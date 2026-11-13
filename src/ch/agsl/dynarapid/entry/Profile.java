/*
* DynaRapid
*
* This file is part of DynaRapid project
* Copyright: See COPYING file that comes with this distribution
*/
package ch.agsl.dynarapid.entry;

import ch.agsl.dynarapid.GenerateDesign;
import ch.agsl.dynarapid.map.MapElement;

import com.xilinx.rapidwright.device.*;

import java.nio.file.*;
import java.util.*;
import java.util.regex.*;

import org.json.*;

/*
 * A board's DynaRapid profile, derived from the part's map and the board's floorplan.xdc (warp
 * shell/boards/<board>/), so that windows, centers and shape limits come with the board rather than
 * being typed by hand:
 *
 *   java ... ch.agsl.dynarapid.entry.Profile -part xcu55n -board varium -floorplan floorplan.xdc -o profile.json
 *
 * Per region (pblock_r<N>, its CLOCKREGION ranges, -add and -remove):
 * - window: the largest rectangle of whole clock regions inside the region, as map rows (top,
 *   bottom; rows count down from the top) and columns (left, right), GenerateDesign's window;
 * - center: a slice near the window's middle, GenerateDesign's -center;
 * - spans: for a shape w map columns wide, how many start columns in the window share the most
 *   common w-column signature (the column types over all the window's rows). A placed shape
 *   relocates only to columns with its own signature, so this is how many columns it can choose
 *   from: wide shapes get one (measured 2026-11-10: xcu55n region 0 has no repeat past 20 columns);
 * - maxCols: the widest shape with at least -k (default 4) such columns, and startColumns, those
 *   columns for that width.
 * The part's library limit (library/profiles/<part>.json, read by PblockGenerator) is the smallest
 * maxCols over every region of every board profiled on that part, each board's entry kept apart.
 */
public class Profile {
    static final Pattern RANGE = Pattern.compile("CLOCKREGION_X(\\d+)Y(\\d+)(?::CLOCKREGION_X(\\d+)Y(\\d+))?");
    static final Pattern RESIZE = Pattern.compile("^\\s*resize_pblock\\s+(?:\\[get_pblocks\\s+)?pblock_r(\\d+)\\]?\\s+-(add|remove)\\s+\\{([^}]*)\\}");

