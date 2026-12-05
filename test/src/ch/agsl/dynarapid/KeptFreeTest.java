package ch.agsl.dynarapid;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.io.TempDir;

import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;

/*
 * The switch boxes kept free of routing (Holes.keepFree): in the region's routing footprint, beside
 * a slice column DFX snapping leaves out of placement. Vivado's contain routing refuses routes through
 * them (HDPostRouteDRC-04). FinishRegion took them while the placer kept them free (netecho -On1
 * 2026-12-05: GND through INT_X97Y189, beside CLEL_R_X97Y189 next to a Laguna column in the Varium's
 * row Y3). Without a placer, the set must come out the same (FinishRegion calls keepFree).
 */
public class KeptFreeTest
{
    @Test
    public void switchBoxBesideUnplaceableColumnIsKeptFree(@TempDir Path dir) throws Exception
    {
        //routing footprint: both switch boxes and the slices beside them; placement: X96's only
        Path route = dir.resolve("route.tcl"), place = dir.resolve("place.tcl");
        Files.writeString(route, "set mytiles [get_tiles { \\\nINT_X96Y189 \\\nCLEM_X96Y189 \\\nCLEL_R_X96Y189 \\\nINT_X97Y189 \\\nCLEL_R_X97Y189 \\\n}]\n");
        Files.writeString(place, "CLEM_X96Y189\nCLEL_R_X96Y189\n");
        String out = probe(route, place, null);
        assertTrue(out.contains("INT_X97Y189 keptFree=true noRouting=true"), out);
        //placeable slices on both sides: routing allowed
        assertTrue(out.contains("INT_X96Y189 keptFree=false noRouting=false"), out);
        //outside the footprint: no routing, but not by this rule
        assertTrue(out.contains("INT_X98Y189 keptFree=false noRouting=true"), out);

        //in one of the window's holes (-Ddynarapid.holes): nothing placed there, but routing through
        //it is allowed, so not kept free. FinishRegion without the holes kept 2340 switch boxes free
        //where DynaRapid kept 1200 (netecho -On1, 2026-12-05) and failed on DynaRapid's own routes.
        String cr = out.lines().filter(l -> l.startsWith("cr ")).findFirst().orElseThrow().substring(3);
        out = probe(route, place, cr);
        assertTrue(out.contains("INT_X97Y189 keptFree=false"), out);
    }

    //Holes reads its lists once per JVM: each case in its own
    private static String probe(Path route, Path place, String holes) throws Exception
    {
        List<String> cmd = new ArrayList<>(List.of(Path.of(System.getProperty("java.home"), "bin", "java").toString(),
                "-cp", System.getProperty("java.class.path"),
                "-Ddynarapid.routingTiles=" + route, "-Ddynarapid.placementTiles=" + place));
        if (holes != null)
            cmd.add("-Ddynarapid.holes=" + holes);
        cmd.addAll(List.of(KeptFreeProbe.class.getName(), "xcu55n", "INT_X97Y189", "INT_X96Y189", "INT_X98Y189"));
        Process p = new ProcessBuilder(cmd).directory(Path.of(System.getProperty("user.dir")).toFile())
                .redirectErrorStream(true).start();
        String out = new String(p.getInputStream().readAllBytes());
        assertEquals(0, p.waitFor(), out);
        return out;
    }
}
