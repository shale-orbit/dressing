import 'package:flutter/material.dart';

import '../../features/favorites/favorites_page.dart';
import '../../features/home/home_page.dart';
import '../../features/profile/profile_page.dart';
import '../../features/wardrobe/wardrobe_page.dart';
import 'widgets/app_bottom_nav.dart';

/// 应用外壳：4 个底部 Tab（首页 / 衣橱 / 收藏 / 我的）。
/// 穿搭推荐与相机预览属于业务流程页面，通过 push 进入。
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;
  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      HomePage(onOpenTab: _openTab),
      const WardrobePage(),
      const FavoritesPage(),
      const ProfilePage(),
    ];
  }

  void _openTab(int index) => setState(() => _index = index);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: AppBottomNav(
        index: _index,
        onTap: (i) => setState(() => _index = i),
      ),
    );
  }
}
