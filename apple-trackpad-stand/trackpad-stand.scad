$fn = 200;
// $fn = 30;

// gap around the trackpad itself
fit_tolerance = 0.3; // for snug fit

trackpad_w = 160 + fit_tolerance;
trackpad_h = 114.7 + fit_tolerance;
trackpad_r = 4 + fit_tolerance;

trackpad_larger_h = 10;
trackpad_lower_h = 4.0;
trackpad_slope_angle = atan2(trackpad_larger_h - trackpad_lower_h, trackpad_h);

ledge = 7; // what is the platform trim size for the trackpad

// depth = 4.9;
h = trackpad_h - 2 * ledge; // inner space size
w = trackpad_w - 2 * ledge; // inner space size
// r = 2;
r = trackpad_r - 3;

angle = 30; // tenting angle

gusset_size = 66; // derive size of the supporting triangles inserts 
thickness = 12; // horizontal offset from the inner space
slab_depth = 12; // depth of the part, e.g. virtically in physical world

upper_w = w + 2 * thickness;
slab_h = h + 2 * thickness;

lower_w = upper_w * cos(angle) + 2;

outer_r = r + thickness;

hole_rad = 6 / 2; //connector hole size
hole_dist = 16; //connector hole size

// IMPORTANT: this is might be computed but I was lazy, hence this needs to be tweaked manually for a given angle
upper_dz = 4; // how much lower the upper part should be relative to just rotation around the right end

module rrect(width, height, r) {
  w = width - 2 * r;
  h = height - 2 * r;
  hull() {
    for (p = [[w, h], [w, -h], [-w, -h], [-w, h]]) {
      // echo(p);
      translate(v=p / 2) circle(r=r);
    }
  }
}

module up(delta) { translate(v=[0, 0, delta]) children(); }
module down(delta) { translate(v=[0, 0, -delta]) children(); }

module left(delta) { translate(v=[-delta, 0, 0]) children(); }
module right(delta) { translate(v=[delta, 0, 0]) children(); }

module front(delta) { translate(v=[0, -delta, 0]) children(); }
module back(delta) { translate(v=[0, delta, 0]) children(); }

module hollow_slab(w, h, depth, inner_wall, r) {
  difference() {
    slab(width=w, height=h, depth=depth, r=r);
    slab(width=w - 2 * inner_wall, height=h - 2 * inner_wall, depth=depth, r=r - inner_wall);
  }
}

module slab(width, height, depth, r) {
  linear_extrude(height=depth, center=true) rrect(width=width, height=height, r=r);
}

// New module for triangular gusset
module triangular_gusset(angle, size, depth) {
  linear_extrude(height=depth, center=true) {
    polygon(points=[[0, 0], [size, 0], [size - size * cos(angle), size * sin(angle)]]);
  }
}

// slab(w=w, h=h, depth=ledge_h, wall=10, r=r);

module structure() {
  upper_part_dz = sin(angle) * upper_w / 2 - upper_dz;

