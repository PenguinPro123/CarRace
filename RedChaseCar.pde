class RedChaseCar {
  PVector pos;
  PVector vel;
  PVector acc;
  float carWidth;
  float carHeight;
  float topSpeed;
  boolean stuck = false;
  int cooldown = 0;

  //constructor: set the starting position, car size and speed
  RedChaseCar(float startX, float startY) {
    pos = new PVector(startX, startY);
    vel = new PVector(0, 0);
    acc = new PVector(0, 0);
    carWidth = 36;
    carHeight = 60;
    topSpeed = 3.5;
  }

  //acceleration from this car toward player car
  void update(PlayerCar p) {
    if (cooldown > 0) cooldown = cooldown - 1;

    if (stuck) {
      //magnet is locked to player car
      pos.x = p.pos.x;
      pos.y = p.pos.y + 68;
      if (pos.y > 630) pos.y = pos.y - 660;
      vel.set(0, 0);
    } else {

      //direction from this car the player car
      acc = PVector.sub(p.pos, pos);

      //if the player car is more than 330 below or above me then change direction
      if (acc.y > 330) acc.y = acc.y - 660;
      if (acc.y < -330) acc.y = acc.y +660;

      //car strength of chase acceleration
      acc.setMag(0.15);

      //acceleration changes velocity
      vel.add(acc);

      //can't go faster than the top speed
      vel.limit(topSpeed);

      //velocity changes the position
      pos.add(vel);

      //keep the car on the road
      pos.x = constrain(pos.x, 100 + carWidth/2, 300 - carWidth/2);
      if (pos.y < -30) pos.y = pos.y + 660;
      if (pos.y > 630) pos.y = pos.y - 660;

      //chaser car never passes the player car
      float behind = pos.y - p.pos.y;
      if (behind > 330) behind = behind - 660;
      if (behind < -330) behind = behind + 660;
      if (behind < 68) {
        pos.y = p.pos.y + 68;
        if (pos.y > 630) pos.y = pos.y - 660;
        if (vel.y < 0) vel.y = 0;
      }

      //if the car is close enough to the player car then stick to it
      if (cooldown == 0 && behind <= 68) {
        stuck = true;
      }
    }
  }
  //the chaser car unsticks from the player car
  void shakeOff() {
    stuck = false;
    pos.y = pos.y + 80;
    vel.set(0, 0);
    cooldown = 120;
  }


  //create the red car
  void display() {
    //car wheels
    fill(0);
    ellipse(pos.x - 20, pos.y - 18, 12, 12);
    ellipse(pos.x + 20, pos.y - 18, 12, 12);
    ellipse(pos.x - 20, pos.y + 18, 12, 12);
    ellipse(pos.x + 20, pos.y + 18, 12, 12);

    //body of car
    rectMode(CENTER);
    fill(220, 0, 0);
    rect(pos.x, pos.y, carWidth, carHeight, 8);

    //white stripe on car
    fill(255);
    rect(pos.x, pos.y, 10, carHeight, 4);

    //windshield of car
    fill(180, 230, 255);
    rect(pos.x, pos.y - 12, 26, 14, 4);

    //bumper in front that sticks to the player car
    fill(150);
    rect(pos.x, pos.y - carHeight/2 - 4, carWidth, 8);

    rectMode(CORNER);
  }
}
