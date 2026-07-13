import 'package:fin_ui/fin_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const items = [
    FUIButtonGroupTabItem(icon: Icons.home, label: 'Home'),
    FUIButtonGroupTabItem(icon: Icons.person, label: 'Profile'),
  ];

  testWidgets('selects tabs and renders labels', (tester) async {
    var selectedIndex = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: FuiTheme.light(),
        home: StatefulBuilder(
          builder: (context, setState) => FUIButtonGroupTabBar(
            items: items,
            selectedIndex: selectedIndex,
            onSelected: (index) => setState(() => selectedIndex = index),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();

    expect(selectedIndex, 1);
  });

  testWidgets('can render icon-only tabs', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: FuiTheme.light(),
        home: FUIButtonGroupTabBar(
          items: items,
          selectedIndex: 0,
          showLabels: false,
          onSelected: (_) {},
        ),
      ),
    );

    expect(find.text('Home'), findsNothing);
    expect(find.text('Profile'), findsNothing);
    expect(find.byIcon(Icons.home), findsOneWidget);
    expect(find.byIcon(Icons.person), findsOneWidget);
  });
}
