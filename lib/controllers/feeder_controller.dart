import 'dart:async';
import 'package:http/http.dart' as http;

import 'package:flutter/material.dart';

import 'device_controller.dart';

class FeedSchedule {
  FeedSchedule(this.time, this.days, {this.enabled = true});
  final TimeOfDay time;
  final Set<int> days;
  bool enabled;
  bool matches(DateTime d) =>
      enabled &&
      days.contains(d.weekday) &&
      time.hour == d.hour &&
      time.minute == d.minute;
}

class FeedEvent {
  FeedEvent(this.time, this.source);
  final DateTime time;
  final String source;
}

class FeederController extends ChangeNotifier {
  FeederController(this.device) {
    clock = Timer.periodic(
      const Duration(seconds: 1),
      (_) => tick(DateTime.now()),
    );
  }
  final DeviceController device;
  final schedules = <FeedSchedule>[];
  final history = <FeedEvent>[];
  late final Timer clock;
  bool disposed = false;
  bool busy = false;
  String status = 'Ready';
  DateTime? lastScheduledMinute;
  void tick(DateTime now) {
    final minute = DateTime(now.year, now.month, now.day, now.hour, now.minute);
    if (!device.online ||
        busy ||
        lastScheduledMinute == minute ||
        !schedules.any((s) => s.matches(now))) {
      return;
    }
    lastScheduledMinute = minute;
    feed('Scheduled');
  }

  DateTime? next(DateTime now) {
    DateTime? earliest;
    for (final s in schedules.where((s) => s.enabled)) {
      for (var offset = 0; offset <= 7; offset++) {
        final day = DateTime(
          now.year,
          now.month,
          now.day + offset,
          s.time.hour,
          s.time.minute,
        );
        if (s.days.contains(day.weekday) &&
            day.isAfter(now) &&
            (earliest == null || day.isBefore(earliest))) {
          earliest = day;
        }
      }
    }
    return earliest;
  }

  void save(FeedSchedule? original, FeedSchedule replacement) {
    if (original == null) {
      schedules.add(replacement);
    } else {
      schedules[schedules.indexOf(original)] = replacement;
    }
    notifyListeners();
  }

  void remove(FeedSchedule s) {
    schedules.remove(s);
    notifyListeners();
  }

  void toggle(FeedSchedule s, bool enabled) {
    s.enabled = enabled;
    notifyListeners();
  }

  Future<void> feed(String source) async {
    if (busy || !device.online) return;
    busy = true;
    status = 'Feeding…';
    notifyListeners();
    try {
      final result = await http.post(Uri.parse('http://192.168.4.1/feed'))
          .timeout(const Duration(seconds: 5));
      if (disposed) return;
      if (result.statusCode == 200 && result.body == 'cycle-commanded') {
        history.insert(0, FeedEvent(DateTime.now(), source));
        status = 'Gate cycle commanded';
      } else {
        status = 'Feeder command unconfirmed';
      }
    } catch (_) {
      if (disposed) return;
      status = 'Check feeder before retrying';
    }
    busy = false;
    notifyListeners();
  }
  @override
  void dispose() {
    clock.cancel();
    disposed = true;
    super.dispose();
  }
}

