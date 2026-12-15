// Retro CRT monitor housing for the XIAO nRF52840 + Waveshare 1.69" LCD Module (24382, no touch).
// Glued on: "knobs", "badge" and a piece of 1.75 mm filament as the power light.
// Printed parts: a front, "shell" (XIAO), and one of "stand", "keyboard_stand", "small_keyboard_stand". All screws: M2x6 button head.
// Fronts: "bezel", or "centered_bezel" with "centered_frame" (lit area centred, black border hidden).
// part: assembly | section | bezel | shell | stand | display | xiao | clash_* (clash_* should be empty)
include <hardware.scad>
part = "assembly";
explode = 0;
$fn = 64;

/* ---- Look ---- */
tilt  = 72;             // screen angle from the desk
outer = [53, 50];  r_out = 5;
v0    = 2.5;            // screen sits this far above the bezel centre, leaving a chin
surround = 2.4;         // bezel: sloped edge around the glass
r_frame = 9.3;          // outline of the drop-in frame, 45.8 x 37.8
hump  = [38, 38];       // rear box, width and height
back  = 30;
stand_h = 7;
foot_s = [52, 50];  foot_y = 5;   // wide foot: the monitor is light, so a cable can tip it
pad = [8.4, 0.6];                  // recess for 8 mm stick-on rubber feet

/* ---- Glued-on parts ---- */
knobs = [[19,-20.4,4.6], [12.5,-20.4,3.6]];          // x, y, diameter
knob_in = 1;                                         // how deep they sit, so there is no peg to snap
badge = [14,3.4];  badge_at = [-15,-20.4];  badge_in = 0.8;
light_at = [5.5,-20.4];

/* ---- Fit ---- */
wall = 2.2;  floor_w = 2.4;  fit = 0.2;   // gap per side between an inserted part and its cutout
plug_d = 5;  seat = 1;  neck = 6;  screw_w = -2.8;

plug = [outer.x - 2*(wall+fit), outer.y - 2*(wall+fit)];  r_plug = r_out - wall - fit;
ledge = seat + stack_h;  front = ledge + glass_t;                     // panel underside, panel front
top = front + 2.4;  top_c = front + 3.6;                               // front face: bezel, centered_bezel
frame_z = front + front_gap;                         // underside of the frame, just clear of the glass
z0 = stand_h;                                        // underside of the monitor
zc = z0 + outer.y/2*sin(tilt) + neck*cos(tilt);      // seam centre
zt = zc + outer.y/2*sin(tilt) - neck*cos(tilt);      // flat top
knee1 = 14.5;  knee2 = 23;                           // cabinet end, hump start
usb_z = z0 + floor_w + 3.4;
pcb_z = usb_z + 1.6;  pcb_y = back - wall - 0.2;
bezel_screw_x = 19;  stand_screw = [6, 3.8];

module rr(s, r) offset(r) square([s.x-2*r, s.y-2*r], center=true);
module slab(s, r, a, b) translate([0,0,a]) linear_extrude(b-a) rr(s, r);
module face(e=0) translate([0,0,zc]) rotate([tilt,0,0]) translate([0,0,e]) children();
module screen(centered=false) translate([centered ? -lit_x : 0, v0, 0]) children();

module centered_bezel() bezel(true);
module bezel(centered=false) { top = centered ? top_c : top; difference() {
  union() {
    slab(plug, r_plug, -plug_d, 0.01);
    hull() {   // shadow gap flare, body, softened front edge
      slab([outer.x-2.4, outer.y-2.4], r_out-1.2, 0, 0.01);
      slab(outer, r_out, 1.2, top-1);
      slab([outer.x-2, outer.y-2], r_out-1, top-0.01, top);
    }
    translate([0,plug.y/2,-2]) rotate([0,90,0]) cylinder(r=0.45, h=12, center=true, $fn=24);
  }
  screen(centered) screen_cut(seat, top, -plug_d);
  if (centered) {
    translate([0,v0,0]) screen_slab(r_frame, frame_z, top+1);           // pocket for the frame
    // thumbnail slot for lifting the frame out
    translate([0,v0-9.598-r_frame,frame_z]) linear_extrude(10) rr([11,3.4],1.2);
    // dot on the back: the screen's cable connector goes on this side
    translate([-19,-17,-plug_d-0.01]) cylinder(d=3, h=0.6);
  } else screen() hull() {
    translate([0,0,front+front_gap]) linear_extrude(0.1) window_outline();
    translate([0,0,top]) linear_extrude(0.1) window_outline(surround);
  }
  // recesses for the glued-on parts (see details())
  translate([badge_at.x,badge_at.y,top-badge_in]) linear_extrude(2) rr(badge,0.6);
  translate([light_at.x,light_at.y,top-3]) cylinder(d=2.1, h=5);        // a piece of 1.75 mm filament
  for (k=knobs) translate([k.x,k.y,top-knob_in]) cylinder(d=k.z+2*fit, h=3);
  for (s=[-1,1]) translate([s*bezel_screw_x,-plug.y/2-1,screw_w]) rotate([-90,0,0]) cylinder(d=1.7, h=7);
}}

