class PlayerCar {
  PVector pos;
  PVector vel;
  PVector acc;
  float carWidth;
  float carHeight;
  float topSpeed;
  boolean stuck = false;

  //constructor: set the starting position, car size and speed
  PlayerCar(float startX, float startY) {
    pos = new PVector(startX, startY);
    vel = new PVector(0, 0);
    acc = new PVector(0, 0);
    carWidth = 36;
    carHeight = 60;
    topSpeed = 4;
  }

  void update() {
    acc.set(0, 0);

    //set keyboard keys to use and keys can be held at same time
    //w is to speed up and s is to slow down
    if (keyW) acc.y = -0.1;
    if (keyS) acc.y = 0.1;
    //a&d is to steer left and right
    if (!stuck) {
      if (keyA) acc.x = -0.2;
      if (keyD) acc.x = 0.2;
    }


    //acceleration changes velocity
    vel.add(acc);

    //car slows down on its own
    vel.mult(0.98);

    //car can't go faster than the top speed
    vel.x = constrain(vel.x, -3, 3);
    if (stuck) {
      vel.y = constrain(vel.y, -3, 3);
    } else {
      vel.y = constrain(vel.y, -topSpeed, topSpeed);
    }

    //velocity changes the cars position
    pos.add(vel);

    //keep the car on the road
    pos.x = constrain(pos.x, 100 + carWidth/2, 300 - carWidth/2);
    if (pos.y < -30) pos.y = 630;
    if (pos.y > 630) pos.y = -30;
  }

  void display() {
    //create body of player car
    //wheels on car
    fill(0);
    ellipse(pos.x - 20, pos.y - 18, 12, 12);
    ellipse(pos.x + 20, pos.y - 18, 12, 12);
    ellipse(pos.x - 20, pos.y + 18, 12, 12);
    ellipse(pos.x + 20, pos.y + 18, 12, 12);

    //body on car
    rectMode(CENTER);
    fill(0, 100, 220);
    rect(pos.x, pos.y, carWidth, carHeight, 8);

    //white stripes on car
    fill(255);
    rect(pos.x, pos.y, 10, carHeight, 8);

    //windsheild on car
    fill(180, 230, 255);
    rect(pos.x, pos.y - 12, 26, 14, 4);

    rectMode(CORNER);
  }
}
