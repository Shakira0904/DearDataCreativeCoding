PImage magnifiedSlice;
void draw() {
background(245, 229, 218);
image(cleanArtwork, 0, 0);

if (selectedDay != -1) {
  // slice magnifies by 20%
if (magnifiedSlice != null) {

 
float middleAngle = -HALF_PI +
  TWO_PI * (selectedDay + 0.5) / 32;

float centreX = 400 + cos(middleAngle) * 175;
float centreY = 400 + sin(middleAngle) * 175;

pushMatrix();

 
translate(centreX, centreY);
scale(1.15);
translate(-centreX, -centreY);

image(magnifiedSlice, 0, 0);

popMatrix();
}

  float start = -HALF_PI + TWO_PI * selectedDay / 32;
  float end = -HALF_PI + TWO_PI * (selectedDay + 1) / 32;
// Find the centre of the selected slice
float outlineAngle = -HALF_PI +
TWO_PI * (selectedDay + 0.5) / 32;

float outlineX = 400 + cos(outlineAngle) * 175;
float outlineY = 400 + sin(outlineAngle) * 175;


pushMatrix();
translate(outlineX, outlineY);
scale(1.15);
translate(-outlineX, -outlineY);
  stroke(110, 65, 75);
  strokeWeight(2.5);
  noFill();
 
  arc(400, 400, 600, 600, start, end);


  line(400 + cos(start) * 50,
       400 + sin(start) * 50,
       400 + cos(start) * 300,
       400 + sin(start) * 300);

  line(400 + cos(end) * 50,
       400 + sin(end) * 50,
       400 + cos(end) * 300,
       400 + sin(end) * 300);
  popMatrix();
}
}

void mousePressed() {

float distance = dist(mouseX, mouseY, 400, 400);

if (distance >= 50 && distance <= 320) {

  float angle = atan2(mouseY - 400, mouseX - 400);
  angle = angle + HALF_PI;

  if (angle < 0) {
    angle = angle + TWO_PI;
  }

  int clickedDay = int(angle / (TWO_PI / 32));

if (selectedDay == clickedDay) {
selectedDay = -1;
magnifiedSlice = null;
} else {
selectedDay = clickedDay;
prepareMagnifiedSlice();
}
}
}
void prepareMagnifiedSlice() {

PImage sliceMask = cleanArtwork.get();

sliceMask.loadPixels();

// Account for the higher screen resolution
float scaleX = sliceMask.pixelWidth / (float) width;
float scaleY = sliceMask.pixelHeight / (float) height;

for (int py = 0; py < sliceMask.pixelHeight; py++) {
  for (int px = 0; px < sliceMask.pixelWidth; px++) {

    float dx = px / scaleX - 400;
    float dy = py / scaleY - 400;

    float distance = sqrt(dx * dx + dy * dy);

    float angle = atan2(dy, dx) + HALF_PI;

    if (angle < 0) {
      angle += TWO_PI;
    }

    if (angle >= TWO_PI) {
      angle -= TWO_PI;
    }

    int day = int(angle / (TWO_PI / 32));

    int index = py * sliceMask.pixelWidth + px;

    if (distance >= 50 && distance <= 300
        && day == selectedDay) {

      sliceMask.pixels[index] = color(255);

    } else {

      sliceMask.pixels[index] = color(0);
    }
  }
}

sliceMask.updatePixels();

magnifiedSlice = cleanArtwork.get();
magnifiedSlice.mask(sliceMask);
}
