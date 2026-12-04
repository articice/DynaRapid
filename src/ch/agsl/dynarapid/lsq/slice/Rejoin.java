/*
* DynaRapid
*
* This file is part of DynaRapid project
* Copyright: See COPYING file that comes with this distribution
*/
package ch.agsl.dynarapid.lsq.slice;

import com.xilinx.rapidwright.edif.*;
import java.nio.file.*;
import java.util.*;

// The slices of a core joined back into one netlist with the core's ports (no placement): each
// slice port net by name (one driver, any readers), core ports from ports.tsv. For checking a
// split against the core's VHDL before any slice is built (shape_cosim.py, after Vivado makes it a dcp).
// usage: Rejoin <core.edf> <out.edf> <part> <slice.edf>:<slice.ports.tsv> ...
public class Rejoin {
    public static void main(String[] a) throws Exception {
        EDIFNetlist core = EDIFTools.readEdifFile(a[0]);
        EDIFNetlist dst = EDIFTools.createNewNetlist(core.getTopCell().getName());
        EDIFCell top = dst.getTopCell();
        for (EDIFPort p : core.getTopCell().getPorts())
            top.createPort(p.getName(), p.getDirection(), p.getWidth());
        EDIFNet clk = top.createNet("clk"), rst = top.createNet("rst");
        clk.createPortInst(top.getPort("clk"));
        rst.createPortInst(top.getPort("rst"));

        Map<String, EDIFNet> nets = new HashMap<>();
        Map<String, Integer> drivers = new HashMap<>();
        Set<String> covered = new HashSet<>();
        int slices = 0;
        for (int k = 3; k < a.length; k++) {
            String[] f2 = a[k].split(":");
            EDIFNetlist s = EDIFTools.readEdifFile(f2[0]);
            EDIFCell cell = s.getTopCell();
            dst.migrateCellAndSubCells(cell);
            EDIFCell moved = dst.getWorkLibrary().getCell(cell.getName());
            EDIFCellInst inst = top.createChildCellInst("slice" + slices++, moved);
            clk.createPortInst("clk", inst);
            rst.createPortInst("rst", inst);
            for (String l : Files.readAllLines(Paths.get(f2[1]))) {
                String[] f = l.split("\t", -1);
                EDIFNet n = nets.computeIfAbsent(f[0], x -> top.createNet("n_" + x));
                n.createPortInst(f[0], inst);
                if (f[1].equals("out"))
                    drivers.merge(f[0], 1, Integer::sum);
                if (!f[2].isEmpty())
                    for (String t : f[2].split(","))
                        if (covered.add(f[0] + "|" + t))
                            addTop(n, t, top);
            }
        }
        int undriven = 0, multi = 0;
        for (String n : nets.keySet()) {
            int d = drivers.getOrDefault(n, 0);
            boolean fromTop = false;
            for (EDIFPortInst p : nets.get(n).getPortInsts())
                if (p.isTopLevelPort() && p.isInput())
                    fromTop = true;
            if (d == 0 && !fromTop) {
                undriven++;
                if (undriven <= 5) System.out.println("  undriven: " + n);
            }
            if (d > 1) multi++;
        }
        int missing = 0;
        Set<String> outBits = new HashSet<>();
        for (EDIFNet n : top.getNets())
            for (EDIFPortInst p : n.getPortInsts())
                if (p.isTopLevelPort() && p.isOutput())
                    outBits.add(p.getName());
        for (EDIFPort p : top.getPorts())
            if (p.isOutput())
                for (int i = 0; i < p.getWidth(); i++)
                    if (!outBits.contains(p.isBus() ? p.getBusName() + "[" + i + "]" : p.getName()))
                        missing++;
        System.out.println("REJOIN " + slices + " slices, " + nets.size() + " nets; undriven " + undriven + ", multiply driven " + multi
                + ", core output bits on no net " + missing);
        EDIFTools.writeEDIFFile(a[1], dst, a[2]);
    }

    static void addTop(EDIFNet n, String topBit, EDIFCell top) {
        int b = topBit.indexOf('[');
        EDIFPort p = top.getPort(b < 0 ? topBit : topBit.substring(0, b));
        if (p == null)
            p = top.getPort(topBit);
        if (b < 0 || !p.isBus())
            n.createPortInst(p);
        else
            n.createPortInst(p, p.getPortIndexFromNameIndex(Integer.parseInt(topBit.substring(b + 1, topBit.length() - 1))));
    }
}
