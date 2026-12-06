// Assembly only; reusable hardware models and dimensions live in the library.
include <Library-pi-hardware-mockup.scad>
library = true;

part = "stack"; // [stack, ups, pi, hat, camera]
explodeGap = 14; // $t=0 exploded, $t=1 assembled
switchOn = true;
cameraPosition = [2.5, -15, 0]; // upright in front of the stack, lens toward -Y

module piStack(explode = 0, knobShift = 0) {
    upsLite(knobShift);
    translate([0, 0, piZ + explode]) piZeroW();
    translate([0, 0, hatZ + 2 * explode]) whisplayHat();
    translate(cameraPosition) rotate([90, 0, 0]) piCamera13();
}

knob = (switchOn ? 1 : -1) * upsSwitchTravel / 2;

if (part == "stack") piStack(explodeGap * (1 - $t), knob);
else if (part == "ups") upsLite(knob);
else if (part == "pi") piZeroW();
else if (part == "hat") whisplayHat();
else if (part == "camera") piCamera13();
else assert(false, "Choose stack, ups, pi, hat or camera.");
