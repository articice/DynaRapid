package ch.agsl.dynarapid.entry;

import com.xilinx.rapidwright.design.Cell;
import com.xilinx.rapidwright.design.Design;
import com.xilinx.rapidwright.design.DesignTools;
import com.xilinx.rapidwright.design.Net;
import com.xilinx.rapidwright.design.NetType;
import com.xilinx.rapidwright.design.SiteInst;
import com.xilinx.rapidwright.design.SitePinInst;
import com.xilinx.rapidwright.design.Unisim;
import com.xilinx.rapidwright.device.BELPin;
import com.xilinx.rapidwright.device.ClockRegion;
import com.xilinx.rapidwright.device.IntentCode;
import com.xilinx.rapidwright.device.Node;
import com.xilinx.rapidwright.device.PIP;
import com.xilinx.rapidwright.device.Site;
import com.xilinx.rapidwright.device.SiteTypeEnum;
import com.xilinx.rapidwright.device.Tile;
import com.xilinx.rapidwright.edif.EDIFCell;
import com.xilinx.rapidwright.edif.EDIFCellInst;
import com.xilinx.rapidwright.edif.EDIFHierCellInst;
import com.xilinx.rapidwright.edif.EDIFHierNet;
import com.xilinx.rapidwright.edif.EDIFNet;
import com.xilinx.rapidwright.edif.EDIFNetlist;
import com.xilinx.rapidwright.edif.EDIFPortInst;
import com.xilinx.rapidwright.edif.EDIFTools;
import com.xilinx.rapidwright.rwroute.RouterHelper;

import java.nio.file.Files;
import java.nio.file.Paths;
import java.util.*;

/*
 * Phase 4 (docs/plans/o0-finish.md): a DynaRapid region design goes into the shell without Vivado's
 * placer or router.
 *
 *   FinishRegion <base.dcp> <dr.dcp> <rp cell> <out.dcp>
 *     -Dfinish.crs=X0Y2:X6Y3,...   without a footprint: the region pblock's clock regions
 *     -Dfinish.footprint=<file>    the region's routing footprint: Vivado's
 *                                  hd_visual/pblock_<r>_Routing_AllTiles.tcl, which write_abstract_shell
 *                                  writes (or a list, one tile per line). Routing stays on its tiles.
 *     -Dfinish.tiles=<file>        without a footprint: tiles outside the clock regions where Vivado
 *                                  routes this region's boundary nets (one name per line)
 *     -Dfinish.prohibited=<file>   sites with PROHIBIT (one name per line)
 *     -Dfinish.pplocs=<file>       the region's partition-pin nodes (get_pplocs: "<pin>\t<node>" per
 *                                  line, written with the abstract shell). A net from the static side
 *                                  that has one reaches the region's sinks only through it.
 *
 * base.dcp: the region's abstract shell (write_abstract_shell -cell, written once per shell build
 * by shell/scripts/finish_shell.tcl from the shell with every region grey-boxed), or that whole
 * grey-boxed shell with this region black-boxed. The static design's routing stays exactly as
 * Vivado locked it.
 *
 * Steps:
 *  0. An abstract shell's dummy route: switches that continue a real net move to that net.
 *  1. Merge: DesignTools.populateBlackBox, except for its cleanup, which unroutes every boundary
 *     net (and with it the shell's locked stubs); here an alias net's pins, site wires and PIPs move
 *     to the parent net.
 *  2. Region outputs DynaRapid tied to a constant get a placed LUT1 driver, as Vivado inserts when
 *     it imports a region (GND_HD_Inserted).
 *  3. Boundary nets: A* from the net's existing tree (static driver pin, shell stub) to each sink,
 *     over free wires in the allowed tiles, ripping up and rerouting DynaRapid nets in the way.
 *     RWRoute can't: it extends only complete connections, and a stub that ends at a partition-pin
 *     node has no source.
 *  4. The new constant pins: A* from the tile's VCC_WIRE.
 * The region clock's pins join the shell's clock net unrouted; Vivado routes that net.
 */
public class FinishRegion
{
    static final List<int[]> crs = new ArrayList<>();
    static final Set<String> extraTiles = new HashSet<>();
    //the routing footprint (-Dfinish.footprint); when given, it alone decides where routing may go
    static final Set<String> footprint = new HashSet<>();
    //partition-pin node per region pin (-Dfinish.pplocs), and per boundary net once merged
    static final Map<String, List<String>> pplocs = new HashMap<>();
    static final Map<Net, Node> ppNode = new HashMap<>();
    //sites with PROHIBIT (-Dfinish.prohibited=<file>, one name per line, from Vivado per shell build)
    static final Set<String> prohibited = new HashSet<>();

    static boolean inCrs(Tile t)
    {
        ClockRegion cr = t.getClockRegion();
        if (cr == null)
            return false;
        for (int[] r : crs)
            if (cr.getInstanceX() >= r[0] && cr.getInstanceX() <= r[2] && cr.getInstanceY() >= r[1] && cr.getInstanceY() <= r[3])
                return true;
        return false;
    }

    static boolean allowed(Tile t)
    {
        if (!footprint.isEmpty())
            return footprint.contains(t.getName());
        return inCrs(t) || extraTiles.contains(t.getName());
    }

