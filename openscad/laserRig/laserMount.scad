//engraver stuff to mount the engraver to
//aim is to hold wooden credit card sized nfc cards in place under the engraver
//effectively this MAY turn into a modular rig to hold holders and the engraver in place

// Print both together with a removable insert; individual exports are optional.
part = "assembly"; // [assembly, mount, card_insert]

VERSION = "Revision 2.6" ;
mountLabel = "VSR-K6" ;
$fn = 110 ;
wiggle = 0.01 ;

//Engraver and holding tabs -> they define the base plate
k6Out = [169, 169, 169] ;  // engraver outer size, see product specs
tab = [126, 4, 7] ;        // sync tab: length, thickness, height
basePlate = [k6Out.x + 2*tab.y, k6Out.y + 2*tab.y, 2] ;
basePlateR = 20 ;

// Keep the previous 83 x 83 mm opening clear, including its margin around the core.
burnCore = [80, 75] ;      // engraver real reach as defined in the VSR-laser app
burnMargin = [1.5, 4] ;    // clearance per side of the core, in X and Y
insertOpening = burnCore + 2*burnMargin ;
//Calibration: center of the burn core, measured from the base plate center
//(the tabs center the engraver on the plate, so this is the only tuning knob)
burnShift = [-1.25, -27] ;
burnCenter = [basePlate.x/2 + burnShift.x, basePlate.y/2 + burnShift.y] ;

//Jig: one per card type. Only these values change between jigs.
jigLabel = "J-A1" ;        // jig alpha 1, extruded on the grip
cardDim = [86, 54, 1.5] ;  // measured card size and thickness
cardSlack = 0.5 ;          // total pocket clearance per axis
cornerR = 2 ;

//Shared jig/base interface: every jig fits the same base opening.
//cardMax is the largest card any jig may hold; z is the flush engraving height.
cardMax = [88, 56, basePlate.z] ;
insertClearance = 0.2 ;    // print-in-place gap per side; tune for printer/material
insertWall = 2 ;
insertSize = [max(insertOpening.x, cardMax.x), max(insertOpening.y, cardMax.y)]
             + [2*insertWall, 2*insertWall] ;
burnWindow = insertSize + [2*insertClearance, 2*insertClearance] ;
insertGrip = [20, 10, 7] ; // two-finger grip and orientation key at the +Y end
labelSize = 4 ;
labelHeight = 0.6 ;

//Derived per jig: the card top always sits at cardMax.z, so laser focus stays the same.
cardPocket = [cardDim.x + cardSlack, cardDim.y + cardSlack] ;
cardLedge = cardMax.z - cardDim.z ;

//Honeycomb (lighter/faster base, keeps outline, burn area and card placement)
honeycombD = 10 ;      // hex hole size across flats
honeycombWall = 2.5 ;  // wall thickness between holes
honeycombBorder = 8 ;  // solid rim kept along plate edge (under the tabs)
honeycombMargin = 4 ;  // solid margin kept around the burn window
keepOutR = 6 ;         // corner radius of the solid version, branding and burn-area blocks

//Branding block above the jig grip
brandLines = ["Virtual Space and", "Global Communications Research"] ;
brandSize = 6 ;
brandLineGap = 10 ;
brandBlock = [130, 24] ;   // solid area kept free of honeycomb; fits the text at brandSize 6
copyrightText = "©2026 Sean Donnellan" ;
copyrightSize = 5 ;
copyrightDepth = 0.6 ;
copyrightLineGap = 7 ;
gripTopY = burnCenter.y + insertSize.y/2 - insertWall + insertGrip.y + insertClearance ;
//centered in the honeycomb field between the grip keep-out and the solid plate rim
brandCenter = [basePlate.x/2, (gripTopY + honeycombMargin + basePlate.y - honeycombBorder)/2] ;

