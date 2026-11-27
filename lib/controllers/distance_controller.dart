import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class DistanceController extends ChangeNotifier {
  final _client = http.Client();
  Timer? _timer;
  bool _closed = false;
  int? millimeters;
  String status = 'Connecting';

  Future<void> poll() async {
    int? next;
    String message;
    try {
      final response = await _client.get(Uri.parse('http://192.168.4.1/distance'))
          .timeout(const Duration(seconds: 3));
      if (response.statusCode == 503) {
        message = 'Sensor unavailable or target out of range';
      } else if (response.statusCode == 200) {
        final value = jsonDecode(response.body)['millimeters'];
        if (value is! int || value < 1 || value > 2000) throw const FormatException();
        next = value;
        message = 'Live';
      } else {
        message = 'Distance endpoint unavailable';
      }
    } on FormatException {
      message = 'Invalid distance reading';
    } catch (_) {
      message = 'Offline';
    }
    if (_closed) return;
    millimeters = next;
    status = message;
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
