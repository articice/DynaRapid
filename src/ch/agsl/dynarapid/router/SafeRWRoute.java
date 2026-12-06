package ch.agsl.dynarapid.router;

import com.xilinx.rapidwright.design.Design;
import com.xilinx.rapidwright.design.Net;
import com.xilinx.rapidwright.device.Node;
import com.xilinx.rapidwright.rwroute.NodeStatus;
import com.xilinx.rapidwright.rwroute.RWRoute;
import com.xilinx.rapidwright.rwroute.RWRouteConfig;
import com.xilinx.rapidwright.rwroute.RouteNode;
import com.xilinx.rapidwright.rwroute.RouteNodeGraph;
import com.xilinx.rapidwright.rwroute.RouteNodeGraphTimingDriven;
import com.xilinx.rapidwright.timing.delayestimator.DelayEstimatorBase;
import com.xilinx.rapidwright.timing.delayestimator.InterconnectInfo;

import ch.agsl.dynarapid.Holes;

//RWRoute whose static nets take only the LUT outputs that hold their constant as sources (see StaticSources)
public class SafeRWRoute extends RWRoute
{
    public SafeRWRoute(Design design, RWRouteConfig config)
    {
        super(design, config);
    }

    @Override
    protected NodeStatus getGlobalRoutingNodeStatus(Net net, Node node)
    {
        if (net.isStaticNet() && StaticSources.unusable(getDesign(), net, node))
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
            return new RouteNodeGraphTimingDriven(design, config, estimator)
            {
                //RapidWright 2024.2: isExcludedTile is static; no new routing outside the region or on the shell's nodes
                @Override
                protected boolean isExcluded(RouteNode parent, Node child)
                {
                    return Holes.noRouting(child.getTile()) || Holes.shell(child) || super.isExcluded(parent, child);
                }
            };
        }
        return new RouteNodeGraph(design, config)
        {
            @Override
            protected boolean isExcluded(RouteNode parent, Node child)
            {
                return Holes.noRouting(child.getTile()) || Holes.shell(child) || super.isExcluded(parent, child);
            }
        };
    }

    //RWRoute.routeDesignFullNonTimingDriven
    public static Design routeDesignFullNonTimingDriven(Design design)
    {
        RWRouteConfig config = new RWRouteConfig(new String[] {"--nonTimingDriven"});
        config.setInvertGndToVccForLutInputs(SafePartialRouter.INVERT_GND);
        return routeDesign(new SafeRWRoute(design, config));
    }
}
