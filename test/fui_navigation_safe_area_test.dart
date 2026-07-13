import 'package:fin_ui/fin_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const _mediaData = MediaQueryData(
  size: Size(400, 800),
  padding: EdgeInsets.only(top: 24, bottom: 20),
);

void main() {
  testWidgets('navigation shell applies primary content safe area', (
    tester,
  ) async {
    const contentKey = Key('primary-content');
    await tester.pumpWidget(
      MaterialApp(
        theme: FuiTheme.light(),
        builder: _withTestMediaQuery,
        home: const FuiNavigationShell(
          selectedIndex: 0,
          onSelected: _ignoreSelection,
          items: [
            FuiNavigationItem(
              destination: FuiNavigationDestination(
                icon: Icons.home_outlined,
                selectedIcon: Icons.home,
                label: 'Home',
              ),
              page: SizedBox.expand(key: contentKey),
            ),
          ],
        ),
      ),
    );

    expect(tester.getTopLeft(find.byKey(contentKey)).dy, 24);
  });

  testWidgets('openDetail applies safe area to pushed content', (tester) async {
    const detailKey = Key('detail-content');
    await tester.pumpWidget(
      MaterialApp(
        theme: FuiTheme.light(),
        builder: _withTestMediaQuery,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => FuiNavigation.openDetail(
              context,
              builder: (_) => const SizedBox.expand(key: detailKey),
            ),
            child: const Text('Open'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    final detail = find.byKey(detailKey);
    expect(tester.getTopLeft(detail).dy, 24);
    expect(tester.getBottomRight(detail).dy, 580);
  });

  testWidgets('navigation content paints behind system insets', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: FuiTheme.light(),
        builder: _withTestMediaQuery,
        home: const FuiNavigationContent(child: SizedBox.expand()),
      ),
    );

    final background = tester.widget<ColoredBox>(
      find.descendant(
        of: find.byType(FuiNavigationContent),
        matching: find.byType(ColoredBox),
      ),
    );
    expect(background.color, FUIColors.light.background);
  });

  testWidgets('forced closeCurrent closes a route guarded by PopScope', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: FuiTheme.light(),
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context).push<void>(
              MaterialPageRoute<void>(
                builder: (context) => PopScope(
                  canPop: false,
                  child: TextButton(
                    onPressed: () =>
                        FuiNavigation.closeCurrent(context, force: true),
                    child: const Text('Close'),
                  ),
                ),
              ),
            ),
            child: const Text('Open'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();

    expect(find.text('Open'), findsOneWidget);
    expect(find.text('Close'), findsNothing);
  });
}

void _ignoreSelection(int _) {}

Widget _withTestMediaQuery(BuildContext context, Widget? child) {
  return MediaQuery(data: _mediaData, child: child!);
}
