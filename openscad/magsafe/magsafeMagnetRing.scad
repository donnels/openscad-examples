magsafeDout = 55;
magsafeDin  = 44.8;

lowerH = 0.5;
upperH = 2.5;

notchAngle = 21;

eps = 0.1;
$fn = 180;


// Oversized radial wedge, pointing down (-Y)
module pieSlice(angle, r, h) {
    linear_extrude(height=h)
        polygon([[0,0],
                [r*cos(-angle/2), r*sin(-angle/2)],
                [r*cos( angle/2), r*sin( angle/2)]
            ]);
}


module magsafeRing() {
    union() {

        // Lower 0.5 mm: full annulus
        difference() {
            cylinder(
                h = lowerH,
                d = magsafeDout
            );

            translate([0,0,-eps])
                cylinder(
                    h = lowerH + 2*eps,
                    d = magsafeDin
                );
        }


        // Upper 2.5 mm: annulus with radial slice removed
        translate([0,0,lowerH])
            difference() {
                cylinder(
                    h = upperH,
                    d = magsafeDout
                );

                // Inner hole
                translate([0,0,-eps])
                    cylinder(
                        h = upperH + 2*eps,
                        d = magsafeDin
                    );

                // Radial gap
                translate([0,0,-eps])
                    pieSlice(
                        notchAngle,
                        magsafeDout,  // deliberately oversized radius
                        upperH + 2*eps
                    );
            }
    }
}

magsafeRing();