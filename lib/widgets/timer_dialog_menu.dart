import 'package:flutter/material.dart';
import '../providers/radio_player.dart';
import 'package:provider/provider.dart';

class TimerDialogMenu extends StatelessWidget {
  final BuildContext context;

  TimerDialogMenu(this.context);

  void _setTimer(BuildContext ctx, Duration duration, String label) {
    Provider.of<RPlayer>(context, listen: false).stopRadioAfter(duration);
    Navigator.of(ctx).pop(); // Close dialog
    Navigator.of(context).pop(); // Close drawer
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      content: Text('Aplicația se va închide în $label.'),
    ));
  }

  @override
  Widget build(BuildContext ctx) {
    final times = [
      {'label': '1 min', 'duration': const Duration(seconds: 60)},
      {'label': '5 min', 'duration': const Duration(minutes: 5)},
      {'label': '15 min', 'duration': const Duration(minutes: 15)},
      {'label': '30 min', 'duration': const Duration(minutes: 30)},
      {'label': '1 oră', 'duration': const Duration(minutes: 60)},
      {'label': '2 ore', 'duration': const Duration(hours: 2)},
    ];

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.timer_outlined, size: 48, color: Theme.of(ctx).colorScheme.primary),
            const SizedBox(height: 16),
            Text(
              "Alegeți perioada",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Theme.of(ctx).colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "Radio-ul se va opri automat.",
              style: TextStyle(color: Theme.of(ctx).colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 24),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              alignment: WrapAlignment.center,
              children: times.map((t) {
                return ActionChip(
                  label: Text(
                    t['label'] as String,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  onPressed: () => _setTimer(ctx, t['duration'] as Duration, t['label'] as String),
                  backgroundColor: Theme.of(ctx).colorScheme.secondaryContainer,
                  labelStyle: TextStyle(color: Theme.of(ctx).colorScheme.onSecondaryContainer),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                );
              }).toList(),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: FilledButton.tonal(
                style: FilledButton.styleFrom(
                  backgroundColor: Theme.of(ctx).colorScheme.errorContainer,
                  foregroundColor: Theme.of(ctx).colorScheme.onErrorContainer,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: () {
                  Provider.of<RPlayer>(context, listen: false).cancelStopRadioAfter();
                  Navigator.of(ctx).pop();
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    content: const Text('Timer anulat. Aplicația nu se va mai închide.'),
                  ));
                },
                child: const Text('Anulați Timerul', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
