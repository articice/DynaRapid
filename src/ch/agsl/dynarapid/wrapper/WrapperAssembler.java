/*
* DynaRapid
*
* This file is part of DynaRapid project
* Copyright: See COPYING file that comes with this distribution
*/
package ch.agsl.dynarapid.wrapper;

import ch.agsl.dynarapid.graphplacer.DesignPorts;
import ch.agsl.dynarapid.modules.Node;

import com.xilinx.rapidwright.design.*;
import com.xilinx.rapidwright.design.Module;
import com.xilinx.rapidwright.edif.*;

import java.nio.file.*;
import java.util.*;

import org.json.*;

/*
 * The kernel's region wrapper (warp flow/rtl/wrapper, docs/plans/o0-finish.md phase 3) placed and
 * stitched by DynaRapid, so that the design is the whole region: its top-level ports are the
 * region's (clk rst re we addr wdata rdata ack net_*) instead of the circuit's.
 *
 * - addNodes (graph generation): one node per wrapper instance of <wrapper.req.json>
 *   (flow/gen_wrapper.py), its library unit the instance's variant (the library's wrapper/ folder);
 * - the greedy placer places them after the circuit, each pulled toward the circuit units and
 *   wrapper units it shares nets with (preferredCenter);
 * - stitch (after the circuit is stitched): the wrapper's netlist, bit by bit. A circuit port that
 *   DynaRapid made a top-level port (ReadHwMlir's port map, v_ports.tsv) is joined to the wrapper
 *   nets of the circuit's instance ("core") and stops being a top-level port; constants and
 *   BUILD_ID are tied to VCC/GND; the circuit's units get the wrapper's core_rst as their reset
 *   (wrapper units keep the region's rst); the region ports the wrapper doesn't use are tied as the
 *   region module does (warp_kernel_r<R>, flow/build_kernel.sh).
 *
 * -Ddynarapid.wrapper=<wrapper.req.json> enables it; -Ddynarapid.wrapperPorts=<v_ports.tsv> (default:
 * v_ports.tsv next to it); -Ddynarapid.buildId=<id> (BUILD_ID; 0x... for hex).
 */
public class WrapperAssembler {
    public static final String REQ_PROPERTY = "dynarapid.wrapper";
    public static final String PORTS_PROPERTY = "dynarapid.wrapperPorts";
    public static final String BUILD_ID_PROPERTY = "dynarapid.buildId";
    static final String CORE = "core";
    static final String PREFIX = "wrapper_";

    //The region module's ports (shell/rtl: the region's black box), their direction and width, and
    //the value an output the wrapper doesn't drive is tied to
    static final Object[][] REGION_PORTS = {
        {"clk", "in", 1}, {"rst", "in", 1}, {"re", "in", 1}, {"we", "in", 1}, {"addr", "in", 20},
        {"wdata", "in", 32}, {"rdata", "out", 32, 0}, {"ack", "out", 1, 0},
        {"net_rx_valid", "in", 1}, {"net_rx_ready", "out", 1, 1}, {"net_rx_data", "in", 64},
        {"net_rx_first", "in", 1}, {"net_rx_last", "in", 1},
        {"net_tx_valid", "out", 1, 0}, {"net_tx_ready", "in", 1}, {"net_tx_data", "out", 64, 0},
        {"net_tx_keep", "out", 8, 0}, {"net_tx_last", "out", 1, 0}, {"net_tx_bad", "out", 1, 0},
    };

    // ---- the wrapper's netlist, bit by bit ----

    enum Kind { UNIT, CIRCUIT, REGION, CORE_RST }

    //One end of a wrapper net bit: a wrapper unit's port bit, a circuit port bit (the design's
    //top-level port DynaRapid made for it), a region port bit, or every circuit unit's reset
    static class End {
        final Kind kind;
        final String inst, port; //UNIT: node name, port; CIRCUIT: design port; REGION: region port
        final int bit;           //-1: a one-bit port
        boolean out;             //drives the net (UNIT: from the library unit; CIRCUIT: from the design)

        End(Kind kind, String inst, String port, int bit, boolean out) {
            this.kind = kind;
            this.inst = inst;
            this.port = port;
            this.bit = bit;
            this.out = out;
        }

        public String toString() {
            return kind + " " + (inst != null ? inst + "." : "") + port + (bit >= 0 ? "[" + bit + "]" : "");
        }
    }

