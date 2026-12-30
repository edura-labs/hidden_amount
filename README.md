# hidden_amount

Hides balances until someone asks to see them. One by one or all at once, no dependencies.

[![CI](https://github.com/edura-labs/hidden_amount/actions/workflows/ci.yml/badge.svg)](https://github.com/edura-labs/hidden_amount/actions/workflows/ci.yml)
[![Licence: MIT](https://img.shields.io/badge/licence-MIT-blue.svg)](https://github.com/edura-labs/hidden_amount/blob/main/LICENSE)

| Dots | Blur |
| --- | --- |
| <img alt="An eye button shows and hides all amounts of a wallet, and a card number hides again by itself" width="240" src="https://raw.githubusercontent.com/edura-labs/hidden_amount/main/doc/dots_light.webp"> | <img alt="Blurred amounts that are shown and hidden together" width="240" src="https://raw.githubusercontent.com/edura-labs/hidden_amount/main/doc/blur_light.webp"> |
| <img alt="An eye button shows and hides all amounts of a wallet, and a card number hides again by itself, in dark mode" width="240" src="https://raw.githubusercontent.com/edura-labs/hidden_amount/main/doc/dots_dark.webp"> | <img alt="Blurred amounts that are shown and hidden together, in dark mode" width="240" src="https://raw.githubusercontent.com/edura-labs/hidden_amount/main/doc/blur_dark.webp"> |

```dart
HiddenAmount('₦ 248,500.00')
```

A tap shows the amount, and another tap hides it.

## What it does

- **Hides all amounts together**, with an eye button or a tap on any of them.
- **Really hides them.** A hidden amount is not in the app's widgets at all: not for a screen reader, not under the blur,
  and not in the length of the dots.
- **Can ask first**, such as for a fingerprint, and can hide amounts again after a while.
- **Fits the platform.** The eye is a Cupertino button on iOS and macOS, and a Material button elsewhere.
- **Keeps still** for people who asked for reduced motion.

## Use

### All amounts together

Put `HideAmounts` above your app. Every `HiddenAmount` and `HideAmountsButton` below it follows the same `AmountPrivacy`:

```dart
final privacy = AmountPrivacy();

HideAmounts(
  privacy: privacy,
  child: MaterialApp(home: WalletPage()),
)

// Anywhere below it:
AppBar(actions: const [HideAmountsButton()])
HiddenAmount('₦ 248,500.00')
```

Keep the `AmountPrivacy` in a `State` and dispose of it there. It is a `ChangeNotifier`, so you can listen to it to save
the choice, and pass what you saved as `hidden` the next time.

| `AmountPrivacy` | Default | What it does |
| --- | --- | --- |
| `hidden` | true | Whether amounts start hidden |
| `mayShow` | none | Asked before amounts are shown. They stay hidden when it returns false or throws |
| `showFor` | none | How long amounts are shown before they are hidden again |
| `show()`, `hide()`, `toggle()` | | Change it from your own code |

### One amount

| `HiddenAmount` | Default | What it does |
| --- | --- | --- |
| `style` | the text around it | The text style |
| `look` | `dots` | What is shown instead: `dots` or `blur` |
| `mask` | `••••••` | The text shown instead, or that is blurred, such as `•••• 4821` |
| `privacy` | the one above it | Lets it hide by itself |
| `tappable` | true | Whether a tap shows and hides it |
| `builder` | a `Text` | Builds the amount, such as with an animated number |
| `hiddenBuilder` | none | Builds what is shown instead |
| `alignment` | start | The side that stays put when the width changes |
| `duration` | 250 ms | How long the change takes |
| `hiddenLabel`, `showHint`, `hideHint` | in English | What screen readers say |

### The eye

| `HideAmountsButton` | Default | What it does |
| --- | --- | --- |
| `privacy` | the one above it | What it hides and shows |
| `size`, `color` | 24, the icon colour | How the eye looks |
| `showLabel`, `hideLabel` | in English | Its name for screen readers, and its tooltip |
| `duration` | 250 ms | How long it takes to cross out the eye |
| `platform` | the theme's | Whose look it has |

### Ask for a fingerprint first

With [local_auth](https://pub.dev/packages/local_auth), for example:

```dart
AmountPrivacy(
  mayShow: () => LocalAuthentication().authenticate(localizedReason: 'Show your balance'),
  showFor: const Duration(minutes: 1),
)
```

## Good to know

- **It hides amounts from people nearby.** It does not encrypt anything, and the amount is still in your app's memory.
- **Shown amounts can be in screenshots** and in the list of recent apps. To cover the whole app when someone leaves it,
  use [away_lock](https://pub.dev/packages/away_lock).
- **Without a `HideAmounts` above it**, each amount hides by itself.
- **In an app without Flutter's own Material theme**, such as one on `material_ui`, set the `color` of the eye, or call
  `toggle()` from a button of that app.

Works on Android, iOS, web, macOS, Windows and Linux, with Flutter 3.27 and later.
