//card holder for NFC bamboo cards pre lasering
//(C)2026 Sean Donnellan

$fn = 100 ;
cardNum = 40 ;
cardDim = [54,86,1.5*cardNum] ;
cornerR  =2 ;
fingerSpace = 30 ;
boxOff = [4,4,4] ;
wiggle = 0.1 ;
module card (dimensions,cornerR){
    hull(){
        translate([0+cornerR,0+cornerR,0]) cylinder(h=dimensions.z,r=cornerR);
        translate([0+cornerR,dimensions.y-cornerR,0]) cylinder(h=dimensions.z,r=cornerR);
        translate([dimensions.x-cornerR,0+cornerR,0]) cylinder(h=dimensions.z,r=cornerR);
        translate([dimensions.x-cornerR,dimensions.y-cornerR,0]) cylinder(h=dimensions.z,r=cornerR);
    }
}
difference(){
    cube(cardDim -[0,0,3]+boxOff);
    translate (boxOff/4) cube(cardDim+boxOff/2);
    translate ([1 +wiggle, cardDim.y/2-fingerSpace/2+(boxOff.y/2), boxOff.z/4]) translate([-wiggle, -wiggle, 0]) cube([cardDim.x+boxOff.x+(wiggle*3), fingerSpace, cardDim.z + wiggle]);
}
difference(){
    translate ([-12-boxOff.x,0,0]) cube([12,94,cardDim.z-boxOff.z]+boxOff);    
    translate ([-12-boxOff.y/2,boxOff.y/2,boxOff.z/2]) cube([12,94,cardDim.z+boxOff.z/4]);
}