module knob(d) difference() {
  union() {
    cylinder(d1=d-0.4, d2=d, h=0.2);                  // no elephant foot
    translate([0,0,0.2]) cylinder(d=d, h=knob_in-0.2);
    translate([0,0,knob_in]) cylinder(d1=d, d2=d-0.6, h=1.6);
  }
  translate([-0.35,0,knob_in+0.9]) cube([0.7,5,2]);   // pointer
}
module badge_plate() linear_extrude(badge_in+0.2) rr([badge.x-2*fit,badge.y-2*fit],0.5);
// the glued-on parts in place; z = 0 is the bezel's front face
module details() {
  for (k=knobs) translate([k.x,k.y,-knob_in]) knob(k.z);
  translate([badge_at.x,badge_at.y,-badge_in]) badge_plate();
  translate([light_at.x,light_at.y,-3]) cylinder(d=1.75, h=3.2);
}

// Drop-in frame for centered_bezel. The window is 0.3 mm inside the lit area on every side.
module centered_frame(ribs=true) translate([0,v0,0]) {
  difference() {
    screen_slab(r_frame-fit, frame_z, top_c);
    hull() {
      slab([lit.x-0.6, lit.y-0.6], 5, frame_z+0.7, frame_z+0.8);
      screen_slab(r_frame-1.1, top_c, top_c+0.1);
    }
    slab([lit.x-0.6, lit.y-0.6], 5, frame_z-1, frame_z+1);
    // undercut lip above the thumbnail slot, 45 degrees so it prints without support
    translate([-5.5,-9.598-r_frame,0]) hull() {
      translate([0,-1,frame_z-1]) cube([11, 2.3, top_c-frame_z-1.4]);
      translate([0,-1,frame_z-1]) cube([11, 1.1, top_c-frame_z-0.2]);
    }
  }
  // small ribs that hold it by friction
  if (ribs) for (x=[-1,1], y=[-1,1]) translate([x*8, y*(9.598+r_frame-0.25), frame_z+0.4]) cylinder(r=0.35, h=top_c-frame_z-1, $fn=16);
}

// upright cross-section at depth y, standing on the monitor's underside
module sec(y, w, h, r, in=0, fl=0) translate([0,y,z0+fl+(h-in-fl)/2]) rotate([90,0,0])
  linear_extrude(0.01) rr([w-2*in, h-in-fl], r-in*0.6);