    static class Group {
        final String key;
        Integer constant; //0 or 1 for a constant
        final List<End> ends = new ArrayList<>();

        Group(String key) {
            this.key = key;
        }
    }

    static WrapperAssembler instance;

    final JSONObject req;
    final Map<String, Integer> widths = new HashMap<>();
    final JSONObject assigns;
    final long buildId;
    //circuit port (Dynamatic's name, as the wrapper's core instance has it) -> design port
    final Map<String, String> designPort = new HashMap<>();
    final Map<String, Group> groups = new LinkedHashMap<>();
    final Map<String, Node> units = new LinkedHashMap<>(); //node name -> wrapper unit node
    final Map<String, Set<String>> neighbours = new HashMap<>(); //node name -> nodes it shares nets with
    final Set<String> regionPortsUsed = new HashSet<>();

    public static boolean any() {
        return instance != null;
    }

    public static boolean enabled() {
        return System.getProperty(REQ_PROPERTY) != null;
    }

    WrapperAssembler(Path reqPath, Path portsPath, long buildId) throws Exception {
        req = new JSONObject(new String(Files.readAllBytes(reqPath)));
        this.buildId = buildId;
        JSONObject nets = req.getJSONObject("nets");
        for (String n : nets.keySet())
            widths.put(n, nets.getInt(n));
        JSONObject ports = req.getJSONObject("ports");
        for (String p : ports.keySet())
            widths.put(p, ports.getJSONArray(p).getInt(1));
        assigns = req.optJSONObject("assigns") != null ? req.getJSONObject("assigns") : new JSONObject();
        readPortMap(portsPath);
    }

    //v_ports.tsv: kernel port, direction, type, design ports. A handshake channel's data, valid and
    //ready are the wrapper's <port>, <port>_valid and <port>_ready (as flow/dr_wrapper.py has them)
    void readPortMap(Path path) throws Exception {
        for (String line : Files.readAllLines(path)) {
            if (line.startsWith("#") || line.isBlank())
                continue;
            String[] f = line.split("\t", -1);
            String name = f[0], type = f[2];
            String[] mapped = f.length > 3 ? f[3].trim().split("\\s+") : new String[0];
            if (type.startsWith("!handshake")) {
                for (String m : mapped) {
                    if (m.matches(".*_d(in|out)_\\d+$"))
                        designPort.put(name, m);
                    else if (m.matches(".*_valid_(in|out)_\\d+$"))
                        designPort.put(name + "_valid", m);
                    else if (m.matches(".*_ready_(in|out)_\\d+$"))
                        designPort.put(name + "_ready", m);
                    else
                        throw new IllegalStateException("port map: " + name + ": unexpected design port " + m);
                }
            } else {
                if (mapped.length != 1)
                    throw new IllegalStateException("port map: " + name + " mapped to " + Arrays.toString(mapped));
                designPort.put(name, mapped[0]);
            }
        }
    }

    int width(String net) {
        Integer w = widths.get(net);
        if (w == null)
            throw new IllegalStateException("wrapper: unknown net " + net);
        return w;
    }

    //The bits of a connection, least significant first: group keys ("net#bit", "const#v"), null for
    //an open bit
    List<String> bits(Object c, int width) {
        JSONObject o = (JSONObject) c;
        List<String> out = new ArrayList<>();
        if (o.has("open")) {
            for (int i = 0; i < width; i++)
                out.add(null);
        } else if (o.has("const")) {
            long v = o.getLong("const");
            for (int i = 0; i < o.getInt("width"); i++)
                out.add("const#" + ((v >> i) & 1));
        } else if (o.has("param")) {
            if (!o.getString("param").equals("BUILD_ID"))
                throw new IllegalStateException("wrapper: unknown parameter " + o.getString("param"));
            for (int i = 0; i < o.getInt("width"); i++)
                out.add("const#" + ((buildId >> i) & 1));
        } else if (o.has("cat")) {
            JSONArray parts = o.getJSONArray("cat");
            for (int k = parts.length() - 1; k >= 0; k--)
                out.addAll(bits(parts.get(k), -1));
        } else {
            String n = o.getString("net");
            int lo = o.has("lo") ? o.getInt("lo") : 0, hi = o.has("hi") ? o.getInt("hi") : width(n) - 1;
            for (int i = lo; i <= hi; i++)
                out.add(resolve(n, i));
        }
        return out;
    }

