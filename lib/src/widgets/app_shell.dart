import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../navigation/app_screens.dart';
import 'sidebar_navigation.dart';

class AppShell extends StatelessWidget {
  final Widget child;

  const AppShell({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          SidebarNavigation(
            router: GoRouter.of(context),
            extended: MediaQuery.sizeOf(context).width >= 1180,
          ),
          const VerticalDivider(width: 1, thickness: 1),
          Expanded(child: child),
        ],
      ),
    );
  }
}
