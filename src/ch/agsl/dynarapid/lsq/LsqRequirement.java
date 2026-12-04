/*
* DynaRapid
*
* This file is part of DynaRapid project
* Copyright: See COPYING file that comes with this distribution
*/
package ch.agsl.dynarapid.lsq;

import java.nio.file.*;
import java.util.*;

import org.json.*;

/*
 * An LSQ's split into library sub-units, as scripts/lsq_subunits.py writes it (<extern>.req.json):
 * its key, the sub-unit of each role (core, ga, lda, ldd, sta, std, stb), the group allocator's
 * table INITs for this kernel, and the net map. Net ends are [block, port]: block "lsq" is the
 * LSQ's own port (the generator's wrapper port, io_<port>[_bits|_valid|_ready]), any other block
 * a sub-unit role. Ports are whole ports: vectors connect bit for bit; an end may name one bit
 * ([block, port, bit]: bit of a bus port, 0 for a 1-bit port).
 *
 * lsq = "wide" (mode "wide"): ports may be "absent" (padding ports the kernel's LSQ doesn't have:
 * inputs tied low) or have an "inner" width above the kernel's (addresses: the extra input bits
 * tied low, the extra output bits unread). When the library holds the wide core cut into
 * sub-units (scripts/lsq_slice.sh: vhdlSynthDCPs/<part>/<core>.slices.json), expandCore puts them
 * in place of the core: roles c<L0..L5|ST|CT>, nets to and from the core one per bit, and the
 * sub-units' own nets by port name; the store sub-unit is the hub the others pack around.
 */
public class LsqRequirement {
    public static final String LSQ = "lsq";

    public static class End {
        public static final int WHOLE = -2;
        public final String block, port;
        public final int bit;     //WHOLE: every bit; else this bit (bus index, 0 for a 1-bit port)

        End(JSONArray a) {
            block = a.getString(0);
            port = a.getString(1);
            bit = a.length() > 2 ? a.getInt(2) : WHOLE;
        }

        End(String block, String port, int bit) {
            this.block = block;
            this.port = port;
            this.bit = bit;
        }

        //The bit this end uses for bit i of a whole-port net
        public int at(int i) {
            return bit == WHOLE ? i : bit;
        }

        public boolean isLsq() {
            return block.equals(LSQ);
        }

        public String toString() {
            return block + "." + port + (bit == WHOLE ? "" : "[" + bit + "]");
        }
    }

    public static class Net {
        public End from;          //null for a constant
        public String constant;   //"0" or "1"
        public List<End> to = new ArrayList<>();
    }

    public static class PortInfo {
        public String name, dir;
        public int width, inner;   //the kernel's width; the sub-units' (>= width)
        public boolean absent;
    }

    public String name, key, mode = "exact", hub = "core";
    public Map<String, PortInfo> ports = new LinkedHashMap<>();
    public Map<String, String> subunits = new LinkedHashMap<>();
    public Map<String, String> gaInits = new LinkedHashMap<>();
    public List<Net> nets = new ArrayList<>();

    public static LsqRequirement read(Path path) throws Exception {
        JSONObject o = new JSONObject(new String(Files.readAllBytes(path)));
        LsqRequirement r = new LsqRequirement();
        r.name = o.getString("name");
        r.key = o.getString("key");
        r.mode = o.optString("mode", "exact");
        JSONArray ps = o.optJSONArray("ports");
        for (int i = 0; ps != null && i < ps.length(); i++) {
            JSONObject p = ps.getJSONObject(i);
            PortInfo pi = new PortInfo();
            pi.name = p.getString("name");
            pi.dir = p.getString("dir");
            pi.width = p.getInt("width");
            pi.inner = p.optInt("inner", pi.width);
            pi.absent = p.optBoolean("absent", false);
            r.ports.put(pi.name, pi);
        }
        JSONObject s = o.getJSONObject("subunits");
        for (String tag : s.keySet())
            r.subunits.put(tag, s.getString(tag));
        JSONObject g = o.getJSONObject("ga_inits");
        for (String cell : g.keySet())
            r.gaInits.put(cell, g.getString(cell));
        JSONArray nets = o.getJSONArray("nets");
        for (int i = 0; i < nets.length(); i++) {
            JSONObject n = nets.getJSONObject(i);
            Net net = new Net();
            if (n.has("const"))
                net.constant = n.getString("const");
            else
                net.from = new End(n.getJSONArray("from"));
            JSONArray to = n.getJSONArray("to");
            for (int k = 0; k < to.length(); k++)
                net.to.add(new End(to.getJSONArray(k)));
            r.nets.add(net);
        }
        return r;
    }

