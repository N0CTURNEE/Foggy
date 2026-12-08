import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/storage/history_repository.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utilities/formatters.dart';
import '../../shared/widgets/sx_widgets.dart';
import 'history_detail_screen.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  Future<void> _clearAll(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear all history?'),
        content: const Text(
            'All entries will be deleted, together with the saved encoded texts, decrypted files and saved keys on this phone.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Clear all', style: TextStyle(color: SX.danger))),
        ],
      ),
    );
    if (ok == true) {
      await ref.read(historyRepositoryProvider).clear();
      ref.invalidate(historyProvider);
    }
  }

                                                                           
  void _openEntry(BuildContext context, HistoryEntry e) {
    Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => HistoryDetailScreen(entry: e)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(historyProvider);
    final hasEntries =
        history.maybeWhen(data: (l) => l.isNotEmpty, orElse: () => false);
    return Scaffold(
      body: AuroraBackground(
        child: SafeArea(
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 12, 8),
              child: Row(children: [
                IconButton(
                  tooltip: 'Back',
                  icon: const Icon(Icons.arrow_back_rounded),
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
                const Expanded(
                  child: Text('History',
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
                ),
                TextButton.icon(
                  onPressed: hasEntries ? () => _clearAll(context, ref) : null,
                  icon: Icon(Icons.delete_sweep_rounded,
                      size: 20, color: hasEntries ? SX.danger : SX.muted),
                  label: Text('Clear all',
                      style: TextStyle(
                          color: hasEntries ? SX.danger : SX.muted,
                          fontWeight: FontWeight.w700)),
                ),
              ]),
            ),
            Expanded(
              child: history.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, __) => const Center(child: Text('Could not load history.')),
                data: (entries) => entries.isEmpty
                    ? const Center(
                        child: Text('No operations yet.',
                            style: TextStyle(color: SX.muted)))
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
                        itemCount: entries.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (_, i) {
                          final e = entries[i];
                          final c = e.wasEncrypt ? SX.cyan : SX.mint;
                          return GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => _openEntry(context, e),
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: SX.surface.withValues(alpha: 0.85),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: SX.stroke),
                              ),
                              child: Row(children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: c.withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Icon(
                                      e.wasEncrypt
                                          ? Icons.lock_rounded
                                          : Icons.lock_open_rounded,
                                      color: c),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(e.fileName,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                                fontWeight: FontWeight.w700)),
                                        const SizedBox(height: 3),
                                        Text(
                                            '${e.wasEncrypt ? 'Encoded' : 'Decoded'} · ${Formatters.fileSize(e.sizeBytes)} · ${Formatters.dateTime(e.date.toLocal())}',
                                            style: const TextStyle(
                                                color: SX.muted, fontSize: 12)),
                                      ]),
                                ),
                                Icon(
                                  e.success
                                      ? Icons.check_circle_rounded
                                      : Icons.error_rounded,
                                  color: e.success ? SX.mint : SX.danger,
                                ),
                                const SizedBox(width: 4),
                                const Icon(Icons.chevron_right_rounded,
                                    color: SX.muted),
                              ]),
                            ),
                          );
                        },
                      ),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
