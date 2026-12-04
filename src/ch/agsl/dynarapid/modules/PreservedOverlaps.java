package ch.agsl.dynarapid.modules;

import com.xilinx.rapidwright.design.Design;
import com.xilinx.rapidwright.design.Net;
import com.xilinx.rapidwright.design.SitePinInst;
import com.xilinx.rapidwright.device.Node;
import com.xilinx.rapidwright.device.PIP;

import java.util.HashMap;
import java.util.LinkedHashSet;
import java.util.Map;
import java.util.Set;

/*
 * Placed library shapes whose own routes share a wire. Vivado's CONTAIN_ROUTING lets a shape's
 * routes out of its pblock by a few tiles; the LSQ assembler keeps sub-units that far apart
 * (LsqAssembler.escape), the placer of the other units doesn't (histogram 2026-11-15: wr_mem_ro
 * host_q[2] and wr_scalar rd_o[31]_i_6_n_0 both on INT_X57Y160/INT_NODE_SDQ_55_INT_OUT0, Vivado
 * CONFLICTS). After placement, before routing: of two signal nets on one wire the one with fewer
 * PIPs is unrouted (the router routes it again with the kernel's nets); a signal net on a wire of a
 * kept constant tree (StaticRoutes) is unrouted. -Ddynarapid.preservedOverlaps=false: off.
 */
public final class PreservedOverlaps
{
    private PreservedOverlaps() {}

    public static int fix(Design d)
    {
        return fix(d, "Preserved overlaps");
    }

    /*
     * The same after routing: RWRoute stops at its iteration limit with overlaps left and reports
     * no unrouted pins (atax -On1 2026-11-15: 100 iterations, two LSQ nets on INT_X58Y127/
     * INT_NODE_IMUX_8_INT_OUT0, Vivado CONFLICTS). Returns the number of nets unrouted.
     */
    public static int fix(Design d, String what)
    {
        if ("false".equals(System.getProperty("dynarapid.preservedOverlaps")))
            return 0;
        Map<Node, Net> owner = new HashMap<>();
        Set<Net> rip = new LinkedHashSet<>();
        int nodes = 0, staticBoth = 0;
        for (Net n : d.getNets())
        {
            if (n.isClockNet())
                continue;
            for (PIP p : n.getPIPs())
                for (Node x : new Node[] {p.getStartNode(), p.getEndNode()})
                {
                    if (x == null)
                        continue;
                    Net o = owner.putIfAbsent(x, n);
                    if (o == null || o == n)
                        continue;
                    nodes++;
                    if (o.isStaticNet() && n.isStaticNet())
                        staticBoth++;
                    else if (o.isStaticNet())
                        rip.add(n);
                    else if (n.isStaticNet())
                        rip.add(o);
                    else
                        rip.add(o.getPIPs().size() <= n.getPIPs().size() ? o : n);
                }
        }
        for (Net n : rip)
        {
            n.getPIPs().clear();
            for (SitePinInst p : n.getPins())
                p.setRouted(false);
        }
        if (nodes > 0)
            System.out.println(what + ": " + nodes + " wires on two nets, " + rip.size() + " nets unrouted to be routed again"
                    + (staticBoth > 0 ? ", " + staticBoth + " between GND and VCC (left)" : "") + ": "
                    + rip.stream().limit(5).map(Net::getName).toList());
        return rip.size();
    }
}
