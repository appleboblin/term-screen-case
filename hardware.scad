// Shared measurements of the bought parts (mm). Used by case.scad and monitor.scad.

/* ---- Screen: exact values from Prospector's prospector.step ---- */
// github.com/carrefinho/prospector, CERN-OHL-P-2.0. Seen from the front, centred on the screen.
hole_x   = [-15.008, 14.922];    // M2 standoffs
hole_y   = [-11.285, 11.285];
r_glass  = 7.067;                // corner radius of the glass recess (41.33 x 33.33)
r_module = 5.947;                // corner radius of the opening for the module (39.09 x 31.09)
glass_fit = 0.1;                 // recess is this much larger than the glass, per side
stack_h  = 7.7;                  // standoff end to glass underside. CHECK: V1/V2 boards differ
glass_t  = 1.8;                  // glass thickness at the centre. CHECK when the screen arrives
lit      = [32.634, 27.972];     // area with pixels
lit_x    = -1.12;                // its centre, towards the cable connector (connector on the left from the front)
grip     = 4.0;                  // plastic under the M2x6 heads
back_room = 2;                   // free depth behind the standoff ends, between the corner mounts
cable_h  = 17.57;                // height of the cable opening

// Outline with Prospector's slightly curved short sides; r sets the size.
module screen_outline(r) offset(r=r, $fn=96) intersection() {
  translate([-108.202,0]) circle(r=121.8, $fn=1440);
  translate([ 108.202,0]) circle(r=121.8, $fn=1440);
  square([60, 2*9.598], center=true);
}
module screen_slab(r, z0, z1) translate([0,0,z0]) linear_extrude(z1-z0) screen_outline(r);
module each_hole() for (x=hole_x, y=hole_y) translate([x,y,0]) children();

// Everything cut from a part to hold the screen. seat = height of the standoff ends, back = rear face.
module screen_cut(seat, top, back) {
  screen_slab(r_module, seat, top);
  screen_slab(r_glass, seat+stack_h, top);
  translate([0,0,seat-back_room]) linear_extrude(back_room+0.01) difference() {
    screen_outline(r_module);
    for (x=[-1,1], y=[-1,1]) translate([x*(12.422+10), y*(8.785+10)]) square(20, center=true);
  }
  translate([0,0,back-1]) linear_extrude(seat-back+1.01) intersection() {
    screen_outline(r_module);
    square([60, cable_h], center=true);
  }
  each_hole() {
    translate([0,0,back-1]) cylinder(d=2.4, h=seat-back+2);
    translate([0,0,back-1]) cylinder(d=4.2, h=1+seat-back-grip);
  }
}
// Stand-in for the screen, for fit checks
module screen_mock(seat) {
  hull() {
    screen_slab(r_glass-glass_fit, seat+stack_h, seat+stack_h+0.8);
    screen_slab(r_glass-glass_fit-0.8, seat+stack_h, seat+stack_h+glass_t);
  }
  screen_slab(r_module-0.25, seat+4.6, seat+stack_h);
  translate([0,0,seat+3]) linear_extrude(1.7) offset(5) square([27.13,19.77], center=true);   // board, 37.13 x 29.77
  each_hole() translate([0,0,seat]) cylinder(d=3.6, h=3.1);
  translate([-12.2,-10.3,seat-1.5]) cube([4.5,20.6,4.6]);   // cable connector, position from Waveshare's photo, depth a guess
}

/* ---- XIAO, component side down ---- */
xiao     = [17.8, 21, 1.25];  // from Seeed's 3D model
reset_x  = 5.7;
reset_in = 1.9;         // button centre from the USB edge
