import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'amount_privacy.dart';

/// What is shown instead of a hidden amount.
enum HiddenLook {
  /// A row of dots.
  dots,

  /// A blur over other digits.
  blur,
}

/// An amount that can be hidden.
///
/// While it is hidden the amount is not in the app's widgets at all: not for a screen reader, not under the blur, and
/// not in the length of what is shown.
///
/// It follows [privacy], or else the [HideAmounts] around it, so that all amounts change together. Without either it is
/// hidden by itself.
class HiddenAmount extends StatefulWidget {
  /// Creates an amount from [text] that is already formatted.
  const HiddenAmount(
    this.text, {
    super.key,
    this.style,
    this.privacy,
    this.look = HiddenLook.dots,
    this.mask,
    this.tappable = true,
    this.builder,
    this.hiddenBuilder,
    this.duration = const Duration(milliseconds: 250),
    this.alignment = AlignmentDirectional.centerStart,
    this.hiddenLabel = 'Amount hidden',
    this.showHint = 'show',
    this.hideHint = 'hide',
  });

  /// The amount, formatted.
  final String text;

  /// The text style, merged as for [Text].
  final TextStyle? style;

  /// Whether the amount is hidden, when it does not follow the [HideAmounts] around it.
  final AmountPrivacy? privacy;

  /// What is shown while it is hidden.
  final HiddenLook look;

  /// The text shown while it is hidden, or that is blurred. It is the same for every amount, as its length would tell how
  /// large the amount is. Six dots, or 88,888.88 under a blur, when null.
  final String? mask;

  /// Whether a tap shows and hides the amount.
  final bool tappable;

  /// Builds the amount while it is shown, such as with an animated number. A [Text] when null.
  final Widget Function(BuildContext context, String text)? builder;

  /// Builds what is shown instead of the amount while it is hidden.
  final WidgetBuilder? hiddenBuilder;

  /// How long the change takes.
  final Duration duration;

  /// Where the amount stays put when what is shown gets wider or narrower.
  final AlignmentGeometry alignment;

  /// What screen readers say while the amount is hidden.
  final String hiddenLabel;

  /// What screen readers say that a tap does while the amount is hidden, as in "double tap to show".
  final String showHint;

  /// What screen readers say that a tap does while the amount is shown.
  final String hideHint;

  @override
  State<HiddenAmount> createState() => _HiddenAmountState();
}

class _HiddenAmountState extends State<HiddenAmount> {
  AmountPrivacy? _own;

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final privacy = widget.privacy ?? HideAmounts.maybeOf(context) ?? (_own ??= AmountPrivacy());
    return ListenableBuilder(listenable: privacy, builder: (context, _) => _build(context, privacy));
  }

  Widget _build(BuildContext context, AmountPrivacy privacy) {
    final hidden = privacy.hidden;
    final duration = MediaQuery.maybeDisableAnimationsOf(context) ?? false ? Duration.zero : widget.duration;
    final shown = hidden
        ? ExcludeSemantics(child: widget.hiddenBuilder?.call(context) ?? _mask(context))
        : widget.builder?.call(context, widget.text) ?? Text(widget.text, style: widget.style, maxLines: 1);
    Widget amount = KeyedSubtree(key: ValueKey(hidden), child: shown);
    if (duration > Duration.zero) {
      amount = AnimatedSize(
        duration: duration,
        curve: Curves.easeInOut,
        alignment: widget.alignment,
        clipBehavior: Clip.none,
        child: AnimatedSwitcher(
          duration: duration,
          // What goes away does not take up room, and is not read out.
          layoutBuilder: (current, previous) => Stack(
            alignment: widget.alignment,
            children: [
              for (final child in previous)
                Positioned.fill(
                  child: OverflowBox(
                    alignment: widget.alignment,
                    maxWidth: double.infinity,
                    maxHeight: double.infinity,
                    child: ExcludeSemantics(child: IgnorePointer(child: child)),
                  ),
                ),
              if (current != null) current,
            ],
          ),
          child: amount,
        ),
      );
    }
    void toggle() => unawaited(privacy.toggle());
    return Semantics(
      container: true,
      label: hidden ? widget.hiddenLabel : null,
      button: widget.tappable ? true : null,
      onTap: widget.tappable ? toggle : null,
      onTapHint: widget.tappable ? (hidden ? widget.showHint : widget.hideHint) : null,
      child: widget.tappable
          ? GestureDetector(
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              onTap: toggle,
              child: amount,
            )
          : amount,
    );
  }

  Widget _mask(BuildContext context) {
    final blur = widget.look == HiddenLook.blur;
    final text = Text(widget.mask ?? (blur ? '88,888.88' : '••••••'), style: widget.style, maxLines: 1);
    if (!blur) return text;
    final size = widget.style?.fontSize ?? DefaultTextStyle.of(context).style.fontSize ?? 14;
    final sigma = MediaQuery.textScalerOf(context).scale(size) / 4;
    return ImageFiltered(
      imageFilter: ui.ImageFilter.blur(sigmaX: sigma, sigmaY: sigma, tileMode: TileMode.decal),
      child: text,
    );
  }
}
