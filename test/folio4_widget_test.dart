import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:folio/core/theme/folio_theme.dart';
import 'package:folio/features/insights/portfolio.dart';
import 'package:folio/features/v4/premium.dart';

void main() {
  for (final dark in [true, false]) {
    testWidgets('unknown cash stays explicit, dark=$dark', (tester) async {
      tester.view.devicePixelRatio=1;
      tester.view.physicalSize=const Size(360,800);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      int info=0, accounts=0;
      final p=Portfolio(today:DateTime(2026,12,30));
      await tester.pumpWidget(MaterialApp(
        theme:dark?FolioTheme.dark():FolioTheme.light(),
        home:Scaffold(body:ListView(children:[
          OverviewBalance(p:p,review:true,calculation:()=>info++,accounts:()=>accounts++),
          ScenarioPanel(portfolio:p),
        ])),
      ));
      await tester.pumpAndSettle();
      expect(find.text('Amount unknown'),findsOneWidget);
      expect(find.textContaining('Safe to spend'),findsNothing);
      expect(find.text('Some bills still need checking.'),findsOneWidget);
      await tester.tap(find.byTooltip('See calculation'));
      await tester.tap(find.text('Add account'));
      expect([info,accounts],[1,1]);
      await tester.tap(find.text('What if I spend today?'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField),'1.234');
      await tester.pumpAndSettle();
      expect(find.textContaining('at most two decimals'),findsOneWidget);
      await tester.enterText(find.byType(TextField),'100.50');
      await tester.pumpAndSettle();
      expect(find.textContaining('Complete your balances'),findsOneWidget);
      expect(p.buffer,isNull);
      expect(p.events,isEmpty);
      expect(tester.takeException(),isNull);
    });
  }
}
