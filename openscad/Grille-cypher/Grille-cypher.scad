// FLEISSNER TURNING GRILLE
// 6 x 6 rotating grille cipher
// Fully parametric OpenSCAD model
//
// Features:
// - 120 x 120 mm square plate
// - 3.2 mm thickness
// - 9 randomly distributed apertures
// - Mathematically valid four-rotation pattern
// - Engraved aperture numbering
// - Four engraved orientation labels for clockwise turns
// - Rounded external corners
//
// Change random_seed to generate a new grille.
//

// ==================================================
// PARAMETERS
// ==================================================

grid_size       = 6;

pitch           = 18;
hole_size       = 10;

plate_size      = 120;
plate_thickness = 2;
corner_radius   = 5;

engrave_depth   = 1;
number_size     = 4;

random_seed     = 20261213;

// Position of engraved number relative to hole
label_offset_x  = 6.2;
label_offset_y  = -6.2;

// ==================================================
// ROTATION MATHEMATICS
// ==================================================

// Rotate a cell index 90 degrees clockwise.
//
// Linear index:
// index = row * grid_size + column
//
// New position:
// row = old column
// column = grid_size - 1 - old row

function rotate_cell(i) =
    (i % grid_size) * grid_size
    + (grid_size - 1 - floor(i / grid_size));

// Rotate a cell n times

function rotate_n(i, n) =
    n == 0
    ? i
    : rotate_n(rotate_cell(i), n-1);

// Find the smallest index in a rotational group

function orbit_min(i) =
    min([
        i,
        rotate_n(i,1),
        rotate_n(i,2),
        rotate_n(i,3)
    ]);

// ==================================================
// GENERATE ROTATIONAL GROUPS
// ==================================================

// Each group contains four cells which cover
// the same position after four rotations.
//
// A 6x6 grid contains exactly nine groups.

orbit_reps = [
    for (i = [0:grid_size*grid_size-1])
        if (orbit_min(i) == i)
            i
];

// ==================================================
// RANDOM HOLE SELECTION
// ==================================================

// Select one random rotation (0, 1, 2 or 3)
// from every rotational group.
//
// This guarantees:
// - Exactly nine holes
// - No overlapping positions after rotation
// - All 36 cells exposed exactly once

random_turns = [
    for (v = rands(
        0,
        3.999,
        len(orbit_reps),
        random_seed
    ))
        floor(v)
];

// Generate actual aperture positions

random_cells = [
    for (j = [0:len(orbit_reps)-1])
        rotate_n(
            orbit_reps[j],
            random_turns[j]
        )
];

// Convert linear indices to row/column coordinates

hole_positions = [
    for (i = random_cells)
        [
            floor(i/grid_size),
            i % grid_size
        ]
];

// ==================================================
// PLATE GEOMETRY
// ==================================================

module rounded_plate() {

    offset(r=corner_radius)
        square([
            plate_size - 2*corner_radius,
            plate_size - 2*corner_radius
        ], center=true);

}

// ==================================================
// GRILLE
// ==================================================

module grille() {

    difference() {

        // ------------------------------------------
        // Main plate
        // ------------------------------------------

        linear_extrude(height=plate_thickness)
            rounded_plate();

        // ------------------------------------------
        // Apertures and engraved numbers
        // ------------------------------------------

        for (i = [0:len(hole_positions)-1]) {

            r = hole_positions[i][0];
            c = hole_positions[i][1];

            // Convert grid coordinates to mm

            x = (c - (grid_size-1)/2) * pitch;
            y = ((grid_size-1)/2 - r) * pitch;

            // Square through-hole

            translate([
                x,
                y,
                plate_thickness/2
            ])
                cube([
                    hole_size,
                    hole_size,
                    plate_thickness + 0.2
                ], center=true);

            // Engraved aperture number
            // Numbers indicate writing order.

            translate([
                x + label_offset_x,
                y + label_offset_y,
                plate_thickness - engrave_depth
            ])
                linear_extrude(
                    height=engrave_depth+0.1
                )
                    text(
                        str(i+1),
                        size=number_size,
                        halign="center",
                        valign="center"
                    );
        }

        // ------------------------------------------
        // Orientation labels in clockwise turn order
        // ------------------------------------------

        for (turn = [0:3])
            rotate([0, 0, 90*turn])
                translate([
                    0,
                    plate_size/2 - 4,
                    plate_thickness - engrave_depth
                ])
                    linear_extrude(
                        height=engrave_depth+0.1
                    )
                        text(
                            str("Oben ", turn+1),
                            size=4,
                            halign="center",
                            valign="center"
                        );

    }
}

// ==================================================
// OUTPUT
// ==================================================

echo("Random seed:", random_seed);
echo("Aperture positions:", hole_positions);
echo("Number of apertures:", len(hole_positions));

grille();
