/*
* DynaRapid
*
* This file is part of DynaRapid project
* Copyright: See COPYING file that comes with this distribution
*/
package ch.agsl.dynarapid.lsq.slice;

import com.xilinx.rapidwright.edif.*;
import java.io.*;
import java.util.*;

// Leaf-cell hypergraph of a synthesized netlist: cells.tsv (index, name, type) and nets.tsv
// (net name, top-port flag, cell indices). The core's clk and rst nets and constant nets are left out.
public class Hgraph {
    public static void main(String[] a) throws Exception {
        EDIFNetlist n = EDIFTools.readEdifFile(a[0]);
        Map<String, Integer> idx = new HashMap<>();
        try (PrintWriter c = new PrintWriter(a[1] + "/cells.tsv")) {
            for (EDIFHierCellInst ci : n.getAllLeafDescendants(n.getTopHierCellInst())) {
                String t = ci.getCellType().getName();
                if (t.equals("GND") || t.equals("VCC") || t.startsWith("IBUF") || t.startsWith("OBUF") || t.startsWith("BUFG")) continue;
                idx.put(ci.getFullHierarchicalInstName(), idx.size());
                c.println((idx.size() - 1) + "\t" + ci.getFullHierarchicalInstName() + "\t" + t);
            }
        }
        int kept = 0, skipped = 0;
        try (PrintWriter w = new PrintWriter(a[1] + "/nets.tsv"); PrintWriter dr = new PrintWriter(a[1] + "/drivers.tsv")) {
            for (Map.Entry<EDIFHierNet, List<EDIFHierPortInst>> e : n.getPhysicalNetPinMap().entrySet()) {
                String name = e.getKey().getHierarchicalNetName();
                // the core's clock and reset ports only (logic nets such as stq_reset_* stay)
                boolean clkRst = false;
                for (EDIFHierNet al : n.getNetAliases(e.getKey()))
                    if (al.getHierarchicalInst().isTopLevelInst())
                        for (EDIFPortInst p : al.getNet().getPortInsts())
                            if (p.isTopLevelPort() && (p.getName().equals("clk") || p.getName().equals("rst"))) clkRst = true;
                if (clkRst || e.getKey().getNet().isGND() || e.getKey().getNet().isVCC()) { skipped++; continue; }
                TreeSet<Integer> cells = new TreeSet<>();
                boolean port = false;
                int drv = -1;
                for (EDIFHierPortInst p : e.getValue()) {
                    Integer i = idx.get(p.getFullHierarchicalInstName());
                    if (i != null) { cells.add(i); if (p.isOutput()) drv = i; }
                    else port = true;
                }
                // top ports show up as the IBUF/OBUF (or no cell); also check the logical net's top ports
                for (EDIFPortInst p : e.getKey().getNet().getPortInsts()) if (p.isTopLevelPort()) port = true;
                if (cells.size() + (port ? 1 : 0) < 2) continue;
                StringBuilder s = new StringBuilder(name).append('\t').append(port ? 1 : 0);
                for (int i : cells) s.append('\t').append(i);
                w.println(s);
                dr.println(drv);
                kept++;
            }
        }
        System.out.println("cells " + idx.size() + " nets " + kept + " (clock/reset/const skipped " + skipped + ")");
    }
}
