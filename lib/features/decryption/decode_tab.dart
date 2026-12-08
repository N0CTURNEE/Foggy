import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/errors/app_exceptions.dart';
import '../../core/file_system/crypto_service.dart';
import '../../core/file_system/file_metadata.dart';
import '../../core/file_system/media_saver.dart';
import '../../core/storage/cleanup.dart';
import '../../core/storage/history_repository.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utilities/formatters.dart';
import '../../shared/widgets/file_preview.dart';
import '../../shared/widgets/sx_widgets.dart';

enum _Phase { form, busy, done }

class DecodeTab extends ConsumerStatefulWidget {
  const DecodeTab({super.key});
  @override
  ConsumerState<DecodeTab> createState() => _DecodeTabState();
}

class _DecodeTabState extends ConsumerState<DecodeTab>
    with AutomaticKeepAliveClientMixin {
  final _title = TextEditingController();
  final _key = TextEditingController();
  bool _obscure = true;
  _Phase _phase = _Phase.form;
  double _fraction = 0;
  String? _error;
  String? _resultPath;
  String? _importedPath;                                        
  String? _importedName;
  int _importedSize = 0;
  bool _picking = false;                                              

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _key.addListener(() => setState(() {}));
    WidgetsBinding.instance.addPostFrameCallback((_) => _recoverPick());
  }

                                                                              
                                                          
  Future<void> _recoverPick() async {
    try {
      final x = await MediaSaver.takeLostPick('decode');
      if (x == null || !mounted) return;
      final f = await FileSelectionService.fromRecovered(x);
      if (!mounted) return;
      setState(() {
        _importedPath = f.path;
        _importedName = f.name;
        _importedSize = f.sizeBytes;
        _error = null;
      });
    } on PlatformException catch (e) {
      _toast('Could not open that file: ${e.message ?? e.code}');
    } catch (_) {}
  }

  @override
  void dispose() {
    _title.dispose();
    _key.dispose();
    super.dispose();
  }

  bool get _hasMessage => _importedPath != null;
  bool get _canDecode => _hasMessage && _key.text.trim().isNotEmpty;

                                                           
  Future<void> _pasteKey() async {
    final d = await Clipboard.getData(Clipboard.kTextPlain);
    final t = d?.text?.trim() ?? '';
    if (t.isEmpty) {
      _toast('Clipboard is empty.');
      return;
    }
    setState(() => _key.text = t);
    HapticFeedback.selectionClick();
  }

  Future<void> _importTxt() async {
    if (_picking) return;
                                                                            
                                                                           
                                                  
    setState(() => _picking = true);
    try {
                                                                        
      final f = await FileSelectionService().pickAnyFile(target: 'decode');
      if (f == null || !mounted) return;
      if (_importedPath != null && _importedPath != f.path) {
        Cleanup.deletePicked(_importedPath);
      }
      setState(() {
        _importedPath = f.path;
        _importedName = f.name;
        _importedSize = f.sizeBytes;
        _error = null;
      });
    } on PlatformException catch (e) {
      _toast('Could not open that file: ${e.message ?? e.code}');
    } catch (_) {
      _toast('Could not open that file.');
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  Future<void> _decode() async {
    final crypto = ref.read(cryptoServiceProvider);
    FocusScope.of(context).unfocus();
                                                                               
    if (crypto.isBusy) {
      setState(() => _error = BusyException().message);
      return;
    }
    setState(() { _phase = _Phase.busy; _fraction = 0; _error = null; });
    final history = ref.read(historyRepositoryProvider);
    final label = _title.text.trim();
    try {
      final rawPath = await crypto.decodeFromText(
            textFilePath: _importedPath!,
            password: _key.text.trim(),
            onProgress: (p) {
              if (mounted) setState(() => _fraction = p.fraction);
            },
          );
                                                                           
                                                                             
                                                                       
      var path = rawPath;
      try {
        path = await history.storeFile(rawPath);
        final name = path.split('/').last;
        int size = 0;
        try { size = await File(path).length(); } catch (_) {}
        await history.add(HistoryEntry(
            fileName: label.isEmpty ? name : label, type: kindOfPath(path).name,
            sizeBytes: size, date: DateTime.now(), wasEncrypt: false, success: true,
            resultPath: path));
      } catch (_) {}
      if (mounted) ref.invalidate(historyProvider);
      await Cleanup.deletePicked(_importedPath);
      HapticFeedback.mediumImpact();
      if (mounted) setState(() { _phase = _Phase.done; _resultPath = path; _saved = false; });
    } on OperationCancelledException {
      if (mounted) setState(() => _phase = _Phase.form);
    } on BusyException catch (e) {
      if (mounted) setState(() { _phase = _Phase.form; _error = e.message; });
    } catch (e) {
      await history.tryAdd(HistoryEntry(
          fileName: label.isEmpty ? 'Decode failed' : label, type: 'file',
          sizeBytes: 0, date: DateTime.now(), wasEncrypt: false, success: false));
      if (mounted) ref.invalidate(historyProvider);
      if (mounted) {
        setState(() {
          _phase = _Phase.form;
          _error = e is SaltyxException
              ? e.message
              : 'Could not decode. Check the message and the key.';
        });
      }
    }
  }

  bool _saving = false;
  bool _saved = false;

  Future<void> _save() async {
    final path = _resultPath;
    if (path == null || _saving) return;
    setState(() => _saving = true);
    try {
      final where = await MediaSaver.save(path);
      if (where == 'cancelled') return;
      HapticFeedback.mediumImpact();
      if (mounted) setState(() => _saved = true);
      _toast(where == 'gallery'
          ? 'Saved to your Gallery ✓'
          : where == 'picker' ? 'File saved ✓' : 'Saved to Downloads ✓');
    } catch (_) {
      _toast('Could not save the file. Check storage space and permissions.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _reset() {
                                                                          
    Cleanup.deletePicked(_importedPath);
    setState(() {
      _phase = _Phase.form; _resultPath = null; _saved = false;
      _title.clear(); _key.clear();
      _importedPath = null; _importedName = null;
    });
  }

  void _toast(String m) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 350),
      switchInCurve: Curves.easeOutCubic,
      transitionBuilder: (c, a) => FadeTransition(
        opacity: a,
        child: SlideTransition(
          position: Tween(begin: const Offset(0, 0.04), end: Offset.zero).animate(a),
          child: c,
        ),
      ),
      child: switch (_phase) {
        _Phase.form => _form(),
        _Phase.busy => _busy(),
        _Phase.done => _done(),
      },
    );
  }

  Widget _form() {
    return Column(key: const ValueKey('form'), children: [
      GlassCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          TextField(
            controller: _title,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(labelText: 'Title (Optional)'),
          ),
          const SizedBox(height: 16),
          _importZone(),
          const SizedBox(height: 16),
          TextField(
            controller: _key,
            obscureText: _obscure,
            autocorrect: false,
            enableSuggestions: false,
            decoration: InputDecoration(
              labelText: 'Key *',
              suffixIcon: Row(mainAxisSize: MainAxisSize.min, children: [
                IconButton(
                  tooltip: 'Paste key',
                  icon: const Icon(Icons.content_paste_rounded, color: SX.mint),
                  onPressed: _pasteKey,
                ),
                IconButton(
                  tooltip: _obscure ? 'Show key' : 'Hide key',
                  icon: Icon(
                      _obscure ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                      color: SX.muted),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
              ]),
            ),
          ),
          const SizedBox(height: 8),
          const Padding(
            padding: EdgeInsets.only(left: 6),
            child: Text('Enter or paste the same key used for encoding',
                style: TextStyle(color: SX.muted, fontSize: 12.5)),
          ),
          if (_error != null) ...[
            const SizedBox(height: 14),
            ErrorBox(_error!),
          ],
          const SizedBox(height: 20),
          GradientButton(
            label: 'DECODE',
            icon: Icons.lock_open_rounded,
            gradient: SX.decodeGradient,
            onPressed: _canDecode ? _decode : null,
          ),
        ]),
      ),
      const SizedBox(height: 18),
      const InfoBox(
          text:
              'Make sure you\'re using the exact same key that was used to encode the file. Any difference will result in decoding failure.'),
    ]);
  }

                                                                                
  Widget _importZone() {
    final has = _importedPath != null;
    final accent = has ? SX.mint : SX.cyan;
    return Semantics(
      button: true,
      enabled: !_picking,
      label: has
          ? 'Selected file ${_importedName ?? 'encoded.txt'}. Tap to change'
          : 'Import the encoded .txt file',
      excludeSemantics: true,
      onTap: _picking ? null : _importTxt,
      child: GestureDetector(
      onTap: _picking ? null : _importTxt,
      child: CustomPaint(
        painter: DashedBorder(color: has ? SX.mint : SX.mint.withValues(alpha: 0.55)),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          width: double.infinity,
          constraints: BoxConstraints(minHeight: has ? 110 : 170),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            color: (has ? SX.mint : accent).withValues(alpha: 0.05),
          ),
          child: _picking
              ? _importPreparing()
              : (has ? _importFilled() : _importEmpty()),
        ),
      ),
    ));
  }

  Widget _importPreparing() => const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
                width: 38,
                height: 38,
                child: CircularProgressIndicator(strokeWidth: 3)),
            SizedBox(height: 14),
            Text('Preparing file…',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
            SizedBox(height: 4),
            Text('Large files can take a minute',
                style: TextStyle(color: SX.muted, fontSize: 12.5)),
          ]);

  Widget _importEmpty() => Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: const BoxDecoration(
                shape: BoxShape.circle, gradient: SX.decodeGradient),
            child: const Icon(Icons.upload_file_rounded, color: SX.bg, size: 32),
          ),
          const SizedBox(height: 14),
          const Text('Tap to import .txt *',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          const SizedBox(height: 4),
          const Text('Choose the encoded message file',
              style: TextStyle(color: SX.muted, fontSize: 12.5)),
        ],
      );

  Widget _importFilled() => Row(children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: SX.decodeGradient,
          ),
          child: const Icon(Icons.description_rounded, color: SX.bg, size: 32),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(_importedName ?? 'encoded.txt',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text(Formatters.fileSize(_importedSize),
                style: const TextStyle(color: SX.mint, fontSize: 12.5)),
            const SizedBox(height: 2),
            const Text('Tap to change',
                style: TextStyle(color: SX.muted, fontSize: 11.5)),
          ]),
        ),
        IconButton(
          tooltip: 'Remove file',
          icon: const Icon(Icons.close_rounded, color: SX.muted),
          onPressed: () {
            Cleanup.deletePicked(_importedPath);
            setState(() {
              _importedPath = null;
              _importedName = null;
            });
          },
        ),
      ]);

  Widget _busy() => GlassCard(
        key: const ValueKey('busy'),
        padding: const EdgeInsets.symmetric(vertical: 44, horizontal: 20),
        child: SizedBox(
          width: double.infinity,
          child: Column(children: [
            ProgressRing(
              fraction: _fraction,
              gradient: SX.decodeGradient,
              label: _fraction <= 0 ? 'Checking your key…' : 'Decoding…',
            ),
            const SizedBox(height: 26),
            TextButton(
              onPressed: () => ref.read(cryptoServiceProvider).cancel(),
              child: const Text('Cancel', style: TextStyle(color: SX.muted)),
            ),
          ]),
        ),
      );

  Widget _done() {
    final path = _resultPath!;
    return Column(key: const ValueKey('done'), children: [
      GlassCard(
        borderColor: SX.mint.withValues(alpha: 0.5),
        child: Column(children: [
          const SizedBox(height: 6),
          const SuccessBadge(),
          const SizedBox(height: 18),
          const Text('Decoded successfully!',
              style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800)),
          if (_title.text.trim().isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(_title.text.trim(), style: const TextStyle(color: SX.muted)),
          ],
          const SizedBox(height: 20),
          FilePreview(path: path),
          const SizedBox(height: 20),
          GradientButton(
            label: _saved ? 'SAVED' : (_saving ? 'SAVING…' : 'SAVE'),
            icon: Icons.download_rounded,
            gradient: SX.decodeGradient,
            onPressed: _saving ? null : _save,
          ),
          const SizedBox(height: 6),
          TextButton(
            onPressed: _reset,
            child: const Text('Done',
                style: TextStyle(color: SX.muted)),
          ),
        ]),
      ),
    ]);
  }
}
