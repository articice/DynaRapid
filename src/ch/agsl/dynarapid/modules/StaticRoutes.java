package ch.agsl.dynarapid.modules;

import com.xilinx.rapidwright.design.Design;
import com.xilinx.rapidwright.design.Module;
import com.xilinx.rapidwright.design.ModuleInst;
import com.xilinx.rapidwright.design.Net;
import com.xilinx.rapidwright.design.SitePinInst;
import com.xilinx.rapidwright.device.Node;
import com.xilinx.rapidwright.device.PIP;
import com.xilinx.rapidwright.device.Tile;

import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.HashSet;
import java.util.IdentityHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;

/*
 * A library shape's GND/VCC routing, carried to where the shape is placed. RapidWright's Module
 * keeps a shape's static pins but not their PIPs (2023.2.0 and 2023.2.2), so every constant pin of
 * a placed unit was routed again after the signal nets, and pins with no free way in stayed
 * unrouted: netecho 2026-11-15, CARRY8.DI[7] = GND on the HX pin of a slice whose AX..GX carry
 * signals, in the LSQ dispatchers; Vivado then failed with ~60 node overlaps there.
 * PartialRouter keeps a static net's existing PIPs and routes only its unrouted pins.
 * -Ddynarapid.keepStaticRoutes=false: off (the old behavior).
 */
public final class StaticRoutes
{
    public static final boolean ENABLED = !"false".equals(System.getProperty("dynarapid.keepStaticRoutes"));

    //per Module: the source DCP's GND and VCC PIPs
    private static final Map<Module, List<List<PIP>>> PIPS = Collections.synchronizedMap(new IdentityHashMap<>());

    //node -> net of every PIP end placed so far (the design's routing before the signal nets)
    private static final Map<Design, Map<Node, Net>> USED = Collections.synchronizedMap(new IdentityHashMap<>());

    private StaticRoutes() {}

    public static Module module(Design src, String metaLoc)
    {
        //before the Module: its constructor empties the source's static nets
        List<List<PIP>> l = new ArrayList<>();
        l.add(new ArrayList<>(src.getGndNet().getPIPs()));
        l.add(new ArrayList<>(src.getVccNet().getPIPs()));
        Module m = new Module(src, metaLoc);
        if (ENABLED)
            PIPS.put(m, l);
        return m;
    }

    private static Map<Node, Net> used(Design d)
    {
        return USED.computeIfAbsent(d, k ->
        {
            Map<Node, Net> u = new HashMap<>();
            for (Net n : k.getNets())
                for (PIP p : n.getPIPs())
                {
                    u.put(p.getStartNode(), n);
                    u.put(p.getEndNode(), n);
                }
            return u;
        });
    }

    /*
     * After every unit is placed, before routing: a kept tree whose source StaticSources refuses is
     * removed (with everything downhill of it; its pins are routed again). Vivado takes a free LUT in the
     * shape's footprint as a constant source, and DynaRapid may later place another unit there (netecho
     * 2026-11-15, 50% shapes: 19 sources on buffer/mux cells, 35-19 and GND CONFLICTS); a LUT mux
     * output or a LUT as VCC source only holds its constant in a site Vivado configures itself.
     */
    public static void prune(Design d)
    {
        if (!ENABLED)
            return;
        for (Net net : new Net[] {d.getGndNet(), d.getVccNet()})
        {
            Map<Node, List<PIP>> down = new HashMap<>();
            for (PIP p : net.getPIPs())
                down.computeIfAbsent(p.getStartNode(), k -> new ArrayList<>()).add(p);
            java.util.ArrayDeque<Node> todo = new java.util.ArrayDeque<>();
            int sources = 0;
            for (Node s : down.keySet())
                if (ch.agsl.dynarapid.router.StaticSources.unusable(d, net, s))
                {
                    todo.add(s);
                    sources++;
                }
            Set<PIP> drop = new HashSet<>();
            Set<Node> seen = new HashSet<>(todo);
            while (!todo.isEmpty())
                for (PIP p : down.getOrDefault(todo.poll(), List.of()))
                    if (drop.add(p) && seen.add(p.getEndNode()))
                        todo.add(p.getEndNode());
            if (!drop.isEmpty())
            {
                net.getPIPs().removeIf(drop::contains);
                System.out.println("Static routes: " + sources + " " + net.getName() + " sources on LUT outputs that won't hold the constant, " + drop.size() + " PIPs removed");
            }
            sourcePins(d, net);
        }
    }

