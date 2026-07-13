import 'package:fin_ui/fin_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

void main() {
  tearDown(Get.reset);

  testWidgets('global toast uses the root navigator overlay', (tester) async {
    await tester.pumpWidget(
      GetMaterialApp(
        theme: FuiTheme.light(),
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => FUIToast.successGlobal(message: 'Saved'),
            child: const Text('Show'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Show'));
    await tester.pump();
    await tester.pump(FUITokens.durationNormal);

    expect(find.text('Saved'), findsOneWidget);
  });
}