    public static void main(String[] args) throws Exception {
        String board = arg(args, "-board"), floorplan = arg(args, "-floorplan"), out = arg(args, "-o");
        int k = Integer.parseInt(Optional.ofNullable(arg(args, "-k")).orElse("4"));
        if (board == null || floorplan == null || out == null) {
            System.out.println("usage: Profile -part <part> -board <name> -floorplan <floorplan.xdc> -o <profile.json> [-k <columns>]");
            System.exit(1);
        }
        if (!GenerateDesign.setPartFromArgs(args) || !Start.start())
            System.exit(1);
        Device device = Device.getDevice(GenerateDesign.fpga_part);

        //Clock regions per region, from the pblocks' -add and -remove ranges
        TreeMap<Integer, Set<String>> regions = new TreeMap<>();
        for (String line : Files.readAllLines(Paths.get(floorplan))) {
            Matcher m = RESIZE.matcher(line);
            if (!m.find())
                continue;
            Set<String> crs = regions.computeIfAbsent(Integer.parseInt(m.group(1)), r -> new TreeSet<>());
            Matcher c = RANGE.matcher(m.group(3));
            while (c.find()) {
                int x0 = Integer.parseInt(c.group(1)), y0 = Integer.parseInt(c.group(2));
                int x1 = c.group(3) != null ? Integer.parseInt(c.group(3)) : x0, y1 = c.group(4) != null ? Integer.parseInt(c.group(4)) : y0;
                for (int x = Math.min(x0, x1); x <= Math.max(x0, x1); x++)
                    for (int y = Math.min(y0, y1); y <= Math.max(y0, y1); y++)
                        if (m.group(2).equals("add"))
                            crs.add("X" + x + "Y" + y);
                        else
                            crs.remove("X" + x + "Y" + y);
            }
        }
        if (regions.isEmpty())
            throw new IllegalStateException(floorplan + ": no resize_pblock pblock_r<N> with CLOCKREGION ranges");

        //Clock region of every map cell (by its interconnect tile)
        List<ArrayList<MapElement>> map = MapElement.map;
        int rows = map.size(), cols = map.get(0).size();
        String[][] cr = new String[rows][cols];
        for (int i = 0; i < rows; i++)
            for (int j = 0; j < cols; j++) {
                MapElement e = map.get(i).get(j);
                Tile t = e == null ? null : device.getTile(e.switchBoxName);
                ClockRegion r = t == null ? null : t.getClockRegion();
                cr[i][j] = r == null ? null : "X" + r.getInstanceX() + "Y" + r.getInstanceY();
            }

        JSONObject profile = new JSONObject();
        profile.put("board", board);
        profile.put("part", GenerateDesign.part);
        profile.put("floorplan", Paths.get(floorplan).toAbsolutePath().normalize().toString());
        profile.put("mapRows", rows);
        profile.put("mapCols", cols);
        profile.put("k", k);
        JSONObject regionsOut = new JSONObject();
        int boardMaxCols = Integer.MAX_VALUE;
        for (Map.Entry<Integer, Set<String>> re : regions.entrySet()) {
            int[] rect = largestRectangle(re.getValue());
            if (rect == null)
                throw new IllegalStateException("region " + re.getKey() + ": no clock regions");
            Set<String> inRect = new HashSet<>();
            for (int x = rect[0]; x <= rect[2]; x++)
                for (int y = rect[1]; y <= rect[3]; y++)
                    inRect.add("X" + x + "Y" + y);
            int top = rows, bottom = -1, left = cols, right = -1;
            for (int i = 0; i < rows; i++)
                for (int j = 0; j < cols; j++)
                    if (cr[i][j] != null && inRect.contains(cr[i][j])) {
                        top = Math.min(top, i);
                        bottom = Math.max(bottom, i);
                        left = Math.min(left, j);
                        right = Math.max(right, j);
                    }
            if (bottom < 0)
                throw new IllegalStateException("region " + re.getKey() + ": its clock regions have no map cells");

            JSONObject r = new JSONObject();
            r.put("clockRegions", new JSONArray(re.getValue()));
            r.put("windowClockRegions", "X" + rect[0] + "Y" + rect[1] + ":X" + rect[2] + "Y" + rect[3]);
            r.put("window", new JSONArray(new int[] {top, bottom, left, right}));
            r.put("center", center(map, device, (top + bottom) / 2, (left + right) / 2, top, bottom, left, right));

            //Column signatures over the window's rows
            String[] sig = new String[right - left + 1];
            for (int j = left; j <= right; j++) {
                StringBuilder b = new StringBuilder();
                for (int i = top; i <= bottom; i++) {
                    MapElement e = map.get(i).get(j);
                    b.append(e == null ? "-" : e.leftElementRootname + "/" + e.rightElementRootname).append(';');
                }
                sig[j - left] = b.toString();
            }
            JSONObject spans = new JSONObject();
            int maxCols = 0;
            List<Integer> starts = List.of();
            for (int w = 1; w <= sig.length; w++) {
                Map<String, List<Integer>> classes = new HashMap<>();
                for (int s = 0; s + w <= sig.length; s++)
                    classes.computeIfAbsent(String.join("|", Arrays.copyOfRange(sig, s, s + w)), x -> new ArrayList<>()).add(left + s);
                List<Integer> biggest = Collections.max(classes.values(), Comparator.comparingInt(List::size));
                spans.put(Integer.toString(w), biggest.size());
                if (biggest.size() >= k) {
                    maxCols = w;
                    starts = biggest;
                }
                if (biggest.size() == 1)
                    break; //every wider span is unique too
            }
            r.put("spans", spans);
            r.put("maxCols", maxCols);
            r.put("startColumns", new JSONArray(starts));
            r.put("maxRows", bottom - top + 1);
            regionsOut.put(Integer.toString(re.getKey()), r);
            boardMaxCols = Math.min(boardMaxCols, maxCols);
            System.out.println("region " + re.getKey() + ": " + re.getValue().size() + " clock regions, window " + r.get("windowClockRegions")
                    + " = rows " + top + ".." + bottom + ", columns " + left + ".." + right + ", center " + r.get("center")
                    + "; shapes up to " + maxCols + " columns have " + k + "+ start columns (" + starts + ")");
        }
        profile.put("regions", regionsOut);
        profile.put("maxCols", boardMaxCols);
        Files.writeString(Paths.get(out), profile.toString(2) + "\n");
        System.out.println("wrote " + out);

        //The part's library limit: every profiled board of this part, the smallest cap wins
        Path lib = Paths.get(ch.agsl.dynarapid.parser.LocationParser.DYNARAPID_ROOT, "library", "profiles", GenerateDesign.part + ".json");
        Files.createDirectories(lib.getParent());
        JSONObject part = Files.exists(lib) ? new JSONObject(Files.readString(lib)) : new JSONObject();
        JSONObject boards = part.optJSONObject("boards");
        if (boards == null)
            boards = new JSONObject();
        boards.put(board, new JSONObject().put("maxCols", boardMaxCols).put("k", k).put("profile", Paths.get(out).toAbsolutePath().normalize().toString()));
        int partMax = Integer.MAX_VALUE;
        for (String b : boards.keySet())
            partMax = Math.min(partMax, boards.getJSONObject(b).getInt("maxCols"));
        part.put("boards", boards);
        part.put("maxCols", partMax);
        Files.writeString(lib, part.toString(2) + "\n");
        System.out.println("library limit for " + GenerateDesign.part + ": " + partMax + " columns (" + lib + ")");
    }

