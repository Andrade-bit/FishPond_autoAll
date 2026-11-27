#pragma once
#include <Arduino.h>
#include <WebServer.h>

inline void registerAirSensor(WebServer& server) {
  constexpr int airPin = 34;
  analogReadResolution(12);
  analogSetPinAttenuation(airPin, ADC_11db);
  server.on("/air", HTTP_GET, [&server]() {
    const int raw = analogRead(airPin);
    server.sendHeader("Access-Control-Allow-Origin", "*");
    server.sendHeader("Cache-Control", "no-store");
    server.send(200, "application/json", String("{\"raw\":") + raw + "}");
  });
}
