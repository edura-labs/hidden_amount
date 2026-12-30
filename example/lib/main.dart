// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:hidden_amount/hidden_amount.dart';

void main() => runApp(const ExampleApp());

class ExampleApp extends StatefulWidget {
  const ExampleApp({super.key, this.look = HiddenLook.dots});

  final HiddenLook look;

  @override
  State<ExampleApp> createState() => _ExampleAppState();
}

class _ExampleAppState extends State<ExampleApp> {
  // Above all pages, so the whole app hides and shows its amounts together. A real app saves the choice.
  final _privacy = AmountPrivacy();

  @override
  void dispose() {
    _privacy.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => HideAmounts(
        privacy: _privacy,
        child: MaterialApp(
          title: 'hidden_amount',
          theme: ThemeData(colorSchemeSeed: Colors.deepPurple),
          darkTheme: ThemeData(colorSchemeSeed: Colors.deepPurple, brightness: Brightness.dark),
          home: WalletPage(look: widget.look),
        ),
      );
}

class WalletPage extends StatefulWidget {
  const WalletPage({super.key, required this.look});

  final HiddenLook look;

  @override
  State<WalletPage> createState() => _WalletPageState();
}

class _WalletPageState extends State<WalletPage> {
  // The card number hides by itself, and again after a few seconds.
  final _card = AmountPrivacy(showFor: const Duration(seconds: 3));

  @override
  void dispose() {
    _card.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Wallet'), actions: const [HideAmountsButton(), SizedBox(width: 8)]),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Balance'),
                HiddenAmount('₦ 248,500.00', look: widget.look, style: theme.textTheme.displaySmall),
              ],
            ),
          ),
          for (final (name, amount) in const [
            ('Naira', '₦ 180,250.00'),
            ('US dollar', r'$ 1,204.18'),
            ('Euro', '€ 96.40'),
            ('Pound', '£ 2,310.75'),
          ])
            ListTile(
              leading: CircleAvatar(child: Text(amount[0])),
              title: Text(name),
              trailing: HiddenAmount(
                amount,
                look: widget.look,
                alignment: AlignmentDirectional.centerEnd,
                style: theme.textTheme.bodyLarge,
              ),
            ),
          const Divider(height: 40),
          ListTile(
            title: const Text('Card number'),
            subtitle: HiddenAmount(
              '5399 8321 0047 4821',
              privacy: _card,
              mask: '•••• •••• •••• 4821',
              hiddenLabel: 'Card ending in 4821',
            ),
          ),
        ],
      ),
    );
  }
}
