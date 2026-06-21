import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_provider.dart';
import '../../theme/app_theme.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          // Profile card
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.surfaceVariant),
            ),
            child: Row(children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: AppColors.primary,
                child: Text((user?['name'] as String? ?? 'H')[0].toUpperCase(),
                    style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w700)),
              ),
              const SizedBox(width: 16),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(user?['name'] ?? '', style: Theme.of(context).textTheme.headlineMedium),
                Text(user?['email'] ?? '', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
              ])),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
                child: Text(user?['role'] ?? 'owner', style: TextStyle(color: AppColors.primary, fontSize: 12, fontWeight: FontWeight.w600)),
              ),
            ]),
          ),

          // Settings sections
          _buildSection(context, '🔔 Notifications', [
            _settingTile('Warranty Expiry Alerts', subtitle: '90, 30, 7 days before', hasToggle: true, value: true),
            _settingTile('Maintenance Reminders', hasToggle: true, value: true),
          ]),

          _buildSection(context, '🔒 Security', [
            _settingTile('Biometric Lock', hasToggle: true, value: false),
            _settingTile('Change Password', hasArrow: true),
          ]),

          _buildSection(context, '☁️ Data', [
            _settingTile('Cloud Backup', subtitle: 'Auto-backup enabled', hasArrow: true),
            _settingTile('Export Inventory Report', subtitle: 'Download PDF', hasArrow: true),
            _settingTile('Export Warranty Report', hasArrow: true),
          ]),

          _buildSection(context, 'ℹ️ About', [
            _settingTile('App Version', subtitle: '1.0.0'),
            _settingTile('Privacy Policy', hasArrow: true),
            _settingTile('Terms of Service', hasArrow: true),
          ]),

          // Logout
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            child: OutlinedButton.icon(
              onPressed: () => _confirmLogout(context),
              icon: const Icon(Icons.logout_rounded, color: AppColors.error),
              label: const Text('Sign Out', style: TextStyle(color: AppColors.error)),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.error),
                foregroundColor: AppColors.error,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(BuildContext context, String title, List<Widget> tiles) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
        child: Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
      ),
      Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.surfaceVariant),
        ),
        child: Column(children: tiles),
      ),
    ]);
  }

  Widget _settingTile(String title, {String? subtitle, bool hasToggle = false, bool hasArrow = false, bool value = false}) {
    return ListTile(
      title: Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
      subtitle: subtitle != null ? Text(subtitle, style: TextStyle(color: AppColors.textSecondary, fontSize: 12)) : null,
      trailing: hasToggle
          ? Switch(value: value, onChanged: (_) {}, activeColor: AppColors.primary)
          : hasArrow
              ? Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppColors.textHint)
              : null,
      dense: true,
    );
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sign Out', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
    if (confirm == true && context.mounted) {
      await context.read<AuthProvider>().logout();
    }
  }
}
