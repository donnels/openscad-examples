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
// Library: include <Library-pi-hardware-mockup.scad> and set library=true in the
// including file (same guard as odroid-case/Library-container.scad).

/* [Boards] */
boardSize = [30, 65];   // SPEC Pi Zero; HAT shares the outline, UPS-Lite is longer
pcbT = 1.6;             // UPS-Lite and HAT (GUESS)
piPcbT = 1.4;           // Pi Zero W, cross-checked against NopSCADlib RPI0
cornerR = 3;            // SPEC
holeD = 2.75;           // Pi Zero and HAT mounting holes
holeInset = 3.5;        // SPEC, 23 x 58 hole pattern

/* [Stack heights] */
standoffH = 9.6;        // MEASURED approx. from UPS PCB top to Pi PCB underside
standoffD = 5;          // GUESS hex across flats
headerPlasticH = 2.5;   // SPEC male header shroud on the Pi
headerPinUp = 6;        // SPEC pin length above the shroud
headerPinDown = 3;      // SPEC solder tails under the Pi
femaleH = 5.4;          // MEASURED HAT female header, underside of the HAT board down
hatBoardGap = 8.4;      // MEASURED from the Pi PCB top to the HAT PCB underside
screwHead = [4.5, 1.8]; // GUESS M2.5 head under the UPS (d, h)
nutH = 2;               // GUESS M2.5 nut on top of the Pi

/* [UPS-Lite] */
upsBoardSize = [30, 70]; // MEASURED length, flush with the other boards at the camera end
upsChargeLedInset = 3.5; // MEASURED charge LED centres from the USB-side PCB edge
upsChargeLedX = [8.5, 5]; // GUESS green (USB side), red (side edge)
batteryWidth = 28;      // GUESS 1000 mAh pouch, lies on the UPS top side
batteryHeight = 6;      // GUESS
batteryPogoClearance = 1; // Clearance to the outer edge of the last pogo pin
upsUsbX = 15;           // GUESS charge micro-USB, back end
upsUsbSize = [8, 5.6, 2.6]; // GUESS
upsUsbY = upsBoardSize.y - 2.3;
upsSwitchX = 15;        // GUESS slide switch, camera end, centred
upsSwitchBody = [7, 3.5, 1.5];
upsSwitchKnob = [1.5, 1.5, 1.5];
upsSwitchTravel = 3;    // GUESS

/* [Pi Zero W] */
piDataUsbSize = [5.6, 8, 2.6];
piDataUsbXY = [2, boardSize.y - 41.4];

/* [Whisplay HAT] */
hatNotchInset = 6.5;            // MEASURED from each side at the bottom (camera end)
hatNotchDepth = 7.5;            // bottom-edge cut-out stops at the display
displayModule = [28.5, 37, 3.5]; // length and height above PCB MEASURED, width GUESS
displayActive = [26.5, 31];      // GUESS 240 x 280 active area, centred
displayY = 7.5;                  // MEASURED from the camera end (20.5 to the far end)
speakerBox = [15, 20, 5];        // MEASURED on-board speaker, underside
speakerInset = [0.6, 6.5];       // MEASURED from left/top edges, viewed from above
keyButtonY = 31;                 // MEASURED centre from the bottom (camera end)
speakerConnectorY = 12;          // MEASURED centre from the bottom (camera end)
speakerConnectorSize = [6, 7.5, 6]; // footprint GUESS, depth below HAT PCB MEASURED
hatTopMicXY = [boardSize.x - 13, boardSize.y - 4.5]; // MEASURED centre
hatTopMicSize = [2.7, 3.5, 1.1]; // GUESS

/* [Pi Camera 1.3] */
// Local frame: PCB rear surface at Z=0, lens faces +Z, ribbon exits toward +Y.
// Y values are measured from the edge opposite the ribbon; heights are above the PCB top.
// V1.3 layout reference: https://www.adafruit.com/product/1367
// Dimensions cross-checked against NopSCADlib rpi_camera_v1 (numbers only, no code used).
camBoard = [25, 24, 1];          // PCB
camHoleD = 2.1;                  // mounting holes
camHoleInset = [2, 2];           // from the side edges and the far edge
camHolePitchY = 12.4;            // distance between mounting hole rows
camLensHousing = [8, 8, 3];      // square sensor housing
camHousingY = 9.5;               // MEASURED from PCB bottom edge to housing bottom edge
camLensY = camHousingY + camLensHousing.y / 2;
camLens = [7.5, 4];              // lens barrel diameter, top height
camLensInner = [5.5, 5];         // lens front diameter, top height
camSensorFpc = [8, 5, 1];        // sensor flex connector on the front
camSensorFpcY = 4;               // its centre
camLedXY = [4.5, 4.5];           // MEASURED red LED centre from left and bottom, lens side
camCsi = [17, 5.5, 2.5];         // GUESS 15-pin ribbon socket body on the rear
camCsiY = camBoard.y - 3.25;     // its centre, 3.25 from the ribbon edge
// Field of view is about 54 x 41 degrees (horizontal x vertical).

