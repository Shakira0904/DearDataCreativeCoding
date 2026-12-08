LipRetouch[] retouches;
PImage cleanArtwork;
int selectedDay = -1;
void setup() {
  size(800, 800);
  smooth(4);
  pixelDensity(2);
  // Load my Excel data
  Table data = loadTable("Dear Data Collection.csv", "header");

  println("Observations: " + data.getRowCount());
  // Create objects for all my observations
  retouches = new LipRetouch[data.getRowCount()];

  String lastDate = "";

  for (int i = 0; i < data.getRowCount(); i++) {

    TableRow row = data.getRow(i);

    String date = row.getString("DATE");

    // Use the previous date if the cell is empty
    if (date != null && !date.trim().equals("")) {
      lastDate = date;
    }

    // Create a LipRetouch object
    retouches[i] = new LipRetouch(
      lastDate,
      row.getString("TIME"),
      row.getString("LIP PRODUCT"),
      row.getString("REASON"),
      row.getString("LOCATION")
    );
  }

  println("Objects created: " + retouches.length);

  // Background colour
  background(225, 205, 185);
  drawGradient();

stroke(85, 55, 40, 75);
strokeWeight(0.7);
noFill();

// Draw the boundaries between the 3 time periods
float noonRadius = 165;
float eveningRadius = 235;

noFill();
stroke(85, 55, 40, 85);
strokeWeight(0.8);

// Morning and afternoon boundary
circle(400, 400, noonRadius * 2);

// Afternoon and evening boundary
circle(400, 400, eveningRadius * 2);

// Draw 32 sections
for (int day = 0; day < 32; day++) {

  float angle = -HALF_PI + (TWO_PI * day / 32);

   float x = 400 + cos(angle) * 300;
float y = 400 + sin(angle) * 300;

float innerX = 400 + cos(angle) * 50;
float innerY = 400 + sin(angle) * 50;

line(innerX, innerY, x, y);
  }
// Draw 32 small dots to represent the dates
noStroke();
fill(95, 55, 45);

for (int day = 0; day < 32; day++) {

  float angle = -HALF_PI + TWO_PI * (day + 0.5) / 32;

  float x = 400 + cos(angle) * 315;
  float y = 400 + sin(angle) * 315;

  circle(x, y, 6);
}
  // Display my 101 observations
int currentDay = 0;

for (int i = 0; i < retouches.length; i++) {

  // Move to the next section when the date changes
  if (i > 0 &&
      !retouches[i].date.equals(retouches[i-1].date)) {
    currentDay++;
  }

  // Read the observation time
  String[] parts = split(retouches[i].time, ':');
  int hour = int(parts[0]);
  int minute = int(parts[1]);

 // Convert the time into hours
float time = hour + minute / 60.0;

// Earlier times are closer to the centre
// Later times are closer to the outside
float radius;

if (time < 12) {
  radius = map(time, 5, 12, 62, 153);
}
else if (time < 18) {
  radius = map(time, 12, 18, 177, 223);
}
else {
  radius = map(time, 18, 24, 247, 285);
}

  // Find the correct day section
// Count how many observations belong to this day

// Spread observations evenly within their day section
// Work out which time zone this observation belongs to
int myZone = time < 12 ? 0 : (time < 18 ? 1 : 2);

int sameZoneTotal = 0;
int sameZoneBefore = 0;

// Count observations on the same date and in the same time zone
for (int j = 0; j < retouches.length; j++) {

  if (retouches[j].date.equals(retouches[i].date)) {

    String[] t = split(retouches[j].time, ':');
    float otherTime = int(t[0]) + int(t[1]) / 60.0;

    int otherZone = otherTime < 12 ? 0 : (otherTime < 18 ? 1 : 2);

    if (otherZone == myZone) {
      sameZoneTotal++;

      if (j < i) {
        sameZoneBefore++;
      }
    }
  }
}

// Spread observations within their own time zone
float position = (sameZoneBefore + 1.0) / (sameZoneTotal + 1.0);

float angle = -HALF_PI + TWO_PI * (currentDay + position) / 32;

  float x = 400 + cos(angle) * radius;
  float y = 400 + sin(angle) * radius;

  // Choose a colour based on the reason
String reason = retouches[i].reason.toLowerCase().trim();

noStroke();

if (reason.contains("initial")) {
  fill(65, 38, 35);       // Deep chocolate brown
}
else if (reason.contains("dry")) {
  fill(180, 60, 95);      // Raspberry pink
}
else if (reason.contains("eat")) {
  fill(180, 100, 30);     // Warm amber caramel
}
else if (reason.contains("retouch")) {
  fill(105, 55, 145);     // Muted purple
}
else {
  fill(80, 45, 40);
}
// Check which lip products I used
String product = retouches[i].product.toLowerCase().replace(" ", "");
if (!product.contains("liner") &&
    !product.contains("lipstick") &&
    !product.contains("cream") &&
    !product.contains("balm") &&
    !product.contains("gloss")) {

  println("Check observation " + (i + 1) +
          ": " + retouches[i].product);
}
// Spread brushstrokes sideways around the circle
// Direction sideways around the circle
float sideX = -sin(angle);
float sideY = cos(angle);

// Work out the available space inside this date section
float leftRoom = radius * (TWO_PI / 32) * position;
float rightRoom = radius * (TWO_PI / 32) * (1 - position);

// Limit movement so brushstrokes stay inside their section
float linerShift = constrain(leftRoom - 4, 0, 7);
float lipstickShift = constrain(rightRoom - 4, 0, 7);

// Shorter strokes in the crowded morning section
float strokeLength = time < 12 ? 10 : 12;

// Lip liner
// Lip liner - small filled rectangle
if (product.contains("liner")) {

  float linerX = x - linerShift * sideX;
  float linerY = y - linerShift * sideY;

  pushMatrix();

  translate(linerX, linerY);
  rotate(angle);

  noStroke();
rect(-4, -2, 8, 4);

  popMatrix();
}

// Lipstick - thicker brushstroke
if (product.contains("lipstick")) {
  drawSwatch(x + lipstickShift * sideX,
             y + lipstickShift * sideY,
             strokeLength, 6, 0);
}
// Lip cream - two parallel strokes with extra space
if (product.contains("cream")) {

  float creamX = x - cos(angle) * 6;
  float creamY = y - sin(angle) * 6;

  drawSwatch(creamX - 2 * sideX, creamY - 2 * sideY,
             strokeLength, 2.2, 0);

  drawSwatch(creamX + 2 * sideX, creamY + 2 * sideY,
             strokeLength, 2.2, 0);
}
// Lip balm - small oval, slightly towards the centre
if (product.contains("balm")) {
  ellipse(x - cos(angle) * 10,
          y - sin(angle) * 10, 6, 4);
}

// Lip gloss - small sparkle
if (product.contains("gloss")) {

  float glossX = x + cos(angle) * 10;
  float glossY = y + sin(angle) * 10;

  beginShape();

  vertex(glossX, glossY - 4);
  vertex(glossX + 1, glossY - 1);
  vertex(glossX + 4, glossY);
  vertex(glossX + 1, glossY + 1);
  vertex(glossX, glossY + 4);
  vertex(glossX - 1, glossY + 1);
  vertex(glossX - 4, glossY);
  vertex(glossX - 1, glossY - 1);

  endShape(CLOSE);
}
// Location markers
String location = retouches[i].location.toLowerCase().trim();
// Position location symbols along the circle
float markerRadius = radius + 12;

// Keep the symbol within its time zone
if (time < 12) {
  markerRadius = constrain(markerRadius, 58, 158);
}
else if (time < 18) {
  markerRadius = constrain(markerRadius, 170, 230);
}
else {
  markerRadius = constrain(markerRadius, 242, 292);
}

float markerX = 400 + cos(angle) * markerRadius;
float markerY = 400 + sin(angle) * markerRadius;
stroke(85, 55, 40);
strokeWeight(1);
noFill();

if (location.contains("home")) {
  circle(markerX, markerY, 4);
}
else if (location.contains("university") ||
         location.contains("univeristy")) {
  rect(markerX - 2, markerY - 2, 4, 4);
}
else if (location.contains("work")) {
  triangle(markerX, markerY - 3,
         markerX - 3, markerY + 2,
         markerX + 3, markerY + 2);
}
  else {
    quad(markerX, markerY - 3,
         markerX + 3, markerY,
         markerX, markerY + 3,
         markerX - 3, markerY);
  }

} // End of observations loop

cleanArtwork = get(0, 0, pixelWidth, pixelHeight);
println("Artwork size: " + cleanArtwork.width + " x " + cleanArtwork.height);

} // End of setup()

