import 'package:dressing/app.dart';
import 'package:dressing/features/shell/widgets/app_bottom_nav.dart';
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

    await tester.tap(
      find.descendant(
        of: find.byType(AppBottomNav),
        matching: find.text('衣橱'),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.widget<AppBottomNav>(find.byType(AppBottomNav)).index, 1);
  });
}
