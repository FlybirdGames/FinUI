import 'dart:async';

import 'package:fin_ui/fin_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('uses the Fluent refresh icon while pulling', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: FuiTheme.light(),
        home: Scaffold(
          body: FUIRefresh(
            refreshOnStart: false,
            loadEnabled: false,
            onRefresh: () async => true,
            childBuilder: (context, physics) => ListView(
              physics: physics,
              children: const [SizedBox(height: 1200)],
            ),
          ),
        ),
      ),
    );

    expect(find.byIcon(FUIIcons.refresh), findsNothing);
    expect(find.text('Pull to refresh'), findsNothing);

    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(ListView)),
    );
    await gesture.moveBy(const Offset(0, 4));
    await tester.pump();

    expect(find.byIcon(FUIIcons.refresh), findsNothing);
    expect(find.text('Pull to refresh'), findsNothing);

    await gesture.moveBy(const Offset(0, 36));
    await tester.pump();

    expect(find.byIcon(FUIIcons.refresh), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('Pull to refresh'), findsOneWidget);
    expect(
      tester.widget<Text>(find.text('Pull to refresh')).style?.fontSize,
      14,
    );

    await gesture.up();
    await tester.pumpAndSettle();
  });

  testWidgets('shows the footer only after load more starts', (tester) async {
    final loadCompleter = Completer<Object?>();
    await tester.pumpWidget(
      MaterialApp(
        theme: FuiTheme.light(),
        home: Scaffold(
          body: FUIRefresh(
            refreshOnStart: false,
            refreshEnabled: false,
            showFooterText: true,
            onLoad: () => loadCompleter.future,
            childBuilder: (context, physics) => ListView(
              physics: physics,
              children: const [SizedBox(height: 1200)],
            ),
          ),
        ),
      ),
    );

    expect(find.text('Pull to load more'), findsNothing);
    expect(find.text('Loading'), findsNothing);

    await tester.drag(find.byType(ListView), const Offset(0, -1000));
    await tester.pump();

    expect(find.text('Loading'), findsOneWidget);
    expect(find.byIcon(FUIIcons.refresh), findsOneWidget);
    final refreshRotation = find.byWidgetPredicate(
      (widget) =>
          widget is RotationTransition &&
          widget.child is Icon &&
          (widget.child! as Icon).icon == FUIIcons.refresh,
    );
    expect(
      tester.getSize(refreshRotation),
      const Size.square(FUITokens.iconLg),
    );
    expect(
      tester
          .widget<Opacity>(
            find
                .ancestor(of: refreshRotation, matching: find.byType(Opacity))
                .first,
          )
          .opacity,
      1,
    );

    loadCompleter.complete(true);
    await tester.pumpAndSettle();

    expect(find.text('Loading'), findsNothing);
  });

  testWidgets('resolves built-in refresh text from locale', (tester) async {
    late FUIRefreshText text;
    await tester.pumpWidget(
      Localizations(
        locale: const Locale('zh'),
        delegates: const [DefaultWidgetsLocalizations.delegate],
        child: Builder(
          builder: (context) {
            text = FUIRefreshText.resolve(context);
            return const SizedBox();
          },
        ),
      ),
    );

    expect(text.pullToRefresh, '下拉刷新');
    expect(text.noMore, '没有更多内容');
  });
}
