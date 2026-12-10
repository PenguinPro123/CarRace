PlayerCar player;
RedChaseCar chaser;
TrafficCar[] traffic = new TrafficCar[2];

float roadScroll = 0;
int crashes = 0;
// game state: ready = 0, playing = 1, won = 2, lost = 3
int state = 0;
int hitWait = 0;

//how many times you pass the starting line
int laps = 0;
//where the starting line is on the screen at start
int finishLineY = -30;
//where the starting/finish line is on the last screen
int lastLineY = -30;
//add "YOU WIN" or "YOU LOSE" on the last screen
String endText = "";

boolean keyW = false;
boolean keyA = false;
boolean keyS = false;
boolean keyD = false;

//press a & d once each to dislodge chaser car
int shakes = 0;
char lastShakeKey = ' ';

//race timer
int startTime = 0;
int raceTime = 0;
//stuck timer
int stuckStart = 0;


//star at the end if you win
int starSize = 0;


void setup() {
  size(400, 600);
  startTime = millis();
  player = new PlayerCar(240, 180);
  chaser = new RedChaseCar(240, 500);

  //traffic cars; one in left lane, one in right lane
  traffic[0] = new TrafficCar(150, -80, color(255, 200, 0));
  traffic[1] = new TrafficCar(250, 350, color(255, 200, 0));
}

void draw() {
  background(60, 160, 60);
  drawRoad();

  //the road scrolls based on how fast the player car is moving
  roadScroll = roadScroll - player.vel.y;

  //only move the cars when the race is being played
  if (state == 1) {
    //clock how long the race is running
    raceTime = millis() - startTime;
    //if the red car is stuck, the player car is stuck too
    player.stuck = chaser.stuck;

    //move the player and chaser cars
    player.update();
    chaser.update(player);

    //how long the cars are stuck together
    if (chaser.stuck) {
      if (stuckStart == 0) stuckStart = millis();
      //stuck for more than 5 seconds, you lose
      if (millis() - stuckStart > 5000) {
        state = 3;
        endText = "GAME OVER";
      }
    } else {
      stuckStart = 0;
    }

    //move the yellow traffic cars
    for (int i = 0; i < traffic.length; i++) {
      traffic[i].update(-player.vel.y);
    }

    //check if the player car hits a yellow car
    checkHits();
    if (state == 1 && hitWait == 0 && lastLineY < player.pos.y && finishLineY >= player.pos.y) {
      laps = laps + 1;
      //third pass of the line and you win
      if (laps >= 3) {
        state = 2;
        endText = "YOU WIN";
      }
    }
    lastLineY = finishLineY;
  }

  //draw the cars
  player.display();
  chaser.display();
  for (int i = 0; i < traffic.length; i++) {
    traffic[i].display();
  }

  //start screen with picture instuctions
  if (state == 0) {
    drawInstructions();
  }

  //race timer in teh bottom right corner while racing
  if (state == 1) {
    fill(255);
    textAlign(RIGHT);
    textSize(16);
    String clockWords = "RACE CLOCK" + " " + (raceTime / 1000) + "s";
    if (chaser.stuck) {
      clockWords = "STUCK" +" " + ((millis() - stuckStart) / 1000) + "s\n" + clockWords;
    }
    text(clockWords, 390, 570);
  }

  //end screen: allowed to crash 3 times into yellow cars before you lose and must pass start/finish line 3 times to win
  if (state == 3 || state == 2) {
    fill(0, 150);
    rect(0, 0, 400, 600);

    //star appears when you win
    if (state == 2) {
      starSize = starSize + 4;
      if (starSize > 200) starSize = 200;
      fill(255, 220, 0);
      drawStar(200, 260, starSize);
    }


    fill(255);
    textAlign(CENTER);
    textSize(28);
    text("GAME OVER\nPress R to race again", 200, 240);
  }
}

void drawRoad() {
  noStroke();
  fill(80);
  rect(100, 0, 200, 600);

  stroke(255);
  strokeWeight(4);
  int dashOffset = (int)(roadScroll % 40);
  for (int y = -40 + dashOffset; y < 600; y = y + 40) {
    line(200, y, 200, y + 20);
  }
  //draw start/finish line
  finishLineY = (int)(roadScroll % 660) - 30;
  noStroke();
  for (int row = 0; row < 2; row++) {
    for (int col = 0; col < 8; col++) {
      if ((row + col) % 2 == 0) {
        fill(0);
      } else {
        fill(255);
      }
      rect(100 + col * 25, finishLineY + row * 10, 25, 10);
    }
  }
}

//checks if the player hits a traffic car
void checkHits() {
  if (hitWait >0) {
    hitWait = hitWait - 1;
    return;
  }

  for (int i = 0; i < traffic.length; i++) {
    if (abs(player.pos.x - traffic[i].pos.x) < 36) {
      float dy = traffic[i].pos.y - player.pos.y;
      if (dy > 330) dy = dy - 660;
      if (dy < -330) dy = dy + 660;

      //the cars are touching
      if (abs(dy) < 60) {
        crashes = crashes + 1;
        //third crash that loses the game
        if (crashes >= 3) {
          state = 3;
          endText = "YOU LOSE";
        } else {
          resetPositions();
        }
        hitWait = 30;
      }
    }
  }
}

