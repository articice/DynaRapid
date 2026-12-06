package ch.agsl.dynarapid.router;

import com.xilinx.rapidwright.design.Design;
import com.xilinx.rapidwright.design.Net;
import com.xilinx.rapidwright.design.SitePinInst;
import com.xilinx.rapidwright.device.Node;
import com.xilinx.rapidwright.rwroute.NodeStatus;
import com.xilinx.rapidwright.rwroute.PartialRouter;
import com.xilinx.rapidwright.rwroute.RWRouteConfig;
import com.xilinx.rapidwright.rwroute.RouteNode;
import com.xilinx.rapidwright.rwroute.RouteNodeGraph;
import com.xilinx.rapidwright.timing.delayestimator.DelayEstimatorBase;
import com.xilinx.rapidwright.timing.delayestimator.InterconnectInfo;

import ch.agsl.dynarapid.Holes;

import java.util.Collection;

//PartialRouter whose static nets take only the LUT outputs that hold their constant as sources (see StaticSources)
public class SafePartialRouter extends PartialRouter
{
    public SafePartialRouter(Design design, RWRouteConfig config, Collection<SitePinInst> pinsToRoute, boolean softPreserve)
    {
        super(design, config, pinsToRoute, softPreserve);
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
            return new RouteNodeGraphPartialTimingDriven(design, config, estimator)
            {
                //RapidWright 2024.2: isExcludedTile is static. A preserved route stays as it is (a library
                //shape's own routing); otherwise no new routing outside the region or on the shell's nodes
                @Override
                protected boolean isExcluded(RouteNode parent, Node child)
                {
                    if (isPartOfExistingRoute(this, parent, child))
                        return false;
                    if (Holes.noRouting(child.getTile()) || Holes.shell(child))
                        return true;
                    return super.isExcluded(parent, child);
                }
            };
        }
        return new RouteNodeGraphPartial(design, config)
        {
            //RapidWright 2024.2: isExcludedTile is static. A preserved route stays as it is (a library
            //shape's own routing); otherwise no new routing outside the region or on the shell's nodes
            @Override
            protected boolean isExcluded(RouteNode parent, Node child)
            {
                if (isPartOfExistingRoute(this, parent, child))
                    return false;
                if (Holes.noRouting(child.getTile()) || Holes.shell(child))
                    return true;
                return super.isExcluded(parent, child);
            }
        };
    }

    /*
     * RapidWright 2023.2.2 ties a LUT input that should be GND to VCC instead, with the LUT's INIT
     * inverted, but leaves the logical netlist tying it to GND. Vivado keeps that as long as it
     * doesn't touch the LUT; route_design -nets re-assigns the pins of every LUT a net it routes
     * reaches, and then routes GND to the pin as well (histogram 2026-11-15: GND and VCC both on
     * SLICE_X88Y169/C2, 418 constant nets in CONFLICTS). Kept on (without it histogram had 1964 GND
     * LUT inputs to route, from constant unit ports, and 38 walled in); modules/StaticRoutes
     * .invertedLutInputs moves the logical pins to VCC after routing, so the netlist matches.
     * -Ddynarapid.invertGndToVcc=false: off.
     */
    public static final boolean INVERT_GND = !"false".equals(System.getProperty("dynarapid.invertGndToVcc"));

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
        RWRouteConfig config = new RWRouteConfig(args);
        config.setInvertGndToVccForLutInputs(INVERT_GND);
        return routeDesign(new SafePartialRouter(design, config, pinsToRoute, softPreserve));
    }
}
