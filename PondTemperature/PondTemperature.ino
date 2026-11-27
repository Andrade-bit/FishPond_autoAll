#include "Feeder.h"
#include "AirSensor.h"
#include <OneWire.h>
#include <DallasTemperature.h>
#include <WiFi.h>
#include <WebServer.h>

OneWire bus(27);
DallasTemperature probe(&bus);
WebServer server(80);
float temperature = DEVICE_DISCONNECTED_C;
unsigned long requestedAt;

void setup() {
  Serial.begin(115200);
  probe.begin();
  probe.setWaitForConversion(false);
  probe.requestTemperatures();
  requestedAt = millis();
  WiFi.mode(WIFI_AP);
  if (!WiFi.softAP("Pondwatch", "pondwatch27")) {
    Serial.println("Wi-Fi startup failed");
  }
  Serial.println(WiFi.softAPIP());
  server.on("/temperature", HTTP_GET, []() {
    server.sendHeader("Access-Control-Allow-Origin", "*");
    server.sendHeader("Cache-Control", "no-store");
    if (temperature == DEVICE_DISCONNECTED_C) {
      server.send(503, "application/json", "{\"error\":\"probe unavailable\"}");
      return;
    }
    server.send(200, "application/json", String("{\"celsius\":") + String(temperature, 2) + "}");
  });
  registerAirSensor(server);
  registerFeeder(server);
  server.begin();
}

void loop() {
  server.handleClient();
  if (millis() - requestedAt >= 2000) {
    temperature = probe.getTempCByIndex(0);
    if (temperature == DEVICE_DISCONNECTED_C) Serial.println("Probe unavailable on GPIO27");
    else Serial.printf("%.2f C\n", temperature);
    probe.requestTemperatures();
    requestedAt = millis();
  }
  delay(1);
}

