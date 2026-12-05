package ch.agsl.dynarapid;

import ch.agsl.dynarapid.map.MapElement;
import ch.agsl.dynarapid.modules.Node;

import com.xilinx.rapidwright.device.ClockRegion;
import com.xilinx.rapidwright.device.Device;
import com.xilinx.rapidwright.device.Tile;

import java.io.IOException;
import java.io.UncheckedIOException;
import java.nio.file.Files;
import java.nio.file.Paths;
import java.util.*;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/*
 * Where in its window a region design may not go: DynaRapid's window is a rectangle, a region's
 * pblock need not be. Varium's region 0 is X0Y1:X6Y3 less X4Y1 (bank 65's I/O, HBM_CATTRIP, is
 * static), and in row Y3, the top of SLR0, Vivado also leaves out the slice columns next to the
 * Laguna columns (DFX snapping). Anything placed there fails Vivado's DRC HDPR-29.
 *
 *   -Ddynarapid.holes=X4Y1,...           clock regions in the window outside the pblock (the
 *                                        board profile's "holes")
 *   -Ddynarapid.placementTiles=<file>    the tiles the region may place in: Vivado's
 *                                        hd_visual/pblock_<r>_Placement_AllTiles.tcl (the shell
 *                                        build keeps it as abstract_r<n>_placement.tcl)
 *   -Ddynarapid.routingTiles=<file>      the tiles it may route in (abstract_r<n>_footprint.tcl,
 *                                        hd_visual/pblock_<r>_Routing_AllTiles.tcl)
 *   -Ddynarapid.prohibitedSites=<file>   sites with PROHIBIT in the shell (prohibited_sites.txt, one
 *                                        per line): no placement there, routing allowed. Varium's
 *                                        region 0 has its bottom slice row (Y60) prohibited; an LSQ
 *                                        dispatcher placed there failed DRC PLDL-1 at write_bitstream
 *                                        (netloop -On1 2026-11-16, SLICE_X98Y60)
 *   -Ddynarapid.shellDcp=<abstract.dcp>  the region's abstract shell: the wires its nets use (static
 *                                        routes through the region, such as Varium's network pipes,
 *                                        and GLOBAL_DUMMY_ROUTE) are taken. Without it, DynaRapid's
 *                                        routes overlapped the shell's (netecho 2026-11-14: 816 nodes)
 *
 * Placement: a map cell in a hole, or with a site tile not in the placement list, holds HOLE, so it
 * reads as taken. Routing (SafeRWRoute, SafePartialRouter): with a routing list, no new routing on
 * tiles outside it; without one, none in the holes; never on a wire the shell uses.
 */
public final class Holes
{
    public static final Set<String> CRS = parse(System.getProperty("dynarapid.holes", ""));
    static final Set<String> PLACE = tiles(System.getProperty("dynarapid.placementTiles"));
    static final Set<String> ROUTE = tiles(System.getProperty("dynarapid.routingTiles"));
    static final Set<String> PROHIBITED = sites(System.getProperty("dynarapid.prohibitedSites"));
    static final Set<com.xilinx.rapidwright.device.Node> SHELL = shellNodes(System.getProperty("dynarapid.shellDcp"));
    public static final Node HOLE = new Node("hole", "hole", "hole", List.of(), List.of(), "outside the region's pblock");

    static Set<String> parse(String s)
    {
        Set<String> crs = new HashSet<>();
        for (String c : s.split("[,\\s]+"))
            if (!c.isEmpty())
            {
                if (!c.matches("X\\d+Y\\d+"))
                    throw new IllegalArgumentException("dynarapid.holes: " + c + " is not a clock region (X<n>Y<n>)");
                crs.add(c);
            }
        return Collections.unmodifiableSet(crs);
    }