    //The sub-unit ports bit i of an LSQ input port drives (End.at(i): the bit of each)
    public List<End> sinks(String lsqPort, int i) {
        List<End> out = new ArrayList<>();
        for (Net n : nets)
            if (n.from != null && n.from.isLsq() && n.from.port.equals(lsqPort)) {
                if (n.from.bit == End.WHOLE)
                    out.addAll(n.to);
                else if (n.from.bit == i)
                    for (End e : n.to)
                        out.add(new End(e.block, e.port, e.at(0)));
            }
        return out;
    }

    //The net that drives bit i of an LSQ output port (a sub-unit port or a constant), or null;
    //n.from.at(i) is the driver's bit
    public Net driver(String lsqPort, int i) {
        for (Net n : nets)
            for (End e : n.to)
                if (e.isLsq() && e.port.equals(lsqPort) && (e.bit == End.WHOLE || e.bit == i)) {
                    if (e.bit == End.WHOLE || n.from == null)
                        return n;
                    Net one = new Net();
                    one.from = new End(n.from.block, n.from.port, n.from.at(0));
                    one.to.add(e);
                    return one;
                }
        return null;
    }

    //---- the wide core as sub-units ----

    public void expandCore(Path slicesJson) throws Exception {
        JSONObject m = new JSONObject(new String(Files.readAllBytes(slicesJson)));
        if (!m.getString("core").equals(subunits.get("core")))
            throw new IllegalStateException(slicesJson + " is for " + m.getString("core") + ", not " + subunits.get("core"));
        Map<String, End> coreOut = new HashMap<>();          //core output bit -> the sub-unit port driving it
        Map<String, List<End>> coreIn = new HashMap<>();     //core input bit -> sub-unit ports reading it
        Map<String, Integer> width = new HashMap<>();         //core port -> bits seen (max index + 1)
        Map<String, End> drivers = new HashMap<>();           //sub-unit port name -> its driver
        Map<String, List<End>> readers = new HashMap<>();
        JSONObject ports = m.getJSONObject("ports");
        for (String l : ports.keySet()) {
            JSONArray list = ports.getJSONArray(l);
            for (int k = 0; k < list.length(); k++) {
                JSONArray f = list.getJSONArray(k);
                End e = new End("c" + l, f.getString(0), 0);
                boolean out = f.getString(1).equals("out");
                if (out) {
                    if (drivers.put(e.port, e) != null)
                        throw new IllegalStateException(slicesJson + ": " + e.port + " driven twice");
                } else
                    readers.computeIfAbsent(e.port, x -> new ArrayList<>()).add(e);
                JSONArray bits = f.getJSONArray(2);
                for (int b = 0; b < bits.length(); b++) {
                    String cb = bits.getString(b);
                    int br = cb.indexOf('[');
                    String p = br < 0 ? cb : cb.substring(0, br);
                    int i = br < 0 ? 0 : Integer.parseInt(cb.substring(br + 1, cb.length() - 1));
                    width.merge(p, i + 1, Math::max);
                    String key = p + "[" + i + "]";
                    if (out)
                        coreOut.put(key, e);
                    else
                        coreIn.computeIfAbsent(key, x -> new ArrayList<>()).add(e);
                }
            }
        }
        List<Net> out = new ArrayList<>();
        for (Net n : nets) {
            if (n.from != null && n.from.block.equals("core")) {
                int w = width.getOrDefault(n.from.port, 0);
                if (w == 0)
                    throw new IllegalStateException(slicesJson + ": no sub-unit drives core output " + n.from.port);
                //a one-bit end (a net per bit, as to sliced dispatchers): that bit only
                int lo = n.from.bit == End.WHOLE ? 0 : n.from.bit, hi = n.from.bit == End.WHOLE ? w : n.from.bit + 1;
                for (int i = lo; i < hi; i++) {
                    End d = coreOut.get(n.from.port + "[" + i + "]");
                    if (d == null)
                        throw new IllegalStateException(slicesJson + ": no sub-unit drives " + n.from.port + "[" + i + "]");
                    Net b = new Net();
                    b.from = d;
                    for (End e : n.to) {
                        if (e.block.equals("core"))
                            throw new IllegalStateException("a core output feeds the core: " + n.from + " -> " + e);
                        b.to.add(new End(e.block, e.port, e.at(i)));
                    }
                    out.add(b);
                }
                continue;
            }
            Net rest = new Net();
            rest.from = n.from;
            rest.constant = n.constant;
            for (End e : n.to) {
                if (!e.block.equals("core")) {
                    rest.to.add(e);
                    continue;
                }
                //every bit of a core input the sub-units read (an input no logic reads has none)
                int lo = e.bit == End.WHOLE ? 0 : e.bit, hi = e.bit == End.WHOLE ? width.getOrDefault(e.port, 0) : e.bit + 1;
                for (int i = lo; i < hi; i++) {
                    List<End> r = coreIn.get(e.port + "[" + i + "]");
                    if (r == null)
                        continue;
                    Net b = new Net();
                    b.constant = n.constant;
                    if (n.from != null)
                        b.from = new End(n.from.block, n.from.port, n.from.at(i));
                    b.to.addAll(r);
                    out.add(b);
                }
            }
            if (!rest.to.isEmpty())
                out.add(rest);
        }
        //the sub-units' own nets, by port name
        for (Map.Entry<String, List<End>> e : readers.entrySet()) {
            End d = drivers.get(e.getKey());
            if (d == null)
                continue;   //read from a core input (above)
            Net b = new Net();
            b.from = d;
            for (End r : e.getValue())
                if (!r.block.equals(d.block))
                    b.to.add(r);
            if (!b.to.isEmpty())
                out.add(b);
        }
        for (Map.Entry<String, List<End>> e : readers.entrySet())
            if (!drivers.containsKey(e.getKey()) && e.getValue().stream().noneMatch(r -> isCoreInputPort(e.getKey(), coreIn)))
                throw new IllegalStateException(slicesJson + ": nothing drives " + e.getKey());
        nets = out;
        Map<String, String> su = new LinkedHashMap<>();
        JSONObject s = m.getJSONObject("subunits");
        for (String l : s.keySet())
            su.put("c" + l, s.getString(l));
        for (Map.Entry<String, String> e : subunits.entrySet())
            if (!e.getKey().equals("core"))
                su.put(e.getKey(), e.getValue());
        subunits = su;
        hub = "c" + m.getString("hub");
    }

