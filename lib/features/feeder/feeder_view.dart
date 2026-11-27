import 'package:flutter/material.dart';

import '../../controllers/feeder_controller.dart';
import '../../widgets/common.dart';

class FeederView extends StatelessWidget {
  const FeederView(this.feeder, {super.key});
  final FeederController feeder;
  Future<void> edit(BuildContext c, [FeedSchedule? original]) async {
    final time = await showTimePicker(
      context: c,
      initialTime: original?.time ?? TimeOfDay.now(),
    );
    if (time == null || !c.mounted) return;
    final selected = {
      ...(original?.days ?? {1, 2, 3, 4, 5, 6, 7}),
    };
    final ok = await showDialog<bool>(
      context: c,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, update) => AlertDialog(
          title: const Text('Repeat feeding'),
          content: Wrap(
            spacing: 6,
            children: [
              for (int i = 1; i <= 7; i++)
                FilterChip(
                  label: Text(days[i - 1]),
                  selected: selected.contains(i),
                  onSelected: (on) => update(() {
                    if (on) {
                      selected.add(i);
                    } else {
                      selected.remove(i);
                    }
                  }),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: selected.isEmpty
                  ? null
                  : () => Navigator.pop(ctx, true),
              child: const Text('Save schedule'),
            ),
          ],
        ),
      ),
    );
    if (ok == true) {
      feeder.save(
        original,
        FeedSchedule(time, selected, enabled: original?.enabled ?? true),
      );
    }
  }

  Future<void> confirm(BuildContext c) async {
    final ok = await showDialog<bool>(
      context: c,
      builder: (ctx) => AlertDialog(
        title: const Text('Dispense one feeding cycle?'),
        content: Text(
          feeder.history.isEmpty
              ? 'No feeds recorded this session.'
              : 'Last feed: ${stamp(c, feeder.history.first.time)}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Feed once'),
          ),
        ],
      ),
    );
    if (ok == true) feeder.feed('Manual');
  }

  @override
  Widget build(BuildContext c) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Heading('Fish feeder'),
      Panel(
        color: mint,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(feeder.status, style: Theme.of(c).textTheme.titleLarge),
            gap,
            const Text('One cycle opens the feeder gate, then closes it.'),
            gap,
            FilledButton.icon(
              onPressed: feeder.busy || !feeder.device.online
                  ? null
                  : () => confirm(c),
              icon: const Icon(Icons.set_meal),
              label: Text(feeder.busy ? 'Feeding…' : 'Feed once'),
            ),
            if (!feeder.device.online)
              const Text('Reconnect the device to feed.'),
          ],
        ),
      ),
      gap,
      ListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('Feeding schedules'),
        trailing: IconButton(
          tooltip: 'Add schedule',
          icon: const Icon(Icons.add),
          onPressed: () => edit(c),
        ),
      ),
      if (feeder.schedules.isEmpty) const Text('No scheduled feeds yet.'),
      for (final s in feeder.schedules)
        Card(
          child: ListTile(
            onTap: () => edit(c, s),
            leading: Switch(
              value: s.enabled,
              onChanged: (v) => feeder.toggle(s, v),
            ),
            title: Text(s.time.format(c)),
            subtitle: Text(
              [
                for (int i = 1; i <= 7; i++)
                  if (s.days.contains(i)) days[i - 1],
              ].join(' · '),
            ),
            trailing: IconButton(
              tooltip: 'Delete schedule',
              onPressed: () => feeder.remove(s),
              icon: const Icon(Icons.delete_outline),
            ),
          ),
        ),
      gap,
      Text('Feeding history', style: Theme.of(c).textTheme.titleLarge),
      gap,
      if (feeder.history.isEmpty)
        const Text('Completed feeds will appear here.'),
      for (final event in feeder.history)
        ListTile(
          leading: const Icon(Icons.check_circle_outline),
          title: Text('${event.source} feed'),
          subtitle: Text(stamp(c, event.time)),
        ),
    ],
  );
}
