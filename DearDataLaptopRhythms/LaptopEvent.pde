/**
 * LaptopEvent.pde
 * Custom class storing one real laptop observation from data/laptop_rhythms.csv.
 */

class LaptopEvent {
  int id, dayIndex, hour, minute, minutes, group;
  String date, weekday, category, family;
  float gapMinutes, x, y, angle;
  color col;

  LaptopEvent(TableRow row) {
    id         = row.getInt("id");
    date       = row.getString("date");
    dayIndex   = row.getInt("day_index");
    weekday    = row.getString("weekday");
    hour       = row.getInt("hour");
    minute     = row.getInt("minute");
    minutes    = row.getInt("minutes_from_midnight");
    category   = row.getString("category");
    family     = row.getString("family");
    gapMinutes = row.getFloat("gap_minutes");

    // Assign one of 4 simple visual groups and colours
    if (category.equals("lid_opened") || category.equals("resume") || category.equals("boot")) {
      group = 0;  col = color(20, 145, 130);   // Teal = Wake / Open
    } else if (family.equals("lid_sleep")) {
      group = 1;  col = color(68, 92, 165);    // Indigo = Sleep / Close
    } else if (family.equals("power")) {
      group = 2;  col = color(208, 122, 34);   // Amber = AC / Battery
    } else {
      group = 3;  col = color(152, 74, 148);   // Plum = Energy Mode
    }
  }

  void setRingPos(float cx, float cy, float innerR, float ringGap, int slot) {
    angle = map(minutes, 0, 1440, -HALF_PI, TWO_PI - HALF_PI);
    float lane = (slot % 3 == 0) ? 0 : (slot % 3 == 1 ? -9 : 9);
    float r = innerR + dayIndex * ringGap + lane;
    x = cx + cos(angle) * r;
    y = cy + sin(angle) * r;
  }

  void setGridPos(int i) {
    x = 32 + (i % 13) * 45 + 20.5;
    y = 84 + (i / 13) * 51 + 21;
  }

  boolean isMouseOver() {
    return dist(mouseX, mouseY, x, y) < 8;
  }

  void display(boolean gridMode, boolean hovered) {
    // In Ring mode, draw a short tail showing quiet time since previous event
    if (!gridMode && gapMinutes > 15) {
      float tail = constrain(map(gapMinutes, 15, 240, 4, 15), 4, 15);
      stroke(col, 140);
      strokeWeight(1.2);
      line(x, y, x + cos(angle) * tail, y + sin(angle) * tail);
    }

    if (hovered) {
      noFill();
      stroke(col);
      strokeWeight(1.8);
      ellipse(x, y, 18, 18);
    }

    drawGlyph(x, y, hovered ? 6.5 : 5.0, group, col);

    if (gridMode) {
      fill(95, 88, 78);
      textAlign(CENTER, TOP);
      textSize(8);
      text("#" + id, x, y + 12);
    }
  }
}

// Shared symbol helper used by both LaptopEvent objects and the right-hand Visual Key
void drawGlyph(float gx, float gy, float s, int group, color c) {
  if (group == 0) {           // Teal triangle = Wake / Open
    noStroke(); fill(c);
    triangle(gx, gy - s, gx - s, gy + s * 0.8, gx + s, gy + s * 0.8);
  } else if (group == 1) {    // Indigo circle = Sleep / Close
    noStroke(); fill(c);
    ellipse(gx, gy, s * 1.8, s * 1.8);
  } else if (group == 2) {    // Amber square = AC / Battery
    noStroke(); fill(c);
    rectMode(CENTER);
    rect(gx, gy, s * 1.6, s * 1.6, 2);
    rectMode(CORNER);
  } else {                    // Plum ring = Energy Mode
    noFill(); stroke(c); strokeWeight(2.0);
    ellipse(gx, gy, s * 1.7, s * 1.7);
  }
}
