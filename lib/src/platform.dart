import 'package:flutter/foundation.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart' show BuildContext, Theme;

/// Whether the app around [context] has a theme from Flutter's own Material library.
bool hasTheme(BuildContext context) => context.findAncestorWidgetOfExactType<Theme>() != null;

/// Whether the app follows Apple's conventions. Without a [platform] or a theme, the device decides.
bool isApple(BuildContext context, [TargetPlatform? platform]) =>
    switch (platform ?? (hasTheme(context) ? Theme.of(context).platform : defaultTargetPlatform)) {
      TargetPlatform.iOS || TargetPlatform.macOS => true,
      _ => false,
    };
