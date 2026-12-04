package ch.agsl.dynarapid.router;

import com.xilinx.rapidwright.design.Design;
import com.xilinx.rapidwright.design.SiteInst;
import com.xilinx.rapidwright.device.Node;

/*
 * RWRoute 2023.2 takes a LUT output (x_O, xMUX) as a GND/VCC source when the output's site wire
 * carries no net (GlobalSignalRouting.isNodeUsableStaticSource). It doesn't look at the LUT cells,
 * so it takes a 6-input LUT's xMUX, an x_O whose 5LUT is in use, and LUTs used as route-throughs
 * (carry inputs, O6=A6). Vivado rejects those sites (PDIL-1, "Cannot replace net ... with net
 * GLOBAL_LOGIC0 on bel pin OUTMUXx/D6"); its router then never clears the overlap.
 * The routers below refuse those outputs to static nets; RapidWright itself is not patched.
 */
public final class StaticSources
{
    private StaticSources() {}

    //a LUT output whose LUT pair holds a cell (logic or route-thru), or in a site the region may not use
    public static boolean occupiedLutOutput(Design design, Node node)
    {
        String w = node.getWireName();
        if (!w.startsWith("CLE_CLE_") || !(w.endsWith("_O") || w.endsWith("MUX")))
            return false;
        int at = w.indexOf("_SITE_0_");
        if (at < 0)
            return false;
        String pin = w.substring(at + "_SITE_0_".length());
        if (!pin.matches("[A-H](_O|MUX)"))
            return false;
        //a LUT in a site outside the region's placement list (the shell's slice next to the region's
        //routing): not the region's to use (netecho -On1 2026-11-16: GND from INT_X70Y183
        //LOGIC_OUTS_E0, Vivado HDPostRouteDRC-04)
        if (ch.agsl.dynarapid.Holes.outsidePlacement(node.getTile()))
            return true;
        SiteInst si = design.getSiteInstFromSite(node.getTile().getSites()[0]);
        if (si == null)
            return false;
        char l = pin.charAt(0);
        return si.getCell(l + "6LUT") != null || si.getCell(l + "5LUT") != null;
    }
}
