// Shared measurements of the bought parts (mm). Used by case.scad and monitor.scad.

/* ---- Screen: Waveshare 1.69inch LCD Module (24382, no touch) ---- */
// From Waveshare's 2D drawing (1.69inch_LCD_Module_2Ddrawing.pdf) and 3D model (1_69inch-lcd-module.stp);
// Seeed's 1.69" LCD wiki page links the same drawing. Seen from the front, landscape, centred on the board,
// with the panel's cable fold and the board's connector on the left.
// The board is larger than the glass: it is the outline that has to fit, and nothing presses on the glass.
board    = [39.0, 31.5];  r_board = 5.0;   // PCB, corners R5.0 and R5.5
board_t  = 1.6;
panel    = [37.43, 30.07]; r_panel = 5.0;  // glass panel (LCM), +-0.1, centred on the board
glass_t  = 1.56;                // panel thickness (drawing: 3.40 - 1.60 board - 0.24 tape)
stud     = [3.5, 2.5];          // brass M2 posts on the back: diameter, length
stack_h  = stud[1] + board_t + 0.24;   // post end to panel underside (drawing: 5.90 - 1.56)
hole_x   = [-15.9, 15.9];       // M2 posts, 31.80 x 24.30 apart
hole_y   = [-12.15, 12.15];
lit      = [32.634, 27.972];    // area with pixels
lit_x    = 1.3;                 // its centre: 1.10 border on the right, 3.70 on the cable-fold side
conn     = [[-7.02, -7.37], [-1.98, 5.87]];   // connector body on the back, x/y corners (from the 3D model)
conn_d   = 1.2;                 // how far it sticks out past the post ends (drawing: 7.1 - 5.90)

/* ---- Fit (FDM): every pocket is this much larger than the part, per side ---- */
// The first bezel for the touch screen used 0.1 mm and had to be sanded and scraped to fit.
screen_fit = 0.3;               // board and panel outline
front_gap  = 0.3;               // panel front to the bezel lip: the screws pull the board onto its posts, not the glass
window_in  = 0.3;               // the lip covers this much of the panel edge, so the board edge doesn't show

grip     = 4.0;                 // plastic under the M2x6 heads
back_room = 2;                  // free depth behind the post ends, between the corner mounts (connector + plug)
cable_h  = 17.57;               // height of the cable opening

// Outline with Prospector's slightly curved short sides; r sets the size. Only the drop-in frame uses it now.
module screen_outline(r) offset(r=r, $fn=96) intersection() {
  translate([-108.202,0]) circle(r=121.8, $fn=1440);
  translate([ 108.202,0]) circle(r=121.8, $fn=1440);
  square([60, 2*9.598], center=true);
}
module screen_slab(r, z0, z1) translate([0,0,z0]) linear_extrude(z1-z0) screen_outline(r);
module rrect(s, r) offset(r=r, $fn=48) square([s.x-2*r, s.y-2*r], center=true);
module rslab(s, r, z0, z1) translate([0,0,z0]) linear_extrude(z1-z0) rrect(s, r);
module each_hole() for (x=hole_x, y=hole_y) translate([x,y,0]) children();
module window_outline(grow=0) rrect([panel.x-2*window_in+2*grow, panel.y-2*window_in+2*grow], r_panel-window_in+grow);
// corners kept solid behind the board, around the posts
module corner_mounts() for (x=[-1,1], y=[-1,1])
  translate([x*(abs(hole_x[1])-2.6+10), y*(abs(hole_y[1])-2.5+10)]) square(20, center=true);

// Everything cut from a part to hold the screen. seat = height of the post ends, back = rear face.
// The pocket stops front_gap above the glass; above it only the window goes through to top.
module screen_cut(seat, top, back) {
  front = seat + stack_h + glass_t;
  rslab(board+[2,2]*screen_fit, r_board+screen_fit, seat, min(front+front_gap, top+0.01));
  translate([0,0,front]) linear_extrude(top-front+0.01) window_outline();
  translate([0,0,seat-back_room]) linear_extrude(back_room+0.01) difference() {
    rrect(board, r_board);
    corner_mounts();
  }
  translate([0,0,back-1]) linear_extrude(seat-back+1.01) intersection() {
    rrect(board, r_board);
    square([60, cable_h], center=true);
  }
  each_hole() {
    translate([0,0,back-1]) cylinder(d=2.4, h=seat-back+2);
    translate([0,0,back-1]) cylinder(d=4.2, h=1+seat-back-grip);
  }
}
// Stand-in for the screen, for fit checks. grow makes the board and glass that much larger on every
// side and in front: the fit_* checks use it to prove the screen_fit and front_gap clearances are there.
module screen_mock(seat, grow=0) {
  each_hole() translate([0,0,seat]) cylinder(d=stud[0], h=stud[1]+0.01);
  rslab(board+[2,2]*grow, r_board+grow, seat+stud[1], seat+stud[1]+board_t);
  rslab(panel+[2,2]*grow, r_panel+grow, seat+stack_h-0.24, seat+stack_h+glass_t+grow);   // with its tape
  translate([conn[0].x, conn[0].y, seat-conn_d]) cube([conn[1].x-conn[0].x, conn[1].y-conn[0].y, conn_d+stud[1]]);
  translate([conn[0].x-4, conn[0].y+0.6, seat-conn_d+0.2]) cube([4, conn[1].y-conn[0].y-1.2, 3]);   // cable plug, a guess
}

/* ---- XIAO, component side down ---- */
xiao     = [17.8, 21, 1.25];  // from Seeed's 3D model
reset_x  = 5.7;
reset_in = 1.9;         // button centre from the USB edge
