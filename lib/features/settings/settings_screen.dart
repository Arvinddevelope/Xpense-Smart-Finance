import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/services/providers/settings_provider.dart';
import '../../../core/services/providers/auth_provider.dart' as auth_provider_lib;
import '../../../widgets/common/confirm_dialog.dart';
import '../../../core/models/currency_model.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadSettings();
    });
  }

  void _loadSettings() {
    final settingsProvider = Provider.of<SettingsProvider>(context, listen: false);
    settingsProvider.loadUserSettings();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        centerTitle: true,
      ),
      body: Consumer<SettingsProvider>(
        builder: (context, settingsProvider, child) {
          if (settingsProvider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (settingsProvider.errorMessage.isNotEmpty) {
            return _buildErrorState(settingsProvider);
          }

          return RefreshIndicator(
            onRefresh: () => _refreshSettings(settingsProvider),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Preferences',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 24),
                  
                  // Appearance Settings
                  _buildSettingsCard(
                    'Appearance',
                    Icons.brush_outlined,
                    [
                      _buildSettingsTile(
                        icon: Icons.color_lens_outlined,
                        title: 'Theme',
                        subtitle: _getThemeModeText(settingsProvider.themeMode),
                        onTap: () => Navigator.pushNamed(context, '/theme-settings'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  
                  // Notification Settings
                  _buildSettingsCard(
                    'Notifications',
                    Icons.notifications_outlined,
                    [
                      _buildSettingsTile(
                        icon: Icons.notifications_active_outlined,
                        title: 'Notification Settings',
                        subtitle: settingsProvider.notificationsEnabled 
                            ? 'Manage your notification preferences' 
                            : 'Notifications are disabled',
                        onTap: () => Navigator.pushNamed(context, '/notification-settings'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  
                  // Preferences
                  _buildSettingsCard(
                    'Preferences',
                    Icons.settings_outlined,
                    [
                      _buildSettingsTile(
                        icon: Icons.attach_money,
                        title: 'Currency',
                        subtitle: _getCurrencyText(settingsProvider.currentSettings?.currency ?? 'INR'),
                        onTap: () => Navigator.pushNamed(context, '/currency-settings'),
                      ),
                      const Divider(height: 1),
                      _buildSettingsTile(
                        icon: Icons.language,
                        title: 'Language',
                        subtitle: _getLanguageText(settingsProvider.language),
                        onTap: () => _showLanguageComingSoon(),
                      ),
                      const Divider(height: 1),
                      SwitchListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        title: const Text('App Lock'),
                        subtitle: const Text('Require authentication to access app'),
                        value: settingsProvider.appLockEnabled,
                        onChanged: (value) => _updateAppLock(settingsProvider, value),
                        secondary: Icon(
                          settingsProvider.appLockEnabled 
                              ? Icons.lock_outlined 
                              : Icons.lock_open_outlined,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  
                  const Text(
                    'App Info',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 24),
                  
                  // App Information
                  _buildSettingsCard(
                    'Information',
                    Icons.info_outlined,
                    [
                      _buildSettingsTile(
                        icon: Icons.privacy_tip_outlined,
                        title: 'Privacy Policy',
                        subtitle: 'Read our privacy policy',
                        onTap: _showPrivacyPolicy,
                      ),
                      const Divider(height: 1),
                      _buildSettingsTile(
                        icon: Icons.info_outline,
                        title: 'About',
                        subtitle: 'Learn about Xpense',
                        onTap: _showAbout,
                      ),
                      const Divider(height: 1),
                      _buildSettingsTile(
                        icon: Icons.rate_review_outlined,
                        title: 'Rate Us',
                        subtitle: 'Share your experience',
                        onTap: _showRateApp,
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  
                  // Logout
                  _buildLogoutButton(),
                  const SizedBox(height: 24),
                  
                  // Version info
                  const Align(
                    alignment: Alignment.center,
                    child: Text(
                      'Version 1.0.0',
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSettingsCard(String title, IconData icon, List<Widget> children) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    icon,
                    color: Theme.of(context).colorScheme.primary,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          ...children,
        ],
      ),
    );
  }

  Widget _buildSettingsTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          icon,
          color: Theme.of(context).colorScheme.primary,
          size: 20,
        ),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
          fontSize: 14,
        ),
      ),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: onTap,
    );
  }

  Widget _buildLogoutButton() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ElevatedButton.icon(
          onPressed: _confirmLogout,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.all(16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          icon: const Icon(Icons.logout, size: 24),
          label: const Text(
            'Logout',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildErrorState(SettingsProvider settingsProvider) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 80,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 24),
            Text(
              'Error Loading Settings',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              settingsProvider.errorMessage,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _loadSettings,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  String _getThemeModeText(ThemeMode themeMode) {
    switch (themeMode) {
      case ThemeMode.light:
        return 'Light Mode';
      case ThemeMode.dark:
        return 'Dark Mode';
      case ThemeMode.system:
        return 'System Default';
    }
  }

  String _getCurrencyText(String currencyCode) {
    final currency = Currency.getByCode(currencyCode);
    return currency != null ? '${currency.name} (${currency.symbol})' : currencyCode;
  }

  String _getLanguageText(String languageCode) {
    final languageMap = {
      'en': 'English',
      'hi': 'Hindi',
      'es': 'Spanish',
    };
    return languageMap[languageCode] ?? languageCode;
  }

  Future<void> _updateAppLock(SettingsProvider settingsProvider, bool enabled) async {
    final success = await settingsProvider.updateAppLockEnabled(enabled);
    if (!success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to update app lock setting'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _showPrivacyPolicy() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Privacy Policy'),
        content: const Text(
          'Your privacy is important to us. We collect only the necessary data to provide our services and do not share your information with third parties.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showAbout() {
    showAboutDialog(
      context: context,
      applicationName: 'Xpense',
      applicationVersion: '1.0.0',
      applicationIcon: Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primary,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(
          Icons.account_balance_wallet,
          color: Colors.white,
          size: 30,
        ),
      ),
      applicationLegalese: 'Made in India 🇮🇳',
    );
  }

  Future<bool?> showConfirmDialog({
    required BuildContext context,
    required String title,
    required String message,
    String confirmText = 'OK',
    String cancelText = 'Cancel',
  }) {
    return showDialog<bool>(
      context: context,
      builder: (dialogContext) => ConfirmDialog(
        title: title,
        content: message,
        confirmText: confirmText,
        cancelText: cancelText,
        onConfirmed: () => Navigator.of(dialogContext).pop(true),
      ),
    );
  }

  void _showRateApp() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Rate Xpense'),
        content: const Text(
          'Enjoying Xpense? Please take a moment to rate us on the Play Store. Your feedback helps us improve!',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Later'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              // In a real app, this would open the Play Store
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Redirecting to Play Store...')),
              );
            },
            child: const Text('Rate Now'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmLogout() async {
    final confirmed = await showConfirmDialog(
      context: context,
      title: 'Logout',
      message: 'Are you sure you want to logout?',
      confirmText: 'Logout',
    );
    
    if (confirmed == true && mounted) {
      final authProvider = Provider.of<auth_provider_lib.AuthProvider>(context, listen: false);
      await authProvider.signOut();
      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
      }
    }
  }

  Future<void> _refreshSettings(SettingsProvider settingsProvider) async {
    await settingsProvider.refreshSettings();
  }

  void _showLanguageComingSoon() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Language Settings'),
        content: const Text(
          'Language settings are coming soon!',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}