module cabinet() {
  hull() { face() slab(outer, r_out, -neck, 0); sec(knee1, outer.x, zt-z0, r_out); }
  hull() { sec(knee1, outer.x, zt-z0, r_out); sec(knee2, hump.x, hump.y, r_out); }
  hull() { sec(knee2, hump.x, hump.y, r_out); sec(back, hump.x, hump.y, r_out); }
}
module cavity() {
  k1 = knee1-0.9; k2 = knee2-0.9;
  hull() { face() slab([plug.x+2*fit, plug.y+2*fit], r_plug+fit, -neck, 0.1); sec(k1, outer.x, zt-z0, r_out, wall, floor_w); }
  hull() { sec(k1, outer.x, zt-z0, r_out, wall, floor_w); sec(k2, hump.x, hump.y, r_out, wall, floor_w); }
  hull() { sec(k2, hump.x, hump.y, r_out, wall, floor_w); sec(back-wall, hump.x, hump.y, r_out, wall, floor_w); }
}
// rails run from the back wall so they print without support
module rails() {
  px = xiao.x/2; y0 = pcb_y - xiao.y; b = z0+1;
  for (s=[-1,1]) scale([s,1,1]) {
    translate([px-0.6,y0-1.4,b]) cube([2.4, back-1-y0+1.4, pcb_z-b]);              // ledge
    translate([px+0.2,y0-1.4,b]) cube([1.6, back-1-y0+1.4, pcb_z+xiao.z+1.5-b]);   // side
    translate([px-0.5,pcb_y-2,pcb_z+xiao.z+0.3]) cube([1.5, back-1-pcb_y+2, 1.2]); // rear lip
    translate([px-0.8,y0-1.4,b]) cube([1.8, 1.2, pcb_z+xiao.z-b]);                 // front stop
    translate([px+0.2,y0+0.2,pcb_z+xiao.z+0.75]) rotate([-90,0,0]) cylinder(r=0.55, h=2.2, $fn=16); // snap
  }
}
module stand_boss() for (s=[-1,1]) hull() {
  translate([s*stand_screw.x, stand_screw.y, z0+1]) cylinder(d=5, h=4.2);
  translate([s*stand_screw.x, stand_screw.y+4, z0+1]) cylinder(d=5, h=1);
}
module shell() difference() {
  union() {
    difference() { cabinet(); cavity(); }
    intersection() { cabinet(); union() { rails(); stand_boss(); } }
  }
  translate([0,back,usb_z]) rotate([90,0,0]) {
    translate([0,0,-3]) linear_extrude(9) rr([9.6,3.8],1.8);
    translate([0,0,-3]) linear_extrude(4.1) rr([12.8,7.4],2.5);
  }
  translate([reset_x, pcb_y-reset_in, z0-1]) linear_extrude(floor_w+2) hull()
    for (d=[-0.9,0.9]) translate([0,d]) circle(d=2.2);
  // vents: top and both sides of the hump
  for (x=[-12:4:12]) hull() for (y=[18.5,27]) translate([x,y,z0+28]) cylinder(d=1.6, h=40, $fn=24);
  for (z=[16:4:28]) hull() for (y=[18.5,27]) translate([0,y,z0+z]) rotate([0,90,0]) cylinder(d=1.6, h=80, center=true, $fn=24);
  for (s=[-1,1]) {
    translate([s*stand_screw.x, stand_screw.y, z0-1]) cylinder(d=1.7, h=5.6);
    face() translate([s*bezel_screw_x,-outer.y/2-3,screw_w]) rotate([-90,0,0]) {
      cylinder(d=2.4, h=6); cylinder(d=4.4, h=3.7); }
  }
  face() translate([0,outer.y/2-wall-0.15,-2]) rotate([0,90,0]) cylinder(r=0.65, h=13, center=true, $fn=24);
}
module stand(fs=foot_s, fy=foot_y) difference() {
  union() {
    translate([0,fy,0]) hull() { slab(fs,7,0,2); slab([fs.x-2,fs.y-2],6,2,2.8); }
    children();
    hull() { translate([0,5,0]) slab([27,24],6,2.7,2.8); translate([0,5,0]) slab([22,16],5,stand_h-0.5,stand_h); }
  }
  for (s=[-1,1]) translate([s*stand_screw.x, stand_screw.y, -1]) { cylinder(d=2.4, h=20); cylinder(d=4.4, h=stand_h-2+1); }
  for (x=[-1,1], y=[-1,1]) translate([x*(fs.x/2-6.5), fy+y*(fs.y/2-6.5), -1]) cylinder(d=pad[0], h=1+pad[1]);
  // reaches the reset pinhole above
  translate([reset_x, pcb_y-reset_in, -1]) linear_extrude(9) hull() for (d=[-0.9,0.9]) translate([0,d]) circle(d=3);
}

// Optional stands with a decorative keyboard in front
kb_slope = 0.13;  kb_h = 5.2;                               // deck slope, mid height
module keyboard_stand()       keyboard(kb_d=28, key=4.2, rows=5, cols=11, space=5, side=1.5);
module small_keyboard_stand() keyboard(kb_d=20, key=3.4, rows=4, cols=13, space=5, side=2);
// bottom row: two keys of "side" units, the space bar, two more
module keyboard(kb_d, key, rows, cols, space, side) {
  front = foot_y - foot_s.y/2;                              // where the plain foot ends
  stand([foot_s.x, foot_s.y+kb_d-1], foot_y-(kb_d-1)/2) translate([0,front-kb_d/2+1,0]) {
    difference() {
      hull() {
        slab([foot_s.x, kb_d],4,0,1);   // tighter corners than the foot, so the key well keeps a rim
        sloped() { slab([foot_s.x, kb_d],4,kb_h-1.2,kb_h-1); slab([foot_s.x-2, kb_d-2],3,kb_h-0.1,kb_h); }
      }
      sloped() slab([cols*key+1, rows*key+1],1,kb_h-0.5,kb_h+5);  // key well
    }
    sloped() for (row=[0:rows-1]) translate([0,(row-(rows-1)/2)*key,kb_h-0.6]) {
      if (row==0) {
        keycap(space*key, key);
        for (s=[-1,1], i=[0,1]) translate([s*(space/2+side*(i+0.5))*key,0,0]) keycap(side*key, key);
      } else {
        // odd rows start and end with a 1.5-wide key, so every row is flush
        n = row%2 ? cols-3 : cols;
        for (i=[0:n-1]) translate([(i-(n-1)/2)*key,0,0]) keycap(key, key);
        if (row%2) for (s=[-1,1]) translate([s*(n/2+0.75)*key,0,0]) keycap(1.5*key, key);
      }
    }
  }
}
module sloped() multmatrix([[1,0,0,0],[0,1,0,0],[0,kb_slope,1,0]]) children();
module keycap(w, d) slab([w-0.7,d-0.7],0.4,0,0.8);