    //Tile names in a Vivado tile list (a get_tiles {...} script, or one name per line); null: none given
    static Set<String> tiles(String path)
    {
        if (path == null || path.isEmpty())
            return null;
        try
        {
            Set<String> s = new HashSet<>();
            Matcher m = Pattern.compile("\\b[A-Z][A-Z0-9_]*_X\\d+Y\\d+\\b").matcher(Files.readString(Paths.get(path)));
            while (m.find())
                s.add(m.group());
            if (s.isEmpty())
                throw new IllegalArgumentException(path + ": no tile names");
            return Collections.unmodifiableSet(s);
        }
        catch (IOException e)
        {
            throw new UncheckedIOException(path, e);
        }
    }

    //Site names, one per line; null: none given
    static Set<String> sites(String path)
    {
        if (path == null || path.isEmpty())
            return null;
        try
        {
            Set<String> s = new HashSet<>();
            for (String l : Files.readAllLines(Paths.get(path)))
                if (!l.isBlank())
                    s.add(l.trim());
            return Collections.unmodifiableSet(s);
        }
        catch (IOException e)
        {
            throw new UncheckedIOException(path, e);
        }
    }

    //A tile with a prohibited site
    static boolean prohibited(Tile t)
    {
        if (PROHIBITED == null || t == null)
            return false;
        for (com.xilinx.rapidwright.device.Site st : t.getSites())
            if (PROHIBITED.contains(st.getName()))
                return true;
        return false;
    }

    //Every wire a net of the shell uses (both ends of each of its PIPs)
    static Set<com.xilinx.rapidwright.device.Node> shellNodes(String dcp)
    {
        if (dcp == null || dcp.isEmpty())
            return null;
        long t = System.currentTimeMillis();
        com.xilinx.rapidwright.design.Design d = com.xilinx.rapidwright.design.Design.readCheckpoint(dcp);
        Set<com.xilinx.rapidwright.device.Node> s = new HashSet<>();
        int nets = 0;
        for (com.xilinx.rapidwright.design.Net n : d.getNets())
        {
            if (n.getPIPs().isEmpty())
                continue;
            nets++;
            for (com.xilinx.rapidwright.device.PIP p : n.getPIPs())
            {
                s.add(p.getStartNode());
                s.add(p.getEndNode());
            }
        }
        s.remove(null);
        System.out.println("Holes: " + s.size() + " wires of " + nets + " shell nets taken (" + dcp + ", " + (System.currentTimeMillis() - t) / 1000 + " s)");
        return Collections.unmodifiableSet(s);
    }

    //A wire the shell uses
    public static boolean shell(com.xilinx.rapidwright.device.Node n)
    {
        return SHELL != null && SHELL.contains(n);
    }

    //Anything to keep out of: then the routers build their own routing graphs
    public static boolean any()
    {
        return !CRS.isEmpty() || ROUTE != null || SHELL != null;
    }

    static boolean inHole(Tile t)
    {
        if (CRS.isEmpty() || t == null)
            return false;
        ClockRegion r = t.getClockRegion();
        return r != null && CRS.contains("X" + r.getInstanceX() + "Y" + r.getInstanceY());
    }

    //Switch-box tiles in the routing list whose map cell has a site tile outside the placement list
    //(filled by block()): Vivado lists them in the region's routing footprint, but routing in them
    //fails its DRC HDPostRouteDRC-04, contain routing (netecho -On1 2026-11-16: GND through
    //INT_X41Y186 and INT_X70Y183, next to CLEL_R_X41Y186 / CLEL_R_X70Y183, the slice columns DFX
    //snapping leaves out beside the Laguna columns in row Y3)
    static final Set<String> SITELESS = Collections.synchronizedSet(new HashSet<>());

    //A switch box kept free of routing beside a slice column left out of placement (SITELESS)
    public static boolean keptFree(Tile t)
    {
        return t != null && SITELESS.contains(t.getName());
    }

