package ch.agsl.dynarapid.router;

import com.xilinx.rapidwright.design.Design;
import com.xilinx.rapidwright.design.Net;
import com.xilinx.rapidwright.design.SitePinInst;
import com.xilinx.rapidwright.device.Node;
import com.xilinx.rapidwright.rwroute.NodeStatus;
import com.xilinx.rapidwright.rwroute.PartialRouter;
import com.xilinx.rapidwright.rwroute.RWRouteConfig;

import java.util.Collection;

//PartialRouter whose static nets don't take occupied LUT outputs as sources (see StaticSources)
public class SafePartialRouter extends PartialRouter
{
    public SafePartialRouter(Design design, RWRouteConfig config, Collection<SitePinInst> pinsToRoute, boolean softPreserve)
    {
        super(design, config, pinsToRoute, softPreserve);
    }

    @Override
    protected NodeStatus getGlobalRoutingNodeStatus(Net net, Node node)
    {
        if (net.isStaticNet() && StaticSources.occupiedLutOutput(getDesign(), node))
            return NodeStatus.UNAVAILABLE;
        return super.getGlobalRoutingNodeStatus(net, node);
    }

    //PartialRouter.routeDesignPartialNonTimingDriven / routeDesignPartialTimingDriven
    public static Design routeDesignPartial(Design design, Collection<SitePinInst> pinsToRoute, boolean softPreserve, boolean timing)
    {
        String[] args = timing ? new String[] {"--fixBoundingBox", "--useUTurnNodes", "--verbose"}
                               : new String[] {"--fixBoundingBox", "--useUTurnNodes", "--nonTimingDriven", "--verbose"};
        if (pinsToRoute == null)
        {
            preprocess(design);
            pinsToRoute = getUnroutedPins(design);
        }
        return routeDesign(design, new SafePartialRouter(design, new RWRouteConfig(args), pinsToRoute, softPreserve));
    }
}
