#pragma once
#include <WebServer.h>

// SG90 on D18, 50 Hz, 14-bit duty. Start with modest gate travel.
inline void registerFeeder(WebServer& server) {
  constexpr int pin = 18;
  constexpr int closed = 1100 * 16384 / 20000;
  constexpr int open = 1600 * 16384 / 20000;
  bool ready = ledcAttach(pin, 50, 14) && ledcWrite(pin, closed);
  server.on("/feed", HTTP_POST, [&server, ready]() {
    server.sendHeader("Access-Control-Allow-Origin", "*");
    if (!ready || !ledcWrite(pin, open)) {
      server.send(503, "text/plain", "Servo PWM unavailable");
      return;
    }
    delay(500);
    bool closedOk = ledcWrite(pin, closed);
    delay(350);
    server.send(closedOk ? 200 : 503, "text/plain", closedOk ? "cycle-commanded" : "Servo PWM error");
  });
}
