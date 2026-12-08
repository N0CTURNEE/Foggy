import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/crypto/crypto_params.dart';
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

final _pickerProvider = Provider<FileSelectionService>((_) => FileSelectionService());

enum _Phase { form, busy, done }

class EncodeTab extends ConsumerStatefulWidget {
  const EncodeTab({super.key});
  @override
  ConsumerState<EncodeTab> createState() => _EncodeTabState();
}

class _EncodeTabState extends ConsumerState<EncodeTab>
    with AutomaticKeepAliveClientMixin {
  final _title = TextEditingController();
  final _key = TextEditingController();
  FileMeta? _file;
  bool _obscure = true;
  _Phase _phase = _Phase.form;
  double _fraction = 0;
  String? _error;
  EncodedResult? _result;
  String _usedKey = '';
  bool _downloading = false;
  bool _saveKey = false;                                                 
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
      final x = await MediaSaver.takeLostPick('encode');
      if (x == null || !mounted) return;
      final meta = await FileSelectionService.fromRecovered(x);
      if (!mounted) return;
      setState(() { _file = meta; _error = null; });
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

  bool get _canEncode => _file != null && _key.text.trim().length >= CryptoParams.minPasswordLength;

                                  

  Future<void> _pickFile() async {
    final type = await showModalBottomSheet<String>(
      context: context,
      builder: (_) => const _PickSheet(),
    );
    if (type == null) return;
    final svc = ref.read(_pickerProvider);
    setState(() => _picking = true);
    try {
      final meta = switch (type) {
        'image' => await svc.pickImage(target: 'encode'),
        'video' => await svc.pickVideo(target: 'encode'),
        _ => await svc.pickAnyFile(target: 'encode'),
      };
      if (meta != null && mounted) {
        final old = _file?.path;
        setState(() { _file = meta; _error = null; });
        if (old != null && old != meta.path) Cleanup.deletePicked(old);
      }
    } on PlatformException catch (e) {
      _toast('Could not open that file: ${e.message ?? e.code}');
    } catch (_) {
      _toast('Could not open that file.');
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  void _generateKey() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnpqrstuvwxyz23456789';
    final r = Random.secure();
    final k = List.generate(16, (_) => chars[r.nextInt(chars.length)]).join();
    setState(() {
      _key.text = k;
      _obscure = false;
    });
  }

  Future<void> _encode() async {
    final f = _file!;
    final pw = _key.text.trim();
    final crypto = ref.read(cryptoServiceProvider);
    FocusScope.of(context).unfocus();
                                                                               
    if (crypto.isBusy) {
      setState(() => _error = BusyException().message);
      return;
    }
    setState(() { _phase = _Phase.busy; _fraction = 0; _error = null; });
    final history = ref.read(historyRepositoryProvider);
    final label = _title.text.trim().isEmpty ? f.name : _title.text.trim();
    final keepKey = _saveKey;
    try {
      final res = await crypto.encodeToText(
            inputPath: f.path,
            contentType: f.contentType,
            originalName: f.name,
            mimeType: f.mimeType,
            password: pw,
            onProgress: (p) {
              if (mounted) setState(() => _fraction = p.fraction);
            },
          );
                                                                              
                                                                             
                                                                       
      var storedPath = res.textPath;
      try {
        storedPath = await history.storeFile(res.textPath);
        await history.add(HistoryEntry(
            fileName: label, type: f.contentType.name, sizeBytes: f.sizeBytes,
            date: DateTime.now(), wasEncrypt: true, success: true,
            encodedPath: storedPath, key: keepKey ? pw : null));
      } catch (_) {}
      if (mounted) ref.invalidate(historyProvider);
                                                                              
      await Cleanup.deletePicked(f.path);
      if (mounted) {
        setState(() {
          _phase = _Phase.done;
          _result = EncodedResult(storedPath, res.chars);
          _usedKey = pw;
        });
      }
    } on OperationCancelledException {
      if (mounted) setState(() => _phase = _Phase.form);
    } on BusyException catch (e) {
      if (mounted) setState(() { _phase = _Phase.form; _error = e.message; });
    } catch (e) {
      await history.tryAdd(HistoryEntry(
          fileName: label, type: f.contentType.name, sizeBytes: f.sizeBytes,
          date: DateTime.now(), wasEncrypt: true, success: false));
      if (mounted) ref.invalidate(historyProvider);
      if (mounted) {
        setState(() {
          _phase = _Phase.form;
          _error = e is SaltyxException ? e.message : 'Something went wrong. Please try again.';
        });
      }
    }
  }

  Future<void> _shareFile() async {
    final title = _title.text.trim();
    await Share.shareXFiles(
      [XFile(_result!.textPath, mimeType: 'text/plain')],
      subject: title.isEmpty ? 'Foggy encoded file' : title,
    );
  }

                                                                             
  Future<void> _download() async {
    if (_downloading) return;
    final r = _result!;
    setState(() => _downloading = true);
    final t = _title.text.trim().replaceAll(RegExp(r'[^\w\-. ]'), '_');
    final name =
        '${t.isEmpty ? 'foggy_encoded' : t}_${DateTime.now().millisecondsSinceEpoch ~/ 1000}.txt';
    try {
      if (!await File(r.textPath).exists()) {
        _toast('The encoded file is missing. Please encode again.');
        return;
      }
      final where = await MediaSaver.save(r.textPath, name: name);
      if (where == 'cancelled') return;                                    
      HapticFeedback.mediumImpact();
      _toast(where == 'picker' ? 'File saved ✓' : 'Saved to Downloads: $name');
    } on PlatformException catch (e) {
      _toast('Could not save: ${e.message ?? e.code}');
    } catch (_) {
      _toast('Could not save the file. Try "Share as text file".');
    } finally {
      if (mounted) setState(() => _downloading = false);
    }
  }

  void _reset() {
                                                                               
    Cleanup.deletePicked(_file?.path);
    setState(() {
      _phase = _Phase.form; _result = null; _file = null;
      _title.clear(); _key.clear(); _usedKey = '';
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
          _dropZone(),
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
                  tooltip: 'Generate a strong key',
                  icon: const Icon(Icons.auto_awesome_rounded, color: SX.cyan),
                  onPressed: _generateKey,
                ),
                IconButton(
                  tooltip: _obscure ? 'Show key' : 'Hide key',
                  icon: Icon(_obscure
                      ? Icons.visibility_off_rounded
                      : Icons.visibility_rounded, color: SX.muted),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
              ]),
            ),
          ),
          const SizedBox(height: 10),
          _strength(),
          const SizedBox(height: 6),
          const Padding(
            padding: EdgeInsets.only(left: 6),
            child: Text(
                'At least ${CryptoParams.minPasswordLength} characters · share this key with the recipient',
                style: TextStyle(color: SX.muted, fontSize: 12.5)),
          ),
          const SizedBox(height: 4),
          CheckboxListTile(
            value: _saveKey,
            onChanged: (v) => setState(() => _saveKey = v ?? false),
            dense: true,
            contentPadding: const EdgeInsets.only(left: 2),
            controlAffinity: ListTileControlAffinity.leading,
            activeColor: SX.cyan,
            title: const Text('Save key in History',
                style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
            subtitle: const Text(
                'Off by default. The saved key is stored unencrypted on this phone.',
                style: TextStyle(color: SX.muted, fontSize: 11.5)),
          ),
          if (_error != null) ...[
            const SizedBox(height: 14),
            ErrorBox(_error!),
          ],
          const SizedBox(height: 20),
          GradientButton(
            label: 'ENCODE',
            icon: Icons.lock_rounded,
            onPressed: _canEncode ? _encode : null,
          ),
        ]),
      ),
      const SizedBox(height: 18),
      const InfoBox(
          text:
              'The recipient needs the exact same key to decode your file. Share it securely through a different channel.'),
    ]);
  }

  Widget _dropZone() {
    final f = _file;
    return Semantics(
      button: true,
      enabled: !_picking,
      label: f == null
          ? 'Choose a file to encode'
          : 'Selected file ${f.name}. Tap to change',
      excludeSemantics: true,
      onTap: _picking ? null : _pickFile,
      child: GestureDetector(
      onTap: _picking ? null : _pickFile,
      child: CustomPaint(
        painter: DashedBorder(color: f == null ? SX.cyan.withValues(alpha: 0.55) : SX.mint),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 150),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            color: (f == null ? SX.cyan : SX.mint).withValues(alpha: 0.05),
          ),
          child: _picking ? _dropPreparing() : (f == null ? _dropEmpty() : _dropFilled(f)),
        ),
      ),
    ));
  }

  Widget _dropPreparing() => const Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        SizedBox(width: 38, height: 38, child: CircularProgressIndicator(strokeWidth: 3)),
        SizedBox(height: 14),
        Text('Preparing file…', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
        SizedBox(height: 4),
        Text('Large files can take a minute',
            style: TextStyle(color: SX.muted, fontSize: 12.5)),
      ]);

  Widget _dropEmpty() => Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Container(
          width: 60,
          height: 60,
          decoration: const BoxDecoration(shape: BoxShape.circle, gradient: SX.encodeGradient),
          child: const Icon(Icons.cloud_upload_rounded, color: SX.bg, size: 30),
        ),
        const SizedBox(height: 14),
        const Text('Tap to upload *',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
        const SizedBox(height: 4),
        const Text('Image · Video · Audio · any file',
            style: TextStyle(color: SX.muted, fontSize: 12.5)),
      ]);

  Widget _dropFilled(FileMeta f) {
    final kind = kindOfPath(f.name);
    return Row(children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: SizedBox(
          width: 68,
          height: 68,
          child: kind == PreviewKind.image
              ? Image.file(File(f.path), fit: BoxFit.cover, cacheWidth: 200,
                  errorBuilder: (_, __, ___) => _kindIcon(kind))
              : _kindIcon(kind),
        ),
      ),
      const SizedBox(width: 14),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(f.name, maxLines: 2, overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(Formatters.fileSize(f.sizeBytes),
              style: const TextStyle(color: SX.mint, fontSize: 12.5)),
        ]),
      ),
      IconButton(
        tooltip: 'Remove file',
        icon: const Icon(Icons.close_rounded, color: SX.muted),
        onPressed: () {
          Cleanup.deletePicked(f.path);
          setState(() => _file = null);
        },
      ),
    ]);
  }

  Widget _kindIcon(PreviewKind k) => Container(
        decoration: const BoxDecoration(gradient: SX.decodeGradient),
        child: Icon(iconForKind(k), color: SX.bg, size: 32),
      );

  Widget _strength() {
    final k = _key.text;
    var score = 0;
    if (k.length >= CryptoParams.minPasswordLength) score++;
    if (k.length >= 14) score++;
    if (RegExp(r'[A-Z]').hasMatch(k) && RegExp(r'[a-z]').hasMatch(k)) score++;
    if (RegExp(r'\d').hasMatch(k) || RegExp(r'[^\w\s]').hasMatch(k)) score++;
    if (k.isEmpty) score = 0;
    const colors = [SX.stroke, SX.danger, Color(0xFFFFB454), SX.cyan, SX.mint];
    return Row(children: List.generate(4, (i) => Expanded(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        height: 4,
        margin: EdgeInsets.only(right: i == 3 ? 0 : 6),
        decoration: BoxDecoration(
          color: i < score ? colors[score] : SX.stroke,
          borderRadius: BorderRadius.circular(4),
        ),
      ),
    )));
  }

  Widget _busy() => GlassCard(
        key: const ValueKey('busy'),
        padding: const EdgeInsets.symmetric(vertical: 44, horizontal: 20),
        child: SizedBox(
          width: double.infinity,
          child: Column(children: [
            ProgressRing(
              fraction: _fraction,
              label: _fraction <= 0 ? 'Securing your key…' : 'Encoding…',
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
    final r = _result!;
    return Column(key: const ValueKey('done'), children: [
      GlassCard(
        borderColor: SX.mint.withValues(alpha: 0.5),
        child: Column(children: [
          const SizedBox(height: 6),
          const SuccessBadge(),
          const SizedBox(height: 18),
          const Text('Encoded successfully!',
              style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          Text('${Formatters.fileSize(r.chars)} of encrypted text',
              style: const TextStyle(color: SX.muted)),
          const SizedBox(height: 20),
          _previewBox(r),
          const SizedBox(height: 20),
          GradientButton(
            label: _downloading ? 'SAVING…' : 'DOWNLOAD TEXT FILE',
            icon: Icons.download_rounded,
            gradient: SX.decodeGradient,
            onPressed: _downloading ? null : _download,
          ),
          const SizedBox(height: 12),
          SoftButton(
            label: 'Share as text file',
            icon: Icons.ios_share_rounded,
            onPressed: _shareFile,
          ),
          const SizedBox(height: 12),
          SoftButton(
            label: 'Copy key',
            icon: Icons.key_rounded,
            color: SX.cyan,
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: _usedKey));
              _toast('Key copied');
            },
          ),
          const SizedBox(height: 6),
          TextButton(
            onPressed: _reset,
            child: const Text('Encode another file',
                style: TextStyle(color: SX.muted)),
          ),
        ]),
      ),
    ]);
  }

  Widget _previewBox(EncodedResult r) => FutureBuilder<String>(
        future: File(r.textPath).openRead(0, 120).transform(utf8.decoder).join(),
        builder: (_, s) => Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: SX.bg.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: SX.stroke),
          ),
          child: Text('${s.data ?? ''}…',
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  fontFamily: 'monospace', fontSize: 12, color: SX.muted, height: 1.4)),
        ),
      );
}

