/**
 * DearDataLaptopRhythms.pde
 * IN1007 Creative Coding — Dear Data 100 (Part 2)
 * "Machine Rhythms"
 *
 * Controls:
 *   [G]  Toggle between Concentric 24-Hour Rings and Numbered 1–123 Count Grid
 *   [S]  Save PNG screenshot via Processing's save()
 *   Hover over any symbol to inspect that observation in the key panel.
 *
 * Credits & Attribution:
 *   - Inspired by Giorgia Lupi & Stefanie Posavec's "Dear Data" postcards
 *     (http://www.dear-data.com/) and IN1007 SCAMPER materials.
 *   - The dataset contains 123 daytime observations (07:00 to 23:59, 5 to 9 December 2026).
 */

ArrayList<LaptopEvent> events = new ArrayList<LaptopEvent>();
String[] dayNames = { "SAT 05", "SUN 06", "MON 07", "TUE 08", "WED 09" };
String[] groupLabels = { "Wake / Open", "Sleep / Close", "AC / Battery", "Energy Mode" };
boolean gridMode = false;

// Layout constants (fits comfortably in a 960x620 laptop window)
float cx = 325, cy = 316, innerR = 70, ringGap = 43, panelX = 640;

void setup() {
  size(960, 620);
  smooth(4);
  Table table = loadTable("laptop_rhythms.csv", "header");
  for (TableRow row : table.rows()) {
    events.add(new LaptopEvent(row));
  }
  positionAll();
}

void positionAll() {
  int[] lastMin = { -999, -999, -999, -999, -999 };
  int[] slot = { 0, 0, 0, 0, 0 };
  for (int i = 0; i < events.size(); i++) {
    LaptopEvent ev = events.get(i);
    if (gridMode) {
      ev.setGridPos(i);
    } else {
      if (abs(ev.minutes - lastMin[ev.dayIndex]) <= 20) slot[ev.dayIndex]++;
      else { slot[ev.dayIndex] = 0; lastMin[ev.dayIndex] = ev.minutes; }
      ev.setRingPos(cx, cy, innerR, ringGap, slot[ev.dayIndex]);
    }
  }
}

void draw() {
  background(249, 245, 235);
  drawFrame();
  if (gridMode) drawGridCells();
  else drawClockRings();

  LaptopEvent hovered = null;
  for (LaptopEvent ev : events) {
    if (ev.isMouseOver()) hovered = ev;
  }
  for (LaptopEvent ev : events) {
    ev.display(gridMode, ev == hovered);
  }
  drawKeyPanel(hovered);
}

void drawFrame() {
  noStroke();
  fill(242, 236, 223);
  rect(panelX, 14, width - panelX - 14, height - 28, 8);
  noFill();
  stroke(188, 178, 160);
  strokeWeight(1.2);
  rect(12, 12, width - 24, height - 24, 8);
  line(panelX, 18, panelX, height - 18);

  fill(40, 36, 32);
  textAlign(LEFT, TOP);
  textSize(20);
  text("Machine Rhythms", 28, 22);
  fill(114, 106, 96);
  textSize(10.5);
  text(gridMode ? "Count Grid — all " + events.size() + " observations (#1–#" + events.size() + ")"
                : "5 concentric 24h days (Sat 5 inner -> Wed 9 outer)", 28, 47);
}

void drawClockRings() {
  float outerR = innerR + 4 * ringGap + 18;
  for (int h = 0; h < 24; h += 3) {
    float a = map(h, 0, 24, -HALF_PI, TWO_PI - HALF_PI);
    stroke(212, 204, 188);
    strokeWeight(h % 6 == 0 ? 1.0 : 0.6);
    line(cx + cos(a) * (innerR - 14), cy + sin(a) * (innerR - 14),
         cx + cos(a) * (outerR + 2),  cy + sin(a) * (outerR + 2));
    fill(h % 6 == 0 ? 45 : 120);
    textAlign(CENTER, CENTER);
    textSize(10);
    text(nf(h, 2) + ":00", cx + cos(a) * (outerR + 18), cy + sin(a) * (outerR + 18));
  }
  for (int d = 0; d < 5; d++) {
    float r = innerR + d * ringGap;
    noFill();
    stroke(188, 178, 162);
    strokeWeight(1.0);
    ellipse(cx, cy, r * 2, r * 2);
    float la = -HALF_PI + 0.22;
    noStroke();
    fill(249, 245, 235);
    rectMode(CENTER);
    rect(cx + cos(la) * r, cy + sin(la) * r, 40, 12, 3);
    rectMode(CORNER);
    fill(92, 84, 74);
    textAlign(CENTER, CENTER);
    textSize(8.5);
    text(dayNames[d], cx + cos(la) * r, cy + sin(la) * r);
  }
  fill(246, 241, 229);
  stroke(196, 188, 172);
  ellipse(cx, cy, 92, 92);
  fill(40, 36, 32);
  textAlign(CENTER, CENTER);
  textSize(24);
  text(events.size(), cx, cy - 8);
  fill(114, 106, 96);
  textSize(8.5);
  text("OBSERVATIONS", cx, cy + 14);
}