    //A net bit, through the wrapper's assigns (nets driven by wiring alone)
    String resolve(String net, int bit) {
        if (assigns.has(net)) {
            List<String> b = bits(assigns.get(net), width(net));
            return b.get(bit);
        }
        return net + "#" + bit;
    }

    Group group(String key) {
        return groups.computeIfAbsent(key, k -> {
            Group g = new Group(k);
            if (k.startsWith("const#"))
                g.constant = Integer.parseInt(k.substring(6));
            return g;
        });
    }

    //The wrapper's nets, and a node for each of its units; called with the circuit's nodes
    public static void addNodes(Map<String, Node> nodes) throws Exception {
        Path reqPath = Paths.get(System.getProperty(REQ_PROPERTY));
        String ports = System.getProperty(PORTS_PROPERTY);
        Path portsPath = ports != null ? Paths.get(ports) : reqPath.resolveSibling("v_ports.tsv");
        String id = System.getProperty(BUILD_ID_PROPERTY);
        if (id == null)
            System.out.println("WARNING: wrapper: no -D" + BUILD_ID_PROPERTY + ", BUILD_ID is 0");
        WrapperAssembler a = new WrapperAssembler(reqPath, portsPath, id == null ? 0 : Long.decode(id));
        a.build(nodes);
        instance = a;
    }

    void build(Map<String, Node> nodes) {
        Set<String> corePorts = new HashSet<>();
        JSONArray insts = req.getJSONArray("instances");
        for (int k = 0; k < insts.length(); k++) {
            JSONObject inst = insts.getJSONObject(k);
            String name = inst.getString("name");
            JSONObject ports = inst.getJSONObject("ports");
            boolean core = name.equals(CORE);
            String node = PREFIX + name;
            if (!core) {
                if (nodes.containsKey(node))
                    throw new IllegalStateException("wrapper: node " + node + " exists in the circuit");
                String variant = inst.getString("variant");
                Node n = new Node(node, "wrapper", variant, List.of(), List.of(), "wrapper " + name + " (" + variant + ")");
                n.wrapper = true;
                units.put(node, n);
            }
            for (String port : ports.keySet()) {
                Object c = ports.get(port);
                boolean isNet = ((JSONObject) c).has("net") && !((JSONObject) c).has("lo");
                String net = isNet ? ((JSONObject) c).getString("net") : null;
                //clocks and resets: placeNode connects every unit's clk and rst to the region's
                if (port.equals(DesignPorts.CLK)) {
                    if (!"clk".equals(net))
                        throw new IllegalStateException("wrapper: " + name + ".clk is not the region clock");
                    continue;
                }
                if (port.equals(DesignPorts.RST)) {
                    if (core)
                        group(resolve(net, 0)).ends.add(new End(Kind.CORE_RST, null, "rst", -1, false));
                    else if (!"rst".equals(net))
                        throw new IllegalStateException("wrapper: " + name + ".rst is not the region reset");
                    continue;
                }
                if (core) {
                    String dp = designPort.get(port);
                    if (dp == null)
                        throw new IllegalStateException("wrapper: circuit port " + port + " is not in the design's port map");
                    corePorts.add(port);
                    List<String> b = bits(c, -1);
                    for (int i = 0; i < b.size(); i++)
                        if (b.get(i) != null)
                            group(b.get(i)).ends.add(new End(Kind.CIRCUIT, null, dp, b.size() > 1 ? i : -1, false));
                } else {
                    List<String> b = bits(c, -1);
                    for (int i = 0; i < b.size(); i++)
                        if (b.get(i) != null)
                            group(b.get(i)).ends.add(new End(Kind.UNIT, node, port, b.size() > 1 ? i : -1, false));
                }
            }
        }
        for (String p : designPort.keySet())
            if (!corePorts.contains(p))
                throw new IllegalStateException("wrapper: circuit port " + p + " (" + designPort.get(p) + ") is not connected");

        //the region's ports (clk and rst: placeNode)
        JSONObject ports = req.getJSONObject("ports");
        for (String p : ports.keySet()) {
            regionPortsUsed.add(p);
            if (p.equals(DesignPorts.CLK) || p.equals(DesignPorts.RST))
                continue;
            int w = ports.getJSONArray(p).getInt(1);
            boolean in = ports.getJSONArray(p).getString(0).equals("in");
            for (int i = 0; i < w; i++) {
                String key = in ? p + "#" + i : resolve(p, i);
                End e = new End(Kind.REGION, null, p, w > 1 ? i : -1, in);
                group(key).ends.add(e);
            }
        }

        //who shares nets with whom, for placement: circuit nodes by the prefix of their design ports
        List<String> names = new ArrayList<>(nodes.keySet());
        names.sort(Comparator.comparingInt(String::length).reversed());
        for (Group g : groups.values()) {
            if (g.constant != null)
                continue;
            Set<String> at = new LinkedHashSet<>();
            int unitEnds = 0;
            for (End e : g.ends) {
                if (e.kind == Kind.UNIT)
                    unitEnds++;
                if (e.kind == Kind.UNIT)
                    at.add(e.inst);
                else if (e.kind == Kind.CIRCUIT)
                    for (String n : names)
                        if (e.port.startsWith(n + "_")) {
                            at.add(n);
                            break;
                        }
            }
            //a broadcast (core_rst, go, addr, ...) pulls toward nothing; the request and finish
            //chains and the circuit's ports are point to point
            if (unitEnds > 2 || at.size() > 16)
                continue;
            for (String u : at)
                if (units.containsKey(u))
                    for (String v : at)
                        if (!v.equals(u))
                            neighbours.computeIfAbsent(u, k -> new LinkedHashSet<>()).add(v);
        }
        nodes.putAll(units);
        System.out.println("Wrapper " + req.getString("top") + ": " + units.size() + " units, " + groups.size() + " net bits");
        for (Node n : units.values())
            System.out.println("  " + n.name + " " + n.dcpName + ", next to " + neighbours.getOrDefault(n.name, Set.of()));
    }

