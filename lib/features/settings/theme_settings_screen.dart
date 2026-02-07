import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/services/providers/settings_provider.dart';

class ThemeSettingsScreen extends StatefulWidget {
  const ThemeSettingsScreen({super.key});

  @override
  State<ThemeSettingsScreen> createState() => _ThemeSettingsScreenState();
}

class _ThemeSettingsScreenState extends State<ThemeSettingsScreen> {
  bool _isUpdating = false;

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
        title: const Text('Theme Settings'),
        centerTitle: true,
      ),
      body: Consumer<SettingsProvider>(
        builder: (context, settingsProvider, child) {
          if (settingsProvider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          return RefreshIndicator(
            onRefresh: () => _refreshSettings(settingsProvider),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Appearance',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Customize the look and feel of your app',
                    style: TextStyle(
                      fontSize: 16,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 24),
                  
                  // Theme Selection
                  _buildThemeSelectionCard(settingsProvider),
                  const SizedBox(height: 24),
                  
                  // Preview Section
                  _buildPreviewCard(settingsProvider),
                  const SizedBox(height: 24),
                  
                  // Additional Customizations
                  _buildCustomizationCard(settingsProvider),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildThemeSelectionCard(SettingsProvider settingsProvider) {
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
                  child: const Icon(
                    Icons.color_lens_outlined,
                    color: Colors.blue,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Theme Mode',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          StatefulBuilder(
            builder: (context, setState) => Column(
              children: [
                RadioListTile<ThemeMode>(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  title: const Text('System Default'),
                  subtitle: const Text('Follow your device theme'),
                  value: ThemeMode.system,
                  groupValue: settingsProvider.themeMode,
                  onChanged: (value) => _updateTheme(settingsProvider, value!),
                ),
                const Divider(height: 1),
                RadioListTile<ThemeMode>(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  title: const Text('Light Mode'),
                  subtitle: const Text('Bright and clean interface'),
                  value: ThemeMode.light,
                  groupValue: settingsProvider.themeMode,
                  onChanged: (value) => _updateTheme(settingsProvider, value!),
                ),
                const Divider(height: 1),
                RadioListTile<ThemeMode>(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  title: const Text('Dark Mode'),
                  subtitle: const Text('Easy on the eyes in low light'),
                  value: ThemeMode.dark,
                  groupValue: settingsProvider.themeMode,
                  onChanged: (value) => _updateTheme(settingsProvider, value!),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreviewCard(SettingsProvider settingsProvider) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Preview',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: settingsProvider.themeMode == ThemeMode.dark 
                    ? Colors.grey[900] 
                    : settingsProvider.themeMode == ThemeMode.light 
                        ? Colors.grey[100] 
                        : Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: settingsProvider.themeMode == ThemeMode.dark 
                      ? Colors.grey[700]! 
                      : Colors.grey[300]!,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: settingsProvider.themeMode == ThemeMode.dark 
                              ? Colors.blue[300] 
                              : Colors.blue,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Icon(
                          Icons.account_balance_wallet,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Total Balance',
                            style: TextStyle(
                              color: settingsProvider.themeMode == ThemeMode.dark 
                                  ? Colors.grey[400] 
                                  : Colors.grey[600],
                              fontSize: 14,
                            ),
                          ),
                          const Text(
                            '₹45,230.50',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: settingsProvider.themeMode == ThemeMode.dark 
                              ? Colors.green[900] 
                              : Colors.green[100],
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '+12.5%',
                          style: TextStyle(
                            color: settingsProvider.themeMode == ThemeMode.dark 
                                ? Colors.green[300] 
                                : Colors.green[800],
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildPreviewStat(
                        'Income',
                        '₹25,000',
                        Colors.green,
                        settingsProvider.themeMode,
                      ),
                      _buildPreviewStat(
                        'Expenses',
                        '₹12,500',
                        Colors.red,
                        settingsProvider.themeMode,
                      ),
                      _buildPreviewStat(
                        'Savings',
                        '₹12,730',
                        Colors.blue,
                        settingsProvider.themeMode,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPreviewStat(String label, String value, Color color, ThemeMode themeMode) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            color: themeMode == ThemeMode.dark ? Colors.grey[400] : Colors.grey[600],
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ],
    );
  }

  Widget _buildCustomizationCard(SettingsProvider settingsProvider) {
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
                  child: const Icon(
                    Icons.tune_outlined,
                    color: Colors.purple,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Customization',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          SwitchListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            title: const Text('OLED Friendly Dark Theme'),
            subtitle: const Text('Use pure black backgrounds in dark mode'),
            value: false,
            onChanged: (value) {
              // Future implementation
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Feature coming soon'),
                  backgroundColor: Colors.orange,
                ),
              );
            },
            secondary: const Icon(Icons.dark_mode_outlined, color: Colors.grey),
          ),
          const Divider(height: 1),
          SwitchListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            title: const Text('Reduce Motion'),
            subtitle: const Text('Reduce animations and motion effects'),
            value: false,
            onChanged: (value) {
              // Future implementation
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Feature coming soon'),
                  backgroundColor: Colors.orange,
                ),
              );
            },
            secondary: const Icon(Icons.animation_outlined, color: Colors.grey),
          ),
          const Divider(height: 1),
          SwitchListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            title: const Text('High Contrast'),
            subtitle: const Text('Increase contrast for better readability'),
            value: false,
            onChanged: (value) {
              // Future implementation
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Feature coming soon'),
                  backgroundColor: Colors.orange,
                ),
              );
            },
            secondary: const Icon(Icons.contrast_outlined, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Future<void> _updateTheme(SettingsProvider settingsProvider, ThemeMode themeMode) async {
    if (_isUpdating) return;
    
    setState(() => _isUpdating = true);
    
    final success = await settingsProvider.updateThemeMode(themeMode);
    
    if (success) {
      // Apply theme immediately
      // The theme will be applied through the main app's themeMode listener
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to update theme'),
          backgroundColor: Colors.red,
        ),
      );
    }
    
    setState(() => _isUpdating = false);
  }

  Future<void> _refreshSettings(SettingsProvider settingsProvider) async {
    await settingsProvider.refreshSettings();
  }
}