    static boolean isConstNet(EDIFNet n)
    {
        for (EDIFPortInst pi : n.getPortInsts())
            if (pi.getCellInst() != null && pi.isOutput())
            {
                String t = pi.getCellInst().getCellType().getName();
                if (t.equals("GND") || t.equals("VCC"))
                    return true;
            }
        return false;
    }

    static boolean isVccNet(EDIFNet n)
    {
        for (EDIFPortInst pi : n.getPortInsts())
            if (pi.getCellInst() != null && pi.isOutput() && pi.getCellInst().getCellType().getName().equals("VCC"))
                return true;
        return false;
    }

    public static void main(String[] args) throws Exception
    {
        if (args.length != 4)
        {
            System.err.println("usage: FinishRegion <base.dcp> <dr.dcp> <rp cell> <out.dcp>");
            System.exit(2);
        }
        String rp = args[2];
        for (String s : System.getProperty("finish.crs", "").split(","))
        {
            if (s.isEmpty())
                continue;
            String[] p = s.replaceAll("[XY]", " ").trim().split("[ :]+");
            crs.add(new int[] {Integer.parseInt(p[0]), Integer.parseInt(p[1]), Integer.parseInt(p[2]), Integer.parseInt(p[3])});
        }
        String pf = System.getProperty("finish.prohibited");
        if (pf != null)
            for (String l : Files.readAllLines(Paths.get(pf)))
                if (!l.isBlank())
                    prohibited.add(l.trim());
        String tf = System.getProperty("finish.tiles");
        if (tf != null)
            for (String l : Files.readAllLines(Paths.get(tf)))
                if (!l.isBlank())
                    extraTiles.add(l.trim());
        String ff = System.getProperty("finish.footprint");
        if (ff != null)
        {
            //Vivado's Tcl ("set mytiles [get_tiles { \\", one tile per line) or a plain list
            for (String l : Files.readAllLines(Paths.get(ff)))
                for (String w : l.trim().split("\\s+"))
                    if (w.matches("[A-Z0-9_]+_X\\d+Y\\d+"))
                        footprint.add(w);
            if (footprint.isEmpty())
                throw new IllegalArgumentException("no tiles in footprint " + ff);
            System.out.println("FINISH footprint " + footprint.size() + " tiles");
        }
        String ppf = System.getProperty("finish.pplocs");
        if (ppf != null)
            for (String l : Files.readAllLines(Paths.get(ppf)))
            {
                String[] w = l.trim().split("\t");
                if (w.length == 2)
                    pplocs.computeIfAbsent(w[0], k -> new ArrayList<>()).add(w[1]);
            }
        long t0 = System.currentTimeMillis();
        Design base = Design.readCheckpoint(args[0]);
        Design dr = Design.readCheckpoint(args[1]);
        System.out.printf("FINISH read %.1f s%n", (System.currentTimeMillis() - t0) / 1000.0);

        //an abstract shell's GLOBAL_DUMMY_ROUTE stands for static routing that isn't in it. Where a
        //bidirectional switch of it continues a real net's stub, Vivado links the two in its own
        //checkpoint but not in one RapidWright writes (RTSTAT-6 on that wire); the switch moves to the
        //real net, so every bit stays and the wire has one owner
        Net dummy = base.getNet("GLOBAL_DUMMY_ROUTE");
        if (dummy != null)
        {
            Map<Node, Net> realEnds = new HashMap<>();
            for (Net n : base.getNets())
                if (n != dummy)
                    for (PIP p : n.getPIPs())
                        realEnds.put(p.getEndNode(), n);
            int moved = 0;
            for (PIP p : new ArrayList<>(dummy.getPIPs()))
            {
                if (!p.isBidirectional())
                    continue;
                //the node the switch is driven from (a reversed switch runs end to start)
                Node drv = p.isReversed() ? p.getEndNode() : p.getStartNode();
                Net r = realEnds.get(drv);
                //clock nets too: a clock distribution segment's direction is a configuration bit, and
                //read as part of the dummy route it came out reversed in the partial bitstream
                if (r == null || r.isStaticNet())
                    continue;
                //the switch and the dummy route downstream of it (the rest of that net in the full shell)
                Map<Node, List<PIP>> byDriver = new HashMap<>();
                for (PIP q : dummy.getPIPs())
                    byDriver.computeIfAbsent(q.isReversed() ? q.getEndNode() : q.getStartNode(), k -> new ArrayList<>()).add(q);
                Set<PIP> sub = new LinkedHashSet<>();
                Deque<PIP> todo = new ArrayDeque<>(List.of(p));
                while (!todo.isEmpty())
                {
                    PIP q = todo.poll();
                    if (!sub.add(q))
                        continue;
                    Node driven = q.isReversed() ? q.getStartNode() : q.getEndNode();
                    todo.addAll(byDriver.getOrDefault(driven, List.of()));
                }
                dummy.getPIPs().removeAll(sub);
                r.getPIPs().addAll(sub);
                moved += sub.size();
                System.out.println("FINISH dummy route: " + p + (p.isReversed() ? " (reversed)" : "") + " and " + (sub.size() - 1) + " switches after it moved to " + r.getName());
            }
            System.out.println("FINISH dummy route: " + moved + " bidirectional switches moved to the nets they continue");
        }

        //2a. tied outputs: in the region's own netlist, a LUT1 drives the port instead of GND/VCC
        long t1 = System.currentTimeMillis();
        EDIFCell top = dr.getTopEDIFCell();
        EDIFNetlist drNl = dr.getNetlist();
        List<String> ties = new ArrayList<>();
        Map<String, Boolean> tieValue = new HashMap<>();
        Map<String, String> tiePort = new HashMap<>();
        for (EDIFNet n : new ArrayList<>(top.getNets()))
        {
            if (!isConstNet(n))
                continue;
            boolean one = isVccNet(n);
            for (EDIFPortInst pi : new ArrayList<>(n.getPortInsts()))
            {
                if (!pi.isTopLevelPort() || !pi.isOutput())
                    continue;
                String leaf = "warp_tie_" + ties.size();
                n.removePortInst(pi);
                EDIFNet tn = top.createNet(leaf);
                tn.addPortInst(pi);
                EDIFCellInst lut = top.createChildCellInst(leaf + "_lut", drNl.getHDIPrimitive(Unisim.LUT1));
                lut.addProperty("INIT", one ? "2'h3" : "2'h0");
                tn.createPortInst("O", lut);
                EDIFTools.getStaticNet(NetType.VCC, top, drNl).createPortInst("I0", lut);
                ties.add(leaf);
                tieValue.put(leaf, one);
                tiePort.put(leaf, pi.getName());
            }
        }

        //1. merge (DesignTools.populateBlackBox without its unrouting cleanup)
        EDIFNetlist nl = base.getNetlist();
        EDIFCellInst inst = nl.getCellInstFromHierName(rp);
        if (inst == null || !inst.isBlackBox())
            throw new IllegalStateException(rp + " is not a black box in " + args[0]);
        if (!inst.getCellType().hasCompatibleInterface(top))
            throw new IllegalStateException(rp + ": the region design's ports differ from the black box's");
        inst.getCellType().getLibrary().removeCell(inst.getCellType());
        nl.migrateCellAndSubCells(top, true);
        inst.setCellType(top);
        nl.removeUnusedCellsFromAllWorkLibraries();
        for (SiteInst si : dr.getSiteInsts())
        {
            for (Cell c : new ArrayList<>(si.getCells()))
            {
                c.updateName(rp + "/" + c.getName());
                if (!c.isRoutethru())
                    base.addCell(c);
                else
                    for (Map.Entry<String, com.xilinx.rapidwright.design.AltPinMapping> p : c.getAltPinMappings().entrySet())
                        p.getValue().setAltCellName(rp + "/" + p.getValue().getAltCellName());
            }
            base.addSiteInst(si);
        }
        int clockPips = 0;
        for (Net net : new ArrayList<>(dr.getNets()))
        {
            if (net.getName().equals(Net.USED_NET))
                continue;
            if (net.isStaticNet())
            {
                Net s = base.getStaticNet(net.getType());
                s.addPins(new ArrayList<>(net.getPins()));
                Set<PIP> u = new HashSet<>(net.getPIPs());
                u.addAll(s.getPIPs());
                s.setPIPs(u);
            }
            else
            {
                if (net.isClockNet())
                {
                    //the region's clock leaves: Vivado routes the shell's clock net to them
                    clockPips += net.getPIPs().size();
                    net.unroute();
                }
                net.updateName(rp + "/" + net.getName());
                base.addNet(net);
            }
        }
        if (drNl.getEncryptedCells() != null && !drNl.getEncryptedCells().isEmpty())
            nl.addEncryptedCells(drNl.getEncryptedCells());
        nl.resetParentNetMap();

        //boundary nets: alias nets fold into the parent net, keeping their routing
        EDIFHierCellInst hinst = nl.getHierCellInstFromName(rp);
        Map<Net, String> boundary = new LinkedHashMap<>();
        Map<Net, EDIFHierNet> boundaryLogical = new LinkedHashMap<>();
        for (EDIFPortInst portInst : hinst.getInst().getPortInsts())
        {
            EDIFHierNet hn = new EDIFHierNet(hinst.getParent(), portInst.getNet());
            EDIFHierNet pn = nl.getParentNet(hn);
            Net parent = base.getNet(pn.getHierarchicalNetName());
            boolean dbg = Boolean.getBoolean("finish.debug") && boundary.size() < 6 || portInst.getName().equals(System.getProperty("finish.debugPort"));
            if (dbg)
            {
                System.out.println("FINISH dbg port " + portInst.getName() + " parent " + pn.getHierarchicalNetName() + " phys " + (parent == null ? "none" : parent.getPins().size() + " pins " + parent.getPIPs().size() + " PIPs"));
                for (EDIFHierNet al : nl.getNetAliases(hn))
                {
                    Net a = base.getNet(al.getHierarchicalNetName());
                    System.out.println("FINISH dbg    alias " + al.getHierarchicalNetName() + (a == null ? " (no phys)" : " phys " + a.getPins().size() + " pins " + a.getPIPs().size() + " PIPs"));
                }
            }
            if (parent == null)
                parent = base.createNet(pn);
            for (EDIFHierNet al : nl.getNetAliases(hn))
            {
                if (parent.getName().equals(al.getHierarchicalNetName()))
                    continue;
                Net alias = base.getNet(al.getHierarchicalNetName());
                if (alias == null || alias == parent)
                    continue;
                for (SiteInst si : new ArrayList<>(alias.getSiteInsts()))
                {
                    List<String> wires = si.getSiteWiresFromNet(alias);
                    if (wires == null)
                        continue;
                    for (String w : new ArrayList<>(wires))
                    {
                        BELPin bp = si.getSite().getBELPins(w)[0];
                        si.unrouteIntraSiteNet(bp, bp);
                        si.routeIntraSiteNet(parent, bp, bp);
                    }
                }
                //the PIPs first: Net.removePin drops the routing to the pin
                Set<PIP> u = new LinkedHashSet<>(parent.getPIPs());
                u.addAll(alias.getPIPs());
                for (SitePinInst p : new ArrayList<>(alias.getPins()))
                {
                    alias.removePin(p);
                    parent.addPin(p);
                }
                parent.setPIPs(new ArrayList<>(u));
                alias.unroute();
                base.removeNet(alias);
            }
            boundary.put(parent, portInst.getName());
            boundaryLogical.put(parent, pn);
            if (dbg)
                System.out.println("FINISH dbg    after merge: " + parent.getName() + " " + parent.getPins().size() + " pins " + parent.getPIPs().size() + " PIPs; in design: " + base.getNet(parent.getName()));
        }
        //DynaRapid creates no site pins for nets that end at a top port: they come from the cells'
        //site routing now that the nets are whole
        indexWires(base);
        int created = 0, folded = 0, noSiteRoute = 0, siteRouted = 0;
        Map<String, Integer> foldedInto = new TreeMap<>(), noRouteBy = new TreeMap<>();
        for (Map.Entry<Net, EDIFHierNet> e : boundaryLogical.entrySet())
        {
            Net parent = e.getKey();
            for (com.xilinx.rapidwright.edif.EDIFHierPortInst lp : nl.getPhysicalPins(e.getValue()))
            {
                Cell c = base.getCell(lp.getFullHierarchicalInstName());
                if (c == null || c.getBEL() == null)
                    continue;
                Set<String> phys = c.getAllPhysicalPinMappings(lp.getPortInst().getName());
                if (phys == null)
                    continue;
                SiteInst si = c.getSiteInst();
                for (String pp : phys)
                {
                    BELPin bp = c.getBEL().getPin(pp);
                    Net w = si.getNetFromSiteWire(bp.getSiteWireName());
                    if (w != null && w != parent && !w.isStaticNet())
                    {
                        if (folded < 8)
                            System.out.println("FINISH fold " + w.getName() + " (" + w.getPins().size() + " pins, " + w.getPIPs().size() + " PIPs) into " + parent.getName() + " at " + si.getSiteName() + "/" + bp);
                        foldedInto.merge(parent.getName(), 1, Integer::sum);
                        fold(base, w, parent);
                        folded++;
                    }
                    String sp = DesignTools.getRoutedSitePinFromPhysicalPin(c, parent, pp);
                    String wn = bp.getSiteWireName();
                    if (parent.getName().endsWith(System.getProperty("finish.debugNet", "\u0000")))
                        System.out.println("FINISH dbg pin " + c.getName() + " " + c.getBEL() + "." + pp + " out " + bp.isOutput() + " wire " + wn
                                + " net " + si.getNetFromSiteWire(wn) + " sitepin? " + si.getSite().getPinIndex(wn) + " routed sp " + sp);
                    if (sp == null && !parent.isClockNet() && si.getSite().getPinIndex(wn) >= 0
                            && (si.getNetFromSiteWire(wn) == null || si.getNetFromSiteWire(wn) == parent))
                    {
                        //a pin whose site wire is a site pin (FF Q -> xQ, LUT input Ax <- Ax) that
                        //DynaRapid left unrouted inside the site: nothing in its design used it
                        BELPin port = si.getSite().getBEL(wn).getPin(wn);
                        if (si.getNetFromSiteWire(wn) == null)
                        {
                            if (bp.isOutput())
                                si.routeIntraSiteNet(parent, bp, port);
                            else
                                si.routeIntraSiteNet(parent, port, bp);
                        }
                        sp = wn;
                        siteRouted++;
                    }
                    if (sp == null)
                    {
                        noSiteRoute++;
                        noRouteBy.merge(parent.getName() + " " + bp.getName(), 1, Integer::sum);
                        if (!parent.isClockNet() && noSiteRoute < 4)
                            System.out.println("FINISH dbg noroute " + c.getName() + " " + c.getBEL() + "." + pp + " wire " + wn + " net " + si.getNetFromSiteWire(wn) + " sitepin? " + si.getSite().getPinIndex(wn));
                        continue;
                    }
                    if (si.getSitePinInst(sp) == null)
                    {
                        parent.createPin(sp, si);
                        created++;
                    }
                }
            }
        }
        System.out.println("FINISH created " + created + " site pins on boundary nets (" + folded + " site-wire nets folded in, " + noSiteRoute + " cell pins without site routing, " + siteRouted + " routed inside their site)");
        foldedInto.entrySet().stream().sorted((a, b) -> b.getValue() - a.getValue()).limit(6).forEach(x -> System.out.println("FINISH   folded into " + x.getKey() + ": " + x.getValue()));
        noRouteBy.entrySet().stream().sorted((a, b) -> b.getValue() - a.getValue()).limit(6).forEach(x -> System.out.println("FINISH   no site routing " + x.getKey() + ": " + x.getValue()));
        if (System.getProperty("finish.debugPort") != null)
            for (Map.Entry<Net, String> e : boundary.entrySet())
                if (e.getValue().equals(System.getProperty("finish.debugPort")))
                    System.out.println("FINISH dbg    after pins: " + e.getKey().getName() + " " + e.getKey().getPins() + " " + e.getKey().getPIPs().size() + " PIPs");
        System.out.printf("FINISH merge %.1f s: %d boundary nets, %d clock PIPs dropped, %d tied outputs%n",
                (System.currentTimeMillis() - t1) / 1000.0, boundary.size(), clockPips, ties.size());

        //2b. place the tie LUTs next to what they drive
        long t2 = System.currentTimeMillis();
        List<Site> free = new ArrayList<>();
        for (Tile t : base.getDevice().getAllTiles())
            if (footprint.isEmpty() ? inCrs(t) : footprint.contains(t.getName()))
                for (Site s : t.getSites())
                    if ((s.getSiteTypeEnum() == SiteTypeEnum.SLICEL || s.getSiteTypeEnum() == SiteTypeEnum.SLICEM)
                            && base.getSiteInstFromSite(s) == null && !prohibited.contains(s.getName()))
                        free.add(s);
        List<SitePinInst> staticPins = new ArrayList<>();
        for (String leaf : ties)
        {
            String hier = rp + "/" + leaf;
            Net n = base.getNet(nl.getParentNet(nl.getHierNetFromName(hier)).getHierarchicalNetName());
            if (n == null)
                n = base.createNet(nl.getParentNet(nl.getHierNetFromName(hier)));
            //near the net's existing routing (a stub) or its first sink
            Tile near = null;
            if (!n.getPIPs().isEmpty())
                near = n.getPIPs().get(0).getTile();
            else
                for (SitePinInst p : n.getPins())
                    if (!p.isOutPin()) { near = p.getTile(); break; }
            Site best = null;
            int bd = Integer.MAX_VALUE;
            for (Site s : free)
            {
                int d = near == null ? 0 : Math.abs(s.getTile().getTileXCoordinate() - near.getTileXCoordinate())
                        + Math.abs(s.getTile().getTileYCoordinate() - near.getTileYCoordinate());
                if (d < bd) { bd = d; best = s; }
            }
            free.remove(best);
            Cell c = base.createCell(rp + "/" + leaf + "_lut", nl.getCellInstFromHierName(rp + "/" + leaf + "_lut"));
            base.placeCell(c, best, best.getBEL("A6LUT"));
            c.getPinMappingsP2L().clear();
            c.addPinMapping("A6", "I0");
            c.addPinMapping("O6", "O");
            SiteInst si = base.getSiteInstFromSite(best);
            SitePinInst out = n.createPin("A_O", si);
            si.routeIntraSiteNet(n, best.getBEL("A6LUT").getPin("O6"), best.getBEL("A_O").getPin("A_O"));
            Net vcc = base.getVccNet();
            SitePinInst in = vcc.createPin("A6", si);
            si.routeIntraSiteNet(vcc, best.getBEL("A6").getPin("A6"), best.getBEL("A6LUT").getPin("A6"));
            staticPins.add(in);
            boundary.put(n, tiePort.get(leaf));
        }
        System.out.printf("FINISH ties %.1f s%n", (System.currentTimeMillis() - t2) / 1000.0);

        //3. boundary nets
        long t3 = System.currentTimeMillis();
        Map<Node, Net> owner = new HashMap<>();
        for (Net n : base.getNets())
        {
            for (PIP p : n.getPIPs())
            {
                owner.put(p.getStartNode(), n);
                owner.put(p.getEndNode(), n);
            }
            for (SitePinInst p : n.getPins())
            {
                Node x = p.getConnectedNode();
                if (x != null)
                    owner.put(x, n);
            }
        }
        Set<Node> used = owner.keySet();
        int routed = 0, failed = 0, pips = 0, outside = 0, ripped = 0, rerouted = 0, rerouteFailed = 0;
        List<String> failures = new ArrayList<>();
        Set<Net> boundaryNets = boundary.keySet();
        //a boundary net's partition-pin node (the clock has many and is Vivado's)
        for (Map.Entry<Net, String> e : boundary.entrySet())
        {
            List<String> pp = pplocs.get(e.getValue());
            if (pp == null || pp.size() != 1)
                continue;
            String[] tw = pp.get(0).split("/", 2);
            Tile t = base.getDevice().getTile(tw[0]);
            Node x = t == null ? null : Node.getNode(t, tw[1]);
            if (x == null)
                throw new IllegalStateException("partition pin " + e.getValue() + ": no node " + pp.get(0));
            ppNode.put(e.getKey(), x);
        }
        if (ppf != null)
            System.out.println("FINISH partition-pin nodes: " + ppNode.size() + " boundary nets");
        Deque<Net> rippedNets = new ArrayDeque<>();
        //DynaRapid nets this router couldn't put back: Vivado routes them with the clock (route_design -nets)
        List<String> leftNets = new ArrayList<>();
        for (Map.Entry<Net, String> e : boundary.entrySet())
        {
            Net n = e.getKey();
            if (n.isClockNet() || n.isStaticNet() || n.getName().endsWith("kclk"))
                continue;
            int[] r = routeNet(n, owner, rp, boundaryNets, rippedNets, failures);
            routed += r[0]; failed += r[1]; pips += r[2]; outside += r[3];
        }
        //DynaRapid nets ripped up to reach a walled-in boundary pin
        while (!rippedNets.isEmpty())
        {
            Net n = rippedNets.poll();
            ripped++;
            //a net that can't be put back may rip up others two wires around its pin (capped)
            deepRip = true;
            int before = failures.size();
            int[] r = routeNet(n, owner, rp, boundaryNets, ripped < 60 ? rippedNets : null, failures);
            deepRip = false;
            if (r[1] > 0)
                leftNets.add(n.getName());
            rerouted += r[0]; rerouteFailed += r[1]; pips += r[2]; outside += r[3];
        }
        failed += rerouteFailed;
        System.out.printf("FINISH boundary %.1f s: %d sinks routed (%d PIPs, %d outside the allowed tiles), %d failed; %d DynaRapid nets ripped up, %d of their sinks rerouted, %d not%n",
                (System.currentTimeMillis() - t3) / 1000.0, routed, pips, outside, failed - rerouteFailed, ripped, rerouted, rerouteFailed);
        failures.forEach(f -> System.out.println("FINISH   failed " + f));

        //4. constant pins of the ties: from the INT tile's VCC tie-off
        long t4 = System.currentTimeMillis();
        int left = 0;
        Net vccNet = base.getVccNet();
        for (SitePinInst p : staticPins)
        {
            Node target = p.getConnectedNode();
            Node tie = Node.getNode(target.getTile(), "VCC_WIRE");
            sourceNode = null;
            List<Node> path = tie == null ? null : route(new HashSet<>(List.of(tie)), target, used);
            if (path == null)
            {
                left++;
                continue;
            }
            vccNet.getPIPs().addAll(pipsOf(path));
            for (Node x : path)
                owner.put(x, vccNet);
            p.setRouted(true);
        }
        System.out.printf("FINISH static %.1f s: %d pins, %d unrouted%n", (System.currentTimeMillis() - t4) / 1000.0, staticPins.size(), left);

        long t5 = System.currentTimeMillis();
        //with <out>_load.tcl when the shell has encrypted cores (the CMACs): Vivado must open it that way
        ch.agsl.dynarapid.modules.EncryptedCores.writeCheckpoint(base, args[3]);
        Files.write(Paths.get(args[3].replaceAll("\\.dcp$", "") + "_vivado_nets.txt"), leftNets);
        System.out.printf("FINISH write %.1f s; total %.1f s; %d region nets left for Vivado%n", (System.currentTimeMillis() - t5) / 1000.0, (System.currentTimeMillis() - t0) / 1000.0, leftNets.size());
        //boundary and constant pins must all be routed here; region-internal leftovers go to Vivado
        if (failed - rerouteFailed > 0 || left > 0)
            System.exit(1);
    }

