package ch.agsl.dynarapid.entry;

import com.xilinx.rapidwright.device.Device;
import com.xilinx.rapidwright.device.Node;
import com.xilinx.rapidwright.device.PIP;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.Test;

import java.util.HashSet;
import java.util.List;
import java.util.Set;

import static org.junit.jupiter.api.Assertions.*;

/*
 * Where FinishRegion's boundary routes may start. Vivado puts some partition pins on wires that begin
 * in the static rows below a region's pblock and end inside it: BCU1525 regions 1 and 2 have 66 and 81
 * of them, the Varium's region 1 has 15; Varium region 0, where every earlier run was, has none. A net
 * from the static side hangs its region sinks below that node, so the node must count as a start
 * although its tile is outside the footprint (fir -O0 in BCU region 2, 2026-12-06: 89 sinks failed
 * with "expanded 0"). The same on RapidWright 2023.2.2 and 2024.2.3: both name the node by its first
 * wire's tile.
 *
 * The case: INT_X45Y717/NN4_W_BEG0, a real partition pin of BCU region 2 (pblock from Y720), and a
 * footprint of the switch boxes from Y720 up.
 */
public class FinishRegionStartTest
{
    @AfterEach
    public void reset()
    {
        FinishRegion.footprint.clear();
        FinishRegion.sourceNode = null;
        FinishRegion.ppStart = null;
    }

    @Test
    public void partitionPinBelowTheRegionStartsTheRoute()
    {
        Device d = Device.getDevice("xcvu9p");
        Node pp = Node.getNode(d.getTile("INT_X45Y717"), "NN4_W_BEG0");
        Node target = Node.getNode(d.getTile("INT_X45Y721"), "NN1_W_BEG0");
        assertNotNull(pp);
        assertNotNull(target);
        for (int y = 720; y <= 723; y++)
            FinishRegion.footprint.add("INT_X45Y" + y);
        //the node is named by its first wire's tile, below the region
        assertEquals("INT_X45Y717", pp.getTile().getName());
        assertFalse(FinishRegion.allowed(pp.getTile()));

        //before the fix: only the source pin was a start outside the footprint, so nothing to grow from
        FinishRegion.ppStart = null;
        assertNull(FinishRegion.route(new HashSet<>(Set.of(pp)), target, new HashSet<>()));
        assertEquals(0, FinishRegion.lastExpanded);

        //the partition pin as a start: routed, and every switch inside the footprint (the switches out
        //of the partition-pin wire are in its end tile, INT_X45Y721)
        FinishRegion.ppStart = pp;
        List<Node> path = FinishRegion.route(new HashSet<>(Set.of(pp)), target, new HashSet<>());
        assertNotNull(path, FinishRegion.lastReason);
        assertEquals(pp, path.get(0));
        assertEquals(target, path.get(path.size() - 1));
        for (PIP p : FinishRegion.pipsOf(path))
        {
            assertNotNull(p);
            assertTrue(FinishRegion.footprint.contains(p.getTile().getName()), "switch outside the footprint: " + p);
        }
    }
}
