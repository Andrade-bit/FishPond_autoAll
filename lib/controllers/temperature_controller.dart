import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class TemperatureController extends ChangeNotifier {
  final _client = http.Client();
  final _minutes = <DateTime, double>{};
  Timer? _timer;
  bool _closed = false;
  String status = 'Connecting to probe';
  double? current;
  String get display => current == null ? '—' : '${current!.toStringAsFixed(2)} °C';

  List<double> get week => _minutes.values.toList();
  List<double> get today {
    final now = DateTime.now();
    final midnight = DateTime(now.year, now.month, now.day);
    return _minutes.entries.where((e) => !e.key.isBefore(midnight)).map((e) => e.value).toList();
  }

  Future<void> poll() async {
    try {
      final response = await _client.get(Uri.parse('http://192.168.4.1/temperature'))
          .timeout(const Duration(seconds: 3));
      if (_closed) return;
      if (response.statusCode == 503) {
        status = 'Probe unavailable';
      } else {
        if (response.statusCode != 200) throw const FormatException();
        final value = jsonDecode(response.body)['celsius'];
        if (value is! num || !value.isFinite || value < -55 || value > 125) {
          throw const FormatException();
        }
        final now = DateTime.now();
        current = value.toDouble();
        _minutes.removeWhere((t, _) => t.isBefore(now.subtract(const Duration(days: 7))));
        _minutes[DateTime(now.year, now.month, now.day, now.hour, now.minute)] = current!;
        status = 'Live';
      }
    } catch (_) {
      if (_closed) return;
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
