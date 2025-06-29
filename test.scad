$fa = 1;
$fs = 0.4;

wall_thickness = 1.25;
inner_w = 41.20 - wall_thickness * 2; // 0.2 is tolerance
wall_height = 33.5;

handle_ledge_depth = 40;
handle_thickness = 21;
support_depth = 10;
support_hole_r = 11;
support_h = 50 + support_hole_r;
support_w = 35;
total_len = handle_ledge_depth + support_depth;
r = 2;

// Rounded version - now complete with support
union() {
  // Main body with rounded edges
  minkowski() {
    difference() {
      cube([inner_w - 2 * r, total_len - 2 * r, wall_height - 2 * r], center=true);

      translate([0, (total_len - handle_ledge_depth) / 2 + r, 0]) {
        // cube([handle_thickness, handle_ledge_depth, wall_height], center=true);
        %cube([handle_thickness, handle_ledge_depth, wall_height], center=true);
        #minkowski() {
          cube([handle_thickness, handle_ledge_depth, wall_height], center=true);
          sphere(r);
        }
      }
    }
    sphere(r);
  }

  // Support structure with rounded edges
  translate([0, (support_depth - total_len) / 2, support_h / 2 - wall_height / 2]) {
    minkowski() {
      difference() {
        cube([support_w - 2 * r, support_depth - 2 * r, support_h - 2 * r], center=true);

        translate([0, 0, support_h / 2 - r])
          rotate([90, 0, 0])
            cylinder(h=support_depth + 1, r=support_hole_r, center=true);
      }
      sphere(r);
    }
  }
}

*translate([50, 0, 0]) {
  union() {
    difference() {
      cube([inner_w, total_len, wall_height], center=true);

      translate([0, (total_len - handle_ledge_depth) / 2, 0])
        cube([handle_thickness, handle_ledge_depth + 1, wall_height + 1], center=true);
    }
    translate([0, (support_depth - total_len) / 2, support_h / 2 - wall_height / 2]) {
      difference() {

        #cube([support_w, support_depth, support_h], center=true);

        translate([0, 0, support_h / 2])
          rotate([90, 0, 0])
            cylinder(h=support_depth + 1, r=support_hole_r, center=true);
      }
    }
  }
}

// for test print
// difference() {
//   cube([inner_w, 10, wall_height], center=true);
//   cube([inner_w - 4, depth + 1, wall_height - 4], center=true);
// }

// cylinder(h=height, r=radius);

// rotate([0, 65, 0])
//   translate([30, 0, 0]) cylinder(h=height, r=radius);