    /*
     * After routing: RWRoute (2023.2.2) ties a LUT input meant for GND to VCC and inverts that input in
     * the LUT's INIT, but leaves the logical pin on GND. Vivado keeps it until it touches the LUT, then
     * routes GND to the pin as well (histogram 2026-11-15: GND and VCC on SLICE_X88Y169/C2). Here the
     * logical pin moves to VCC in the LUT's parent cell: same function, netlist and routing agree.
     */
    public static void invertedLutInputs(Design d)
    {
        com.xilinx.rapidwright.edif.EDIFNetlist nl = d.getNetlist();
        nl.resetParentNetMap();
        int moved = 0, skipped = 0;
        for (SitePinInst p : new ArrayList<>(d.getVccNet().getPins()))
        {
            if (p.isOutPin() || !p.isLUTInputPin())
                continue;
            for (com.xilinx.rapidwright.design.Cell c : com.xilinx.rapidwright.design.DesignTools.getConnectedCells(p))
            {
                if (!com.xilinx.rapidwright.design.tools.LUTTools.isCellALUT(c))
                    continue;
                String lp = c.getLogicalPinMapping("A" + p.getName().charAt(1));
                //by name, not c.getEDIFHierCellInst(): EDIFTools.uniqueifyNetlist (routeDesignWithLsqs)
                //copies a shared cell definition for every instance but its first ("_RW<n>"), and the
                //physical cells keep pointing at the original's leaves, so a move went to the first
                //instance's definition and the copy kept its GND pin (atax -On1 2026-11-15: 329
                //pins in 7 units, cmpi0's "j == 20" never true in the netlist)
                com.xilinx.rapidwright.edif.EDIFHierCellInst ehci = nl.getHierCellInstFromName(c.getName());
                if (lp == null || ehci == null)
                {
                    skipped++;
                    continue;
                }
                com.xilinx.rapidwright.edif.EDIFHierPortInst hpi = ehci.getPortInst(lp);
                com.xilinx.rapidwright.edif.EDIFHierNet hn = hpi == null ? null : hpi.getHierarchicalNet();
                com.xilinx.rapidwright.edif.EDIFHierNet parent = hn == null ? null : nl.getParentNet(hn);
                if (parent == null || !parent.getNet().isGND())
                    continue;
                com.xilinx.rapidwright.edif.EDIFCell cell = ehci.getParent().getCellType();
                hpi.getNet().removePortInst(hpi.getPortInst());
                com.xilinx.rapidwright.edif.EDIFTools.getStaticNet(com.xilinx.rapidwright.design.NetType.VCC, cell, nl).addPortInst(hpi.getPortInst());
                moved++;
            }
        }
        nl.resetParentNetMap();
        int left = invertedLeft(d);
        System.out.println("Inverted LUT inputs: " + moved + " logical pins moved from GND to VCC" + (skipped > 0 ? ", " + skipped + " without a logical cell" : "")
                + (left > 0 ? "; " + left + " STILL on GND logically (netlist and routing disagree)" : ""));
    }

    //LUT inputs on the VCC net whose logical net is GND (after invertedLutInputs: 0)
    static int invertedLeft(Design d)
    {
        com.xilinx.rapidwright.edif.EDIFNetlist nl = d.getNetlist();
        int n = 0;
        for (SitePinInst p : d.getVccNet().getPins())
        {
            if (p.isOutPin() || !p.isLUTInputPin())
                continue;
            for (com.xilinx.rapidwright.design.Cell c : com.xilinx.rapidwright.design.DesignTools.getConnectedCells(p))
            {
                if (!com.xilinx.rapidwright.design.tools.LUTTools.isCellALUT(c))
                    continue;
                String lp = c.getLogicalPinMapping("A" + p.getName().charAt(1));
                com.xilinx.rapidwright.edif.EDIFHierCellInst e = nl.getHierCellInstFromName(c.getName());
                com.xilinx.rapidwright.edif.EDIFHierPortInst h = lp == null || e == null ? null : e.getPortInst(lp);
                com.xilinx.rapidwright.edif.EDIFHierNet hn = h == null ? null : h.getHierarchicalNet();
                com.xilinx.rapidwright.edif.EDIFHierNet par = hn == null ? null : nl.getParentNet(hn);
                if (par != null && par.getNet().isGND())
                    n++;
            }
        }
        return n;
    }

