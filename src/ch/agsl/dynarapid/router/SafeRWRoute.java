package ch.agsl.dynarapid.router;

import com.xilinx.rapidwright.design.Design;
import com.xilinx.rapidwright.design.Net;
import com.xilinx.rapidwright.device.Node;
import com.xilinx.rapidwright.rwroute.NodeStatus;
import com.xilinx.rapidwright.rwroute.RWRoute;
import com.xilinx.rapidwright.rwroute.RWRouteConfig;
import com.xilinx.rapidwright.rwroute.RouteNodeGraph;
import com.xilinx.rapidwright.rwroute.RouteNodeGraphTimingDriven;
import com.xilinx.rapidwright.timing.delayestimator.DelayEstimatorBase;
import com.xilinx.rapidwright.timing.delayestimator.InterconnectInfo;

import ch.agsl.dynarapid.Holes;

//RWRoute whose static nets don't take occupied LUT outputs as sources (see StaticSources)
public class SafeRWRoute extends RWRoute
{
    public SafeRWRoute(Design design, RWRouteConfig config)
    {
        super(design, config);
    }

    @Override
    protected NodeStatus getGlobalRoutingNodeStatus(Net net, Node node)
    {
        if (net.isStaticNet() && StaticSources.occupiedLutOutput(getDesign(), node))
            return NodeStatus.UNAVAILABLE;
        if (Holes.shell(node))
            return NodeStatus.UNAVAILABLE;
        //static nets are routed outside the route graph (its isExcludedTile below doesn't apply):
        //the same tiles refused here (netloop -On1 2026-11-16: GND down to INT_X57Y59, a row under
        //region 0, and back up; Vivado DRC HDPostRouteDRC-04)
        if (net.isStaticNet() && Holes.any() && Holes.noRouting(node.getTile()))
            return NodeStatus.UNAVAILABLE;
        return super.getGlobalRoutingNodeStatus(net, node);
    }

    //No new routing outside the region (see Holes)
    @Override
    protected RouteNodeGraph createRouteNodeGraph()
    {
        if (!Holes.any())
            return super.createRouteNodeGraph();
        if (config.isTimingDriven())
        {
            DelayEstimatorBase estimator = new DelayEstimatorBase(design.getDevice(), new InterconnectInfo(), config.isUseUTurnNodes(), 0);
            return new RouteNodeGraphTimingDriven(rnodesTimer, design, config, estimator)
            {
                @Override
                protected boolean isExcludedTile(Node child)
                {
                    return Holes.noRouting(child.getTile()) || super.isExcludedTile(child);
                }
                @Override
                protected boolean isExcluded(Node parent, Node child)
                {
                    return Holes.shell(child) || super.isExcluded(parent, child);
                }
            };
        }
        return new RouteNodeGraph(rnodesTimer, design, config)
        {
            @Override
            protected boolean isExcludedTile(Node child)
            {
                return Holes.noRouting(child.getTile()) || super.isExcludedTile(child);
            }
            @Override
            protected boolean isExcluded(Node parent, Node child)
            {
                return Holes.shell(child) || super.isExcluded(parent, child);
            }
        };
    }

    //RWRoute.routeDesignFullNonTimingDriven
    public static Design routeDesignFullNonTimingDriven(Design design)
    {
        RWRouteConfig config = new RWRouteConfig(new String[] {"--nonTimingDriven"});
        config.setInvertGndToVccForLutInputs(SafePartialRouter.INVERT_GND);
        return routeDesign(design, new SafeRWRoute(design, config));
    }
}