    static String arg(String[] args, String name) {
        for (int i = 0; i + 1 < args.length; i++)
            if (args[i].equals(name))
                return args[i + 1];
        return null;
    }

    //{x0, y0, x1, y1} of the largest rectangle of clock regions all in the set (ties: the widest, more
    //start columns for narrow shapes; then lowest y, then x)
    static int[] largestRectangle(Set<String> crs) {
        int mx = 0, my = 0;
        Pattern p = Pattern.compile("X(\\d+)Y(\\d+)");
        for (String c : crs) {
            Matcher m = p.matcher(c);
            m.matches();
            mx = Math.max(mx, Integer.parseInt(m.group(1)));
            my = Math.max(my, Integer.parseInt(m.group(2)));
        }
        int[] best = null;
        int area = 0;
        for (int y0 = 0; y0 <= my; y0++)
            for (int x0 = 0; x0 <= mx; x0++)
                for (int y1 = y0; y1 <= my; y1++)
                    for (int x1 = x0; x1 <= mx; x1++) {
                        int a = (x1 - x0 + 1) * (y1 - y0 + 1);
                        boolean wider = a == area && best != null && x1 - x0 > best[2] - best[0];
                        if ((a < area || (a == area && !wider)) || !all(crs, x0, y0, x1, y1))
                            continue;
                        area = a;
                        best = new int[] {x0, y0, x1, y1};
                    }
        return best;
    }

    static boolean all(Set<String> crs, int x0, int y0, int x1, int y1) {
        for (int x = x0; x <= x1; x++)
            for (int y = y0; y <= y1; y++)
                if (!crs.contains("X" + x + "Y" + y))
                    return false;
        return true;
    }

    //The slice nearest map cell (i, j) inside the window
    static String center(List<ArrayList<MapElement>> map, Device device, int i, int j, int top, int bottom, int left, int right) {
        for (int d = 0; d < map.size() + map.get(0).size(); d++)
            for (int di = -d; di <= d; di++)
                for (int dj : new int[] {-(d - Math.abs(di)), d - Math.abs(di)}) {
                    int a = i + di, b = j + dj;
                    if (a < top || a > bottom || b < left || b > right)
                        continue;
                    MapElement e = map.get(a).get(b);
                    if (e == null)
                        continue;
                    for (String t : new String[] {e.leftElementName, e.rightElementName})
                        if (t != null && t.startsWith("CLE")) {
                            Tile tile = device.getTile(t);
                            if (tile != null && tile.getSites().length > 0)
                                return tile.getSites()[0].getName();
                        }
                }
        throw new IllegalStateException("no slice in the window");
    }
}
