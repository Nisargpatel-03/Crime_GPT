import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../theme/theme.dart';
import '../../features/auth/presentation/auth_provider.dart';

class MainLayout extends ConsumerWidget {
  final int activeIndex;
  final Widget child;

  const MainLayout({super.key, required this.activeIndex, required this.child});

  void _onMenuItemSelected(BuildContext context, int index) {
    switch (index) {
      case 0:
        context.go('/dashboard');
        break;
      case 1:
        context.go('/cases');
        break;
      case 2:
        context.go('/ai-analysis');
        break;
      case 3:
        context.go('/evidence');
        break;
      case 4:
        context.go('/reports');
        break;
      case 5:
        context.go('/profile');
        break;
      case 6:
        context.go('/settings');
        break;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final width = MediaQuery.of(context).size.width;
    final isDesktop = width >= 900;
    final authState = ref.watch(authProvider);
    final user = authState.user;

    final menuItems = [
      _NavigationItem(
        title: 'Dashboard',
        icon: Icons.dashboard_outlined,
        selectedIcon: Icons.dashboard,
      ),
      _NavigationItem(
        title: 'Cases',
        icon: Icons.folder_open_outlined,
        selectedIcon: Icons.folder,
      ),
      _NavigationItem(
        title: 'AI Analysis',
        icon: Icons.psychology_outlined,
        selectedIcon: Icons.psychology,
      ),
      _NavigationItem(
        title: 'Evidence',
        icon: Icons.attachment_outlined,
        selectedIcon: Icons.attachment,
      ),
      _NavigationItem(
        title: 'Reports',
        icon: Icons.analytics_outlined,
        selectedIcon: Icons.analytics,
      ),
      _NavigationItem(
        title: 'Profile',
        icon: Icons.person_outline,
        selectedIcon: Icons.person,
      ),
      _NavigationItem(
        title: 'Settings',
        icon: Icons.settings_outlined,
        selectedIcon: Icons.settings,
      ),
    ];

    if (isDesktop) {
      return Scaffold(
        body: Row(
          children: [
            // Permanent Sidebar
            Container(
              width: 260,
              color: AppColors.darkBg,
              child: Column(
                children: [
                  // Logo/Header
                  Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.security,
                          color: AppColors.primaryTeal,
                          size: 32,
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'CRIMEGPT',
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(
                                    color: AppColors.textWhite,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1.5,
                                  ),
                            ),
                            Text(
                              'LEGAL INTELLIGENCE',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: AppColors.primaryTeal,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 8,
                                    letterSpacing: 1.0,
                                  ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const Divider(color: AppColors.borderDark, height: 1),
                  const SizedBox(height: 16),

                  // Menu Items
                  Expanded(
                    child: ListView.builder(
                      itemCount: menuItems.length,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      itemBuilder: (context, index) {
                        final item = menuItems[index];
                        final isSelected = index == activeIndex;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 6.0),
                          child: InkWell(
                            onTap: () => _onMenuItemSelected(context, index),
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.darkCard
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(8),
                                border: isSelected
                                    ? Border.all(
                                        color: AppColors.primaryTeal
                                            .withOpacity(0.3),
                                        width: 1,
                                      )
                                    : null,
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    isSelected ? item.selectedIcon : item.icon,
                                    color: isSelected
                                        ? AppColors.primaryTeal
                                        : AppColors.textLight,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 16),
                                  Text(
                                    item.title,
                                    style: TextStyle(
                                      color: isSelected
                                          ? AppColors.primaryTeal
                                          : AppColors.textWhite,
                                      fontWeight: isSelected
                                          ? FontWeight.w600
                                          : FontWeight.normal,
                                      fontSize: 14,
                                      fontFamily: 'Poppins',
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  // User Details Card at bottom
                  const Divider(color: AppColors.borderDark, height: 1),
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: AppColors.primaryTeal
                                  .withOpacity(0.2),
                              foregroundColor: AppColors.primaryTeal,
                              child: Text(
                                user?.name.substring(0, 1).toUpperCase() ?? 'O',
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    user?.name ?? 'Officer Name',
                                    style: const TextStyle(
                                      color: AppColors.textWhite,
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    user?.role.displayName ?? 'Officer',
                                    style: const TextStyle(
                                      color: AppColors.primaryTeal,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: () {
                              ref.read(authProvider.notifier).logout();
                            },
                            icon: const Icon(Icons.logout, size: 16),
                            label: const Text(
                              'Logout',
                              style: TextStyle(fontSize: 12),
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.redAccent,
                              side: const BorderSide(
                                color: Colors.redAccent,
                                width: 0.5,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(6),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 10),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const VerticalDivider(width: 1, color: AppColors.borderDark),
            // Content
            Expanded(child: child),
          ],
        ),
      );
    } else {
      // Mobile Layout (Bottom Nav Bar + AppBar with Drawer)
      return Scaffold(
        appBar: AppBar(
          title: Row(
            children: [
              const Icon(
                Icons.security,
                color: AppColors.primaryTeal,
                size: 24,
              ),
              const SizedBox(width: 8),
              Text(
                menuItems[activeIndex].title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          iconTheme: const IconThemeData(color: AppColors.primaryTeal),
        ),
        drawer: Drawer(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          child: Column(
            children: [
              DrawerHeader(
                decoration: const BoxDecoration(color: AppColors.darkBg),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.security,
                        color: AppColors.primaryTeal,
                        size: 48,
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'CRIMEGPT',
                        style: TextStyle(
                          color: AppColors.textWhite,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.5,
                        ),
                      ),
                      Text(
                        user?.email ?? '',
                        style: const TextStyle(
                          color: AppColors.textLight,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    ListTile(
                      leading: const Icon(Icons.person),
                      title: const Text('My Profile'),
                      selected: activeIndex == 5,
                      onTap: () {
                        Navigator.pop(context);
                        _onMenuItemSelected(context, 5);
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.settings),
                      title: const Text('Settings'),
                      selected: activeIndex == 6,
                      onTap: () {
                        Navigator.pop(context);
                        _onMenuItemSelected(context, 6);
                      },
                    ),
                  ],
                ),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.logout, color: Colors.redAccent),
                title: const Text(
                  'Logout',
                  style: TextStyle(color: Colors.redAccent),
                ),
                onTap: () {
                  Navigator.pop(context);
                  ref.read(authProvider.notifier).logout();
                },
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
        body: child,
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: activeIndex > 4
              ? 0
              : activeIndex, // Map profile/settings to Dashboard in bottom bar
          onTap: (index) {
            _onMenuItemSelected(context, index);
          },
          type: BottomNavigationBarType.fixed,
          backgroundColor: Theme.of(context).brightness == Brightness.dark
              ? AppColors.darkBg
              : Colors.white,
          selectedItemColor: AppColors.primaryTeal,
          unselectedItemColor: AppColors.textLight,
          items: [
            BottomNavigationBarItem(
              icon: Icon(menuItems[0].icon),
              activeIcon: Icon(menuItems[0].selectedIcon),
              label: 'Dashboard',
            ),
            BottomNavigationBarItem(
              icon: Icon(menuItems[1].icon),
              activeIcon: Icon(menuItems[1].selectedIcon),
              label: 'Cases',
            ),
            BottomNavigationBarItem(
              icon: Icon(menuItems[2].icon),
              activeIcon: Icon(menuItems[2].selectedIcon),
              label: 'AI Analyser',
            ),
            BottomNavigationBarItem(
              icon: Icon(menuItems[3].icon),
              activeIcon: Icon(menuItems[3].selectedIcon),
              label: 'Evidence',
            ),
            BottomNavigationBarItem(
              icon: Icon(menuItems[4].icon),
              activeIcon: Icon(menuItems[4].selectedIcon),
              label: 'Reports',
            ),
          ],
        ),
      );
    }
  }
}

class _NavigationItem {
  final String title;
  final IconData icon;
  final IconData selectedIcon;

  _NavigationItem({
    required this.title,
    required this.icon,
    required this.selectedIcon,
  });
}
