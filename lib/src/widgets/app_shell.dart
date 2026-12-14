import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../navigation/app_screens.dart';
import 'sidebar_navigation.dart';

class AppShell extends StatelessWidget {
  final Widget child;

  const AppShell({super.key, required this.child});

  static const List<AppScreen> _mobileScreens = [
    AppScreen.movies,
    AppScreen.series,
    AppScreen.search,
    AppScreen.favorites,
  ];

  int _selectedMobileIndex(String path) {
    final index = _mobileScreens.indexWhere((screen) => screen.route == path);
    if (index >= 0) return index;
    return 4;
  }

  void _showMore(BuildContext context) {
    final extraScreens = [
      AppScreen.countries,
      AppScreen.livetv,
      AppScreen.settings,
    ];
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final screen in extraScreens)
              ListTile(
                leading: Icon(screen.icon),
                title: Text(screen.title),
                onTap: () {
                  Navigator.pop(sheetContext);
                  context.go(screen.route);
                },
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final path = GoRouterState.of(context).uri.path;
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 760) {
          return Scaffold(
            body: child,
            bottomNavigationBar: NavigationBar(
              height: 68,
              selectedIndex: _selectedMobileIndex(path),
              onDestinationSelected: (index) {
                if (index == 4) {
                  _showMore(context);
                } else {
                  context.go(_mobileScreens[index].route);
                }
              },
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.movie_outlined),
                  selectedIcon: Icon(Icons.movie),
                  label: 'فیلم‌ها',
                ),
                NavigationDestination(
                  icon: Icon(Icons.live_tv_outlined),
                  selectedIcon: Icon(Icons.live_tv),
                  label: 'سریال‌ها',
                ),
                NavigationDestination(
                  icon: Icon(Icons.search),
                  label: 'جستجو',
                ),
                NavigationDestination(
                  icon: Icon(Icons.favorite_border),
                  selectedIcon: Icon(Icons.favorite),
                  label: 'علاقه‌مندی',
                ),
                NavigationDestination(
                  icon: Icon(Icons.more_horiz),
                  label: 'بیشتر',
                ),
              ],
            ),
          );
        }

        return Scaffold(
          body: Row(
            children: [
              SidebarNavigation(
                router: GoRouter.of(context),
                extended: constraints.maxWidth >= 1180,
              ),
              const VerticalDivider(width: 1, thickness: 1),
              Expanded(child: child),
            ],
          ),
        );
      },
    );
  }
}