    //Check of an expansion (no placement): every output bit of the kernel's LSQ has a driver, every
    //sub-unit input of the core's sub-units is driven once.
    //usage: LsqRequirement <req.json> <slices.json>
    public static void main(String[] a) throws Exception {
        LsqRequirement r = read(Paths.get(a[0]));
        r.expandCore(Paths.get(a[1]));
        int bad = 0, bits = 0;
        for (PortInfo p : r.ports.values()) {
            if (!p.dir.equals("out") || p.absent)
                continue;
            for (int i = 0; i < p.width; i++, bits++)
                if (r.driver(p.name, i) == null) {
                    bad++;
                    if (bad <= 10)
                        System.out.println("  no driver: " + p.name + "[" + i + "]");
                }
        }
        Map<String, Integer> driven = new HashMap<>();
        for (Net n : r.nets)
            for (End e : n.to)
                if (e.block.startsWith("c") && !e.isLsq())
                    driven.merge(e.block + "." + e.port + "." + e.bit, 1, Integer::sum);
        JSONObject m = new JSONObject(new String(Files.readAllBytes(Paths.get(a[1]))));
        JSONObject ports = m.getJSONObject("ports");
        int ins = 0, undriven = 0, multi = 0;
        for (String l : ports.keySet())
            for (int k = 0; k < ports.getJSONArray(l).length(); k++) {
                JSONArray f = ports.getJSONArray(l).getJSONArray(k);
                if (!f.getString(1).equals("in"))
                    continue;
                ins++;
                int d = driven.getOrDefault("c" + l + "." + f.getString(0) + ".0", 0);
                if (d == 0 && undriven++ < 10)
                    System.out.println("  undriven: c" + l + "." + f.getString(0));
                if (d > 1)
                    multi++;
            }
        System.out.println("EXPAND " + r.subunits.size() + " sub-units, " + r.nets.size() + " nets, hub " + r.hub
                + "; LSQ output bits " + bits + " without driver " + bad + "; core sub-unit inputs " + ins
                + " undriven " + undriven + " driven twice " + multi);
        if (bad > 0 || multi > 0)
            System.exit(1);
    }

    static boolean isCoreInputPort(String port, Map<String, List<End>> coreIn) {
        for (List<End> l : coreIn.values())
            for (End e : l)
                if (e.port.equals(port))
                    return true;
        return false;
    }

    //Nets between sub-units
    public List<Net> internal() {
        List<Net> out = new ArrayList<>();
        for (Net n : nets)
            if (n.from != null && !n.from.isLsq())
                for (End e : n.to)
                    if (!e.isLsq()) {
                        out.add(n);
                        break;
                    }
        return out;
    }

    //Number of nets between two roles, either way (for the gap between their sub-units)
    public int netsBetween(String a, String b) {
        int k = 0;
        for (Net n : nets) {
            if (n.from == null)
                continue;
            for (End e : n.to)
                if ((n.from.block.equals(a) && e.block.equals(b)) || (n.from.block.equals(b) && e.block.equals(a)))
                    k++;
        }
        return k;
    }
}
