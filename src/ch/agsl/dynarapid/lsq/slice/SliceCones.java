/*
* DynaRapid
*
* This file is part of DynaRapid project
* Copyright: See COPYING file that comes with this distribution
*/
package ch.agsl.dynarapid.lsq.slice;

import com.xilinx.rapidwright.design.NetType;
import com.xilinx.rapidwright.design.Unisim;
import com.xilinx.rapidwright.edif.*;
import java.nio.file.*;
import java.util.*;

// Cuts one block of a cone assignment (cones.py --write: cell index, block, home flag; a cell may
// be in several blocks) out of a synthesized netlist as its own flat netlist. A net driven in the
// block stays inside, and becomes an output port too when the block holds the driver's home copy
// and some reader's block has no copy of it (or the net reaches a core output). A net read in the
// block but driven elsewhere (or by a core input) is an input port. Port names are the source
// net's, so every slice names a net the same. clk and rst stay clk and rst; constants are re-tied.
// (scripts/lsq_slice.sh runs it) usage: SliceCones <src.edf> <cells.tsv> <assign.tsv> <block> <top name> <out.edf> <ports.tsv> <part>
// ports.tsv: slice port, direction, the source top-level port bits on the same net (comma-separated)
public class SliceCones {
    static String clean(String s) { return "x_" + s.replaceAll("[^A-Za-z0-9]", "_"); }

    public static void main(String[] a) throws Exception {
        EDIFNetlist src = EDIFTools.readEdifFile(a[0]);
        Map<String, Integer> index = new HashMap<>();
        for (String l : Files.readAllLines(Paths.get(a[1]))) {
            String[] f = l.split("\t");
            index.put(f[1], Integer.parseInt(f[0]));
        }
        int block = Integer.parseInt(a[3]);
        Map<Integer, Set<Integer>> owner = new HashMap<>();
        Map<Integer, Integer> home = new HashMap<>();
        for (String l : Files.readAllLines(Paths.get(a[2]))) {
            String[] f = l.split("\t");
            int v = Integer.parseInt(f[0]), b = Integer.parseInt(f[1]);
            owner.computeIfAbsent(v, x -> new HashSet<>()).add(b);
            if (f[2].equals("1"))
                home.put(v, b);
        }

        EDIFNetlist dst = EDIFTools.createNewNetlist(a[4]);
        EDIFCell top = dst.getTopCell();
        Map<String, EDIFCellInst> insts = new HashMap<>();
        for (EDIFHierCellInst ci : src.getAllLeafDescendants(src.getTopHierCellInst())) {
            String n = ci.getFullHierarchicalInstName();
            String t = ci.getCellType().getName();
            Integer v = index.get(n);
            if (v == null) {
                if (t.equals("GND") || t.equals("VCC") || t.startsWith("IBUF") || t.startsWith("OBUF") || t.startsWith("BUFG"))
                    continue;
                throw new IllegalStateException(n + " (" + t + ") is not in cells.tsv");
            }
            if (!owner.containsKey(v))
                throw new IllegalStateException(n + " (" + t + ") is in no block");
            if (!owner.get(v).contains(block))
                continue;
            EDIFCell prim = dst.getHDIPrimitive(Unisim.valueOf(t));
            EDIFCellInst ni = top.createChildCellInst(n.replace('/', '_'), prim);
            for (Map.Entry<String, EDIFPropertyValue> p : ci.getInst().getPropertiesMap().entrySet())
                ni.addProperty(p.getKey(), p.getValue().getValue(), p.getValue().getType());
            insts.put(n, ni);
        }

        EDIFPort clk = top.createPort("clk", EDIFDirection.INPUT, 1), rst = top.createPort("rst", EDIFDirection.INPUT, 1);
        EDIFNet clkNet = top.createNet("clk"), rstNet = top.createNet("rst");
        clkNet.createPortInst(clk);
        rstNet.createPortInst(rst);
        int in = 0, out = 0, inner = 0;
        StringBuilder map = new StringBuilder();
        for (Map.Entry<EDIFHierNet, List<EDIFHierPortInst>> e : src.getPhysicalNetPinMap().entrySet()) {
            List<EDIFHierPortInst> mine = new ArrayList<>();
            Integer driver = null;
            Set<Integer> readerBlocks = new HashSet<>();
            for (EDIFHierPortInst p : e.getValue()) {
                String n = p.getFullHierarchicalInstName();
                Integer v = index.get(n);
                if (p.isOutput() && v != null)
                    driver = v;
                if (insts.containsKey(n))
                    mine.add(p);
                if (!p.isOutput() && v != null)
                    readerBlocks.addAll(owner.get(v));
            }
            if (mine.isEmpty())
                continue;
            EDIFNet net0 = e.getKey().getNet();
            List<String> tops = new ArrayList<>();
            boolean topOut = false;
            // the source's own top ports: on an alias of this net in the top cell
            for (EDIFHierNet al : src.getNetAliases(e.getKey()))
                if (al.getHierarchicalInst().isTopLevelInst())
                    for (EDIFPortInst p : al.getNet().getPortInsts())
                        if (p.isTopLevelPort()) {
                            tops.add(p.getName());
                            topOut |= p.isOutput();
                        }
            String name = e.getKey().getHierarchicalNetName();
            EDIFNet net;
            boolean port = false, driven = false;
            if (net0.isGND())
                net = EDIFTools.getStaticNet(NetType.GND, top, dst);
            else if (net0.isVCC())
                net = EDIFTools.getStaticNet(NetType.VCC, top, dst);
            else if (name.equals("clk"))
                net = clkNet;
            else if (name.equals("rst"))
                net = rstNet;
            else {
                net = top.createNet(clean(name));
                if (driver != null && owner.get(driver).contains(block)) {
                    driven = true;
                    if (Objects.equals(home.get(driver), block)) {
                        boolean uncovered = topOut;
                        for (int b : readerBlocks)
                            if (!owner.get(driver).contains(b))
                                uncovered = true;
                        port = uncovered;
                    }
                } else {
                    if (driver != null && !home.containsKey(driver))
                        throw new IllegalStateException(name + ": read in block " + block + ", its driver has no home copy");
                    port = true;
                }
            }
            if (port) {
                EDIFPort p = top.createPort(clean(name), driven ? EDIFDirection.OUTPUT : EDIFDirection.INPUT, 1);
                net.createPortInst(p);
                if (driven) out++; else in++;
                map.append(clean(name)).append('\t').append(driven ? "out" : "in").append('\t').append(String.join(",", tops)).append('\n');
            } else if (net != clkNet && net != rstNet && !net0.isGND() && !net0.isVCC())
                inner++;
            for (EDIFHierPortInst p : mine) {
                EDIFCellInst ni = insts.get(p.getFullHierarchicalInstName());
                EDIFPortInst pi = p.getPortInst();
                EDIFPort cp = ni.getCellType().getPort(pi.getPort().getBusName());
                if (cp == null)
                    cp = ni.getCellType().getPort(pi.getPort().getName());
                if (cp.isBus())
                    net.createPortInst(cp, pi.getIndex(), ni);
                else
                    net.createPortInst(cp, ni);
            }
        }
        System.out.println("block " + block + ": cells " + insts.size() + " inputs " + in + " outputs " + out + " internal nets " + inner);
        EDIFTools.writeEDIFFile(a[5], dst, a[7]);
        Files.write(Paths.get(a[6]), map.toString().getBytes());
    }
}
