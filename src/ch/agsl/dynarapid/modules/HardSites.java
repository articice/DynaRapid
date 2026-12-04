package ch.agsl.dynarapid.modules;

import ch.agsl.dynarapid.map.MapElement;
import ch.agsl.dynarapid.parser.LocationParser;
import com.xilinx.rapidwright.design.Design;
import com.xilinx.rapidwright.design.SiteInst;

import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/*
 * The map cells of a shape's block RAM and DSP sites outside its slice rectangle, relative to the
 * rectangle's top-left cell. The library builder's pblocks list only slices, so Vivado puts a unit's
 * RAM or DSP on the nearest free site, which can be outside the shape's columns: every wr_mem_ro
 * shape (C1 at J75, C4 at J76, ...) uses the RAMB36 at the same relative place. The placer counted
 * only the rectangle and put two such units onto one RAMB (atax monolithic, fir -O0 2026-11-16:
 * "Could not place node in anchor site"). Node.canPlace / updateFabric take these cells as well.
 * -Ddynarapid.hardSites=false: off (the rectangle only).
 */
public final class HardSites
{
    public static final boolean ENABLED = !"false".equals(System.getProperty("dynarapid.hardSites"));

    //pblock name -> cells (di, dj) outside the rectangle
    private static final Map<String, List<int[]>> CELLS = Collections.synchronizedMap(new HashMap<>());

    //BRAM/DSP tile name -> map cell (the first row whose element it is)
    private static Map<String, int[]> tileCell;

    private HardSites() {}

    public static List<int[]> of(Shape s)
    {
        if (!ENABLED)
            return List.of();
        return CELLS.computeIfAbsent(s.pblockName, k -> compute(s));
    }

    private static List<int[]> compute(Shape s)
    {
        List<int[]> out = new ArrayList<>();
        try
        {
            Path dir = LocationParser.libraryPath(s.component.dcpName);
            Path util = dir.resolve(s.pblockName + ".util");
            //the unit's utilization report names its RAMB/DSP primitives; none: nothing to read
            if (Files.exists(util))
            {
                String u = Files.readString(util);
                if (!u.matches("(?s).*\\|\\s*(RAMB36E2|RAMB18E2|FIFO36E2|FIFO18E2|DSP48E2)\\s*\\|\\s*[1-9].*"))
                    return out;
            }
            Path dcp = dir.resolve(s.pblockName + "_placedRouted.dcp");
            if (!Files.exists(dcp))
                return out;
            Design d = Design.readCheckpoint(dcp);
            for (SiteInst si : d.getSiteInsts())
            {
                if (si.getSite() == null || si.getSiteName().startsWith("SLICE"))
                    continue;
                int[] c = cellOf(si.getTile().getName());
                if (c == null)
                    continue;
                int di = c[0] - s.starti, dj = c[1] - s.startj;
                if (di >= 0 && di < s.currRow && dj >= 0 && dj < s.currCol)
                    continue;
                out.add(new int[] {di, dj});
            }
            if (!out.isEmpty())
                System.out.println("Hard sites of " + s.pblockName + " outside its rectangle: "
                        + out.stream().map(c -> "(" + c[0] + "," + c[1] + ")").toList());
        }
        catch (Exception e)
        {
            System.out.println("WARNING: hard sites of " + s.pblockName + ": " + e);
        }
        return out;
    }

    private static synchronized int[] cellOf(String tile)
    {
        if (tileCell == null)
        {
            tileCell = new HashMap<>();
            for (int i = 0; i < MapElement.map.size(); i++)
                for (int j = 0; j < MapElement.map.get(i).size(); j++)
                {
                    MapElement m = MapElement.map.get(i).get(j);
                    if (m == null)
                        continue;
                    for (String n : new String[] {m.leftElementName, m.rightElementName})
                        if (n != null && !n.equals("NULL"))
                            tileCell.putIfAbsent(n, new int[] {i, j});
                }
        }
        return tileCell.get(tile);
    }
}
