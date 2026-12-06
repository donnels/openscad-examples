// VERY Draft mock-up of the laser controller PCB stack (see the wainlux-pi repo):
//   bottom: UPS-Lite (V1.1/V1.2 style, MAX17040G) with 1000 mAh LiPo on top,
//   middle: Raspberry Pi Zero W Rev 1.1 with soldered 40-pin header,
//   top:    LAFVIN HAT (clone of PiSugar Whisplay HAT V1), ST7789 1.69in display.
//
// Purpose: fit checks for upsmount-enclosure, not a precise CAD model.
// Values marked SPEC come from published Pi Zero dimensions, rest is guess and still
// needs better measuring on the real hardware after taking it apart again.
//
// Stack frame (matches the enclosure):
//   X across the board (30 mm), X=0 is the left side with the Pi USB/HDMI ports
//   Y along the board (65 mm), Y=0 is the camera end (CSI, UPS switch, display)
//   Z up, Z=0 is the underside of the UPS PCB
//
// part: "stack" (exploded with $t, 0 = exploded, 1 = assembled), "ups", "pi", "hat",
// or "camera" (standalone Camera Module 1.3)

part = "stack"; // [stack, ups, pi, hat, camera]
explodeGap = 14;        // layer spacing when exploded
switchOn = true;        // UPS switch knob position (right = on)

/* [Boards] */
boardSize = [30, 65];   // SPEC Pi Zero; UPS-Lite and HAT share the outline (PHOTO)
pcbT = 1.6;             // SPEC
cornerR = 3;            // SPEC
holeD = 2.75;           // SPEC
holeInset = 3.5;        // SPEC, 23 x 58 hole pattern

/* [Stack heights] */
standoffH = 11;         // GUESS M2.5 standoffs between UPS and Pi (pogo length)
standoffD = 5;          // GUESS hex across flats
headerPlasticH = 2.5;   // SPEC male header shroud on the Pi
headerPinUp = 6;        // SPEC pin length above the shroud
headerPinDown = 3;      // SPEC solder tails under the Pi
femaleH = 8.5;          // SPEC common female header height on the HAT
screwHead = [4.5, 1.8]; // GUESS M2.5 head under the UPS (d, h)
nutH = 2;               // GUESS M2.5 nut on top of the Pi

/* [UPS-Lite] */
battery = [28, 40, 6];  // GUESS 1000 mAh pouch, lies on the UPS top side
batteryY = 6;           // GUESS start of the battery from the camera end
upsUsbX = 15;           // GUESS charge micro-USB, back end
upsSwitchX = 15;        // GUESS slide switch, camera end, centred
upsSwitchBody = [7, 3.5, 1.5];
upsSwitchKnob = [1.5, 1.5, 1.5];
upsSwitchTravel = 3;    // GUESS

/* [Whisplay HAT] */
displayModule = [28.5, 35, 2.2]; // GUESS outline incl. glass
displayActive = [26.5, 31];      // GUESS 240 x 280 active area
displayY = 2.5;                  // GUESS display sits at the camera end
speakerBox = [18, 20, 4];        // GUESS on-board speaker, underside
keyButtonY = 15;                 // GUESS side-actuated KEY, left edge

/* [Camera Module 1.3] */
camBoard = [25, 24, 1];        // nominal PCB from the original camera mount
camHoleD = 2;                  // GUESS; verify against the actual board
camHoleInset = [2, 2];         // PHOTO: measured from the edge opposite the ribbon
camHolePitchY = 12.5;          // PHOTO estimate
camLensY = 14.5;               // PHOTO estimate from the edge opposite the ribbon
camLensHousing = [8.5, 8.5, 4]; // GUESS, above the PCB
camLens = [7, 1.5];            // GUESS barrel diameter and height above the housing
camCsi = [17, 5.5, 2.5];       // GUESS 15-pin ribbon socket body on the rear

$fn = 32;

// Derived Z levels
upsTop = pcbT;
piZ = upsTop + standoffH;
piTop = piZ + pcbT;
hatZ = piTop + headerPlasticH + femaleH;
hatTop = hatZ + pcbT;
stackTop = hatTop + displayModule.z;

echo(str("stack height incl. display: ", stackTop,
         " mm, plus screw heads below: ", screwHead[1], " mm"));

