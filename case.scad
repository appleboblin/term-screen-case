// Desk housing for the XIAO nRF52840 + Waveshare 1.69" LCD Module (24382, no touch).
// Two printed parts: "tray" (holds the screen) and "base" (holds the XIAO).
// part: assembly | tray | base | display | xiao | clash_*   (clash_* should be empty)
part = "assembly";
explode = 0;
$fn = 64;

/* ---- Look ---- */
tilt   = 45;            // screen angle from the desk
outer  = [45, 37];      // face size
r_out  = 10;
wall   = 2;

include <hardware.scad>
rim      = 1.0;
usb_z    = 5.6;         // USB centre above desk

/* ---- Fit ---- */
fit    = 0.15;          // per side, tray plug in base
plug_d = 5;
screw_w = -2.8;         // tray screw, distance behind the seam
floor_t = 1;            // tray floor above the seam (plug adds plug_d)

neck = 6;  back = 25;
zc = 1 + outer.y/2*sin(tilt) + neck*cos(tilt);   // seam centre height
plug = [outer.x - 2*(wall+fit), outer.y - 2*(wall+fit)];
r_plug = r_out - wall - fit;
seat = floor_t;  ledge = seat + stack_h;  top = ledge + glass_t + rim;   // tray face rim above the glass
pcb_z = usb_z + 1.6;  pcb_y = back - wall - 0.2;  // underside, USB edge

module rr(s, r) offset(r) square([s.x-2*r, s.y-2*r], center=true);
module slab(s, r, z0, z1) translate([0,0,z0]) linear_extrude(z1-z0) rr(s, r);
module face(e=0) translate([0,0,zc]) rotate([tilt,0,0]) translate([0,0,e]) children();
module foot(y0, y1, z0, z1, in=0)
  translate([0,(y0+y1)/2,0]) slab([outer.x-2*in, y1-y0-2*in], 7-in, z0, z1);

module tray() difference() {
  union() {
    slab(plug, r_plug, -plug_d, 0.01);
    // small shoulder, then a 45 degree flare: the shadow gap, printable without support
    hull() {
      slab([outer.x-2.4, outer.y-2.4], r_out-1.2, 0, 0.01);
      slab(outer, r_out, 1.2, top-0.8);
      slab([outer.x-1.6, outer.y-1.6], r_out-0.8, top-0.01, top);
    }
    // locating nub, lower edge
    translate([0,-plug.y/2,-2]) rotate([0,90,0]) cylinder(r=0.45, h=12, center=true, $fn=24);
  }
  screen_cut(seat, top+1, -plug_d);
  translate([0,plug.y/2+1,screw_w]) rotate([90,0,0]) cylinder(d=1.7, h=6.5); // M2x6 button head
}

module base_outer() intersection() {
  hull() {
    face() slab(outer, r_out, -neck, 0);
    foot(-9, back, 0, 1);
    foot(5, back, 0, 10);
  }
  union() { face() translate([-50,-60,-100]) cube([100,120,100]); }
}
module base() difference() {
  union() {
    difference() {
      base_outer();
      hull() {
        face() slab([plug.x+2*fit, plug.y+2*fit], r_plug+fit, -neck, 0.1);
        foot(-5, back, 2, 3, wall);
        foot(5, back, 2, 9.5, wall);
      }
    }
    intersection() { base_outer(); cradle(); }
  }
  // USB-C opening and recess for the plug body
  translate([0,back,usb_z]) rotate([90,0,0]) {
    translate([0,0,-3]) linear_extrude(9) rr([9.6,3.8],1.8);
    translate([0,0,-3]) linear_extrude(3.9) rr([12.8,7.6],2.5);
  }
  // reset pinhole, underneath
  translate([reset_x, pcb_y-reset_in, -1]) linear_extrude(4) hull()
    for (d=[-0.9,0.9]) translate([0,d]) circle(d=2.2);
  // tray screw and nub groove
  face() translate([0,outer.y/2+2,screw_w]) rotate([90,0,0]) { cylinder(d=2.3, h=6); cylinder(d=4.4, h=2.6); }
  face() translate([0,-plug.y/2,-2]) rotate([0,90,0]) cylinder(r=0.65, h=13, center=true, $fn=24);
}
module cradle() {
  px = xiao.x/2; y0 = pcb_y - xiao.y;
  for (s=[-1,1]) scale([s,1,1]) for (y=[y0+0.5, pcb_y-5.5]) translate([0,y,1]) {
    translate([px-0.9,0,0]) cube([0.9+0.2+1.6, 5, pcb_z-1]);       // ledge
    translate([px+0.2,0,0]) cube([1.6, 5, pcb_z+xiao.z+1.4-1]);    // post
    translate([px+0.2,0.5,pcb_z+xiao.z+0.75-1]) rotate([-90,0,0]) cylinder(r=0.55, h=4, $fn=16); // snap
  }
  translate([-5, y0-0.2-1.6, 1]) cube([10, 1.6, pcb_z+xiao.z-1]);  // front stop
}

module display(grow=0) screen_mock(seat, grow);
module xiao_board() {
  translate([-xiao.x/2, pcb_y-xiao.y, pcb_z]) cube(xiao);
  translate([0,pcb_y+1.3,usb_z]) rotate([90,0,0]) linear_extrude(7.3) rr([9,3.2],1.5);
  translate([-5.5,pcb_y-19,pcb_z-1.8]) cube([11,10.5,1.81]);
}

if (part=="tray") tray();
if (part=="base") base();
if (part=="display") display();
if (part=="xiao") xiao_board();
// lifted 0.02 mm so resting contact does not count
if (part=="clash_tray_base") intersection() { face(0.02) tray(); base(); }
if (part=="clash_display_tray") intersection() { translate([0,0,0.02]) display(); tray(); }
if (part=="clash_fit_display_tray") intersection() { translate([0,0,0.02]) display(grow=0.25); tray(); }
if (part=="clash_xiao_base") intersection() { translate([0,0,0.02]) xiao_board(); base(); }
if (part=="clash_xiao_screen") intersection() { xiao_board(); face() union() { tray(); display(); } }
if (part=="section") difference() { union() { color("SlateGray") base(); color("Tan") face() tray(); color("Black") face() display(); color("Green") xiao_board(); } translate([0.01,-60,-5]) cube(120); }
if (part=="assembly") {
  color("SlateGray") base();
  color("Tan") face(explode) tray();
  color("#181926") face(2*explode) display();
  color("SeaGreen") translate([0,0,explode/2]) xiao_board();
}
