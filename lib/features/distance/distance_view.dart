import 'package:flutter/material.dart';
import '../../controllers/distance_controller.dart';
import '../../widgets/common.dart';

class DistanceView extends StatelessWidget {
  const DistanceView(this.controller, {super.key});
  final DistanceController controller;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) {
      final mm = controller.millimeters;
      return Panel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Distance to target · VL53L0X'),
            if (mm != null)
              Text('${(mm / 10).toStringAsFixed(1)} cm',
                  style: Theme.of(context).textTheme.displaySmall),
            Text(controller.status),
          ],
        ),
      );
    },
  );
}
