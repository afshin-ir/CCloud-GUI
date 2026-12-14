import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import '../navigation/app_screens.dart';

class SidebarNavigation extends StatelessWidget {
  final GoRouter router;
  final bool extended;

  const SidebarNavigation({
    super.key,
    required this.router,
    this.extended = false,
  });

  @override
  Widget build(BuildContext context) {
    final currentPath = GoRouterState.of(context).uri.path;
    final screens = AppScreen.values.where((screen) => screen.showInSidebar).toList();
    final selectedIndex = screens.indexWhere((screen) => screen.route == currentPath);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: NavigationRail(
          extended: extended,
          minWidth: 76,
          minExtendedWidth: 216,
          selectedIndex: selectedIndex < 0 ? 0 : selectedIndex,
          onDestinationSelected: (index) => router.go(screens[index].route),
          labelType: extended
              ? NavigationRailLabelType.none
              : NavigationRailLabelType.all,
          destinations: screens.map((screen) {
            return NavigationRailDestination(
              icon: Icon(screen.icon),
              label: Text(
                screen.title,
                style: GoogleFonts.vazirmatn(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}
