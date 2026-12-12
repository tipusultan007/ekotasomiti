import 'package:ekota_somiti/l10n/l10n.dart';
import 'package:ekota_somiti/shared/helpers/amount_guard.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget buildHarness({
    required double amount,
    required double reference,
    required void Function(bool) onResult,
  }) {
    return MaterialApp(
      locale: const Locale('en'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: Scaffold(
        body: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () async {
              final ok = await confirmUnusualAmount(
                context,
                amount: amount,
                reference: reference,
                isBn: false,
              );
              onResult(ok);
            },
            child: const Text('Submit'),
          ),
        ),
      ),
    );
  }

  testWidgets('returns true without dialog when amount <= 3x reference', (tester) async {
    bool? result;
    await tester.pumpWidget(buildHarness(amount: 300, reference: 100, onResult: (v) => result = v));

    await tester.tap(find.text('Submit'));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsNothing);
    expect(result, isTrue);
  });

  testWidgets('returns true without dialog when reference <= 0', (tester) async {
    bool? result;
    await tester.pumpWidget(buildHarness(amount: 5000, reference: 0, onResult: (v) => result = v));

    await tester.tap(find.text('Submit'));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsNothing);
    expect(result, isTrue);
  });

  testWidgets('prompts and returns false when user cancels unusual amount', (tester) async {
    bool? result;
    await tester.pumpWidget(buildHarness(amount: 1000, reference: 100, onResult: (v) => result = v));

    await tester.tap(find.text('Submit'));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsOneWidget);
    await tester.tap(find.text('Edit amount'));
    await tester.pumpAndSettle();

    expect(result, isFalse);
  });

  testWidgets('prompts and returns true when user confirms unusual amount', (tester) async {
    bool? result;
    await tester.pumpWidget(buildHarness(amount: 1000, reference: 100, onResult: (v) => result = v));

    await tester.tap(find.text('Submit'));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsOneWidget);
    await tester.tap(find.text('Yes, submit'));
    await tester.pumpAndSettle();

    expect(result, isTrue);
  });
}