    // ---- placement ----

    //The order the placer places wrapper units in, after the circuit: those next to circuit units first
    public static List<Node> order() {
        List<Node> out = new ArrayList<>();
        for (int pass = 0; pass < 2; pass++)
            for (Node n : instance.units.values()) {
                boolean nextToCircuit = false;
                for (String v : instance.neighbours.getOrDefault(n.name, Set.of()))
                    nextToCircuit |= !instance.units.containsKey(v);
                if (nextToCircuit == (pass == 0))
                    out.add(n);
            }
        return out;
    }

    //Mean center of the placed nodes a wrapper unit shares nets with (the design center if none)
    public static int[] preferredCenter(Node node, Map<String, Node> nodes, int ci, int cj) {
        int count = 0, i = 0, j = 0;
        for (String v : instance.neighbours.getOrDefault(node.name, Set.of())) {
            Node n = nodes.get(v);
            if (n == null || !n.hasPlacementData())
                continue;
            String c = n.getCenterCoordinates();
            i += Integer.parseInt(c.substring(1, c.indexOf('_')));
            j += Integer.parseInt(c.substring(c.indexOf('_') + 2));
            count++;
        }
        return count == 0 ? new int[] {ci, cj} : new int[] {i / count, j / count};
    }

    // ---- stitching ----

    static String bitName(String port, int bit) {
        return bit == -1 ? port : port + "[" + bit + "]";
    }

    static int member(EDIFPort p, int bit) {
        return bit == -1 ? -1 : p.getPortIndexFromNameIndex(bit);
    }

    //The physical net a library unit's output pin drives (VCC/GND for a constant output; null when
    //nothing inside drives it)
    static Net driverNet(ModuleInst mi, String pin) {
        Port p = mi.getPort(pin);
        if (p == null)
            return null;
        Net n = mi.getCorrespondingNet(p);
        if (n != null)
            return n;
        if (p.getType() == PortType.POWER)
            return mi.getDesign().getVccNet();
        if (p.getType() == PortType.GROUND)
            return mi.getDesign().getGndNet();
        return null;
    }

    static void movePins(ModuleInst mi, String pin, Net to) {
        Port p = mi.getPort(pin);
        if (p == null || to == null)
            return; //the pin goes nowhere inside the unit, or the net has no physical source
        for (SitePinInst sp : mi.getCorrespondingPins(p)) {
            Net old = sp.getNet();
            if (old == to)
                continue;
            if (old != null)
                old.removePin(sp, true);
            to.addPin(sp);
        }
    }

    Design design;
    EDIFCell top;
    final Map<String, EDIFNet> topNets = new HashMap<>(); //top-level port bit name -> its net
    int created = 0;

