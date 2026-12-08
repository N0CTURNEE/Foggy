import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/file_system/crypto_service.dart';
import '../../core/storage/history_repository.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/sx_widgets.dart';
import '../decryption/decode_tab.dart';
import '../encryption/encode_tab.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});
  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _tab = 0;

  final _scroll = ScrollController();

                                                                                
                                                                                
  double _extra = 0;

  void _syncPad() {
    if (!mounted || !_scroll.hasClients) return;
    final overflows = _scroll.position.maxScrollExtent - _extra > 0.5;
    final want = overflows ? 84.0 : 0.0;
    if (want != _extra) setState(() => _extra = want);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _syncPad());
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

                                                                            
                                                           
  Future<void> _onBack() async {
    final crypto = ref.read(cryptoServiceProvider);
    if (!crypto.isBusy) {
      SystemNavigator.pop();
      return;
    }
    final leave = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Operation in progress'),
        content: const Text(
            'An encode / decode is still running. If you leave now it will be cancelled.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Stay')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Leave', style: TextStyle(color: SX.danger))),
        ],
      ),
    );
    if (leave == true) {
      crypto.cancel();
      SystemNavigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final count = ref.watch(historyProvider).maybeWhen(
        data: (l) => l.length, orElse: () => 0);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _onBack();
      },
      child: Scaffold(
      resizeToAvoidBottomInset: true,
      body: AuroraBackground(
        child: SafeArea(
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: () => FocusScope.of(context).unfocus(),
            child: NotificationListener<ScrollMetricsNotification>(
              onNotification: (_) {
                WidgetsBinding.instance.addPostFrameCallback((_) => _syncPad());
                return false;
              },
              child: ListView(
                controller: _scroll,
                physics: const ClampingScrollPhysics(),
                padding: EdgeInsets.fromLTRB(20, 20, 20, 24 + _extra),
                children: [
                  _header(context, count),
                  const SizedBox(height: 26),
                  _tabBar(),
                  const SizedBox(height: 18),
                                                                                  
                  Stack(children: [
                    Offstage(offstage: _tab != 0, child: const EncodeTab()),
                    Offstage(offstage: _tab != 1, child: const DecodeTab()),
                  ]),
                ],
              ),
            ),
          ),
        ),
      ),
      floatingActionButton: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: SX.encodeGradient,
          boxShadow: [
            BoxShadow(
                color: SX.cyan.withValues(alpha: 0.40),
                blurRadius: 16,
                offset: const Offset(0, 5)),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: Tooltip(
            message: 'History',
            child: Semantics(
              button: true,
              label: 'History',
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => context.push('/history'),
                child: const SizedBox(
                  width: 48,
                  height: 48,
                  child: Icon(Icons.history_rounded, color: SX.bg, size: 24),
                ),
              ),
            ),
          ),
        ),
      ),
    ));
  }

  Widget _header(BuildContext context, int count) {
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          ShaderMask(
            shaderCallback: (r) => const LinearGradient(
                    colors: [SX.cyan, SX.mint, SX.violet])
                .createShader(r),
            child: const Text('FOGGY',
                style: TextStyle(
                    fontSize: 44,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    letterSpacing: 1,
                    height: 1)),
          ),
          const SizedBox(height: 8),
          const Text('Secure Image, Video & File Encoder',
              style: TextStyle(color: SX.muted, fontSize: 14.5)),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: SX.surface.withValues(alpha: 0.8),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: SX.stroke),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.shield_rounded, color: SX.mint, size: 18),
              const SizedBox(width: 10),
              Text('$count operations · fully offline',
                  style: const TextStyle(fontSize: 13)),
            ]),
          ),
        ]),
      ),
      IconButton(
        tooltip: 'About',
        onPressed: () => context.push('/about'),
        icon: const Icon(Icons.info_outline_rounded, size: 30),
      ),
    ]);
  }

  Widget _tabBar() {
    Widget tab(int i, String t, Color c) => Expanded(
          child: Semantics(
            button: true,
            selected: _tab == i,
            label: t == 'ENCODE' ? 'Encode tab' : 'Decode tab',
            excludeSemantics: true,
            onTap: () {
              FocusScope.of(context).unfocus();
              setState(() => _tab = i);
            },
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              FocusScope.of(context).unfocus();
              setState(() => _tab = i);
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 18),
              child: AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 250),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  letterSpacing: 1.4,
                  fontWeight: _tab == i ? FontWeight.w800 : FontWeight.w500,
                  color: _tab == i ? c : SX.muted,
                ),
                child: Text(t),
              ),
            ),
          ),
        ));

    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: Container(
        decoration: BoxDecoration(
          color: SX.surface.withValues(alpha: 0.85),
          border: Border.all(color: SX.stroke),
          borderRadius: BorderRadius.circular(22),
        ),
        child: Stack(children: [
          Row(children: [
            tab(0, 'ENCODE', SX.cyan),
            tab(1, 'DECODE', SX.mint),
          ]),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: AnimatedAlign(
              duration: const Duration(milliseconds: 320),
              curve: Curves.easeOutCubic,
              alignment: _tab == 0 ? Alignment.centerLeft : Alignment.centerRight,
              child: FractionallySizedBox(
                widthFactor: 0.5,
                child: Container(
                  height: 4,
                  decoration: BoxDecoration(
                    gradient: _tab == 0 ? SX.encodeGradient : SX.decodeGradient,
                    borderRadius: BorderRadius.circular(4),
                    boxShadow: [
                      BoxShadow(
                          color: (_tab == 0 ? SX.cyan : SX.mint)
                              .withValues(alpha: 0.6),
                          blurRadius: 12)
                    ],
                  ),
                ),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}
