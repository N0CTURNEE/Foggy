import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

                                                      
class AuroraBackground extends StatefulWidget {
  final Widget child;
  const AuroraBackground({super.key, required this.child});
  @override
  State<AuroraBackground> createState() => _AuroraBackgroundState();
}

class _AuroraBackgroundState extends State<AuroraBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(seconds: 14))
        ..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Widget _blob(Color color, double size, Alignment a) => Align(
        alignment: a,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(colors: [
              color.withValues(alpha: 0.22),
              color.withValues(alpha: 0),
            ]),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: SX.bg,
      child: Stack(children: [
        Positioned.fill(
          child: AnimatedBuilder(
            animation: _c,
            builder: (_, __) {
              final t = _c.value * 2 * math.pi;
              return Stack(children: [
                _blob(SX.cyan, 520, Alignment(-1.1 + 0.25 * math.sin(t), -0.95)),
                _blob(SX.violet, 480,
                    Alignment(1.2, -0.2 + 0.25 * math.cos(t))),
                _blob(SX.mint, 460,
                    Alignment(-0.6 + 0.2 * math.cos(t), 1.15)),
              ]);
            },
          ),
        ),
        widget.child,
      ]),
    );
  }
}

                        
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final Color? borderColor;
  const GlassCard(
      {super.key,
      required this.child,
      this.padding = const EdgeInsets.all(20),
      this.borderColor});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            color: SX.surface.withValues(alpha: 0.72),
            border: Border.all(
                color: borderColor ?? SX.stroke.withValues(alpha: 0.9)),
          ),
          child: child,
        ),
      ),
    );
  }
}

                                                                      
class GradientButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  final Gradient gradient;
  const GradientButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.gradient = SX.encodeGradient,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      height: 58,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: enabled ? gradient : null,
        color: enabled ? null : SX.surface2,
        boxShadow: enabled
            ? [
                BoxShadow(
                  color: (gradient.colors.first).withValues(alpha: 0.35),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                )
              ]
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onPressed,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: enabled ? SX.bg : SX.muted, size: 22),
              const SizedBox(width: 10),
              Text(
                label,
                style: TextStyle(
                  color: enabled ? SX.bg : SX.muted,
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SoftButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  final Color color;
  const SoftButton(
      {super.key,
      required this.label,
      required this.icon,
      required this.onPressed,
      this.color = SX.text});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 54,
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 20, color: color),
        label: Text(label,
            style: TextStyle(color: color, fontWeight: FontWeight.w700)),
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: SX.stroke),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        ),
      ),
    );
  }
}

                                           
class InfoBox extends StatelessWidget {
  final String text;
  final IconData icon;
  final Color color;
  const InfoBox(
      {super.key,
      required this.text,
      this.icon = Icons.info_rounded,
      this.color = const Color(0xFF4F8CFF)});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: SX.surface.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: SX.stroke.withValues(alpha: 0.7)),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(width: 14),
        Expanded(
            child: Text(text,
                style: const TextStyle(
                    color: SX.text, fontSize: 13.5, height: 1.45))),
      ]),
    );
  }
}

class ErrorBox extends StatelessWidget {
  final String text;
  const ErrorBox(this.text, {super.key});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: SX.danger.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: SX.danger.withValues(alpha: 0.5)),
        ),
        child: Row(children: [
          const Icon(Icons.error_outline_rounded, color: SX.danger),
          const SizedBox(width: 12),
          Expanded(
              child: Text(text, style: const TextStyle(color: SX.danger))),
        ]),
      );
}

                                                            
class ProgressRing extends StatefulWidget {
  final double fraction;                      
  final String label;
  final Gradient gradient;
  const ProgressRing(
      {super.key,
      required this.fraction,
      required this.label,
      this.gradient = SX.encodeGradient});
  @override
  State<ProgressRing> createState() => _ProgressRingState();
}

class _ProgressRingState extends State<ProgressRing>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(seconds: 2))
        ..repeat(reverse: true);
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.gradient.colors.first;
    return Column(mainAxisSize: MainAxisSize.min, children: [
      AnimatedBuilder(
        animation: _c,
        builder: (_, child) => Container(
          width: 150,
          height: 150,
          decoration: BoxDecoration(shape: BoxShape.circle, boxShadow: [
            BoxShadow(
                color: color.withValues(alpha: 0.15 + 0.2 * _c.value),
                blurRadius: 40 + 20 * _c.value)
          ]),
          child: child,
        ),
        child: Stack(alignment: Alignment.center, children: [
          SizedBox(
            width: 140,
            height: 140,
            child: CircularProgressIndicator(
              value: widget.fraction <= 0 ? null : widget.fraction,
              strokeWidth: 8,
              strokeCap: StrokeCap.round,
              color: color,
              backgroundColor: SX.stroke,
            ),
          ),
          Text(
            widget.fraction <= 0
                ? '…'
                : '${(widget.fraction * 100).toStringAsFixed(0)}%',
            style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800),
          ),
        ]),
      ),
      const SizedBox(height: 22),
      Text(widget.label,
          style: const TextStyle(color: SX.muted, letterSpacing: 0.5)),
    ]);
  }
}

                          
class SuccessBadge extends StatelessWidget {
  final Gradient gradient;
  const SuccessBadge({super.key, this.gradient = SX.decodeGradient});
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 700),
        curve: Curves.elasticOut,
        builder: (_, v, __) => Transform.scale(
          scale: v,
          child: Container(
            width: 86,
            height: 86,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: gradient,
              boxShadow: [
                BoxShadow(
                    color: gradient.colors.first.withValues(alpha: 0.45),
                    blurRadius: 34)
              ],
            ),
            child: const Icon(Icons.check_rounded, size: 52, color: SX.bg),
          ),
        ),
      );
}

                                                 
class DashedBorder extends CustomPainter {
  final Color color;
  final double radius;
  DashedBorder({required this.color, this.radius = 22});
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(
          Offset.zero & size, Radius.circular(radius)));
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    for (final m in path.computeMetrics()) {
      double d = 0;
      while (d < m.length) {
        canvas.drawPath(m.extractPath(d, d + 7), paint);
        d += 13;
      }
    }
  }

  @override
  bool shouldRepaint(covariant DashedBorder old) => old.color != color;
}