class _PickSheet extends StatelessWidget {
  const _PickSheet();
  @override
  Widget build(BuildContext context) {
    Widget item(String id, IconData icon, String t, String sub, Gradient g) =>
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
          leading: Container(
            width: 46, height: 46,
            decoration: BoxDecoration(gradient: g, borderRadius: BorderRadius.circular(14)),
            child: Icon(icon, color: SX.bg),
          ),
          title: Text(t, style: const TextStyle(fontWeight: FontWeight.w700)),
          subtitle: Text(sub, style: const TextStyle(color: SX.muted, fontSize: 12.5)),
          onTap: () => Navigator.pop(context, id),
        );
    return SafeArea(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const SizedBox(height: 12),
        Container(width: 42, height: 4,
            decoration: BoxDecoration(color: SX.stroke, borderRadius: BorderRadius.circular(4))),
        const SizedBox(height: 12),
        item('image', Icons.image_rounded, 'Image', 'JPG · PNG · WEBP · HEIC', SX.encodeGradient),
        item('video', Icons.videocam_rounded, 'Video', 'MP4 · MOV · MKV · AVI', SX.decodeGradient),
        item('file', Icons.folder_rounded, 'File / Audio', 'Any file type', const LinearGradient(colors: [SX.violet, SX.cyan])),
        const SizedBox(height: 12),
      ]),
    );
  }
}
