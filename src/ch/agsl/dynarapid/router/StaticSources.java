package ch.agsl.dynarapid.router;

import com.xilinx.rapidwright.design.Design;
import com.xilinx.rapidwright.design.Net;
import com.xilinx.rapidwright.design.SiteInst;
import com.xilinx.rapidwright.device.Node;
import com.xilinx.rapidwright.device.PIP;
import com.xilinx.rapidwright.device.SitePIP;
import com.xilinx.rapidwright.device.Tile;

import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Set;
import java.util.function.Predicate;

/*
 * Which LUT outputs a GND/VCC route may start from. RWRoute takes a LUT output (x_O, xMUX) as a
 * static source when its site wire carries no net (GlobalSignalRouting.isNodeUsableStaticSource) and
 * leaves the site's configuration to Vivado, which then decides the value on the wire:
 *  - xMUX: Vivado sets the output mux to the unused LUT (OUTMUXx:D6) only in a site with no cells. In a
 *    site that holds cells it keeps the checkpoint's site configuration, where RapidWright set no
 *    OUTMUX: the mux stays at its default and reads 1 (fir -O0, BCU1525 regions 0 and 2, 2026-12-06:
 *    the multiplier's A[19] and A[21:26] tied to SLICE_X91Y838/FMUX, every product off by -0x180000*d;
 *    the routed-netlist simulation, which is logical, passed).
 *  - VCC from any LUT output: Vivado leaves such a LUT unconfigured the same way, and an unconfigured
 *    LUT outputs 0. Every switch box has a VCC_WIRE, so VCC never needs a LUT.
 *  - x_O of a LUT pair holding a cell, or of a LUT used as a route-through: the output carries that
 *    signal, or Vivado rejects the site (PDIL-1, "Cannot replace net ... with net GLOBAL_LOGIC0 on bel
 *    pin OUTMUXx/D6") and its router never clears the overlap (RWRoute 2023.2).
 *  - any LUT output in a site outside the region's placement list: not the region's to use (netecho
 *    -On1 2026-11-16: GND from INT_X70Y183 LOGIC_OUTS_E0, Vivado HDPostRouteDRC-04).
 * What remains is GND from x_O of an unused LUT pair in the region: x_O is wired straight to the LUT's
 * O6, and an unconfigured LUT outputs 0.
 * The routers refuse the rest (SafeRWRoute, SafePartialRouter), StaticRoutes.prune drops kept library
 * routes that start there, and require() fails a build that still has one. RapidWright isn't patched.
 */
public final class StaticSources
{
    private StaticSources() {}

    //why a GND (vcc false) or VCC route may not start at this node; null if it may, or if the node is
    //no LUT output (VCC_WIRE, a shell stub)
    public static String whyUnusable(Design design, boolean vcc, Node node)
    {
        String w = node.getWireName();
        if (!w.startsWith("CLE_CLE_"))
            return null;
        int at = w.indexOf("_SITE_0_");
        if (at < 0)
            return null;
        String pin = w.substring(at + "_SITE_0_".length());
        if (!pin.matches("[A-H](_O|MUX)"))
            return null;
        if (ch.agsl.dynarapid.Holes.outsidePlacement(node.getTile()))
            return "a LUT outside the region's placement";
        if (vcc)
            return "VCC from a LUT output";
        if (pin.endsWith("MUX"))
            return "a LUT output mux (xMUX)";
        SiteInst si = design.getSiteInstFromSite(node.getTile().getSites()[0]);
        if (si == null)
            return null;
        char l = pin.charAt(0);
        for (String b : new String[] {l + "6LUT", l + "5LUT"})
            if (si.getCell(b) != null)
                return b + " holds a cell";
        for (SitePIP sp : si.getUsedSitePIPs())
            if (sp.getBELName().equals(l + "6LUT") || sp.getBELName().equals(l + "5LUT"))
                return sp.getBELName() + " is a route-through";
        return null;
    }

    public static boolean unusable(Design design, Net net, Node node)
    {
        return whyUnusable(design, net.isVCCNet(), node) != null;
    }

    //the sources of the design's GND and VCC routing (nodes no PIP of the net drives) on tiles inRegion
    //accepts, that whyUnusable refuses: "<net> from <node>: <why>"
    public static List<String> check(Design design, Predicate<Tile> inRegion)
    {
        List<String> bad = new ArrayList<>();
        for (Net net : new Net[] {design.getGndNet(), design.getVccNet()})
        {
            Set<Node> ends = new HashSet<>();
            for (PIP p : net.getPIPs())
                ends.add(p.getEndNode());
            Set<Node> seen = new HashSet<>();
            for (PIP p : net.getPIPs())
            {
                Node s = p.getStartNode();
                if (ends.contains(s) || !seen.add(s) || !inRegion.test(s.getTile()))
                    continue;
                String why = whyUnusable(design, net.isVCCNet(), s);
                if (why != null)
                    bad.add(net.getName() + " from " + s + ": " + why);
            }
        }
        return bad;
    }

    //the backstop before a checkpoint is written: a constant from an unusable source reads wrong on
    //hardware with nothing in simulation to show it. -Ddynarapid.staticSources=warn only prints.
    public static void require(Design design, Predicate<Tile> inRegion, String where)
    {
        List<String> bad = check(design, inRegion);
        if (bad.isEmpty())
        {
            System.out.println(where + " static sources: all usable");
            return;
        }
        String msg = where + " static sources: " + bad.size() + " GND/VCC routes start at LUT outputs that won't hold the constant: "
                + String.join("; ", bad.subList(0, Math.min(8, bad.size())));
        if (!"warn".equals(System.getProperty("dynarapid.staticSources")))
            throw new IllegalStateException(msg);
        System.out.println(msg);
    }
}
