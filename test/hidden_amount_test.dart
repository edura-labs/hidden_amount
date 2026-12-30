// ignore_for_file: deprecated_member_use

import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_amount/hidden_amount.dart';

const amount = '₦ 248,500.00', dots = '••••••';

void main() {
  Widget app(Widget child) => MaterialApp(home: Scaffold(body: Center(child: child)));

  testWidgets('a tap shows and hides the amount', (tester) async {
    await tester.pumpWidget(app(const HiddenAmount(amount)));
    expect((find.text(amount).evaluate().length, find.text(dots).evaluate().length), (0, 1));
    await tester.tap(find.byType(HiddenAmount));
    await tester.pumpAndSettle();
    expect((find.text(amount).evaluate().length, find.text(dots).evaluate().length), (1, 0));
    await tester.tap(find.byType(HiddenAmount));
    await tester.pumpAndSettle();
    expect(find.text(amount), findsNothing);
  });

  testWidgets('what is hidden says nothing about the amount', (tester) async {
    for (final look in HiddenLook.values) {
      final sizes = <Size>{};
      for (final text in ['₦ 1', '₦ 248,500,000.00']) {
        await tester.pumpWidget(app(HiddenAmount(text, key: UniqueKey(), look: look)));
        sizes.add(tester.getSize(find.byType(HiddenAmount)));
        expect(find.text(text), findsNothing);
      }
      expect(sizes, hasLength(1));
    }
  });

  testWidgets('screen readers hear the amount only while it is shown', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(app(const HiddenAmount(amount)));
    SemanticsNode node() => tester.getSemantics(find.byType(HiddenAmount));
    expect(
      node(),
      matchesSemantics(label: 'Amount hidden', isButton: true, hasTapAction: true, onTapHint: 'show'),
    );
    tester.binding.pipelineOwner.semanticsOwner!.performAction(node().id, SemanticsAction.tap);
    await tester.pumpAndSettle();
    expect(node().label, amount);
    // Not read out either while it fades away.
    await tester.tap(find.byType(HiddenAmount));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text(amount), findsOneWidget);
    expect(find.semantics.byLabel(RegExp('248')), findsNothing);
    await tester.pumpAndSettle();
    semantics.dispose();
  });

  testWidgets('all amounts below HideAmounts change together', (tester) async {
    final privacy = AmountPrivacy();
    addTearDown(privacy.dispose);
    await tester.pumpWidget(HideAmounts(
      privacy: privacy,
      child: app(const Column(children: [HideAmountsButton(), HiddenAmount('1'), HiddenAmount('2', tappable: false)])),
    ));
    await tester.tap(find.byType(HideAmountsButton));
    await tester.pumpAndSettle();
    expect((find.text('1').evaluate().length, find.text('2').evaluate().length), (1, 1));
    await tester.tap(find.text('2'));
    await tester.pumpAndSettle();
    expect(privacy.hidden, isFalse);
    await tester.tap(find.text('1'));
    await tester.pumpAndSettle();
    expect((privacy.hidden, find.text(dots).evaluate().length), (true, 2));
  });

  testWidgets('the eye is the button of the platform, with a name', (tester) async {
    final semantics = tester.ensureSemantics();
    final privacy = AmountPrivacy(hidden: false);
    addTearDown(privacy.dispose);
    await tester.pumpWidget(app(HideAmountsButton(privacy: privacy)));
    final apple = [TargetPlatform.iOS, TargetPlatform.macOS].contains(debugDefaultTargetPlatformOverride);
    expect(find.byType(CupertinoButton), apple ? findsOneWidget : findsNothing);
    expect(find.byType(IconButton), apple ? findsNothing : findsOneWidget);
    String name() {
      final data = tester.getSemantics(find.byType(CustomPaint).last).getSemanticsData();
      return data.label + data.tooltip;
    }

    expect(name(), 'Hide amounts');
    await tester.tap(find.byType(HideAmountsButton));
    await tester.pumpAndSettle();
    expect((name(), privacy.hidden), ('Show amounts', true));
    semantics.dispose();
  }, variant: TargetPlatformVariant.all());

  testWidgets('asks first, once, and stays hidden without a yes', (tester) async {
    final answers = <Completer<bool>>[];
    final privacy = AmountPrivacy(
      mayShow: () {
        answers.add(Completer());
        return answers.last.future;
      },
    );
    addTearDown(privacy.dispose);
    await tester.pumpWidget(app(HiddenAmount(amount, privacy: privacy)));
    await tester.tap(find.byType(HiddenAmount));
    await tester.tap(find.byType(HiddenAmount));
    expect(answers, hasLength(1));
    answers.last.complete(false);
    await tester.pumpAndSettle();
    expect(find.text(amount), findsNothing);
    await tester.tap(find.byType(HiddenAmount));
    answers.last.complete(true);
    await tester.pumpAndSettle();
    expect(find.text(amount), findsOneWidget);
  });

  test('an answer that comes after dispose is ignored, and an error leaves it hidden', () async {
    final answer = Completer<bool>();
    final gone = AmountPrivacy(mayShow: () => answer.future);
    final showing = gone.show();
    gone.dispose();
    answer.complete(true);
    await showing;
    expect(gone.hidden, isTrue);

    final broken = AmountPrivacy(mayShow: () async => throw StateError('no sensor'));
    await expectLater(broken.show(), throwsStateError);
    expect(broken.hidden, isTrue);
    broken.dispose();
  });

  testWidgets('hides again after a while, counted from the last time it was shown', (tester) async {
    final privacy = AmountPrivacy(showFor: const Duration(seconds: 5));
    await tester.pumpWidget(app(HiddenAmount(amount, privacy: privacy)));
    await privacy.show();
    await tester.pump(const Duration(seconds: 4));
    privacy.hide();
    await privacy.show();
    await tester.pump(const Duration(seconds: 4));
    expect(privacy.hidden, isFalse);
    await tester.pump(const Duration(seconds: 2));
    expect(privacy.hidden, isTrue);
    await tester.pumpAndSettle();
    privacy.dispose();
  });

  testWidgets('changes at once for someone who wants less motion', (tester) async {
    await tester.pumpWidget(app(
      const MediaQuery(data: MediaQueryData(disableAnimations: true), child: HiddenAmount(amount)),
    ));
    await tester.tap(find.byType(HiddenAmount));
    await tester.pump();
    await tester.pump();
    expect((find.text(amount).evaluate().length, find.text(dots).evaluate().length), (1, 0));
  });

  testWidgets('what fades away stays at the side it is aligned to', (tester) async {
    for (final (alignment, edge) in [
      (AlignmentDirectional.centerStart, (Rect r) => r.left),
      (AlignmentDirectional.centerEnd, (Rect r) => r.right),
    ]) {
      await tester.pumpWidget(app(Align(
        alignment: alignment,
        child: HiddenAmount(amount, key: UniqueKey(), alignment: alignment),
      )));
      final before = edge(tester.getRect(find.text(dots)));
      await tester.tap(find.byType(HiddenAmount));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(edge(tester.getRect(find.text(dots))), before);
      expect(edge(tester.getRect(find.text(amount))), before);
    }
  });

  testWidgets('takes a look of your own, from right to left too', (tester) async {
    await tester.pumpWidget(CupertinoApp(
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: Center(
          child: HiddenAmount(
            amount,
            builder: (_, text) => Text('<$text>'),
            hiddenBuilder: (_) => const Text('secret'),
          ),
        ),
      ),
    ));
    expect(find.text('secret'), findsOneWidget);
    await tester.tap(find.text('secret'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.takeException(), isNull);
    await tester.pumpAndSettle();
    expect(find.text('<$amount>'), findsOneWidget);
  });
}