    //Takes the module-instance ends off a circuit port's net (and the top-level port off it); returns them
    List<EDIFPortInst> takeCircuitPort(String designPortBit) {
        EDIFNet n = topNets.get(designPortBit);
        if (n == null)
            throw new IllegalStateException("wrapper: design port " + designPortBit + " has no net");
        List<EDIFPortInst> moved = new ArrayList<>();
        for (EDIFPortInst pi : new ArrayList<>(n.getPortInsts())) {
            if (pi.isTopLevelPort()) {
                if (!pi.getName().equals(designPortBit))
                    throw new IllegalStateException("wrapper: design ports " + pi.getName() + " and " + designPortBit + " share a net");
                n.removePortInst(pi);
                top.removeInternalPortMapEntry(pi.getName());
            } else if (!n.isGND() && !n.isVCC()) {
                n.removePortInst(pi);
                moved.add(pi);
            }
        }
        if (!n.isGND() && !n.isVCC())
            top.removeNet(n);
        return moved;
    }

    ModuleInst moduleInst(EDIFPortInst pi) {
        ModuleInst mi = design.getModuleInst(pi.getCellInst().getName());
        if (mi == null)
            throw new IllegalStateException("wrapper: " + pi.getFullName() + " is not on a placed unit");
        return mi;
    }

    public static void stitch(Design design) {
        instance.stitchDesign(design);
    }

