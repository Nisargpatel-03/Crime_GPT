import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/theme.dart';
import '../domain/auth_model.dart';
import 'auth_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final user = authState.user;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppColors.darkCard : Colors.white;
    final textColor = isDark ? AppColors.textWhite : AppColors.darkBlueText;
    final subColor = isDark ? AppColors.textLight : AppColors.textDark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'My Profile',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Active Session Security Credentials',
              style: TextStyle(color: subColor, fontSize: 14),
            ),
            const SizedBox(height: 24),

            // Profile Info Card
            Center(
              child: Container(
                constraints: const BoxConstraints(maxWidth: 600),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isDark
                        ? AppColors.borderDark
                        : AppColors.borderLight,
                  ),
                  boxShadow: isDark
                      ? []
                      : [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                ),
                padding: const EdgeInsets.all(32.0),
                child: Column(
                  children: [
                    // Badge Icon Avatar
                    CircleAvatar(
                      radius: 54,
                      backgroundColor: AppColors.primaryTeal.withOpacity(0.15),
                      foregroundColor: AppColors.primaryTeal,
                      child: const Icon(Icons.admin_panel_settings, size: 54),
                    ),
                    const SizedBox(height: 20),

                    // Name
                    Text(
                      user?.name ?? 'Inspector Arjun Sharma',
                      style: TextStyle(
                        color: textColor,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Poppins',
                      ),
                    ),
                    const SizedBox(height: 4),

                    // Role Badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primaryTeal.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppColors.primaryTeal,
                          width: 0.5,
                        ),
                      ),
                      child: Text(
                        user?.role.displayName.toUpperCase() ?? 'OFFICER',
                        style: const TextStyle(
                          color: AppColors.primaryTeal,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Profile Properties List
                    _buildProfileRow(
                      context,
                      icon: Icons.email_outlined,
                      label: 'System Registered Email',
                      value: user?.email ?? 'officer@crimegpt.gov',
                      isDark: isDark,
                    ),
                    const Divider(height: 24),

                    _buildProfileRow(
                      context,
                      icon: Icons.shield_outlined,
                      label: 'Security Authorization Level',
                      value: user?.role == UserRole.admin
                          ? 'Level 3 - Root Administrator Access'
                          : 'Level 1 - Active Patrol Investigator',
                      isDark: isDark,
                    ),
                    const Divider(height: 24),

                    _buildProfileRow(
                      context,
                      icon: Icons.login_outlined,
                      label: 'Session Authentication Stamp',
                      value: user?.lastLogin != null
                          ? user!.lastLogin!
                                .toLocal()
                                .toString()
                                .split('.')
                                .first
                          : DateTime.now()
                                .toLocal()
                                .toString()
                                .split('.')
                                .first,
                      isDark: isDark,
                    ),
                    const Divider(height: 24),

                    _buildProfileRow(
                      context,
                      icon: Icons.vpn_lock_outlined,
                      label: 'Terminal Node ID',
                      value:
                          'NODE-HYD-${user?.uid.substring(0, 4).toUpperCase() ?? 'DEMO'}',
                      isDark: isDark,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileRow(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
    required bool isDark,
  }) {
    final titleColor = isDark ? AppColors.textLight : AppColors.textDark;
    final valueColor = isDark ? AppColors.textWhite : AppColors.darkBlueText;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.primaryTeal, size: 20),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(color: titleColor, fontSize: 12)),
              const SizedBox(height: 4),
              Text(
                value,
                style: TextStyle(
                  color: valueColor,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
