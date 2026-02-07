import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/services/providers/settings_provider.dart';

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() => _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState extends State<NotificationSettingsScreen> {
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
        title: const Text('Notification Settings'),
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
                    'Notification Preferences',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Customize when and how you receive notifications',
                    style: TextStyle(
                      fontSize: 16,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 24),
                  
                  // Master Notification Toggle
                  _buildMasterToggleCard(settingsProvider),
                  const SizedBox(height: 24),
                  
                  // Notification Types
                  _buildNotificationTypesCard(settingsProvider),
                  const SizedBox(height: 24),
                  
                  // Notification Schedule
                  _buildScheduleCard(settingsProvider),
                  const SizedBox(height: 24),
                  
                  // Preview Section
                  _buildPreviewCard(settingsProvider),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildMasterToggleCard(SettingsProvider settingsProvider) {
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
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    settingsProvider.notificationsEnabled 
                        ? Icons.notifications_active_outlined 
                        : Icons.notifications_off_outlined,
                    color: Theme.of(context).colorScheme.primary,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'All Notifications',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Enable Notifications'),
              subtitle: Text(
                settingsProvider.notificationsEnabled 
                    ? 'You will receive all enabled notifications' 
                    : 'All notifications are currently disabled',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              value: settingsProvider.notificationsEnabled,
              onChanged: (value) => _updateNotificationsEnabled(settingsProvider, value),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationTypesCard(SettingsProvider settingsProvider) {
    final isDisabled = !settingsProvider.notificationsEnabled;
    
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
                    Icons.notifications_outlined,
                    color: Colors.blue,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Notification Types',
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
            title: const Text('Expense Added'),
            subtitle: const Text('Notify when a new expense is recorded'),
            value: settingsProvider.expenseAlerts && !isDisabled,
            onChanged: isDisabled ? null : (value) => _updateExpenseAlerts(settingsProvider, value),
            secondary: Icon(
              Icons.arrow_upward_outlined,
              color: isDisabled ? Colors.grey : Colors.red,
            ),
          ),
          const Divider(height: 1),
          SwitchListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            title: const Text('Budget Exceeded'),
            subtitle: const Text('Notify when you exceed your budget limit'),
            value: settingsProvider.budgetAlerts && !isDisabled,
            onChanged: isDisabled ? null : (value) => _updateBudgetAlerts(settingsProvider, value),
            secondary: Icon(
              Icons.warning_outlined,
              color: isDisabled ? Colors.grey : Colors.orange,
            ),
          ),
          const Divider(height: 1),
          SwitchListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            title: const Text('Monthly Summary'),
            subtitle: const Text('Receive monthly financial summary'),
            value: settingsProvider.monthlySummary && !isDisabled,
            onChanged: isDisabled ? null : (value) => _updateMonthlySummary(settingsProvider, value),
            secondary: Icon(
              Icons.analytics_outlined,
              color: isDisabled ? Colors.grey : Colors.green,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScheduleCard(SettingsProvider settingsProvider) {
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
                    Icons.schedule_outlined,
                    color: Colors.purple,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Notification Schedule',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            title: const Text('Daily Summary Time'),
            subtitle: const Text('Set time for daily financial summary'),
            trailing: const Text('09:00 AM'),
            onTap: _showTimePicker,
            enabled: settingsProvider.notificationsEnabled,
          ),
          const Divider(height: 1),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            title: const Text('Weekly Report Day'),
            subtitle: const Text('Set day for weekly financial report'),
            trailing: const Text('Monday'),
            onTap: _showDayPicker,
            enabled: settingsProvider.notificationsEnabled,
          ),
          const Divider(height: 1),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            title: const Text('Monthly Report Day'),
            subtitle: const Text('Set day for monthly financial report'),
            trailing: const Text('1st of month'),
            onTap: _showMonthlyDayPicker,
            enabled: settingsProvider.notificationsEnabled,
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
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(
                          color: Colors.blue,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.account_balance_wallet,
                          color: Colors.white,
                          size: 16,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        'Xpense',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '9:00 AM',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Daily Summary',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Your expenses today: ₹1,250. Spent 65% of your daily budget.',
                    style: TextStyle(
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _updateNotificationsEnabled(SettingsProvider settingsProvider, bool enabled) async {
    if (_isUpdating) return;
    
    setState(() => _isUpdating = true);
    
    final success = await settingsProvider.updateNotificationsEnabled(enabled);
    
    if (!success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to update notification settings'),
          backgroundColor: Colors.red,
        ),
      );
    }
    
    if (mounted) {
      setState(() => _isUpdating = false);
    }
  }

  Future<void> _updateExpenseAlerts(SettingsProvider settingsProvider, bool enabled) async {
    if (_isUpdating) return;
    
    setState(() => _isUpdating = true);
    
    final success = await settingsProvider.updateExpenseAlerts(enabled);
    
    if (!success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to update expense alerts'),
          backgroundColor: Colors.red,
        ),
      );
    }
    
    if (mounted) {
      setState(() => _isUpdating = false);
    }
  }

  Future<void> _updateBudgetAlerts(SettingsProvider settingsProvider, bool enabled) async {
    if (_isUpdating) return;
    
    setState(() => _isUpdating = true);
    
    final success = await settingsProvider.updateBudgetAlerts(enabled);
    
    if (!success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to update budget alerts'),
          backgroundColor: Colors.red,
        ),
      );
    }
    
    if (mounted) {
      setState(() => _isUpdating = false);
    }
  }

  Future<void> _updateMonthlySummary(SettingsProvider settingsProvider, bool enabled) async {
    if (_isUpdating) return;
    
    setState(() => _isUpdating = true);
    
    final success = await settingsProvider.updateMonthlySummary(enabled);
    
    if (!success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to update monthly summary'),
          backgroundColor: Colors.red,
        ),
      );
    }
    
    if (mounted) {
      setState(() => _isUpdating = false);
    }
  }

  void _showTimePicker() {
    showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    ).then((time) {
      if (time != null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Daily summary time set to ${time.format(context)}'),
            backgroundColor: Colors.green,
          ),
        );
      }
    });
  }

  void _showDayPicker() {
    final days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    String selectedDay = 'Monday'; // Default value
    
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Select Weekly Report Day',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ...days.map((day) => RadioListTile<String>(
                    title: Text(day),
                    value: day,
                    groupValue: selectedDay,
                    onChanged: (value) {
                      if (value != null) {
                        setModalState(() {
                          selectedDay = value;
                        });
                        Navigator.pop(context);
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Weekly report day set to $value'),
                              backgroundColor: Colors.green,
                            ),
                          );
                        }
                      }
                    },
                  )),
                  const SizedBox(height: 16),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showMonthlyDayPicker() {
    int selectedDay = 1; // Default value
    
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Select Monthly Report Day',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ...List.generate(28, (index) => index + 1).map((day) => RadioListTile<int>(
                    title: Text('Day $day'),
                    value: day,
                    groupValue: selectedDay,
                    onChanged: (value) {
                      if (value != null) {
                        setModalState(() {
                          selectedDay = value;
                        });
                        Navigator.pop(context);
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Monthly report day set to Day $value'),
                              backgroundColor: Colors.green,
                            ),
                          );
                        }
                      }
                    },
                  )),
                  const SizedBox(height: 16),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _refreshSettings(SettingsProvider settingsProvider) async {
    await settingsProvider.refreshSettings();
  }
}