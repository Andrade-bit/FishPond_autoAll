import 'controllers/distance_controller.dart';
import 'features/distance/distance_view.dart';
import 'package:flutter/material.dart';

import 'controllers/temperature_controller.dart';
import 'controllers/air_controller.dart';
import 'controllers/device_controller.dart';
import 'controllers/feeder_controller.dart';
import 'features/temperature/temperature_view.dart';
import 'features/air/air_view.dart';
import 'features/air/alerts_view.dart';
import 'features/feeder/feeder_view.dart';
import 'widgets/common.dart';

class PondwatchApp extends StatelessWidget {
  const PondwatchApp({super.key});
  @override
  Widget build(BuildContext c) => MaterialApp(
    title: 'Pondwatch',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: ink,
        primary: ink,
        surface: sand,
      ),
      scaffoldBackgroundColor: sand,
    ),
    home: const PondHome(),
  );
}

class PondHome extends StatefulWidget {
  const PondHome({super.key});
  @override
  State<PondHome> createState() => _PondHomeState();
}

class _PondHomeState extends State<PondHome> {
  final distance = DistanceController();
  final temp = TemperatureController(),
      air = AirController(),
      device = DeviceController();
  late final feeder = FeederController(device);
  int tab = 0;
  bool airTab = false, weekly = false;
  void readings(bool gas) => setState(() {
    tab = 1;
    airTab = gas;
  });
  @override
  void initState() {
    super.initState();
    distance.poll();
    temp.poll();
    air.poll();
  }
  @override
  void dispose() {
    distance.dispose();
    temp.dispose();
    feeder.dispose();
    device.dispose();
    air.dispose();
    super.dispose();
  }

  void settings() => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (c) => ListenableBuilder(
      listenable: Listenable.merge([air, device]),
      builder: (c, _) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 0, 22, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Heading('Device controls'),
              Text('ESP32 · Last sample ${stamp(c, device.lastSeen)}'),
              SwitchListTile(
                title: const Text('Enable feeder controls'),
                value: device.online,
                onChanged: device.setOnline,
              ),
            ],
          ),
        ),
      ),
    ),
  );
  Widget overview(BuildContext c) {
    final next = feeder.next(DateTime.now());
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Heading('My fishpond'),
        Text(
          'Temperature: ${temp.status} · Air: ${air.status}',
        ),
        gap,
        InkWell(
          onTap: () => readings(false),
          child: Panel(
            color: ink,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.thermostat, color: Colors.white),
                    Text(
                      ' Water temperature',
                      style: TextStyle(color: Colors.white),
                    ),
                  ],
                ),
                gap,
                Text(
                  temp.display,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 46,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (temp.today.length > 1) Trend(temp.today, light: true),
                gap,
                Text(
                  'DS18B20 · ${temp.status}',
                  style: const TextStyle(color: Colors.white),
                ),
              ],
            ),
          ),
        ),
        gap,
        Panel(
          color: mint,
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.air),
            title: const Text('Air above pond'),
            subtitle: Text('${air.display} · ${air.status}'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => readings(true),
          ),
        ),
        gap,
        Panel(
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.set_meal_outlined),
            title: const Text('Fish feeder'),
            subtitle: Text(
              'Last feed: ${feeder.history.isEmpty ? 'None yet' : stamp(c, feeder.history.first.time)}\nNext: ${next == null ? 'No schedule' : stamp(c, next)}',
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => setState(() => tab = 2),
          ),
        ),
        gap,
        DistanceView(distance),
        gap,
        Text('Last sample · ${stamp(c, device.lastSeen)}'),
      ],
    );
  }

  Widget readingsView() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Heading('Sensor readings'),
      SegmentedButton<bool>(
        segments: const [
          ButtonSegment(value: false, label: Text('Water temp')),
          ButtonSegment(value: true, label: Text('Air signal')),
        ],
        selected: {airTab},
        onSelectionChanged: (v) => setState(() => airTab = v.first),
      ),
      gap,
      Wrap(
        spacing: 10,
        children: [
          for (final w in [false, true])
            ChoiceChip(
              label: Text(w ? '7 days' : 'Today'),
              selected: w == weekly,
              onSelected: (_) => setState(() => weekly = w),
            ),
        ],
      ),
      gap,
      airTab ? AirView(air, weekly) : TemperatureView(temp, weekly),
      gap,
      DistanceView(distance),
    ],
  );
  @override
  Widget build(BuildContext c) => ListenableBuilder(
    listenable: Listenable.merge([device, air, feeder, temp]),
    builder: (c, _) => Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.waves, color: ink),
            SizedBox(width: 8),
            Text('Pondwatch'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: settings,
            child: Text('Controls'),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              key: ValueKey(tab),
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
              children: [
                switch (tab) {
                  0 => overview(c),
                  1 => readingsView(),
                  2 => FeederView(feeder),
                  _ => AlertsView(air, () => readings(true)),
                },
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (v) => setState(() => tab = v),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            label: 'Overview',
          ),
          NavigationDestination(
            icon: Icon(Icons.show_chart),
            label: 'Readings',
          ),
          NavigationDestination(
            icon: Icon(Icons.set_meal_outlined),
            label: 'Feeder',
          ),
          NavigationDestination(
            icon: Icon(Icons.notifications_outlined),
            label: 'Alerts',
          ),
        ],
      ),
    ),
  );
}


