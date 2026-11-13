/*
* DynaRapid
*
* This file is part of DynaRapid project
* Copyright: See COPYING file that comes with this distribution
* For any questions, please contact Andrea Guerrieri <andrea.guerrieri@ieee.org> (C) 2024
*/
package ch.agsl.dynarapid.graphplacer;

import ch.agsl.dynarapid.lsq.LsqAssembler;
import ch.agsl.dynarapid.GenerateDesign;
import ch.agsl.dynarapid.debug.TimeProfiler;
import ch.agsl.dynarapid.entry.GenerateRouted;
import ch.agsl.dynarapid.modules.EncryptedCores;
import ch.agsl.dynarapid.modules.Node;
import ch.agsl.dynarapid.modules.Shape;
import ch.agsl.dynarapid.parser.LocationParser;
import ch.agsl.dynarapid.strings.StringUtils;

import com.xilinx.rapidwright.design.Design;
import com.xilinx.rapidwright.design.Module;
import com.xilinx.rapidwright.edif.EDIFCell;
import com.xilinx.rapidwright.edif.EDIFDirection;
import com.xilinx.rapidwright.edif.EDIFNet;
import com.xilinx.rapidwright.edif.EDIFNetlist;
import com.xilinx.rapidwright.edif.EDIFPort;
import com.xilinx.rapidwright.examples.SLRCrosserGenerator;

import java.nio.file.Path;
import java.util.HashSet;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.TimeUnit;

public class GraphPlacer {
    
