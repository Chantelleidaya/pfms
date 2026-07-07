import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/finance_data_service.dart';
import '../theme/app_theme.dart';
import 'analytics_screen.dart';
import 'savings_screen.dart';
import 'settings_screen.dart';
import 'login_screen.dart';

/// User profile screen: avatar, name/email, and a menu linking to
/// Savings Goals, Analytics, Settings, and Log out.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Log Out'),
        content: const Text('Are you sure you want to log out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              context.read<FinanceDataService>().logout();
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            },
            child: const Text('Log Out', style: TextStyle(color: AppColors.expense)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<FinanceDataService>().currentUser;

    return Scaffold(
      backgroundColor: AppColors.mintBackground,
      appBar: AppBar(
        title: const Text('Profile'),
        backgroundColor: AppColors.mintBackground,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: Column(
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundColor: AppColors.primary,
                  child: Text(
                    user?.initials ?? 'AO',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 14),
                Text(user?.fullName ?? 'Amara Odhiambo',
                    style: AppTextStyles.heading2),
                const SizedBox(height: 4),
                Text(user?.email ?? 'amara@example.com',
                    style: AppTextStyles.bodyMuted),
              ],
            ),
          ),
          const SizedBox(height: 28),
          _ProfileMenuItem(
            icon: Icons.savings_outlined,
            label: 'Savings Goals',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SavingsScreen()),
            ),
          ),
          _ProfileMenuItem(
            icon: Icons.bar_chart_rounded,
            label: 'Analytics',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const AnalyticsScreen()),
            ),
          ),
          _ProfileMenuItem(
            icon: Icons.settings_outlined,
            label: 'Settings',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
          _ProfileMenuItem(
            icon: Icons.help_outline_rounded,
            label: 'Help & Support',
            onTap: () {},
          ),
          const SizedBox(height: 10),
          _ProfileMenuItem(
            icon: Icons.logout_rounded,
            label: 'Log Out',
            color: AppColors.expense,
            onTap: () => _confirmLogout(context),
          ),
        ],
      ),
    );
  }
}

class _ProfileMenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color color;

  const _ProfileMenuItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color = AppColors.textPrimary,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(14),
      ),
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon, color: color),
        title: Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w500)),
        trailing: Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}
