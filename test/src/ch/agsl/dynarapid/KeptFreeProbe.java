package ch.agsl.dynarapid;

import com.xilinx.rapidwright.device.Device;

//Forked by KeptFreeTest: Holes reads its tile lists once, at class load, from system properties.
//usage: KeptFreeProbe <part> <tile>...  prints "<tile> keptFree=<b> noRouting=<b>" per tile
public class KeptFreeProbe
{
    public static void main(String[] args)
    {
        int n = Holes.keepFree(args[0]);
        System.out.println("keepFree " + n);
        Device dev = Device.getDevice(GenerateDesign.fpga_part);
        System.out.println("cr " + dev.getTile(args[1]).getClockRegion().getName());
        for (int i = 1; i < args.length; i++)
            System.out.println(args[i] + " keptFree=" + Holes.keptFree(dev.getTile(args[i]))
                    + " noRouting=" + Holes.noRouting(dev.getTile(args[i])));
    }
}
