// ignore_for_file: deprecated_member_use

import 'dart:async';

import 'package:flutter/cupertino.dart' show CupertinoButton, CupertinoTheme;
import 'package:flutter/material.dart' show IconButton;
import 'package:flutter/widgets.dart';

import 'amount_privacy.dart';
import 'platform.dart';

/// An eye that hides and shows all amounts of the [HideAmounts] around it. The eye is crossed out while they are hidden.
class HideAmountsButton extends StatelessWidget {
  /// Creates the button.
  const HideAmountsButton({
    super.key,
    this.privacy,
    this.size = 24,
    this.color,
    this.showLabel = 'Show amounts',
    this.hideLabel = 'Hide amounts',
    this.duration = const Duration(milliseconds: 250),
    this.platform,
  });

  /// What to hide and show, when it is not the [HideAmounts] around the button.
  final AmountPrivacy? privacy;

  /// How wide and high the eye is.
  final double size;

  /// The colour of the eye. The one of icons in this place when null.
  final Color? color;

  /// What the button is called while amounts are hidden.
  final String showLabel;

  /// What the button is called while amounts are shown.
  final String hideLabel;

  /// How long it takes to cross out the eye.
  final Duration duration;

  /// The platform whose look the button has. The one of the theme or device when null.
  final TargetPlatform? platform;

  @override
  Widget build(BuildContext context) {
    final privacy = this.privacy ?? HideAmounts.maybeOf(context);
    if (privacy == null) {
      throw FlutterError('HideAmountsButton needs a HideAmounts above it, or a privacy of its own.');
    }
    final apple = isApple(context, platform);
    final duration = MediaQuery.maybeDisableAnimationsOf(context) ?? false ? Duration.zero : this.duration;
    return ListenableBuilder(
      listenable: privacy,
      builder: (context, _) {
        final label = privacy.hidden ? showLabel : hideLabel;
        final eye = TweenAnimationBuilder(
          tween: Tween(end: privacy.hidden ? 1.0 : 0.0),
          duration: duration,
          builder: (context, crossed, _) => CustomPaint(
            size: Size.square(size),
            painter: _EyePainter(
              crossed,
              color ??
                  (apple && !hasTheme(context) ? CupertinoTheme.of(context).primaryColor : null) ??
                  IconTheme.of(context).color ??
                  const Color(0xFF000000),
            ),
          ),
        );
        void toggle() => unawaited(privacy.toggle());
        if (!apple) return IconButton(onPressed: toggle, tooltip: label, iconSize: size, icon: eye);
        return CupertinoButton(
          onPressed: toggle,
          padding: const EdgeInsets.all(8),
          child: Semantics(label: label, child: eye),
        );
      },
    );
  }
}

/// Drawn, so that no icon font is needed.
class _EyePainter extends CustomPainter {
  _EyePainter(this.crossed, this.color);

  /// How far the line through the eye is drawn, from 0 to 1.
  final double crossed;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.075
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final from = Offset(s * 0.17, s * 0.15);
    final to = Offset.lerp(from, Offset(s * 0.83, s * 0.85), crossed)!;
    canvas.saveLayer(Offset.zero & size, Paint());
    canvas
      ..drawPath(
        Path()
          ..moveTo(s * 0.06, s * 0.5)
          ..cubicTo(s * 0.24, s * 0.1, s * 0.76, s * 0.1, s * 0.94, s * 0.5)
          ..cubicTo(s * 0.76, s * 0.9, s * 0.24, s * 0.9, s * 0.06, s * 0.5)
          ..close(),
        stroke,
      )
      ..drawCircle(Offset(s / 2, s / 2), s * 0.13, Paint()..color = color);
    if (crossed > 0) {
      // A gap beside the line, so it can be told from the eye.
      final gap = Offset(s * 0.055, -s * 0.052);
      canvas
        ..drawLine(
          from + gap,
          to + gap,
          Paint()
            ..blendMode = BlendMode.clear
            ..strokeWidth = s * 0.1,
        )
        ..drawLine(from, to, stroke);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_EyePainter old) => old.crossed != crossed || old.color != color;
}
