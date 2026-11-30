//microwave foot
//microwave is a bit too high off the ground
// to give it top clearance sawed the foot a bit lower.
$fn=100;
//originl outside dimensions
//cylinder(h=15,d1=22,d2=24);
wiggle = 0.01;
height = 8 ;
diam1 = 22 ;
diam2 = 24 ;
screwD = 4 ;
innerD = 12 ;
innerH = height -3 ;
difference(){
    cylinder(h=height , d1=diam1 , d2=diam2);
    translate([0, 0, -wiggle/2]) cylinder(h = height + wiggle, d = screwD);
       translate([0, 0, -wiggle/2]) cylinder(h = innerH + wiggle/2, d = innerD);

}
