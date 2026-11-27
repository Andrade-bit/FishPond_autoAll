import 'package:flutter/material.dart';

import '../../controllers/temperature_controller.dart';
import '../../widgets/common.dart';

class TemperatureView extends StatelessWidget {
  const TemperatureView(this.controller, this.weekly, {super.key});
  final TemperatureController controller;
  final bool weekly;
  @override
  Widget build(BuildContext c) {
    final v = weekly ? controller.week : controller.today;
    return Panel(
      color: mint,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Water temperature · DS18B20'),
          Text(
            controller.display,
            style: Theme.of(c).textTheme.displaySmall,
          ),
          gap,
          Text(controller.status),
          if (v.length > 1) Trend(v),
          gap,
          Text(weekly ? '6 days ago → Today' : 'Earlier today → Latest'),
          const Divider(),
          if (v.isNotEmpty) Text(
            'Low ${v.reduce((a, b) => a < b ? a : b).toStringAsFixed(2)} °C     High ${v.reduce((a, b) => a > b ? a : b).toStringAsFixed(2)} °C',
          ),
        ],
      ),
    );
  }
}