    /**
     * The switch boxes kept free of routing (SITELESS), for a process that doesn't place: builds
     * DynaRapid's map of the part and blocks it as the placer does (block), from the same
     * dynarapid.routingTiles / placementTiles lists. FinishRegion's router used the footprint alone
     * and took them (netecho -On1 2026-12-05: GND through INT_X97Y189, Vivado HDPostRouteDRC-04;
     * 2026-11-16 the same through INT_X41Y180, then let through). Returns how many; 0 without a
     * placement list or for a part DynaRapid has no map of.
     */
    public static synchronized int keepFree(String part)
    {
        if (!SITELESS.isEmpty() || PLACE == null || ROUTE == null)
            return SITELESS.size();
        if (!ch.agsl.dynarapid.GenerateDesign.setPart(part))
            return 0;
        if (MapElement.map == null && !ch.agsl.dynarapid.map.MapBuilderFPGA.mapBuilderFPGA())
            throw new IllegalStateException("no DynaRapid map of " + part);
        Node[][] fabric = new Node[MapElement.map.size()][MapElement.map.get(0).size()];
        block(fabric, Device.getDevice(ch.agsl.dynarapid.GenerateDesign.fpga_part));
        return SITELESS.size();
    }

    //No new routing on this tile
    public static boolean noRouting(Tile t)
    {
        if (t == null)
            return false;
        if (SITELESS.contains(t.getName()))
            return true;
        return ROUTE != null ? !ROUTE.contains(t.getName()) : inHole(t);
    }

    //A site tile the region may not use (not in the placement list; with no list: none)
    public static boolean outsidePlacement(Tile t)
    {
        return (PLACE != null && t != null && t.getSites().length > 0 && !PLACE.contains(t.getName())) || prohibited(t);
    }

    //A site tile of the map cell outside the placement list. Only cells in the region's routing
    //area count: cells beyond it stay free as before (the window bounds placement; shapes' padding
    //and the LSQ placer's route escapes may reach past the window's edges)
    static boolean notPlaceable(MapElement e, Device device)
    {
        if (PLACE == null || (ROUTE != null && !ROUTE.contains(e.switchBoxName)))
            return false;
        for (String n : new String[] {e.leftElementName, e.rightElementName})
        {
            Tile t = n == null ? null : device.getTile(n);
            if (t != null && t.getSites().length > 0 && !PLACE.contains(n))
                return true;
        }
        return false;
    }

    //Marks the map cells nothing may be placed in as taken (HOLE); returns how many
    public static int block(Node[][] fabric, Device device)
    {
        if (CRS.isEmpty() && PLACE == null && PROHIBITED == null)
            return 0;
        int holes = 0, outside = 0, prohibited = 0;
        List<ArrayList<MapElement>> map = MapElement.map;
        for (int i = 0; i < fabric.length; i++)
            for (int j = 0; j < fabric[i].length; j++)
            {
                MapElement e = map.get(i).get(j);
                if (e == null || fabric[i][j] != null)
                    continue;
                if (inHole(device.getTile(e.switchBoxName)))
                    holes++;
                else if (notPlaceable(e, device))
                {
                    outside++;
                    if (!"false".equals(System.getProperty("dynarapid.sitelessNoRouting")))
                        SITELESS.add(e.switchBoxName);
                }
                else if (prohibited(device.getTile(e.leftElementName == null ? "" : e.leftElementName))
                        || prohibited(device.getTile(e.rightElementName == null ? "" : e.rightElementName)))
                    prohibited++;
                else
                    continue;
                fabric[i][j] = HOLE;
            }
        System.out.println("Holes " + CRS + ": " + holes + " map cells blocked; "
                + (PLACE == null ? "no placement tile list" : outside + " more with a site tile outside the placement list")
                + (SITELESS.isEmpty() ? "" : "; " + SITELESS.size() + " of their switch boxes kept free of routing")
                + (PROHIBITED == null ? "" : "; " + prohibited + " more with a prohibited site (" + PROHIBITED.size() + " sites listed)"));
        return holes + outside + prohibited;
    }
}
