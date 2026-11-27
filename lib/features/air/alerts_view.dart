import 'package:flutter/material.dart';
import '../../controllers/air_controller.dart';
import '../../widgets/common.dart';

class AlertsView extends StatelessWidget {
  const AlertsView(this.air, this.openReadings, {super.key});
  final AirController air;
  final VoidCallback openReadings;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Heading('Pond alerts'),
      Panel(child: ListTile(
        title: const Text('Air signal monitoring'),
        subtitle: Text('${air.status} · No alert threshold configured'),
        trailing: const Icon(Icons.chevron_right),
        onTap: openReadings,
      )),
    ],
  );
}
