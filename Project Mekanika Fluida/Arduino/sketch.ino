
#include <math.h>

const int potPin = A1;
const int servoPin = 9;

float PS = 500.0;
float VB = 0.5;
float KV = 8.0;
float KD0 = 5.0;

float KP = 0.0025;
float KI = 0.0020;

float P = 200.0;
float I = 0.0;
float u = 0.0;

float TS = 0.05;
float waktu = 0.0;
float U0;
float target = 200.0;

void gerakkanServo(int sudut) {
  sudut = constrain(sudut, 0, 180);
    int pulsa = map(sudut, 0, 180, 1000, 2000);

      digitalWrite(servoPin, HIGH);
        delayMicroseconds(pulsa);
          digitalWrite(servoPin, LOW);
            delayMicroseconds(20000 - pulsa);
            }

            void setup() {
              Serial.begin(9600);
                pinMode(servoPin, OUTPUT);

                  U0 = KD0 * sqrt(P) / (KV * sqrt(PS - P));
                    u = U0;

                      Serial.println("Waktu,Target,Tekanan,Bukaan,Sudut");
                      }

                      void loop() {
                        int adc = analogRead(potPin);

                          // Mengubah nilai potentiometer menjadi target tekanan
                            target = 200.0;
                              target = target + (100.0 * adc / 1023.0);

                                // Gangguan beban
                                  float KD = KD0;

                                    if (waktu >= 15.0) {
                                        KD = KD0 * 1.20;
                                          }

                                            // Pengendali PI
                                              float errorTekanan = target - P;

                                                float uRaw = U0 + KP * errorTekanan + I;
                                                  float Ibaru = I + KI * TS * errorTekanan;

                                                    if ((uRaw > 0.0 && uRaw < 1.0) ||
                                                          (uRaw >= 1.0 && errorTekanan < 0.0) ||
                                                                (uRaw <= 0.0 && errorTekanan > 0.0)) {
                                                                    I = Ibaru;
                                                                      }

                                                                        u = U0 + KP * errorTekanan + I;
                                                                          u = constrain(u, 0.0, 1.0);

                                                                            // Model tekanan pipa
                                                                              float Pin = KV * u * sqrt(max(PS - P, 0.0));
                                                                                float Pout = KD * sqrt(max(P, 0.0));

                                                                                  float dP = (Pin - Pout) / VB;

                                                                                    P = P + dP * TS;
                                                                                      P = constrain(P, 0.0, PS);

                                                                                        // Servo
                                                                                          int sudut = (int)(u * 180.0);
                                                                                            gerakkanServo(sudut);

                                                                                              // Output
                                                                                                Serial.print(waktu, 2);
                                                                                                  Serial.print(",");
                                                                                                    Serial.print(target, 2);
                                                                                                      Serial.print(",");
                                                                                                        Serial.print(P, 2);
                                                                                                          Serial.print(",");
                                                                                                            Serial.print(u * 100.0, 2);
                                                                                                              Serial.print("%,");
                                                                                                                Serial.println(sudut);

                                                                                                                  waktu = waktu + TS;
                                                                                                                  }
                                                                                                                  