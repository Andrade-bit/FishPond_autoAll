import 'package:flutter/foundation.dart';

class DeviceController extends ChangeNotifier {
  bool online = true;
  DateTime lastSeen = DateTime.now();

  void setOnline(bool value) {
    online = value;
    if (online) lastSeen = DateTime.now();
    notifyListeners();
  }
}
