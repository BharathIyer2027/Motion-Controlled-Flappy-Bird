#define TRIG 9
#define ECHO 10
const int FPGA_OUT = 3;

const int NEAR_THRESH  = 15;
const int RESET_THRESH = 25;

bool readyToJump = true;
const unsigned long COOLDOWN = 150;  // Reduced from 200ms for faster response
unsigned long lastJump = 0;

const int LED_PIN = 13;

// Jump pulse state
bool jumpPulseActive = false;
unsigned long jumpPulseStart = 0;
const unsigned long JUMP_PULSE_WIDTH = 100;  // ms

long lastDistance = 0;

long readRawDistance() {
  digitalWrite(TRIG, LOW);
  delayMicroseconds(2);
  digitalWrite(TRIG, HIGH);
  delayMicroseconds(10);
  digitalWrite(TRIG, LOW);

  long duration = pulseIn(ECHO, HIGH, 25000);  
  if (duration == 0) return -1;
  return duration * 0.0343 / 2;
}

void setup() {
  Serial.begin(115200);  
  pinMode(TRIG, OUTPUT);
  pinMode(ECHO, INPUT);
  pinMode(FPGA_OUT, OUTPUT);
  pinMode(LED_PIN, OUTPUT);

  digitalWrite(FPGA_OUT, LOW);
  
  Serial.println("=== Flappy Bird Motion Sensor - FAST MODE ===");
  Serial.println("Wave hand < 15cm to jump");
}

void loop() {
  unsigned long now = millis();
  
  long d = readRawDistance();
  
  // Simple smoothing with previous reading
  if (d > 0 && d < 200) {
    if (lastDistance == 0) {
      lastDistance = d;
    } else {
      // Exponential moving average (fast response, some smoothing)
      d = (d + lastDistance) / 2;
      lastDistance = d;
    }
  } else {
    d = lastDistance;
  }

  if (d < 2 || d > 200) {
    lastDistance = 0;
    return;
  }

  if (!jumpPulseActive &&
      readyToJump &&
      d <= NEAR_THRESH &&
      (now - lastJump > COOLDOWN))
  {
    readyToJump = false;
    lastJump = now;

    jumpPulseActive = true;
    jumpPulseStart = now;

    digitalWrite(FPGA_OUT, HIGH);
    digitalWrite(LED_PIN, HIGH);

    Serial.print(">>> JUMP! Distance: ");
    Serial.println(d);
  }


  if (!readyToJump && d >= RESET_THRESH) {
    readyToJump = true;
    Serial.println("Ready");
  }

  if (jumpPulseActive && (now - jumpPulseStart >= JUMP_PULSE_WIDTH)) {
    // End pulse
    digitalWrite(FPGA_OUT, LOW);
    digitalWrite(LED_PIN, LOW);
    jumpPulseActive = false;
  }

}