    //a net's site wires, pins and PIPs move to another net (an alias the netlist doesn't report)
    //site wires by net, over all site instances (a net without site pins has no SiteInst list)
    static Map<Net, List<Object[]>> wiresOf;

    static void indexWires(Design d)
    {
        wiresOf = new HashMap<>();
        for (SiteInst si : d.getSiteInsts())
            for (Map.Entry<String, Net> e : si.getSiteWireToNetMap().entrySet())
                if (e.getValue() != null)
                    wiresOf.computeIfAbsent(e.getValue(), k -> new ArrayList<>()).add(new Object[] {si, e.getKey()});
    }

    static void fold(Design d, Net from, Net to)
    {
        for (Object[] sw : wiresOf.getOrDefault(from, List.of()))
        {
            SiteInst si = (SiteInst) sw[0];
            String w = (String) sw[1];
            if (si.getNetFromSiteWire(w) != from)
                continue;
            BELPin bp = si.getSite().getBELPins(w)[0];
            si.unrouteIntraSiteNet(bp, bp);
            si.routeIntraSiteNet(to, bp, bp);
            wiresOf.computeIfAbsent(to, k -> new ArrayList<>()).add(sw);
        }
        wiresOf.remove(from);
        Set<PIP> u = new LinkedHashSet<>(to.getPIPs());
        u.addAll(from.getPIPs());
        for (SitePinInst p : new ArrayList<>(from.getPins()))
        {
            from.removePin(p);
            to.addPin(p);
        }
        to.setPIPs(new ArrayList<>(u));
        from.unroute();
        d.removeNet(from);
    }

