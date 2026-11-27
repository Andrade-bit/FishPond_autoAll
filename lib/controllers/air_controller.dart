import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class AirController extends ChangeNotifier {
  final _client = http.Client();
  final _minutes = <DateTime, double>{};
  Timer? _timer;
  bool _closed = false;
  String status = 'Connecting';
  int? current;
  String get display => current == null ? '—' : '$current counts';

  List<double> get week => _minutes.values.toList();
  List<double> get today {
    final now = DateTime.now();
    final midnight = DateTime(now.year, now.month, now.day);
    return _minutes.entries.where((e) => !e.key.isBefore(midnight)).map((e) => e.value).toList();
  }

  final _referenceSamples = <int>[];
  bool sampling = false;
  int? baseline;
  void startReference() {
    _referenceSamples.clear();
    sampling = true;
    baseline = null;
    notifyListeners();
  }

  void recordReference(int raw) {
    if (!sampling) return;
    if (raw == 0 || raw == 4095) {
      _referenceSamples.clear();
      return;
    }
    _referenceSamples.add(raw);
    if (_referenceSamples.length == 20) {
      final sorted = [..._referenceSamples]..sort();
      baseline = ((sorted[9] + sorted[10]) / 2).round();
      sampling = false;
    }
  }

  String get quality {
    final raw = current;
    final ref = baseline;
    if (raw == null) return status;
    if (raw == 0 || raw == 4095) return 'Check sensor range';
    if (sampling) return 'Sampling ${_referenceSamples.length}/20';
    if (ref == null) return 'Set reference';
    if (raw * 100 >= ref * 130) return 'BAD';
    if (raw * 100 >= ref * 115) return 'MODERATE';
    return 'GOOD';
  }

  Future<void> poll() async {
    try {
      final response = await _client.get(Uri.parse('http://192.168.4.1/air'))
          .timeout(const Duration(seconds: 3));
      if (_closed) return;
      if (response.statusCode == 503) {
        current = null;
        if (sampling) _referenceSamples.clear();
        status = 'Air reading unavailable';
      } else {
        if (response.statusCode != 200) throw const FormatException();
        final value = jsonDecode(response.body)['raw'];
        if (value is! int || value < 0 || value > 4095) {
          throw const FormatException();
        }
        final now = DateTime.now();
        current = value;
        recordReference(value);
        _minutes.removeWhere((t, _) => t.isBefore(now.subtract(const Duration(days: 7))));
        _minutes[DateTime(now.year, now.month, now.day, now.hour, now.minute)] = value.toDouble();
        status = 'Live';
      }
    } catch (_) {
      if (_closed) return;
      current = null;
        if (sampling) _referenceSamples.clear();
      status = 'Offline';
    }
    notifyListeners();
    _timer = Timer(const Duration(seconds: 3), poll);
  }

  @override
  void dispose() {
    _closed = true;
    _timer?.cancel();
    _client.close();
    super.dispose();
  }
}

