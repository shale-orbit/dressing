import 'package:dressing/app.dart';
import 'package:dressing/features/wardrobe/wardrobe_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/test_env.dart';

void main() {
  setUpAll(TestEnv.setUp);
  tearDownAll(TestEnv.tearDown);

  testWidgets('底部导航包含 4 个 Tab 且可切换', (tester) async {
    await tester.pumpWidget(TestEnv.wrap(const DressingApp()));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsNothing); // 自定义悬浮导航栏
    expect(find.text('首页'), findsWidgets);
    expect(find.text('我的'), findsWidgets);

    await tester.tap(find.byIcon(Icons.checkroom_rounded));
    await tester.pumpAndSettle();

    expect(find.byType(WardrobePage), findsOneWidget);
  });
}