//Base
module roundedSlab(coords,cornerR) {
    hull(){
        translate([coords.x-cornerR, cornerR, 0]) cylinder(h=coords.z, r=cornerR);
        translate([coords.x-cornerR, coords.y-cornerR, 0]) cylinder(h=coords.z, r=cornerR);
        translate([cornerR, coords.y-cornerR, 0]) cylinder(h=coords.z, r=cornerR);
        translate([cornerR, cornerR,0]) cylinder(h=coords.z, r=cornerR);
    }
}
module basePlate(coords,cornerR) {
    difference() {
        roundedSlab(coords, cornerR);
        translate ([20,20,basePlate.z/2]) linear_extrude(2)
            text(mountLabel, size=6, halign="center", valign="center", $fn=16);
        //branding, recessed like the mount label
        translate([brandCenter.x, brandCenter.y, basePlate.z/2])
            for (i = [0 : len(brandLines)-1])
                translate([0, ((len(brandLines)-1)/2 - i)*brandLineGap, 0])
                    linear_extrude(2) text(brandLines[i], size=brandSize, halign="center", valign="center", $fn=16);
        //copyright engraving on the underside of the branding block
        translate([brandCenter.x, brandCenter.y, -wiggle])
            linear_extrude(copyrightDepth + wiggle)
                mirror([1, 0, 0])
                    text(copyrightText, size=copyrightSize, halign="center", valign="center", $fn=16);
        translate([brandCenter.x, brandCenter.y - copyrightLineGap, -wiggle])
            linear_extrude(copyrightDepth + wiggle)
                mirror([1, 0, 0])
                    text(VERSION, size=copyrightSize, halign="center", valign="center", $fn=16);
    }
}
//place children so their [size.x, size.y] footprint is centered on the burn core
module onBurnCenter(size) {
    translate([burnCenter.x - size.x/2, burnCenter.y - size.y/2, 0]) children();
}
// Local to the insert; shared by the grip, its keyed socket and the solid rim.
module insertHandle(clearance=0) {
    // Grip spans the full top wall for a solid joint, then protrudes past the insert.
    translate([(insertSize.x-insertGrip.x)/2-clearance, insertSize.y-insertWall-clearance, 0])
        cube(insertGrip + [2*clearance, 2*clearance, 0]);
}
module honeycomb(size,holeD,wall) {
    pitch = holeD + wall;
    rowH = pitch*sqrt(3)/2;
    for (j = [0 : ceil(size.y/rowH)])
        for (i = [0 : ceil(size.x/pitch)])
            translate([i*pitch + (j%2)*pitch/2, j*rowH, 0])
                rotate(30) cylinder(h=size.z, r=holeD/sqrt(3), $fn=6);
}
//solid block kept around a footprint centered on the burn core
module honeycombKeepOut(size) {
    onBurnCenter(size + [2*honeycombMargin, 2*honeycombMargin])
        translate([0, 0, -2*wiggle])
            roundedSlab([size.x + 2*honeycombMargin, size.y + 2*honeycombMargin, basePlate.z + 4*wiggle], keepOutR);
}
module honeycombCutout() {
    intersection() {
        translate([0, 0, -wiggle])
            honeycomb(basePlate + [0, 0, 2*wiggle], honeycombD, honeycombWall);
        //only honeycomb where the plate stays strong enough
        difference() {
            translate([honeycombBorder, honeycombBorder, -wiggle])
                roundedSlab(basePlate - [2*honeycombBorder, 2*honeycombBorder, -2*wiggle], basePlateR-honeycombBorder);
            honeycombKeepOut(burnWindow);
            onBurnCenter(insertSize)
                translate([0, 0, -2*wiggle]) insertHandle(honeycombMargin + insertClearance);
            translate([0, 10, -2*wiggle])
                roundedSlab([40, 20, basePlate.z + 4*wiggle], keepOutR); //keep mount label solid
            translate([brandCenter.x - brandBlock.x/2, brandCenter.y - brandBlock.y/2, -2*wiggle])
                roundedSlab([brandBlock.x, brandBlock.y, basePlate.z + 4*wiggle], keepOutR); //keep branding solid
        }
    }
}
module cardInsert() {
    rim = (insertSize - cardPocket)/2;
    assert(insertClearance > 0 && insertWall > 0 && burnMargin.x >= 0 && burnMargin.y >= 0,
           "Insert needs positive print clearance and walls, and nonnegative burn margins.");
    assert(cardDim.x > insertOpening.x && cardPocket.y < insertOpening.y,
           "Card must span the clear opening in X, with its end stops outside the opening.");
    assert(cardPocket.x <= cardMax.x && cardPocket.y <= cardMax.y,
           "Card plus slack exceeds cardMax; raise cardMax (this changes the base).");
    assert(cardLedge >= 0 && cardMax.z <= basePlate.z,
           "Card is thicker than the flush height; raise cardMax.z and basePlate.z.");
    assert(insertGrip.x > 0 && insertGrip.x < insertSize.x && insertGrip.y > insertWall && insertGrip.z > basePlate.z,
           "Grip must fit the insert width and rise above the plate for pinching.");
    difference() {
        union() {
            cube([insertSize.x, insertSize.y, basePlate.z]);
            insertHandle();
            // Raised label on the grip top
            translate([insertSize.x/2, insertSize.y - insertWall + insertGrip.y/2, insertGrip.z - wiggle])
                linear_extrude(labelHeight + wiggle)
                    text(jigLabel, size=labelSize, halign="center", valign="center", $fn=16);
        }
        // Burn opening goes through to the bed: no plastic under the laser.
        translate([(insertSize.x-insertOpening.x)/2, (insertSize.y-insertOpening.y)/2, -wiggle])
            cube([insertOpening.x, insertOpening.y, basePlate.z + 2*wiggle]);
        // Card pocket: side ledges outside the opening hold the card top flush at cardMax.z.
        translate([rim.x, rim.y, cardLedge > 0 ? cardLedge : -wiggle])
            roundedSlab([cardPocket.x, cardPocket.y, basePlate.z + 2*wiggle], cornerR);
    }
}

