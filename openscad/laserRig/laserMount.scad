//engraver stuff to mount the engraver to
//aim is to hold wooden credit card sized nfc cards in place under the engraver
//effectively this MAY turn into a modular rig to hold holders and the engraver in place

VERSION = "V2.2" ;
$fn = 110 ;
wiggle = 0.01 ;
wiggleZ= [0 ,0 ,wiggle] ;
holder = [126, 4, 7] ;
k6Out = [169,169,169] ; // see product specs
basePlate = [k6Out.x+holder.y*2, k6Out.y+holder.y*2, .75] ;
basePlateR = 20 ;
burnArea = [83, 83, basePlate.z] + wiggleZ;
burnAreaOffset = [46.75, 20, 0];
cardDim = [86, 54, 1.5] ;
cornerR  =2 ;
//Base
module basePlate(coords,cornerR) {
    difference() {
        hull(){
            translate([coords.x-cornerR, cornerR, 0]) cylinder(h=coords.z, r=cornerR);
            translate([coords.x-cornerR, coords.y-cornerR, 0]) cylinder(h=coords.z, r=cornerR);
            translate([cornerR, coords.y-cornerR, 0]) cylinder(h=coords.z, r=cornerR);
            translate([cornerR, cornerR,0]) cylinder(h=coords.z, r=cornerR);
        }
        translate ([20,20,basePlate.z/2]) linear_extrude(2) text(VERSION,halign = "center", valign = "center", $fn = 16);
    }
}
module card (dimensions,cornerR){
    hull(){
        translate([0+cornerR,0+cornerR,0]) cylinder(h=dimensions.z,r=cornerR);
        translate([0+cornerR,dimensions.y-cornerR,0]) cylinder(h=dimensions.z,r=cornerR);
        translate([dimensions.x-cornerR,0+cornerR,0]) cylinder(h=dimensions.z,r=cornerR);
        translate([dimensions.x-cornerR,dimensions.y-cornerR,0]) cylinder(h=dimensions.z,r=cornerR);
    }
}

union(){
    difference(){
        basePlate(basePlate, basePlateR);
        translate(burnAreaOffset)
            translate([burnArea.x, burnArea.y, burnArea.z]/2 - wiggleZ/2) 
                color("red")
                    cube(burnArea,center=true);
        translate(burnAreaOffset+[-1.5,15,0]-wiggleZ) card(cardDim + [.5,.5,4], cornerR);
    }
    //Tabs
    translate([basePlate.x/2-holder.x/2, 0, basePlate.z]) cube(holder);
    translate([basePlate.x/2-holder.x/2, basePlate.y-holder.y, basePlate.z]) cube(holder);
    translate([holder.y, basePlate.y/2-holder.x/2, basePlate.z]) rotate([0, 0, 90]) cube(holder);
    translate([basePlate.x, basePlate.y/2-holder.x/2, basePlate.z]) rotate([0, 0, 90]) cube(holder);
}

//engraver
*translate([holder.y, holder.y, basePlate.z] + [wiggle/2, wiggle/2, wiggle]) cube(k6Out-[wiggle, wiggle, 0]);

//Card
*translate(burnAreaOffset+[-1.25,15,0]-wiggleZ) color("yellow",.3) card(cardDim, cornerR);