holePos = [for (x = [holeInset, boardSize.x - holeInset])
           for (y = [holeInset, boardSize.y - holeInset]) [x, y]];

// Pi 40-pin header, converted from Pi coordinates (SD end, port edge) to the
// stack frame. Pin 1 is at the SD end (back), even pins on the outer edge.
headerCenterX = boardSize.x - 3.5;
function pinXY(n) = let(k = floor((n - 1) / 2))
    [headerCenterX + (n % 2 == 0 ? 1.27 : -1.27), boardSize.y - 8.37 - k * 2.54];
// Pi feature positions measured from the SD end, converted to Y
function piY(px) = boardSize.y - px;

module pcb(colorName) {
    color(colorName) linear_extrude(pcbT) difference() {
        offset(cornerR) offset(-cornerR) square(boardSize);
        for (p = holePos) translate(p) circle(d = holeD);
    }
}

module box(size, at, colorName) {
    color(colorName) translate(at) cube(size);
}

// Cube centred in X/Y on [cx, cy], sitting on z
module cbox(size, cx, cy, z, colorName) {
    box(size, [cx - size.x / 2, cy - size.y / 2, z], colorName);
}

module header2x20(z, plasticH, pinUp, pinDown) {
    cbox([5.08, 50.8, plasticH], headerCenterX, boardSize.y / 2, z, "Black");
    color("Gold") for (n = [1:40]) translate([each pinXY(n), z - pinDown])
        translate([-0.32, -0.32, 0]) cube([0.64, 0.64, pinDown + plasticH + pinUp]);
}

module upsLite(knobShift = 0) {
    pcb("#202020");
    // battery and wiring
    box(battery, [(boardSize.x - battery.x) / 2, batteryY, upsTop], "Gold");
    // charge micro-USB at the back edge, slightly proud of the board
    cbox([8, 5.6, 2.6], upsUsbX, boardSize.y - 2.3, upsTop, "Silver");
    // inductor, gauge chip, charge LEDs
    cbox([5, 5, 2.5], 9, 54, upsTop, "DimGray");
    cbox([3, 3, 1], 9, 49, upsTop, "Black");
    cbox([1.6, 0.8, 0.6], 5, 60, upsTop, "Red");
    cbox([1.6, 0.8, 0.6], 5, 58, upsTop, "Lime");
    cbox([1.6, 0.8, 0.6], 25, 3.5, upsTop, "DeepSkyBlue");   // 5V output LED
    // Ten pogo pins contact the first ten Pi header positions: five per row.
    color("Gold") for (n = [1:10]) translate([each pinXY(n), upsTop])
        cylinder(d = 1.2, h = standoffH - headerPinDown);
    // slide switch at the camera end, knob points toward the camera
    cbox(upsSwitchBody, upsSwitchX, upsSwitchBody.y / 2, upsTop, "Silver");
    cbox(upsSwitchKnob, upsSwitchX + knobShift, -upsSwitchKnob.y / 2 + 0.01,
         upsTop + (upsSwitchBody.z - upsSwitchKnob.z) / 2, "WhiteSmoke");
    // M2.5 screws from below, standoffs up to the Pi
    for (p = holePos) {
        color("Silver") translate([each p, -screwHead[1]])
            cylinder(d = screwHead[0], h = screwHead[1]);
        color("dimgrey") translate([each p, upsTop])
            cylinder(d = standoffD / cos(30), h = standoffH, $fn = 6);
    }
}

module piZeroW() {
    pcb("ForestGreen");
    // SoC and wifi module
    cbox([12, 12, 1.2], 14, piY(32), pcbT, "#303030");
    cbox([7, 9, 1], 8, piY(50), pcbT, "Silver");
    // micro-SD at the back (SD end)
    cbox([12, 11.5, 1.3], 16.9, piY(5.25) + 1.5, pcbT, "Silver");
    // CSI camera connector at the front
    cbox([17, 4.3, 1.2], 15, 2.15, pcbT, "WhiteSmoke");
    // left edge ports: mini-HDMI, USB data, USB power
    box([7.5, 11.2, 3.2], [-0.5, piY(12.4) - 5.6, pcbT], "Silver");
    box([5.6, 8, 2.6], [-1, piY(41.4) - 4, pcbT], "Silver");
    box([5.6, 8, 2.6], [-1, piY(54) - 4, pcbT], "Silver");
    // activity LED
    cbox([1.6, 0.8, 0.6], 4, piY(57), pcbT, "Lime");
    header2x20(pcbT, headerPlasticH, headerPinUp, headerPinDown);
    // nuts on the standoff screws
    color("Silver") for (p = holePos) translate([each p, pcbT])
        cylinder(d = 5 / cos(30), h = nutH, $fn = 6);
}

