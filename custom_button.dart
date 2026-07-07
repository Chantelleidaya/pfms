import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// App settings: notification/currency preferences and app info.
/// Uses local widget state for toggle switches (mock persistence).
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _pushNotifications = true;
  bool _budgetAlerts = true;
  bool _biometricLogin = false;
  String _currency = 'KES';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.mintBackground,
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: AppColors.mintBackground,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text('Preferences', style: AppTextStyles.label),
          const SizedBox(height: 10),
          _SettingsCard(
            children: [
              _SwitchTile(
                title: 'Push Notifications',
                subtitle: 'Get notified about account activity',
                value: _pushNotifications,
                onChanged: (v) => setState(() => _pushNotifications = v),
              ),
              const Divider(height: 1, color: AppColors.border),
              _SwitchTile(
                title: 'Budget Alerts',
                subtitle: 'Alert me when nearing my budget limit',
                value: _budgetAlerts,
                onChanged: (v) => setState(() => _budgetAlerts = v),
              ),
              const Divider(height: 1, color: AppColors.border),
              _SwitchTile(
                title: 'Biometric Login',
                subtitle: 'Use fingerprint or Face ID to log in',
                value: _biometricLogin,
                onChanged: (v) => setState(() => _biometricLogin = v),
              ),
            ],
          ),
          const SizedBox(height: 22),
          const Text('Currency', style: AppTextStyles.label),
          const SizedBox(height: 10),
          _SettingsCard(
            children: [
              ListTile(
                title: const Text('Default Currency'),
                trailing: DropdownButton<String>(
                  value: _currency,
                  underline: const SizedBox(),
                  items: const ['KES', 'USD', 'EUR', 'GBP']
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _currency = v);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          const Text('About', style: AppTextStyles.label),
          const SizedBox(height: 10),
          _SettingsCard(
            children: const [
              ListTile(title: Text('App Version'), trailing: Text('1.0.0')),
              Divider(height: 1, color: AppColors.border),
              ListTile(title: Text('Privacy Policy'), trailing: Icon(Icons.chevron_right)),
              Divider(height: 1, color: AppColors.border),
              ListTile(title: Text('Terms of Service'), trailing: Icon(Icons.chevron_right)),
            ],
          ),
        ],
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  final List<Widget> children;
  const _SettingsCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(children: children),
    );
  }
}

class _SwitchTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SwitchTile({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      subtitle: Text(subtitle, style: AppTextStyles.bodyMuted),
      value: value,
      activeColor: AppColors.primary,
      onChanged: onChanged,
    );
  }
}
