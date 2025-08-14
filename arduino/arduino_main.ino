#include <Wire.h>
#include <LiquidCrystal_I2C.h>

LiquidCrystal_I2C lcd(0x27, 16, 2);
int c1;
const int signalPin = 4;
const unsigned long PULSE_TIMEOUT = 50000; 
String inputString = "";

void setup() {
  Serial.begin(9600);
  pinMode(signalPin, INPUT_PULLUP);
  lcd.init();
  lcd.backlight();
  lcd.setCursor(0, 0);
  lcd.print("Note   Freq:");
}

void loop() {
  c1= digitalRead(4);
  unsigned long tH = pulseIn(signalPin, HIGH, PULSE_TIMEOUT);
  unsigned long tL = pulseIn(signalPin, LOW, PULSE_TIMEOUT);

  if (tH>0 && tL>0) {  
    float period = tH + tL;
    float freq = 1000000.0 / period;

    lcd.setCursor(0, 1);
    lcd.print("                ");
    lcd.setCursor(0, 1);
    lcd.print(freq, 2);
    lcd.print(" Hz");
  }
  else {
    while (Serial.available()) {
      char inChar = (char)Serial.read();
      if (inChar == '\n') {
        lcd.setCursor(0, 1);
        lcd.print("                ");
        lcd.setCursor(0, 1);
        lcd.print(inputString + " Hz");
        inputString = "";
      } else {
        inputString += inChar;
      }
    }
  }

  delay(10);
}