    //wires the boundary router may use: interconnect only, a pin's input wire only as the target
    static boolean usable(Node n, Node target)
    {
        if (n.equals(target))
            return true;
        IntentCode ic = n.getIntentCode();
        switch (ic)
        {
            case NODE_SINGLE: case NODE_DOUBLE: case NODE_HQUAD: case NODE_VQUAD:
            case NODE_HLONG: case NODE_VLONG: case NODE_LOCAL:
                return true;
            default:
                return false;
        }
    }

    //routes a net's unrouted sinks from its existing tree; with rip (boundary nets), a sink whose input
    //wires are all taken by DynaRapid nets gets them freed: those nets go on rip and are routed again later
    static int[] routeNet(Net n, Map<Node, Net> owner, String rp, Set<Net> boundaryNets, Deque<Net> rip, List<String> failures)
    {
        int routed = 0, failed = 0, pips = 0, outside = 0;
        SitePinInst src = n.getSource();
        sourceNode = src == null ? null : src.getConnectedNode();
        //the tree is what the source reaches; other routing on the net is a shell stub that starts at a
        //partition-pin node and must be joined at that node
        Map<Node, List<PIP>> from = new HashMap<>();
        Set<Node> ends = new HashSet<>();
        for (PIP p : n.getPIPs())
        {
            from.computeIfAbsent(p.getStartNode(), k -> new ArrayList<>()).add(p);
            ends.add(p.getEndNode());
            if (p.isBidirectional())
            {
                from.computeIfAbsent(p.getEndNode(), k -> new ArrayList<>()).add(p);
                ends.add(p.getStartNode());
            }
        }
        Set<Node> tree = new HashSet<>();
        if (sourceNode != null)
            grow(tree, sourceNode, from);
        //everything already connected (static sinks included); tree: where new routing may start
        Set<Node> reached = new HashSet<>(tree);
        //a net from the static side with a partition pin: the region's sinks hang below that node, never
        //off the static routing before it (DFX: Constraints 18-4430)
        Node pp = ppNode.get(n);
        if (pp != null && tree.contains(pp))
        {
            tree.clear();
            grow(tree, pp, from);
        }
        List<Node> roots = new ArrayList<>();
        for (Node st : from.keySet())
            if (!ends.contains(st) && !reached.contains(st))
                roots.add(st);
        if (n.getName().endsWith(System.getProperty("finish.debugNet", "\u0000")))
        {
            System.out.println("FINISH dbg net " + n.getName() + " src " + sourceNode + " roots " + roots + " tree " + tree.size());
            for (PIP p : n.getPIPs())
                System.out.println("FINISH dbg    " + p + (p.isBidirectional() ? " (bidir)" : ""));
        }
        for (Node root : roots)
        {
            if (reached.contains(root) || sourceNode == null)
                continue;
            List<Node> path = route(tree, root, owner.keySet());
            if (path == null)
            {
                failed++;
                if (failures.size() < 25)
                    failures.add(n.getName() + " -> stub root " + root + " (" + lastReason + ")");
                continue;
            }
            List<PIP> newPips = pipsOf(path);
            n.getPIPs().addAll(newPips);
            pips += newPips.size();
            for (Node x : path)
                owner.put(x, n);
            tree.addAll(path);
            grow(tree, root, from);
            reached.addAll(tree);
        }
        List<SitePinInst> sinks = new ArrayList<>();
        for (SitePinInst sink : n.getPins())
            if (!sink.isOutPin() && sink.getConnectedNode() != null && !reached.contains(sink.getConnectedNode()))
                sinks.add(sink);
        if (src != null)
        {
            Tile st = src.getTile();
            sinks.sort(Comparator.comparingInt(x -> Math.abs(x.getTile().getTileXCoordinate() - st.getTileXCoordinate())
                    + Math.abs(x.getTile().getTileYCoordinate() - st.getTileYCoordinate())));
        }
        for (SitePinInst sink : sinks)
        {
            Node target = sink.getConnectedNode();
            if (reached.contains(target))
                continue;
            List<Node> path = route(tree, target, owner.keySet());
            if (path == null && rip != null)
            {
                //free the target's input wires held by DynaRapid's own nets
                boolean any = false;
                Set<Node> around = new HashSet<>();
                for (Node u : target.getAllUphillNodes())
                {
                    around.add(u);
                    if (deepRip)
                        around.addAll(u.getAllUphillNodes());
                }
                for (Node u : around)
                {
                    Net o = owner.get(u);
                    if (o == null || o == n || o.isStaticNet() || o.isClockNet() || boundaryNets.contains(o) || !o.getName().startsWith(rp + "/"))
                        continue;
                    unrouteNet(o, owner);
                    rip.add(o);
                    any = true;
                }
                if (any)
                    path = route(tree, target, owner.keySet());
            }
            if (path == null)
            {
                failed++;
                if (failures.size() < 25)
                    failures.add(n.getName() + " -> " + sink + " (sink tile " + target.getTile() + (allowed(target.getTile()) ? "" : " NOT ALLOWED")
                             + ", expanded " + lastExpanded + " (" + lastReason + "), free input wires " + target.getAllUphillNodes().stream().filter(u -> !owner.containsKey(u)).count() + ")");
                continue;
            }
            List<PIP> newPips = pipsOf(path);
            for (PIP p : newPips)
                if (!allowed(p.getTile()) && !p.getStartNode().equals(sourceNode))
                    outside++;
            n.getPIPs().addAll(newPips);
            pips += newPips.size();
            for (Node x : path)
            {
                owner.put(x, n);
                tree.add(x);
                reached.add(x);
            }
            sink.setRouted(true);
            routed++;
        }
        return new int[] {routed, failed, pips, outside};
    }