    void stitchDesign(Design design) {
        this.design = design;
        EDIFNetlist netlist = design.getNetlist();
        top = netlist.getTopCell();
        for (EDIFNet n : top.getNets())
            for (EDIFPortInst pi : n.getPortInsts())
                if (pi.isTopLevelPort())
                    topNets.put(pi.getName(), n);
        Set<String> circuitPorts = new HashSet<>(designPort.values());

        //a circuit output that DynaRapid tied to a constant makes its wrapper net a constant
        for (Group g : groups.values())
            for (End e : g.ends)
                if (e.kind == Kind.CIRCUIT) {
                    EDIFPort p = top.getPort(e.port);
                    if (p == null)
                        throw new IllegalStateException("wrapper: the design has no port " + e.port);
                    e.out = p.isOutput();
                    EDIFNet n = topNets.get(bitName(e.port, e.bit));
                    if (e.out && n != null && (n.isGND() || n.isVCC())) {
                        if (g.constant != null && g.constant != (n.isVCC() ? 1 : 0))
                            throw new IllegalStateException("wrapper: " + g.key + " is driven by two constants");
                        g.constant = n.isVCC() ? 1 : 0;
                    }
                } else if (e.kind == Kind.UNIT) {
                    ModuleInst mi = units.get(e.inst).moduleInst;
                    EDIFPort p = mi.getCellInst().getPort(e.port);
                    if (p == null)
                        throw new IllegalStateException("wrapper: " + mi.getName() + " (" + units.get(e.inst).dcpName + ") has no port " + e.port);
                    e.out = p.isOutput();
                }

        //the region's ports
        Map<String, EDIFPort> region = new HashMap<>();
        for (Object[] rp : REGION_PORTS) {
            String name = (String) rp[0];
            int w = (Integer) rp[2];
            EDIFPort p = top.getPort(name);
            if (p == null)
                p = top.createPort(w > 1 ? name + "[" + (w - 1) + ":0]" : name, rp[1].equals("in") ? EDIFDirection.INPUT : EDIFDirection.OUTPUT, w);
            region.put(name, p);
        }

        EDIFNet rstNet = top.getNet(DesignPorts.RST);
        int unitPins = 0, circuitBits = 0, consts = 0;
        for (Group g : groups.values()) {
            List<End> drivers = new ArrayList<>();
            for (End e : g.ends)
                if (e.out && !(g.constant != null && e.kind == Kind.CIRCUIT))
                    drivers.add(e);
            if (drivers.size() + (g.constant != null ? 1 : 0) != 1)
                throw new IllegalStateException("wrapper: " + g.key + " has " + (drivers.isEmpty() && g.constant == null ? "no driver"
                        : "drivers " + drivers + (g.constant != null ? " and a constant" : "")) + "; ends " + g.ends);
            End driver = drivers.isEmpty() ? null : drivers.get(0);

            //the logical net, and the physical net its sinks go on
            EDIFNet net;
            Net phys = null;
            if (g.constant != null) {
                net = EDIFTools.getStaticNet(g.constant == 1 ? NetType.VCC : NetType.GND, top, netlist);
                phys = g.constant == 1 ? design.getVccNet() : design.getGndNet();
                consts++;
            } else {
                String base = "wr_" + g.key.replace('#', '_');
                String name = base;
                while (top.getNet(name) != null)
                    name = base + "_" + (created++);
                net = top.createNet(name);
            }

            List<ModuleInst> sinkInsts = new ArrayList<>();
            List<String> sinkPins = new ArrayList<>();
            for (End e : g.ends) {
                switch (e.kind) {
                    case UNIT: {
                        ModuleInst mi = units.get(e.inst).moduleInst;
                        EDIFPort p = mi.getCellInst().getPort(e.port);
                        net.createPortInst(e.port, member(p, e.bit), mi.getCellInst());
                        if (e == driver)
                            phys = driverNet(mi, bitName(e.port, e.bit));
                        else if (!e.out) {
                            sinkInsts.add(mi);
                            sinkPins.add(bitName(e.port, e.bit));
                        }
                        unitPins++;
                        break;
                    }
                    case CIRCUIT: {
                        for (EDIFPortInst pi : takeCircuitPort(bitName(e.port, e.bit))) {
                            net.addPortInst(pi);
                            if (pi.isOutput()) {
                                if (e == driver)
                                    phys = driverNet(moduleInst(pi), pi.getName());
                            } else {
                                sinkInsts.add(moduleInst(pi));
                                sinkPins.add(pi.getName());
                            }
                        }
                        circuitBits++;
                        break;
                    }
                    case REGION: {
                        EDIFPort p = region.get(e.port);
                        net.createPortInst(p, member(p, e.bit));
                        break;
                    }
                    case CORE_RST: {
                        for (EDIFPortInst pi : new ArrayList<>(rstNet.getPortInsts()))
                            if (!pi.isTopLevelPort() && !units.containsKey(pi.getCellInst().getName())) {
                                rstNet.removePortInst(pi);
                                net.addPortInst(pi);
                                sinkInsts.add(moduleInst(pi));
                                sinkPins.add(pi.getName());
                            }
                        break;
                    }
                }
            }

            //the sinks' pins onto the driver's physical net (a region input has none yet)
            for (int i = 0; i < sinkInsts.size(); i++)
                movePins(sinkInsts.get(i), sinkPins.get(i), phys);
        }

        //the circuit's ports are gone (an open output's net keeps its driver and loses the port);
        //the region's outputs the wrapper doesn't drive are tied
        int open = 0;
        for (String p : circuitPorts) {
            EDIFPort ep = top.getPort(p);
            if (ep == null)
                continue;
            for (EDIFNet n : new HashSet<>(topNets.values())) //nets taken by the stitch have no top port inst left
                for (EDIFPortInst pi : new ArrayList<>(n.getPortInsts()))
                    if (pi.isTopLevelPort() && pi.getPort() == ep) {
                        if (!ep.isOutput())
                            throw new IllegalStateException("wrapper: circuit input " + pi.getName() + " is left open");
                        n.removePortInst(pi);
                        top.removeInternalPortMapEntry(pi.getName());
                        open++;
                    }
            top.removePort(ep);
        }
        int tied = 0;
        for (Object[] rp : REGION_PORTS) {
            String name = (String) rp[0];
            if (regionPortsUsed.contains(name) || rp[1].equals("in"))
                continue;
            EDIFPort p = region.get(name);
            int w = (Integer) rp[2];
            EDIFNet c = EDIFTools.getStaticNet(((Integer) rp[3]) == 1 ? NetType.VCC : NetType.GND, top, netlist);
            for (int i = 0; i < w; i++)
                c.createPortInst(p, member(p, w > 1 ? i : -1));
            tied++;
        }

        List<String> left = new ArrayList<>();
        for (EDIFPort p : top.getPorts())
            if (!region.containsKey(p.getBusName()))
                left.add(p.getName());
        if (!left.isEmpty())
            throw new IllegalStateException("wrapper: design ports left that aren't the region's: " + left);
        System.out.println("Wrapper stitched: " + groups.size() + " net bits (" + consts + " constant), " + unitPins
                + " unit pins, " + circuitBits + " circuit port bits joined, " + open + " left open; " + tied + " unused region outputs tied");
    }
}
