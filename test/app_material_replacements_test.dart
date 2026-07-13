import 'package:fin_ui/fin_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget host(Widget child) {
    return MaterialApp(
      theme: FuiTheme.light(),
      home: Scaffold(body: Center(child: child)),
    );
  }

  testWidgets('icon button exposes loading and stable sizing', (tester) async {
    await tester.pumpWidget(
      host(const FUIIconButton(icon: FUIIcons.save, loading: true, size: 44)),
    );

    expect(tester.getSize(find.byType(FUIIconButton)), const Size(44, 44));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('selection tile reports the next selected state', (tester) async {
    bool? selected;
    await tester.pumpWidget(
      host(
        FUISelectionTile(
          title: 'Choice',
          selected: false,
          onChanged: (value) => selected = value,
        ),
      ),
    );

    await tester.tap(find.text('Choice'));
    expect(selected, isTrue);
  });

  testWidgets('selection tile uses Fluent state icons', (tester) async {
    await tester.pumpWidget(
      host(
        FUISelectionTile(title: 'Selected', selected: true, onChanged: (_) {}),
      ),
    );

    expect(find.byIcon(FUIIcons.checkmarkSmall), findsOneWidget);
    expect(find.byIcon(Icons.check_rounded), findsNothing);
  });

  testWidgets('dialog and app bar use the FinUI public surface', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: FuiTheme.light(),
        home: Scaffold(
          appBar: const FUIAppBar(
            title: 'Files',
            automaticallyImplyLeading: false,
          ),
          body: Builder(
            builder: (context) => FUIButton(
              label: 'Open',
              onPressed: () => showDialog<void>(
                context: context,
                builder: (_) => const FUIDialog(
                  title: 'Dialog title',
                  content: Text('Dialog content'),
                  actions: [
                    FUIButton(label: 'Close', variant: FUIButtonVariant.ghost),
                  ],
                ),
              ),
            ),
          ),
          floatingActionButton: const FUIFloatingActionButton(
            icon: FUIIcons.add,
          ),
        ),
      ),
    );

    expect(find.text('Files'), findsOneWidget);
    expect(find.byType(FUIFloatingActionButton), findsOneWidget);
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text('Dialog title'), findsOneWidget);
    expect(find.text('Dialog content'), findsOneWidget);
  });
}
