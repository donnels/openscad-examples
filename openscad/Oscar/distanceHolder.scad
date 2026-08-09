// distance holder for clothes stand
$fn = 180;
barX = 15.5;
barY = 15.5;
holderThickness = 4 ;
holderHeight = 10 ;
barDist = 147.4 ;
module holderBlock () {
    difference(){
        cube([barX + holderThickness, barY + holderThickness, holderHeight], center=true);
        cube([barX, barY, holderHeight + 1], center=true);
        rotate([0,90,0]) cylinder(h=20,d=3, center=true);
    }
}
translate([0,0,0]) holderBlock();
translate([barDist + barX, 0, 0]) holderBlock();
translate([barX/2+.05, -holderHeight/2, -holderHeight/2]) cube([barDist-.1,holderHeight,holderHeight]);