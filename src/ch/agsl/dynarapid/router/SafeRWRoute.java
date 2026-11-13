package ch.agsl.dynarapid.router;

import com.xilinx.rapidwright.design.Design;
import com.xilinx.rapidwright.design.Net;
import com.xilinx.rapidwright.device.Node;
import com.xilinx.rapidwright.rwroute.NodeStatus;
import com.xilinx.rapidwright.rwroute.RWRoute;
import com.xilinx.rapidwright.rwroute.RWRouteConfig;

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
        return super.getGlobalRoutingNodeStatus(net, node);
    }

    //RWRoute.routeDesignFullNonTimingDriven
    public static Design routeDesignFullNonTimingDriven(Design design)
    {
        return routeDesign(design, new SafeRWRoute(design, new RWRouteConfig(new String[] {"--nonTimingDriven"})));
    }
}