// Method
float calculateDiameter(int number) {
  return number * 150;
}

// Create a light-to-dark circular gradient
void drawGradient() {

  noStroke();

  // Evening - soft muted rose
  fill(222, 193, 191);
  circle(400, 400, 600);

  // Afternoon - soft dusty blush
  fill(231, 207, 202);
  circle(400, 400, 470);

  // Morning - pale nude
  fill(241, 220, 211);
  circle(400, 400, 330);

  // Empty centre
  fill(246, 230, 220);
  circle(400, 400, 100);
}
// Draw a makeup-inspired brushstroke
void drawSwatch(float x, float y,
                float length, float thickness,
                float tilt) {

  pushMatrix();

  translate(x, y);

  // Rotate towards the centre of the circle
  float angle = atan2(y - 400, x - 400);
  rotate(angle);

  noStroke();

  beginShape();

  // Thin end points towards the centre
  vertex(-length / 2, 0);

  // Gradually becomes wider
  bezierVertex(
    -length / 6, -thickness / 2,
    length / 3, -thickness,
    length / 2, -thickness / 3
  );

  // Rounded outer end
  bezierVertex(
    length / 2, thickness / 2,
    length / 4, thickness,
    -length / 2, 0
  );

  endShape(CLOSE);

  popMatrix();
}
