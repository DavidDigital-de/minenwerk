import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minenwerk/main.dart';

void main() {
  testWidgets('Menü, Stufe wählen, erstes Feld aufdecken', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MinenwerkApp());
    await tester.tap(find.text('Spielen'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Anfänger'));
    await tester.pumpAndSettle();
    expect(find.text('Tippe auf ein beliebiges Feld'), findsOneWidget);

    await tester.tap(find.byKey(const Key('board')));
    await tester.pump();
    expect(find.text('Tippe auf ein beliebiges Feld'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Experte und Tagesfeld öffnen ohne Fehler', (tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MinenwerkApp());
    await tester.tap(find.text('Spielen'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Experte'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Menü'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tagesfeld'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