    //This is teh actual placer. Requires the nodes from the placer algorithm
    //The complete param tells if the design is to be routed completely or partially
    public static boolean graphPlacer(Map<String, Node> nodes, String graphName, boolean complete, int threads, boolean debug, boolean noClock)
    {
        //////////////////////////////////////////////////////////////////////////////////////////////////////
        if(!TimeProfiler.addAndStartTimeElement("Module Loading", "Graph Stitching"))
            return false;

        StringUtils.printIntro("Loading modules for graph: " + graphName);

        //create a design
        Design design = new Design(graphName, GenerateDesign.fpga_part);
        EDIFCell top = design.getNetlist().getTopCell();

        //What gets placed: every unit, with each LSQ as its sub-units (lsq/LsqAssembler)
        Map<String, Node> units = new java.util.LinkedHashMap<>();
        for (Map.Entry<String,Node> entry : nodes.entrySet())
            if(!entry.getValue().lsq)
                units.put(entry.getKey(), entry.getValue());
            else
                entry.getValue().design = design;
        try
        {
            for (Node n : LsqAssembler.expand())
                units.put(n.name, n);
        }
        catch (Exception e)
        {
            e.printStackTrace();
            System.out.println("ERROR: Could not place the LSQ sub-units: " + e.getMessage());
            return false;
        }

        HashSet<Shape> shapes = new HashSet<>();
        for (Map.Entry<String,Node> entry : units.entrySet()) 
        {
            Node node = entry.getValue();
            if(!shapes.contains(node.shape))
                shapes.add(node.shape);
        }

        Map<Shape, Module> moduleMap = new ConcurrentHashMap<>();
        int customThreadCount = threads; // Change this to your desired number of threads
        ExecutorService executor = Executors.newFixedThreadPool(customThreadCount);

        try 
        {
            for (Shape sh : shapes) 
            {
                executor.submit(() -> 
                {
                    System.out.println("Trying to create module for shape: " + sh.pblockName);

                    //submit() keeps a task's exception in its Future: print it, the node then
                    //loads its module when it's placed (Shape.createModule(Design))
                    Module module = null;
                    try { module = sh.createModule(); }
                    catch (Throwable t) { System.out.println("WARNING: loading " + sh.pblockName + " failed (" + t + "), loading it again when placed"); }
                    if (module == null) 
                        System.err.println("ERROR: Could not load module: " + sh.pblockName);
                    else 
                        moduleMap.put(sh, module);
                });
            }
        } 
        finally 
        {
            executor.shutdown();
        }

        try 
        {
            executor.awaitTermination(Long.MAX_VALUE, TimeUnit.NANOSECONDS);
        } 
        
        catch (InterruptedException e) 
        {
            System.err.println("ERROR: Thread execution interrupted: " + e.getMessage());
            return false;
        }
        System.out.println("Loaded all modules");

        StringUtils.printIntro("Adding modules to shapes");
        for (Map.Entry<Shape, Module> entry : moduleMap.entrySet()) 
            if(!entry.getKey().addModule(design, entry.getValue()))
            {
                System.out.println("ERROR: Could not add module to shape: " + entry.getKey().pblockName);
                return false;

            }
        //encrypted IP cores of the units (modules/EncryptedCores): createModuleInst doesn't carry them
        for (Module module : moduleMap.values())
            EncryptedCores.add(design.getNetlist(), module.getNetlist());

        if(!TimeProfiler.endTimeElement("Module Loading"))
            return false;
        //////////////////////////////////////////////////////////////////////////////////////////////////////
        if(!TimeProfiler.addAndStartTimeElement("Module Placement", "Graph Stitching"))
            return false;

        //A region wrapper (wrapper/WrapperAssembler) makes the design the whole region: its clock is
        //the region's clk port, without a buffer (the shell's clock routing drives it)
        if(ch.agsl.dynarapid.wrapper.WrapperAssembler.any())
            noClock = true;

        //create a rst net and clk net
        EDIFNet clkNet = null;
        EDIFNet rstNet = null;

        if(!noClock)
        {
            String bufgInstName = "bufgce_inst";
		    SLRCrosserGenerator.createBUFGCE(design, DesignPorts.CLK, DesignPorts.CLK + "in", DesignPorts.CLK + "out", bufgInstName);
		    SLRCrosserGenerator.placeBUFGCE(design, design.getDevice().getSite("BUFGCE_X0Y8"), bufgInstName);
		    clkNet = top.getNet(DesignPorts.CLK); //clk net
        }
        else
        {
            EDIFPort clkPort = top.createPort(DesignPorts.CLK, EDIFDirection.INPUT, 1);
            clkNet = top.createNet(DesignPorts.CLK);
            clkNet.createPortInst(clkPort);
        }

		EDIFPort rstPort = top.createPort(DesignPorts.RST, EDIFDirection.INPUT, 1); //reset port
        rstNet = top.createNet(DesignPorts.RST);
        rstNet.createPortInst(rstPort);

        //place all the nodes
        StringUtils.printIntro("Placing graph: " + graphName);
        for (Map.Entry<String,Node> entry : units.entrySet()) 
        {
            Node node = entry.getValue();
            if(!node.placeNode(design, clkNet, rstNet))
            {
                System.out.println("ERROR: Could not place node: " + node.name + ". Aborting DCP generation. See above logs!");
                return false;
            }
        }

        design.setAutoIOBuffers(false);
        design.getNetlist().resetParentNetMap();

        if(debug)
            EncryptedCores.writeCheckpoint(design, LocationParser.designs + graphName + "/" + graphName + "_placed.dcp");

        if(!TimeProfiler.endTimeElement("Module Placement"))
            return false;

        //////////////////////////////////////////////////////////////////////////////////////////////////////

        if(!TimeProfiler.addAndStartTimeElement("Stitching Peripherals", "Graph Stitching"))
            return false;

        //Correcting graph for bitwidth mismatch
        StringUtils.printIntro("Checking connections for bitwidth mismatch");
        for (Map.Entry<String,Node> entry : nodes.entrySet()) 
        {
            if(entry.getValue().lsq)
                continue;
            try
            {
                entry.getValue().updateConnectionsForBitwidthMismatch();
            }

            catch (Exception e)
            {
                e.printStackTrace();
                System.out.println("ERROR: Bitwidth mismatch detected. Exiting design creation");
                return false;
            }
        }

        //stitch all the node peripherals
        StringUtils.printIntro("Started Stitching Graph");
        for (Map.Entry<String,Node> entry : nodes.entrySet()) 
            if(entry.getValue().lsq)
                LsqAssembler.of(entry.getValue()).stitch();
            else if(!entry.getValue().wrapper)
                entry.getValue().stitchPeripherals();
        if(ch.agsl.dynarapid.wrapper.WrapperAssembler.any())
        {
            try
            {
                design.getNetlist().resetParentNetMap();
                ch.agsl.dynarapid.wrapper.WrapperAssembler.stitch(design);
            }
            catch (Exception e)
            {
                e.printStackTrace();
                System.out.println("ERROR: Could not stitch the region wrapper: " + e.getMessage());
                return false;
            }
        }
        
        //Adding extras
        design.getNetlist().resetParentNetMap();

        if(!noClock)
            design.addXDCConstraint("create_clock -name " + DesignPorts.CLK + " -period 0.500 [get_nets " + DesignPorts.CLK + "]");

        //the design.writeCheckpoint() function has a bug which changes the design causing probles while routing
        //The temporary workaround solution is to re-read the dcp just written which coonsumes time but since done in debug mode, workaround is appreciable.
        if(debug)
        {
            EDIFNetlist written = design.getNetlist();
            EncryptedCores.writeCheckpoint(design, LocationParser.designs + graphName + "/" + graphName + "_stitched.dcp");
            design = Design.readCheckpoint(LocationParser.designs + graphName + "/" + graphName + "_stitched.dcp");
            EncryptedCores.add(design.getNetlist(), written);
        }

        if(!TimeProfiler.endTimeElement("Stitching Peripherals"))
            return false;
		
        //////////////////////////////////////////////////////////////////////////////////////////////////////

        if(!TimeProfiler.addAndStartTimeElement("Routing Design", "Graph Stitching"))
            return false;
        
        //Starting the routing of the design
        Path dcpFile = GenerateDesign.getDefaultOutputDCPPath(graphName);
        if(LsqAssembler.any())
            return GenerateRouted.routeDesignWithLsqs(design, dcpFile);
        if(!complete)
            return GenerateRouted.routeDesignPartially(design, dcpFile);

        else 
            return GenerateRouted.routeDesignFully(design, dcpFile);
    }
}