  difference() {
    union() {
      hollow_slab(w=lower_w, h=slab_h, depth=slab_depth, inner_wall=thickness, r=outer_r);

      up(upper_part_dz)
        right((lower_w - cos(angle) * upper_w) / 2 - 0) rotate([0, angle, 0])
            hollow_slab(w=upper_w, h=slab_h, depth=slab_depth, inner_wall=thickness, r=outer_r);

      right(lower_w / 2 - gusset_size) rotate([90, 0, 0])
          triangular_gusset(angle=angle, size=gusset_size, depth=slab_h);
      // cube([gusset_size, slab_h, gusset_size], center=true);
    }

    // outer side trim buffer, e.g distance around the part
    buffer = 20;

    // inner part of the lower part
    slab(width=lower_w - 2 * thickness, height=h, depth=gusset_size, r=r);
    // below the lower part
    down((slab_depth + gusset_size) / 2) slab(width=lower_w + buffer, height=slab_h + buffer, depth=gusset_size, r=1);

    // inner part of the upper part and trackpad itself
    up(upper_part_dz)
      right((lower_w - cos(angle) * upper_w) / 2 - 0) rotate([0, angle, 0]) {
          //trackpad cutout
          up((slab_depth - trackpad_larger_h) / 2 + sin(trackpad_slope_angle) * trackpad_h / 2 + 0.1)
            front(sin(trackpad_slope_angle) * (trackpad_larger_h - trackpad_lower_h) / 2)
              // front((trackpad_h / cos(trackpad_slope_angle) - trackpad_h) / 2)
              rotate([-trackpad_slope_angle, 0, 0])
                trackpad_shape();
          // inner part to clear out intersection artifacts
          slab(width=w, height=h, depth=slab_depth * 2, r=r);
          // everything above the upper slab
          up((slab_depth + gusset_size) / 2) slab(width=upper_w, height=slab_h, depth=gusset_size, r=1);
          // outside side trim around upper slab
          hollow_slab(w=upper_w + 2 * buffer, h=slab_h + 2 * buffer, depth=upper_w * sin(angle), inner_wall=buffer, r=outer_r + buffer);
        }

    // hollow_slab(w=lower_w + 2 * buffer, h=slab_h + 2 * buffer, depth=upper_w * sin(angle), inner_wall=buffer, r=outer_r + buffer);

    // connector holes
    left(lower_w / 2 - thickness / 2) {
      front(hole_dist / 2) cylinder(h=slab_depth, r=hole_rad, center=true);
      back(hole_dist / 2) cylinder(h=slab_depth, r=hole_rad, center=true);
    }

    front(slab_h / 2 - thickness / 2) left(hole_dist / 2) {
        left(hole_dist / 2) cylinder(h=slab_depth, r=hole_rad, center=true);
        right(hole_dist / 2) cylinder(h=slab_depth, r=hole_rad, center=true);
      }

    back(slab_h / 2 - thickness / 2) left(hole_dist / 2) {
        left(hole_dist / 2) cylinder(h=slab_depth, r=hole_rad, center=true);
        right(hole_dist / 2) cylinder(h=slab_depth, r=hole_rad, center=true);
      }
    // end of connector holes
  }
}

module standalone_test_case() {
  outer_w = w + 2 * wall;
  outer_h = h + 2 * wall;
  outer_r = r + wall;

  power_cutout = [8, 2, 10];
  power_cutout_pos = [w / 2 - 11, h / 2, 4]; // to the center of the button

  difference() {
    hollow_slab(w=outer_w, h=outer_h, depth=trackpad_larger_h, inner_wall=wall, r=outer_r);
    up(trackpad_lower_h + (trackpad_larger_h - trackpad_lower_h) / 2) rotate([trackpad_slope_angle, 0, 0])
        cube(size=[outer_w * 2, outer_w * 2, trackpad_larger_h], center=true);
    translate(power_cutout_pos)
      cube(power_cutout, center=true);
  }
}

module trackpad_shape() {
  w = trackpad_w;
  h = trackpad_h;
  r = trackpad_r;

  power_cutout = [8, 2, 10];
  power_cutout_pos = [w / 2 - 11, h / 2, 4]; // to the center of the button

  difference() {
    union() {
      slab(width=w, height=h, depth=trackpad_larger_h, r=r);
      translate(power_cutout_pos)
        cube(power_cutout, center=true);
    }
    up(trackpad_lower_h + (trackpad_larger_h - trackpad_lower_h) / 2) rotate([trackpad_slope_angle, 0, 0])
        cube(size=[w * 2, w * 2, trackpad_larger_h], center=true);
  }
}
// module supporter() {
//   // it should be touching the upper part with slight tension
//   // and go only half way down in the lower part fo ease of pulling it out
//   touch_h = sin(angle) * upper_w - slab_depth / 2 * sin(angle) - upper_dz + 0.5 - slab_depth / 2;

//   affordance = 0.1;

//   rad = hole_rad - affordance;

//   union() {
//     for (pos = [-hole_dist / 2, hole_dist / 2])
//       back(pos)
//         hull() {
//           up(touch_h - rad) {
//             sphere(r=rad);
//           }
//           cylinder(h=1, r=rad, center=false);
//         }

//     connector_w = hole_dist + rad * 2;
//     up((slab_depth + rad) / 2)
//       rotate([0, 0, 90])
//         slab(width=connector_w, height=rad * 2, depth=rad * 2, r=rad);
//   }
// }

// trackpad_shape();
structure();

// left(lower_w / 2 - thickness / 2)
//   supporter();
