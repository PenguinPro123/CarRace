class TrafficCar {
  PVector pos;
  float carWidth;
  float carHeight;
  float speed;
  color carColor;

  //constructor: set the starting position, car size and speed
  TrafficCar(float startX, float startY, color c) {
    pos = new PVector(startX, startY);
    carWidth = 36;
    carHeight = 60;
    carColor = c;
    speed = 1.5;
  }

  void update(float scrollSpeed) {
    //speed of the cars
    pos.y = pos.y + scrollSpeed - speed;

    //re-enter on bottom of screen when it leaves the top
    if (pos.y > 630) pos.y = pos.y - 660;
    if (pos.y < - 30) pos.y = pos.y + 660;
  }

  void display() {
    //create cars
    //wheels on car
    fill(0);
    ellipse(pos.x - 20, pos.y - 18, 12, 12);
    ellipse(pos.x + 20, pos.y - 18, 12, 12);
    ellipse(pos.x - 20, pos.y + 18, 12, 12);
    ellipse(pos.x + 20, pos.y + 18, 12, 12);

    //body of car
    rectMode(CENTER);
    fill(carColor);
    rect(pos.x, pos.y, carWidth, carHeight, 8);

    //windshield of car
    fill(180, 230, 255);
    rect(pos.x, pos.y - 12, 26, 14, 4);

    rectMode(CORNER);
  }
}
