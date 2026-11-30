$fn=360;
difference() {
    hull(){
        cylinder(h=30,d1=50,d2=40);
        translate([60,0,0])cylinder(h=30,d1=50,d2=25);
    }
    translate([0,0,3]) cylinder(h=30,d=22.5);
    translate([32,0,3]) cylinder(h=30,d=16);
    translate([60,0,3]) cylinder(h=30,d=16);
}