//put every car back to starting position
void resetPositions() {
  player.pos.set(240, 180);
  player.vel.set(0, 0);
  chaser.pos.set(240, 500);
  chaser.vel.set(0, 0);
  chaser.stuck = false;
  chaser.cooldown = 0;
  traffic[0].pos.set(150, -80);
  traffic[1].pos.set(250, 350);
  roadScroll = 0;
  lastLineY = -30;
  starSize = 0;
  startTime = millis();
  raceTime = 0;
  stuckStart = 0;
}

void keyPressed() {
  //more than one key can be pressed at the same time
  if (key == 'w' || key == 'W') keyW = true;
  if (key == 'a' || key == 'A') keyA = true;
  if (key == 's' || key == 'S') keyS = true;
  if (key == 'd' || key == 'D') keyD = true;

  if (state == 0) {
    state = 1;
    startTime = millis();
  }


  //R restarts the race
  if (key == 'r' || key == 'R') {
    crashes = 0;
    laps = 0;
    state = 1;
    resetPositions();
    return;
  }

  //wiggle player car left right once to shake off the chaser car
  if (state == 1 && chaser.stuck) {
    if (key == 'a' || key == 'A' || key == 'd' || key == 'D') {
      char thisKey = key;
      if (thisKey == 'A') thisKey = 'a';
      if (thisKey == 'D') thisKey = 'd';

      //count the press if it is opposite direction
      if (thisKey != lastShakeKey) {
        shakes = shakes + 1;
        lastShakeKey = thisKey;

        //left and right pressed once then the chaser car unsticks
        if (shakes >=2) {
          chaser.shakeOff();
          shakes = 0;
          lastShakeKey = ' ';
        }
      }
    }
  }
}

//when a key is let go it will let you use another key

void keyReleased() {
  if (key == 'w' || key == 'W') keyW = false;
  if (key == 'a' || key == 'A') keyA = false;
  if (key == 's' || key == 'S') keyS = false;
  if (key == 'd' || key == 'D') keyD = false;
}

//draw the start screen instructions
void drawInstructions() {
  fill(0, 170);
  rect(40, 60, 320, 430);

  //draw key squares in keyboard layout
  drawKey(200, 120, 0);
  drawKey(155, 165, 1);
  drawKey(200, 165, 2);
  drawKey(245, 165, 3);

  //draw the wiggle picutre to unstick the red car
  rectMode(CENTER);
  fill(0, 100, 220);
  rect(160, 280, 24, 40, 6);
  fill(255);
  rect(160, 280, 6, 40);
  fill(220, 0, 0);
  rect(160, 328, 24, 40, 6);
  fill(255);
  rect(160, 328, 6, 40);
  fill(150);
  rect(160, 304, 24, 8);
  noFill();
  stroke(255, 220, 0);
  strokeWeight(3);
  rect(160, 304, 36, 20);
  noStroke();
  rectMode(CORNER);

  //unstick the car: press a & d once
  drawKey(205, 305, 1);
  drawKey(250, 305, 3);
}

//draw a square on the start screen for instructions
void drawKey (int cx, int cy, int letter) {
  fill(240);
  rect(cx - 17, cy - 17, 34, 34, 6);
  stroke(0);
  strokeWeight(2);
  //W
  if (letter == 0) {
    line(cx - 9, cy - 10, cx - 5, cy + 10);
    line(cx - 5, cy + 10, cx, cy - 2);
    line(cx, cy - 2, cx + 5, cy + 10);
    line(cx + 5, cy + 10, cx + 9, cy - 10);
  }
  //A 
  if (letter == 1) {
    line(cx - 7, cy + 10, cx, cy - 10);
    line(cx, cy - 10, cx + 7, cy + 10);
    line(cx - 4, cy + 3, cx + 4, cy + 3);
  }
  //S
  if (letter == 2) {
    line(cx + 8, cy - 10, cx - 8, cy - 10);
    line(cx - 8, cy - 10, cx - 8, cy);
    line(cx - 8, cy, cx + 8, cy);
    line(cx + 8, cy, cx + 8, cy + 10);
    line(cx + 8, cy + 10, cx - 8, cy + 10);
  }
  //D
  if (letter == 3) {
    line(cx - 6, cy - 10, cx - 6, cy + 10);
    line(cx - 6, cy - 10, cx + 2, cy - 10);
    line(cx + 2, cy - 10, cx + 8, cy);
    line(cx + 8, cy, cx + 2, cy + 10);
    line(cx + 2, cy + 10, cx - 6, cy + 10);
  }
  noStroke();
}

//draw star at end of game if you win
void drawStar(int cx, int cy, int s) {
  beginShape();
  vertex(cx, cy -s);
  vertex(cx + s * 22 / 100, cy - s * 31 / 100);
  vertex(cx + s * 95 / 100, cy - s * 31 / 100);
  vertex(cx + s * 36 / 100, cy + s * 12 / 100);
  vertex(cx + s * 59 / 100, cy + s * 81 / 100);
  vertex(cx, cy + s * 38 / 100);
  vertex(cx - s * 59 / 100, cy + s * 81 / 100);
  vertex(cx - s * 36 / 100, cy + s * 12 / 100);
  vertex(cx - s * 95 / 100, cy - s * 31 / 100);
  vertex(cx - s * 22 / 100, cy - s * 31 / 100);
  endShape(CLOSE);
}