module display(centered=false, grow=0) screen(centered) screen_mock(seat, grow);
module xiao_board() {
  translate([-xiao.x/2, pcb_y-xiao.y, pcb_z]) cube(xiao);
  translate([0,pcb_y+1.3,usb_z]) rotate([90,0,0]) linear_extrude(7.3) rr([9,3.2],1.5);
  translate([-5.5,pcb_y-19,pcb_z-1.8]) cube([11,10.5,1.81]);
}

if (part=="bezel") bezel();
if (part=="knobs") for (i=[0:2]) { translate([i*8,0,0]) knob(knobs[0].z); translate([i*8,8,0]) knob(knobs[1].z); }   // three of each, two are spares
if (part=="badge") badge_plate();
if (part=="details") details();
if (part=="clash_details_bezel") intersection() { translate([0,0,top+0.02]) details(); bezel(); }
if (part=="clash_details_centered_bezel") intersection() { translate([0,0,top_c+0.02]) details(); centered_bezel(); }
if (part=="centered_bezel") centered_bezel();
if (part=="centered_frame") translate([0,0,-frame_z]) centered_frame();
if (part=="centered_frame_placed") centered_frame();
if (part=="clash_centered_frame_bezel") intersection() { translate([0,0,0.02]) centered_frame(ribs=false); centered_bezel(); }
if (part=="clash_centered_frame_display") intersection() { centered_frame(); display(true); }
if (part=="clash_centered_display_bezel") intersection() { translate([0,0,0.02]) display(true); centered_bezel(); }
if (part=="clash_centered_bezel_shell") intersection() { face(0.02) centered_bezel(); shell(); }
if (part=="clash_centered_bezel_keyboard") intersection() { keyboard_stand(); face() centered_bezel(); }
if (part=="shell") translate([0,0,back]) rotate([-90,0,0]) shell();   // lying on its back, as printed
if (part=="shell_upright") shell();
if (part=="stand") stand();
if (part=="keyboard_stand") keyboard_stand();
if (part=="small_keyboard_stand") small_keyboard_stand();
if (part=="display") display();
if (part=="xiao") xiao_board();
// lifted 0.02 mm so resting contact does not count
if (part=="clash_bezel_shell") intersection() { face(0.02) bezel(); shell(); }
if (part=="clash_display_bezel") intersection() { translate([0,0,0.02]) display(); bezel(); }
// the screen 0.25 mm larger all round still fits: the 0.3 mm clearance is really there (screen_fit, front_gap)
if (part=="clash_fit_display_bezel") intersection() { translate([0,0,0.02]) display(grow=0.25); bezel(); }
if (part=="clash_fit_centered_display_bezel") intersection() { translate([0,0,0.02]) display(true, grow=0.25); centered_bezel(); }
if (part=="clash_xiao_shell") intersection() { translate([0,0,0.02]) xiao_board(); shell(); }
if (part=="clash_xiao_screen") intersection() { xiao_board(); face() union() { bezel(); display(); } }
if (part=="clash_stand_shell") intersection() { translate([0,0,-0.02]) stand(); shell(); }
if (part=="clash_keyboard_shell") intersection() { translate([0,0,-0.02]) keyboard_stand(); shell(); }
if (part=="clash_keyboard_bezel") intersection() { keyboard_stand(); face() bezel(); }
if (part=="clash_small_keyboard_shell") intersection() { translate([0,0,-0.02]) small_keyboard_stand(); shell(); }
if (part=="clash_small_keyboard_bezel") intersection() { small_keyboard_stand(); face() bezel(); }
if (part=="clash_stand_bezel") intersection() { stand(); face() bezel(); }
module all() { shell(); stand(); face(explode) bezel(); }
if (part=="section") difference() { all(); translate([0.01,-60,-5]) cube(120); }
if (part=="assembly") { color("#d8cfb4") all(); color("#181926") face(2*explode) display(); color("SeaGreen") xiao_board(); }
