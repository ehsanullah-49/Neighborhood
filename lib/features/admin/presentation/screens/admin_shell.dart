import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';

class AdminShell extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const AdminShell({super.key, required this.navigationShell});

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF1E3A8A);

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          child: NavigationBar(
            backgroundColor: Colors.white,
            indicatorColor: primaryColor.withOpacity(0.1),
            selectedIndex: navigationShell.currentIndex,
            onDestinationSelected: (index) {
              navigationShell.goBranch(
                index,
                initialLocation: index == navigationShell.currentIndex,
              );
            },
            height: 70,
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            destinations: const [
              NavigationDestination(
                icon: Icon(Iconsax.category),
                selectedIcon: Icon(Iconsax.category, color: primaryColor),
                label: 'Dashboard',
              ),
              NavigationDestination(
                icon: Icon(Iconsax.people),
                selectedIcon: Icon(Iconsax.people, color: primaryColor),
                label: 'Users',
              ),
              NavigationDestination(
                icon: Icon(Iconsax.document_text),
                selectedIcon: Icon(Iconsax.document_text, color: primaryColor),
                label: 'Posts',
              ),
              NavigationDestination(
                icon: Icon(Iconsax.danger),
                selectedIcon: Icon(Iconsax.danger, color: primaryColor),
                label: 'Reports',
              ),
              NavigationDestination(
                icon: Icon(Iconsax.setting),
                selectedIcon: Icon(Iconsax.setting, color: primaryColor),
                label: 'Settings',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