    static boolean deepRip;

    //the switches along a path, one per hop; a bidirectional switch used end-to-start is marked reversed
    //(RouterHelper.getPIPsFromNodes lost the last hop into BYPASS pins)
    static List<PIP> pipsOf(List<Node> path)
    {
        List<PIP> ps = new ArrayList<>();
        for (int i = 0; i + 1 < path.size(); i++)
        {
            Node a = path.get(i), b = path.get(i + 1);
            PIP p = PIP.getArbitraryPIP(a, b);
            if (p == null)
            {
                p = PIP.getArbitraryPIP(b, a);
                if (p != null && p.isBidirectional())
                {
                    p.setIsReversed(true);
                    ps.add(p);
                    continue;
                }
                ps.add(null);
                continue;
            }
            if (p.isBidirectional() && !p.getStartNode().equals(a))
                p.setIsReversed(true);
            ps.add(p);
        }
        return ps;
    }

    static void grow(Set<Node> tree, Node start, Map<Node, List<PIP>> from)
    {
        Deque<Node> q = new ArrayDeque<>(List.of(start));
        Set<Node> seen = new HashSet<>();
        while (!q.isEmpty())
        {
            Node x = q.poll();
            if (!seen.add(x))
                continue;
            tree.add(x);
            for (PIP p : from.getOrDefault(x, List.of()))
                q.add(p.getStartNode().equals(x) ? p.getEndNode() : p.getStartNode());
        }
    }

