$fn=100;
//template
wiggle = 0.01;
template = [55,3,70] ;
templateLip = 20 ;
holes = [38,58] ;
holeOffset = 43 ;
holeD = 3 ;
difference() {
    union(){
        //lip
        cube([template.x,templateLip,template.y]);
        //template
        translate([0,0,template.y]) cube(template);
    }
    //drill holes
    translate([holeOffset,template.y+wiggle/2,holes[0]+template.y]) rotate([90,0,0]) cylinder (h=template.y+wiggle,d=holeD);
    translate([holeOffset,template.y+wiggle/2,holes[1]+template.y]) rotate([90,0,0]) cylinder (h=template.y+wiggle,d=holeD);
    translate([template.x-holeOffset,template.y+wiggle/2,holes[0]+template.y]) rotate([90,0,0]) cylinder (h=template.y+wiggle,d=holeD);
    translate([template.x-holeOffset,template.y+wiggle/2,holes[1]+template.y]) rotate([90,0,0]) cylinder (h=template.y+wiggle,d=holeD);
}