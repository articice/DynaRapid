package ch.agsl.dynarapid.router;

import com.xilinx.rapidwright.design.Design;
import com.xilinx.rapidwright.design.SiteInst;
import com.xilinx.rapidwright.design.Unisim;
import com.xilinx.rapidwright.device.Node;
import com.xilinx.rapidwright.device.SitePIP;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

import java.util.List;

import static org.junit.jupiter.api.Assertions.*;

/*
 * Which LUT outputs may start a GND/VCC route (StaticSources). The case behind the xMUX rule: fir -O0
 * in BCU1525 region 2 (2026-12-06) took GND for the multiplier's A[19] and A[21:26] from
 * SLICE_X91Y838/FMUX while its A-D LUTs and E-H flip-flops held an mc_rd_arb sub-unit and the F LUTs
 * were free. Vivado set no output mux in that occupied slice, FMUX read 1 and every product was off by
 * -0x180000*d. The same slice and an empty one (SLICE_X88Y843) here.
 */
public class StaticSourcesTest
{
    static final String PART = "xcvu9p-fsgd2104-2L-e";
    Design d;

    @BeforeEach
    public void design()
    {
        d = new Design("static_sources", PART);
        //SLICE_X91Y838 as in the failing build: A-D LUTs and E-H flip-flops in use, F LUTs free
        for (char l = 'A'; l <= 'D'; l++)
            d.createAndPlaceCell("lut" + l, Unisim.LUT3, "SLICE_X91Y838/" + l + "6LUT");
        for (char l = 'E'; l <= 'H'; l++)
            d.createAndPlaceCell("ff" + l, Unisim.FDRE, "SLICE_X91Y838/" + l + "FF");
    }

    Node occupied(String pin)
    {
        Node n = Node.getNode(d.getDevice().getTile("CLEL_R_X58Y838"), "CLE_CLE_L_SITE_0_" + pin);
        assertNotNull(n, pin);
        return n;
    }

    Node empty(String pin)
    {
        Node n = Node.getNode(d.getDevice().getTile("CLEM_X57Y843"), "CLE_CLE_M_SITE_0_" + pin);
        assertNotNull(n, pin);
        return n;
    }

    @Test
    public void lutMuxOutputIsNoSource()
    {
        //the failing build's source: a free F LUT pair in an occupied slice, through its output mux
        assertEquals("a LUT output mux (xMUX)", StaticSources.whyUnusable(d, false, occupied("FMUX")));
        //in an empty slice Vivado sets the mux itself, but the rule doesn't lean on that
        assertNotNull(StaticSources.whyUnusable(d, false, empty("HMUX")));
    }

    @Test
    public void freeLutOutputIsGndSource()
    {
        //x_O is the LUT's O6, and an unconfigured LUT outputs 0: in the occupied slice as in the empty one
        assertNull(StaticSources.whyUnusable(d, false, occupied("F_O")));
        assertNull(StaticSources.whyUnusable(d, false, empty("H_O")));
    }

    @Test
    public void usedLutOutputIsNoSource()
    {
        assertEquals("A6LUT holds a cell", StaticSources.whyUnusable(d, false, occupied("A_O")));
        //a LUT used as a route-through carries that signal
        SiteInst si = d.getSiteInstFromSiteName("SLICE_X91Y838");
        SitePIP rt = si.getSitePIP("F6LUT", "A1");
        assertNotNull(rt);
        si.addSitePIP(rt);
        assertEquals("F6LUT is a route-through", StaticSources.whyUnusable(d, false, occupied("F_O")));
    }

    @Test
    public void vccNeverFromLut()
    {
        assertEquals("VCC from a LUT output", StaticSources.whyUnusable(d, true, empty("H_O")));
        Node vccWire = Node.getNode(d.getDevice().getTile("INT_X57Y843"), "VCC_WIRE");
        assertNotNull(vccWire);
        assertNull(StaticSources.whyUnusable(d, true, vccWire));
    }

    @Test
    public void checkNamesBadSourcesOnly()
    {
        d.getGndNet().addPIP(occupied("FMUX").getAllDownhillPIPs().get(0));
        d.getGndNet().addPIP(occupied("F_O").getAllDownhillPIPs().get(0));
        d.getVccNet().addPIP(empty("H_O").getAllDownhillPIPs().get(0));
        List<String> bad = StaticSources.check(d, t -> true);
        assertEquals(2, bad.size(), bad.toString());
        assertTrue(bad.stream().anyMatch(b -> b.contains("FMUX") && b.contains("xMUX")), bad.toString());
        assertTrue(bad.stream().anyMatch(b -> b.contains("H_O") && b.contains("VCC")), bad.toString());
        //sources outside the region (the shell's own routing in FinishRegion) aren't checked
        assertTrue(StaticSources.check(d, t -> false).isEmpty());
        assertThrows(IllegalStateException.class, () -> StaticSources.require(d, t -> true, "test"));
    }
}