    /*
     * The source pins of the kept trees. Vivado's GND trees start at a free LUT output; the Module
     * keeps the tree's PIPs here but not that output pin, so DesignTools.updatePinsIsRouted (which
     * walks a static tree from tie-offs and the net's output pins) found the sinks unrouted and the
     * router routed them a second time (histogram 2026-11-15: 20 GND sink wires driven twice, Vivado
     * CONFLICTS). As RWRoute makes a LUT a static source (GlobalSignalRouting): a SitePinInst on the
     * output, on a detached STATIC_SOURCE SiteInst where no unit uses the site.
     */
    private static void sourcePins(Design d, Net net)
    {
        Set<Node> ends = new HashSet<>();
        for (PIP p : net.getPIPs())
            ends.add(p.getEndNode());
        Set<Node> roots = new HashSet<>();
        for (PIP p : net.getPIPs())
        {
            Node s = p.getStartNode();
            if (s != null && !ends.contains(s) && !s.isTiedToGnd() && !s.isTiedToVcc())
                roots.add(s);
        }
        int made = 0, other = 0;
        for (Node s : roots)
        {
            String w = s.getWireName();
            int at = w.indexOf("_SITE_0_");
            String pin = at < 0 ? "" : w.substring(at + "_SITE_0_".length());
            if (!w.startsWith("CLE_CLE_") || !pin.matches("[A-H](_O|MUX)"))
            {
                other++;
                continue;
            }
            com.xilinx.rapidwright.device.Site site = s.getTile().getSites()[0];
            com.xilinx.rapidwright.design.SiteInst si = d.getSiteInstFromSite(site);
            if (si == null)
            {
                si = new com.xilinx.rapidwright.design.SiteInst(com.xilinx.rapidwright.design.SiteInst.STATIC_SOURCE + "_" + site.getName(), site.getSiteTypeEnum());
                si.place(site);
            }
            else
            {
                SitePinInst have = si.getSitePinInst(pin);
                if (have != null)
                {
                    if (have.getNet() != net)
                        other++;
                    continue;
                }
            }
            SitePinInst spi = new SitePinInst(pin, si);
            net.addPin(spi, false);
            spi.setRouted(true);
            made++;
        }
        if (made + other > 0)
            System.out.println("Static routes: " + net.getName() + " " + made + " LUT source pins made" + (other > 0 ? ", " + other + " roots not a free LUT output" : ""));
    }

    /*
     * After inst.place(): the shape's static PIPs at the instance's location, added to the design's
     * GND/VCC nets, then the instance's static pins those PIPs reach are marked routed. A tree
     * whose relocated PIP lands on a node another net already uses is left out (routed later).
     */
    public static void apply(Design d, Module m, ModuleInst inst)
    {
        List<List<PIP>> l = PIPS.get(m);
        if (l == null)
            return;
        Tile anchor = inst.getAnchor().getTile();
        Map<Node, Net> used = used(d);
        //this instance's own signal routes (and earlier instances', if the map predates them)
        for (Net n : inst.getNets())
            if (!n.isStaticNet())
                for (PIP p : n.getPIPs())
                {
                    used.put(p.getStartNode(), n);
                    used.put(p.getEndNode(), n);
                }
        int added = 0, skipped = 0;
        for (int k = 0; k < 2; k++)
        {
            Net net = k == 0 ? d.getGndNet() : d.getVccNet();
            List<PIP> moved = new ArrayList<>();
            boolean ok = true;
            for (PIP p : l.get(k))
            {
                Tile t = m.getCorrespondingTile(p.getTile(), anchor);
                if (t == null) { ok = false; break; }
                PIP q = new PIP(p);
                q.setTile(t);
                //the region's no-routing tiles and the shell's wires (Holes), as the routers keep to
                //(netecho 2026-11-15: a moved GND tree in INT_X81Y119, Vivado HDPostRouteDRC-04)
                if (ch.agsl.dynarapid.Holes.any() && (ch.agsl.dynarapid.Holes.noRouting(t)
                        || ch.agsl.dynarapid.Holes.shell(q.getStartNode()) || ch.agsl.dynarapid.Holes.shell(q.getEndNode())))
                { ok = false; break; }
                Net a = used.get(q.getStartNode()), b = used.get(q.getEndNode());
                if ((a != null && a != net) || (b != null && b != net)) { ok = false; break; }
                moved.add(q);
            }
            if (!ok)
            {
                skipped += l.get(k).size();
                continue;
            }
            Set<PIP> have = new HashSet<>(net.getPIPs());
            for (PIP q : moved)
                if (have.add(q))
                {
                    net.addPIP(q);
                    used.put(q.getStartNode(), net);
                    used.put(q.getEndNode(), net);
                    added++;
                }
        }
        //mark the instance's static sink pins reached by the added PIPs
        int routed = 0;
        for (Net net : new Net[] {d.getGndNet(), d.getVccNet()})
            for (SitePinInst p : net.getPins())
                if (!p.isOutPin() && !p.isRouted() && p.getSiteInst().getName().startsWith(inst.getName() + "/")
                        && used.get(p.getConnectedNode()) == net)
                {
                    p.setRouted(true);
                    routed++;
                }
        System.out.println("Static routes of " + inst.getName() + ": " + added + " PIPs kept, " + routed + " pins routed"
                + (skipped > 0 ? ", " + skipped + " PIPs left out (conflict)" : ""));
    }
}
