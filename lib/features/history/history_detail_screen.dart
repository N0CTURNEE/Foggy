import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/file_system/media_saver.dart';
import '../../core/storage/history_repository.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utilities/formatters.dart';
import '../../shared/widgets/file_preview.dart';
import '../../shared/widgets/sx_widgets.dart';

                           
                                                                                  
                                                      
class HistoryDetailScreen extends ConsumerWidget {
  final HistoryEntry entry;
  const HistoryDetailScreen({super.key, required this.entry});

                                                                 
  Future<void> _deleteItem(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete this item?'),
        content: Text(entry.wasEncrypt
            ? 'The saved encoded text and the saved key (if any) will be deleted from this phone.'
            : 'The decrypted file saved in History will be deleted from this phone.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Delete', style: TextStyle(color: SX.danger))),
        ],
      ),
    );
    if (ok != true) return;
    await ref.read(historyRepositoryProvider).remove(entry);
    ref.invalidate(historyProvider);
    if (context.mounted) Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = entry.wasEncrypt ? SX.cyan : SX.mint;
    return Scaffold(
      body: AuroraBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Row(children: [
                IconButton(
                  tooltip: 'Back',
                  icon: const Icon(Icons.arrow_back_rounded),
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
                Expanded(
                  child: Text(entry.wasEncrypt ? 'Encoded item' : 'Decoded item',
                      style: const TextStyle(
                          fontSize: 24, fontWeight: FontWeight.w800)),
                ),
                IconButton(
                  tooltip: 'Delete this item',
                  icon: const Icon(Icons.delete_outline_rounded, color: SX.danger),
                  onPressed: () => _deleteItem(context, ref),
                ),
              ]),
              const SizedBox(height: 16),
              GlassCard(
                borderColor: c.withValues(alpha: 0.4),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(entry.fileName,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 6),
                  Text(
                      '${Formatters.fileSize(entry.sizeBytes)} · ${Formatters.dateTime(entry.date.toLocal())}',
                      style: const TextStyle(color: SX.muted, fontSize: 12.5)),
                  const SizedBox(height: 20),
                  if (!entry.hasContent)
                    _NoContentBody(entry: entry)
                  else if (entry.wasEncrypt)
                    _EncodedBody(entry: entry)
                  else
                    _DecodedBody(entry: entry),
                ]),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

void _toast(BuildContext context, String m) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
}

class _Missing extends StatelessWidget {
  const _Missing();
  @override
  Widget build(BuildContext context) => const InfoBox(
        icon: Icons.warning_amber_rounded,
        color: Color(0xFFFFB454),
        text: 'This file is no longer available on the device.',
      );
}

                                                                           

                                                                           
                                                                             
class _NoContentBody extends StatelessWidget {
  final HistoryEntry entry;
  const _NoContentBody({required this.entry});

  Widget _row(String k, String v, [Color? vc]) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(width: 84, child: Text(k, style: const TextStyle(color: SX.muted))),
          Expanded(
              child: Text(v,
                  style: TextStyle(fontWeight: FontWeight.w600, color: vc))),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final c = entry.wasEncrypt ? SX.cyan : SX.mint;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _row('Action', entry.wasEncrypt ? 'Encoded' : 'Decoded', c),
      _row('Type', entry.type),
      _row('Size', Formatters.fileSize(entry.sizeBytes)),
      _row('Date', Formatters.dateTime(entry.date.toLocal())),
      _row('Status', entry.success ? 'Successful' : 'Failed',
          entry.success ? SX.mint : SX.danger),
      const SizedBox(height: 16),
      InfoBox(
        icon: Icons.info_rounded,
        text: entry.success
            ? 'This item was created before History started keeping files, so its '
                'file${entry.wasEncrypt ? ' and key are' : ' is'} not available. '
                'New items are fully available here.'
            : 'This operation failed, so there is no file to show.',
      ),
    ]);
  }
}

                                                                           

class _EncodedBody extends StatefulWidget {
  final HistoryEntry entry;
  const _EncodedBody({required this.entry});
  @override
  State<_EncodedBody> createState() => _EncodedBodyState();
}

class _EncodedBodyState extends State<_EncodedBody> {
  bool _showKey = false;
  bool _keyCopied = false;
  bool _forgotten = false;

  String? get _savedKey => _forgotten ? null : widget.entry.key;

  Future<void> _forgetKey() async {
    final container = ProviderScope.containerOf(context);
    await container.read(historyRepositoryProvider).removeKey(widget.entry);
    if (!mounted) return;
    container.invalidate(historyProvider);
    setState(() { _forgotten = true; _showKey = false; });
    _toast(context, 'Saved key removed from this phone ✓');
  }
  late final Future<bool> _exists = File(widget.entry.encodedPath!).exists();

  String get _path => widget.entry.encodedPath!;

  Future<void> _copyKey() async {
    final k = _savedKey;
    if (k == null) return;
    await Clipboard.setData(ClipboardData(text: k));
    HapticFeedback.mediumImpact();
    if (!mounted) return;
    setState(() => _keyCopied = true);
    _toast(context, 'Key copied');
  }

  bool _downloading = false;
  bool _downloaded = false;