module whisplayHat() {
    pcb("#151515");
    // top side
    translate([(boardSize.x - displayModule.x) / 2, displayY, pcbT]) {
        color("#202028") linear_extrude(displayModule.z - 0.2)
            offset(4) offset(-4) square([displayModule.x, displayModule.y]);
        color("#102040") translate([(displayModule.x - displayActive.x) / 2,
                                     (displayModule.y - displayActive.y) / 2,
                                     displayModule.z - 0.2])
            linear_extrude(0.2) offset(3) offset(-3) square(displayActive);
    }
    cbox([1.6, 1.6, 0.8], 25.5, 1.4, pcbT, "White");            // RGB LED
    cbox([4, 4, 0.9], 12, 50, pcbT, "Black");                 // WM8960
    cbox([3.5, 2.7, 1.1], 9, 44, pcbT, "Silver");             // MIC R
    // underside
    translate([0, 0, -femaleH]) cbox([5.08, 50.8, femaleH], headerCenterX,
                                     boardSize.y / 2, 0, "Black");
    cbox([3.5, 2.7, 1.1], 6, 5, -1.1, "Silver");              // MIC L
    cbox(speakerBox, 13, 49, -speakerBox.z, "#2a2a2a");      // speaker
    cbox([6, 7.5, 6], 4, 33, -6, "WhiteSmoke");               // PH2.0 speaker
    cbox([4.5, 2.5, 1.5], 15, 37, -1.5, "WhiteSmoke");        // SP1/SP2 switch
    cbox([13, 4, 1.5], 15, 24, -1.5, "WhiteSmoke");           // display FPC
    // KEY button: side-actuated, red plunger out of the left edge
    cbox([3.5, 6, 3.5], 2.5, keyButtonY, -3.5, "WhiteSmoke");
    cbox([1.5, 2, 1.5], 0, keyButtonY, -2.5, "Red");
}

// Local frame: PCB rear surface at Z=0, lens faces +Z, ribbon exits toward +Y.
// V1.3 layout reference: https://www.adafruit.com/product/1367
module piCamera13() {
    camX = camBoard.x / 2;
    csiY = camBoard.y - camCsi.y / 2;
    lensZ = camBoard.z + camLensHousing.z;
    color("ForestGreen") linear_extrude(camBoard.z) difference() {
        square([camBoard.x, camBoard.y]);
        for (x = [camHoleInset.x, camBoard.x - camHoleInset.x],
             y = [camHoleInset.y, camHoleInset.y + camHolePitchY])
            translate([x, y]) circle(d = camHoleD);
    }
    cbox(camLensHousing, camX, camLensY, camBoard.z, "#202020");
    color("Black") translate([camX, camLensY, lensZ])
        cylinder(d = camLens.x, h = camLens.y);
    color("#25364a") translate([camX, camLensY, lensZ + camLens.y])
        cylinder(d = camLens.x * 0.55, h = 0.15);
    cbox(camCsi, camX, csiY, -camCsi.z, "WhiteSmoke");
    cbox([camCsi.x, 1, 0.8], camX, camBoard.y - 0.5, -camCsi.z - 0.3, "#303030");
}

// Assembled stack in the stack frame. explode spreads the layers apart.
module piStack(explode = 0, knobShift = 0) {
    upsLite(knobShift);
    translate([0, 0, piZ + explode]) piZeroW();
    translate([0, 0, hatZ + 2 * explode]) whisplayHat();
}

knob = (switchOn ? 1 : -1) * upsSwitchTravel / 2;

if (part == "ups") upsLite(knob);
else if (part == "pi") piZeroW();
else if (part == "hat") whisplayHat();
else if (part == "camera") piCamera13();
else piStack(explodeGap * (1 - $t), knob);