    static void unrouteNet(Net o, Map<Node, Net> owner)
    {
        for (PIP p : o.getPIPs())
        {
            if (owner.get(p.getStartNode()) == o)
                owner.remove(p.getStartNode());
            if (owner.get(p.getEndNode()) == o)
                owner.remove(p.getEndNode());
        }
        o.getPIPs().clear();
        for (SitePinInst p : o.getPins())
        {
            p.setRouted(false);
            if (p.getConnectedNode() != null)
                owner.put(p.getConnectedNode(), o);
        }
    }

    static List<Node> route(Set<Node> tree, Node target, Set<Node> used)
    {
        Tile tt = target.getTile();
        int tx = tt.getTileXCoordinate(), ty = tt.getTileYCoordinate();
        //the target's input wires (two levels) may be of any kind: BRAM/DSP pins are fed through interface wires
        Set<Node> feeders = new HashSet<>();
        for (Node u : target.getAllUphillNodes())
        {
            feeders.add(u);
            feeders.addAll(u.getAllUphillNodes());
        }
        Map<Node, Node> prev = new HashMap<>();
        Map<Node, Integer> cost = new HashMap<>();
        PriorityQueue<Object[]> q = new PriorityQueue<>(Comparator.comparingInt(o -> (Integer) o[1]));
        for (Node s : tree)
        {
            //grow only from wires whose switches the region may program (or the source pin itself)
            if (!allowed(s.getTile()) && !s.equals(sourceNode))
                continue;
            cost.put(s, 0);
            q.add(new Object[] {s, h(s, tx, ty)});
        }
        int expanded = 0;
        while (!q.isEmpty() && expanded < 400000)
        {
            Node n = (Node) ((Object[]) q.poll())[0];
            if (n.equals(target))
            {
                LinkedList<Node> path = new LinkedList<>();
                for (Node x = n; x != null; x = prev.get(x))
                    path.addFirst(x);
                //the switches: none a route-thru, none outside the allowed tiles (but the source's own)
                List<PIP> ps = pipsOf(path);
                for (PIP p : ps)
                    if (p == null || p.isRouteThru() || (!allowed(p.getTile()) && !p.getStartNode().equals(sourceNode)))
                    {
                        lastExpanded = expanded;
                        lastReason = p == null ? "no PIP" : p.isRouteThru() ? "route-thru " + p : "outside " + p;
                        return null;
                    }
                return path;
            }
            expanded++;
            int c = cost.get(n);
            for (Node d : n.getAllDownhillNodes())
            {
                if (!d.equals(target) && (used.contains(d) || tree.contains(d)))
                    continue;
                if (!allowed(d.getTile()) || !(usable(d, target) || feeders.contains(d)))
                    continue;
                if (feeders.contains(d) || d.equals(target))
                {
                    //the last hops into a pin: check the switch now (route-thrus live here)
                    PIP p = PIP.getArbitraryPIP(n, d);
                    if (p == null || p.isRouteThru() || (!allowed(p.getTile()) && !n.equals(sourceNode)))
                        continue;
                }
                int nc = c + 1 + (d.getIntentCode() == IntentCode.NODE_HLONG || d.getIntentCode() == IntentCode.NODE_VLONG ? 2 : 0);
                Integer old = cost.get(d);
                if (old != null && old <= nc)
                    continue;
                cost.put(d, nc);
                prev.put(d, n);
                q.add(new Object[] {d, nc + h(d, tx, ty)});
            }
        }
        lastExpanded = expanded;
        lastReason = q.isEmpty() ? "nothing left to expand" : "expansion limit";
        return null;
    }
    static int lastExpanded;
    static String lastReason;
    //the net's source pin wire: a start even outside the allowed tiles (a static driver next to the pblock)
    static Node sourceNode;

    static int h(Node n, int tx, int ty)
    {
        Tile t = n.getTile();
        return Math.abs(t.getTileXCoordinate() - tx) + Math.abs(t.getTileYCoordinate() - ty);
    }
}