$fn = 32;

// Derived Z levels
upsTop = pcbT;
piZ = upsTop + standoffH;
piTop = piZ + piPcbT;
hatZ = piTop + hatBoardGap;
hatTop = hatZ + pcbT;
stackTop = hatTop + displayModule.z;

holePos = [for (x = [holeInset, boardSize.x - holeInset])
           for (y = [holeInset, boardSize.y - holeInset]) [x, y]];

// Pi 40-pin header, converted from Pi coordinates (SD end, port edge) to the
// stack frame. Pin 1 is at the SD end (back), even pins on the outer edge.
headerCenterX = boardSize.x - 3.5;
function pinXY(n) = let(k = floor((n - 1) / 2))
    [headerCenterX + (n % 2 == 0 ? 1.27 : -1.27), boardSize.y - 8.37 - k * 2.54];
// Pi feature positions measured from the SD end, converted to Y
function piY(px) = boardSize.y - px;

module pcb(colorName, t = pcbT, d = holeD, size = boardSize) {
    color(colorName) linear_extrude(t) difference() {
        offset(cornerR) offset(-cornerR) square(size);
        for (p = holePos) translate(p) circle(d = d);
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
    pogoCount = 10;
    pogoD = 1.2;
    batteryY = holeInset + standoffD / 2; // Inner face of the camera-end standoffs.
    batteryEndY = pinXY(pogoCount).y - pogoD / 2 - batteryPogoClearance;

    // Longer than the Pi; flush with it at the camera/display end, holes on the Pi pattern.
    pcb("#202020", size = upsBoardSize);
    box([batteryWidth, batteryEndY - batteryY, batteryHeight],
        [(upsBoardSize.x - batteryWidth) / 2, batteryY, upsTop], "Gold");
    // charge micro-USB at the back edge, slightly proud of the board
    cbox(upsUsbSize, upsUsbX, upsUsbY, upsTop, "Silver");
    // Charge LEDs on a line from the USB toward the side edge: green USB side, red edge side
    for (led = [[upsChargeLedX[0], "Lime"], [upsChargeLedX[1], "Red"]])
        cbox([1.6, 0.8, 0.6], led[0], upsBoardSize.y - upsChargeLedInset, upsTop, led[1]);
    // Power-on red LED midway between the switch housing and the port-side camera-end standoff
    // (exact centre and size GUESS)
    cbox([1.6, 0.8, 0.6],
         (upsSwitchX - upsSwitchBody.x / 2 + holeInset + standoffD / cos(30) / 2) / 2,
         upsSwitchKnob.y + upsSwitchBody.y / 2, upsTop, "Red");
    // Ten pogo pins contact the first ten Pi header positions: five per row.
    color("Gold") for (n = [1:pogoCount]) translate([each pinXY(n), upsTop])
        cylinder(d = pogoD, h = standoffH - headerPinDown);
    // Black actuator faces the camera, flush with the PCB edge; housing sits behind it.
    cbox(upsSwitchBody, upsSwitchX, upsSwitchKnob.y + upsSwitchBody.y / 2, upsTop, "Silver");
    cbox(upsSwitchKnob, upsSwitchX + knobShift, upsSwitchKnob.y / 2,
         upsTop + (upsSwitchBody.z - upsSwitchKnob.z) / 2, "Black");
    // M2.5 screws from below, standoffs up to the Pi
    for (p = holePos) {
        color("Silver") translate([each p, -screwHead[1]])
            cylinder(d = screwHead[0], h = screwHead[1]);
        color("dimgrey") translate([each p, upsTop])
            cylinder(d = standoffD / cos(30), h = standoffH, $fn = 6);
    }
}

// Pi Zero W Rev 1.1. Positions follow the official mechanical drawing and were
// cross-checked against NopSCADlib RPI0 (numbers only, no code used).
module piZeroW() {
    t = piPcbT;
    pcb("ForestGreen", t);
    // SoC, wifi chip (GUESS)
    cbox([12, 12, 1.2], 13, piY(25.5), t, "#303030");
    cbox([7, 9, 1], 8.5, piY(50), t, "Silver");
    // micro-SD socket at the back (SD end)
    cbox([11.5, 12, 1.4], 16.7, piY(7.25), t, "Silver");
    // CSI camera connector at the front (size GUESS)
    cbox([17, 4.3, 1.2], 15, 2.15, t, "WhiteSmoke");
    // left edge ports: mini-HDMI, USB data, USB power (centres from the drawing)
    cbox([7.5, 11.2, 3.2], 3.4, piY(12.4), t, "Silver");
    cbox(piDataUsbSize, piDataUsbXY.x, piDataUsbXY.y, t, "Silver");
    cbox([5.6, 8, 2.6], 2, piY(54), t, "Silver");
    // activity LED (GUESS)
    cbox([1.6, 0.8, 0.6], 6.5, piY(57), t, "Lime");
    header2x20(t, headerPlasticH, headerPinUp, headerPinDown);
    // nuts on the standoff screws
    color("Silver") for (p = holePos) translate([each p, t])
        cylinder(d = 5 / cos(30), h = nutH, $fn = 6);
}

module whisplayHat() {
    difference() {
        pcb("#151515");
        translate([hatNotchInset, -0.01, -0.01])
            cube([boardSize.x - 2 * hatNotchInset, hatNotchDepth + 0.01, pcbT + 0.02]);
    }
    // top side
    translate([(boardSize.x - displayModule.x) / 2, displayY, pcbT]) {
        color("#202028") linear_extrude(displayModule.z - 0.2)
            offset(4) offset(-4) square([displayModule.x, displayModule.y]);
        color("#102040") translate([(displayModule.x - displayActive.x) / 2,
                                     (displayModule.y - displayActive.y) / 2,
                                     displayModule.z - 0.2])
            linear_extrude(0.2) offset(3) offset(-3) square(displayActive);
    }
    // Top-side MEMS: measured centre 13 mm from right, 4.5 mm from top; package size GUESS.
    cbox(hatTopMicSize, hatTopMicXY.x, hatTopMicXY.y, pcbT, "Silver");
    // underside
    translate([0, 0, -femaleH]) cbox([5.08, 50.8, femaleH], headerCenterX,
                                     boardSize.y / 2, 0, "Black");
    // Underside MEMS: measured centre 12 mm from top and GPIO-side PCB edge; package size GUESS.
    cbox([3.5, 2.7, 1.1], boardSize.x - 12, boardSize.y - 12, -1.1, "Silver");
    box(speakerBox, [speakerInset.x, boardSize.y - speakerInset.y - speakerBox.y,
                    -speakerBox.z], "#2a2a2a");
    cbox(speakerConnectorSize, 4, speakerConnectorY, -speakerConnectorSize.z, "WhiteSmoke"); // PH2.0 socket
    // SMD speaker selector: estimated midway, biased toward the speaker socket.
    speakerSwitchY = (speakerConnectorY + keyButtonY) / 2 - 1;
    speakerSwitchBody = [3.5, 7.3, 2]; // length along PCB edge MEASURED
    speakerSwitchActuator = [1.5, 1.3, 1];
    cbox(speakerSwitchBody, 2, speakerSwitchY, -2, "Silver");
    // Leave 1.9 mm between the actuator and the button-side end of the switch body.
    cbox(speakerSwitchActuator, 0,
         speakerSwitchY + (speakerSwitchBody.y - speakerSwitchActuator.y) / 2 - 1.9,
         -1.5, "White");
    // On-board speaker connector: centre 8 mm from the slider-side edge, 22 mm from the bottom.
    cbox([3, 5, 6], 8, 22, -6, "WhiteSmoke");
    // Display FPC connector: centre approx. 35 mm from the top edge.
    cbox([13, 4, 1.5], 15, boardSize.y - 35, -1.5, "WhiteSmoke");
    // KEY button: side-actuated, black plunger out of the left edge
    cbox([3.5, 6, 3.5], 2.5, keyButtonY, -3.5, "WhiteSmoke");
    cbox([1.5, 2, 1.5], 0, keyButtonY, -2.5, "Black");
}

module piCamera13() {
    camX = camBoard.x / 2;
    top = camBoard.z;
    color("ForestGreen") linear_extrude(camBoard.z) difference() {
        square([camBoard.x, camBoard.y]);
        for (x = [camHoleInset.x, camBoard.x - camHoleInset.x],
             y = [camHoleInset.y, camHoleInset.y + camHolePitchY])
            translate([x, y]) circle(d = camHoleD);
    }
    // front
    cbox(camLensHousing, camX, camLensY, top, "#202020");
    color("#202020") translate([camX, camLensY, top]) {
        cylinder(d = camLens.x, h = camLens.y);
        cylinder(d = camLensInner.x, h = camLensInner.y);
    }
    color("#25364a") translate([camX, camLensY, top + camLensInner.y])
        cylinder(d = camLensInner.x * 0.4, h = 0.1);
    cbox(camSensorFpc, camX, camSensorFpcY, top, "#c08020");
    cbox([1.6, 0.8, 0.5], camLedXY.x, camLedXY.y, top, "Red");
    // rear
    cbox(camCsi, camX, camCsiY, -camCsi.z, "WhiteSmoke");
    cbox([camCsi.x, 1, 0.8], camX, camBoard.y - 0.5, -camCsi.z - 0.3, "#303030");
}

if (is_undef(library) || !library) {
    echo("trying to compile a library!");
    linear_extrude(height = 4) text("trying to compile a library!");
}