module laserMount() {
    assert(brandCenter.y - brandBlock.y/2 >= gripTopY + honeycombMargin
           && brandCenter.y + brandBlock.y/2 <= basePlate.y - honeycombBorder
           && brandBlock.x <= basePlate.x - 2*honeycombBorder,
           "Branding block does not fit between the jig grip and the plate edge.");
    difference(){
        basePlate(basePlate, basePlateR);
        //burn window, cut through the plate
        onBurnCenter(burnWindow)
            translate([0, 0, -wiggle])
                cube([burnWindow.x, burnWindow.y, basePlate.z + 2*wiggle]);
        onBurnCenter(insertSize)
            translate([0, 0, -wiggle]) insertHandle(insertClearance);
        honeycombCutout();
    }
    //Tabs
    translate([basePlate.x/2-tab.x/2, 0, basePlate.z]) cube(tab);
    translate([basePlate.x/2-tab.x/2, basePlate.y-tab.y, basePlate.z]) cube(tab);
    translate([tab.y, basePlate.y/2-tab.x/2, basePlate.z]) rotate([0, 0, 90]) cube(tab);
    translate([basePlate.x, basePlate.y/2-tab.x/2, basePlate.z]) rotate([0, 0, 90]) cube(tab);
}

if (part == "card_insert") {
    cardInsert();
} else {
    assert(part == "assembly" || part == "mount", "Choose assembly, mount or card_insert.");
    laserMount();
    if (part == "assembly")
        onBurnCenter(insertSize) cardInsert();

    //inserted nfc bamboo card
    *onBurnCenter(cardDim) translate([0, 0, cardLedge]) color("yellow",1) roundedSlab(cardDim, cornerR);

    //burn core (what the laser can really reach)
    *onBurnCenter(burnCore) color("red",.3) cube([burnCore.x, burnCore.y, basePlate.z]);

    //engraver
    *translate([tab.y, tab.y, basePlate.z] + [wiggle/2, wiggle/2, wiggle]) color("red",.3) cube(k6Out-[wiggle, wiggle, 0]);


}