void drawGridCells() {
  for (int i = 0; i < events.size(); i++) {
    float gx = 32 + (i % 13) * 45;
    float gy = 84 + (i / 13) * 51;
    fill(246, 241, 231);
    stroke(214, 206, 190);
    rect(gx, gy, 41, 47, 4);
  }
}

void drawKeyPanel(LaptopEvent hovered) {
  float x = panelX + 20, w = width - panelX - 48, y = 30;
  fill(40, 36, 32);
  textAlign(LEFT, TOP);
  textSize(13);
  text("VISUAL KEY", x, y);
  fill(114, 106, 96);
  textSize(10.5);
  text(events.size() + " daytime events (07:00–23:59)", x, y + 20);
  y += 50;

  for (int g = 0; g < 4; g++) {
    int count = 0;
    color c = color(60);
    for (LaptopEvent ev : events) {
      if (ev.group == g) { count++; c = ev.col; }
    }
    drawGlyph(x + 12, y + 8, 7, g, c);
    fill(40, 36, 32);
    textAlign(LEFT, CENTER);
    textSize(12);
    text(groupLabels[g], x + 32, y + 8);
    fill(114, 106, 96);
    textAlign(RIGHT, CENTER);
    text(count, x + w, y + 8);
    y += 32;
  }

  y += 10;
  stroke(204, 195, 178);
  line(x, y, x + w, y);
  y += 14;
  fill(40, 36, 32);
  textAlign(LEFT, TOP);
  textSize(11);
  text("HOW TO READ", x, y);
  fill(114, 106, 96);
  textSize(10.5);
  text("• Angle = time of day (00:00 top)", x, y + 18);
  text("• Ring = day (Sat 5 -> Wed 9)", x, y + 35);
  text("• Short tail = quiet gap before event", x, y + 52);
  y += 82;

  // Hover inspector card
  fill(249, 245, 235);
  stroke(hovered != null ? hovered.col : color(196, 188, 172));
  strokeWeight(hovered != null ? 1.5 : 1);
  rect(x, y, w, 128, 6);
  if (hovered != null) {
    drawGlyph(x + 22, y + 24, 8, hovered.group, hovered.col);
    fill(40, 36, 32);
    textAlign(LEFT, TOP);
    textSize(12.5);
    text("Item #" + hovered.id + " of " + events.size(), x + 40, y + 14);
    fill(hovered.col);
    textSize(11);
    text(hovered.category.replace("_", " "), x + 40, y + 32);
    fill(114, 106, 96);
    text("When: " + hovered.weekday + " " + hovered.date + " " + nf(hovered.hour, 2) + ":" + nf(hovered.minute, 2), x + 12, y + 66);
    text("Quiet gap: " + nf(hovered.gapMinutes, 0, 1) + " min", x + 12, y + 88);
  } else {
    fill(40, 36, 32);
    textAlign(LEFT, TOP);
    textSize(11.5);
    text("Hover any symbol to inspect", x + 12, y + 18);
    fill(114, 106, 96);
    textSize(10.5);
    text("Press [G] for 1–" + events.size() + " Count Grid", x + 12, y + 48);
    text("Press [S] to save PNG image", x + 12, y + 70);
  }

  fill(92, 84, 74);
  textAlign(LEFT, TOP);
  textSize(10);
  text("[G] Toggle Rings / Grid    [S] Save PNG", x, height - 36);
}

void keyPressed() {
  if (key == 'g' || key == 'G') { gridMode = !gridMode; positionAll(); }
  if (key == 's' || key == 'S') { save("DearDataLaptopRhythms.png"); println("Saved PNG"); }
}