  Future<void> _download() async {
    if (_downloading) return;
    setState(() => _downloading = true);
    final t = widget.entry.fileName.replaceAll(RegExp(r'[^\w\-. ]'), '_');
    final name = '${t.isEmpty ? 'foggy_encoded' : t}_'
        '${widget.entry.date.millisecondsSinceEpoch ~/ 1000}.txt';
    try {
                                                                               
                                                           
      final where = await MediaSaver.save(_path, name: name);
      if (where == 'cancelled') return;
      HapticFeedback.mediumImpact();
      if (mounted) {
        setState(() => _downloaded = true);
        _toast(context, where == 'picker' ? 'File saved ✓' : 'Saved to Downloads ✓');
      }
    } catch (_) {
                                           
      try {
        final size = await File(_path).length();
        if (size > 200 * 1024 * 1024) {
          if (mounted) _toast(context, 'File is very large to save this way.');
          return;
        }
        final saved = await FilePicker.platform.saveFile(
          dialogTitle: 'Save encoded file',
          fileName: name,
          bytes: await File(_path).readAsBytes(),
        );
        if (saved != null) {
          HapticFeedback.mediumImpact();
          if (mounted) {
            setState(() => _downloaded = true);
            _toast(context, 'Saved ✓');
          }
        }
      } catch (_) {
        if (mounted) _toast(context, 'Could not save the file.');
      }
    } finally {
      if (mounted) setState(() => _downloading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _exists,
      builder: (_, snap) {
        if (!snap.hasData) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 30),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        if (snap.data != true) return const _Missing();
        final key = _savedKey;
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Encoded text',
              style: TextStyle(fontWeight: FontWeight.w700, color: SX.cyan)),
          const SizedBox(height: 8),
          _textPreview(),
          const SizedBox(height: 20),
          const Text('Key',
              style: TextStyle(fontWeight: FontWeight.w700, color: SX.cyan)),
          const SizedBox(height: 8),
          if (key == null)
            const InfoBox(text: 'The key of this item was not saved.')
          else
            _keyBox(key),
          const SizedBox(height: 20),
          GradientButton(
            label: _downloaded
                ? 'SAVED'
                : (_downloading ? 'SAVING…' : 'DOWNLOAD TEXT FILE'),
            icon: Icons.download_rounded,
            gradient: SX.decodeGradient,
            onPressed: _downloading ? null : _download,
          ),
          if (key != null) ...[
            const SizedBox(height: 12),
            SoftButton(
              label: _keyCopied ? 'Key copied' : 'Copy key',
              icon: Icons.key_rounded,
              color: SX.cyan,
              onPressed: _copyKey,
            ),
            const SizedBox(height: 12),
            SoftButton(
              label: 'Forget saved key',
              icon: Icons.delete_outline_rounded,
              color: SX.danger,
              onPressed: _forgetKey,
            ),
          ],
        ]);
      },
    );
  }

                                                                          
  Widget _textPreview() => FutureBuilder<String>(
        future: File(_path).openRead(0, 400).transform(utf8.decoder).join(),
        builder: (_, s) => Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: SX.bg.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: SX.stroke),
          ),
          child: Text('${s.data ?? ''}…',
              maxLines: 6,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  fontFamily: 'monospace', fontSize: 12, color: SX.muted, height: 1.4)),
        ),
      );

  Widget _keyBox(String key) => Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
        decoration: BoxDecoration(
          color: SX.bg.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: SX.stroke),
        ),
        child: Row(children: [
          Expanded(
            child: SelectableText(
              _showKey ? key : '•' * key.length.clamp(6, 24).toInt(),
              style: const TextStyle(
                  fontFamily: 'monospace', fontSize: 15, fontWeight: FontWeight.w700),
            ),
          ),
          IconButton(
            tooltip: _showKey ? 'Hide key' : 'Show key',
            icon: Icon(
                _showKey ? Icons.visibility_rounded : Icons.visibility_off_rounded,
                color: SX.muted),
            onPressed: () => setState(() => _showKey = !_showKey),
          ),
        ]),
      );
}

                                                                           

class _DecodedBody extends StatefulWidget {
  final HistoryEntry entry;
  const _DecodedBody({required this.entry});
  @override
  State<_DecodedBody> createState() => _DecodedBodyState();
}

class _DecodedBodyState extends State<_DecodedBody> {
  bool _saving = false;
  bool _saved = false;
  late final bool _exists = File(widget.entry.resultPath!).existsSync();

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      final where = await MediaSaver.save(widget.entry.resultPath!);
      if (where == 'cancelled') return;
      HapticFeedback.mediumImpact();
      if (mounted) setState(() => _saved = true);
      if (mounted) {
        _toast(context,
            where == 'gallery'
                ? 'Saved to your Gallery ✓'
                : where == 'picker' ? 'File saved ✓' : 'Saved to Downloads ✓');
      }
    } catch (_) {
      if (mounted) {
        _toast(context, 'Could not save the file. Check storage space and permissions.');
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_exists) return const _Missing();
    return Column(children: [
      FilePreview(path: widget.entry.resultPath!),
      const SizedBox(height: 20),
      GradientButton(
        label: _saved ? 'SAVED' : (_saving ? 'SAVING…' : 'SAVE'),
        icon: Icons.download_rounded,
        gradient: SX.decodeGradient,
        onPressed: _saving ? null : _save,
      ),
    ]);
  }
}
