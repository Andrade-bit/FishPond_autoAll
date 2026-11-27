import 'package:flutter/material.dart';

import '../../controllers/air_controller.dart';
import '../../widgets/common.dart';

class AirView extends StatelessWidget {
  const AirView(this.air, this.weekly, {super.key});
  final AirController air;
  final bool weekly;

  @override
  Widget build(BuildContext context) {
    final samples = weekly ? air.week : air.today;
    final raw = air.current;
    final ref = air.baseline;
    final valid = raw != null && raw > 0 && raw < 4095;
    final change = valid && ref != null && ref > 0
        ? (raw - ref) * 100 / ref
        : null;
    return Panel(
      color: mint,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Air above pond · MQ-135'),
          Text(air.quality, style: Theme.of(context).textTheme.displaySmall),
          Text('MQ-135 reading: ${air.display}'),
          Text(change == null
              ? 'Change from reference: unavailable'
              : 'Change from reference: ${change > 0 ? "+" : ""}${change.toStringAsFixed(1)}%'),
          if (raw == 0) const Text('D34 reads zero. Check sensor power and the AO divider before sampling.'),
          if (air.baseline != null) Text('Reference: ${air.baseline} counts'),
          const Text('Relative signal bands for this prototype. GOOD below +15%, MODERATE from +15%, BAD from +30% above reference.'),
          TextButton(
            onPressed: !valid || air.sampling ? null : air.startReference,
            child: const Text('Sample a reference in clean air'),
          ),
          Text(air.status),
          if (samples.length > 1) Trend(samples),
          gap,
          const Text('Raw air sensor signal. Dissolved ammonia requires a water test.'),
        ],
      ),
    );
  }
}


