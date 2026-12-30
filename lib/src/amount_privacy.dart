import 'dart:async';

import 'package:flutter/widgets.dart';

/// Whether amounts are hidden, for one amount or for a whole app.
class AmountPrivacy extends ChangeNotifier {
  /// Creates a state that starts [hidden]. Pass what was saved last time to remember the choice.
  AmountPrivacy({bool hidden = true, this.mayShow, this.showFor}) : _hidden = hidden {
    if (!hidden) _hideLater();
  }

  /// Asked before amounts are shown, such as for a fingerprint. They stay hidden when it returns false or throws.
  final Future<bool> Function()? mayShow;

  /// How long amounts are shown before they are hidden again. Until someone hides them when null.
  final Duration? showFor;

  bool _hidden;
  bool _asking = false;
  bool _disposed = false;
  Timer? _timer;

  /// Whether amounts are hidden now.
  bool get hidden => _hidden;

  /// Shows amounts, when [mayShow] agrees.
  Future<void> show() async {
    if (!_hidden || _asking) return;
    if (mayShow case final mayShow?) {
      _asking = true;
      try {
        if (!await mayShow() || _disposed) return;
      } finally {
        _asking = false;
      }
    }
    _hidden = false;
    _hideLater();
    notifyListeners();
  }

  /// Hides amounts.
  void hide() {
    _timer?.cancel();
    if (_hidden) return;
    _hidden = true;
    notifyListeners();
  }

  /// Shows amounts when they are hidden, and hides them when they are shown.
  Future<void> toggle() async => _hidden ? await show() : hide();

  void _hideLater() {
    if (showFor case final showFor?) _timer = Timer(showFor, hide);
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    super.dispose();
  }
}

/// Hides and shows all amounts below it together.
class HideAmounts extends InheritedNotifier<AmountPrivacy> {
  /// Gives [privacy] to everything in [child].
  const HideAmounts({super.key, required AmountPrivacy privacy, required super.child}) : super(notifier: privacy);

  /// The privacy of the amounts around [context], or null when there is no [HideAmounts]. The widget rebuilds when
  /// amounts are hidden or shown.
  static AmountPrivacy? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<HideAmounts>()?.notifier;
}
