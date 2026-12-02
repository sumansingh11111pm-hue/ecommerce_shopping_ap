import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../address/address_book_screen.dart';


class SettingsScreen extends StatefulWidget {
  final VoidCallback? onLogout;

  const SettingsScreen({
    super.key,
    this.onLogout,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool notificationsEnabled = true;
  bool isLoading = true;

  static const Color primaryColor = Color(0xFF2874F0);
  static const Color backgroundColor = Color(0xFFF5F6FA);

  @override
  void initState() {
    super.initState();
    loadSettings();
  }

  Future<void> loadSettings() async {
    SharedPreferences prefs =
    await SharedPreferences.getInstance();

    if (!mounted) return;

    setState(() {
      notificationsEnabled =
          prefs.getBool('notifications_enabled') ?? true;
      isLoading = false;
    });
  }

  Future<void> updateNotification(bool value) async {
    setState(() {
      notificationsEnabled = value;
    });

    SharedPreferences prefs =
    await SharedPreferences.getInstance();

    await prefs.setBool('notifications_enabled', value);
  }

  void openAddressBook() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddressesScreen(),
      ),
    );
  }

  void showInformation(String title, String message) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(title),
          content: Text(message),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'OK',
                style: TextStyle(color: primaryColor),
              ),
            ),
          ],
        );
      },
    );
  }

  void showLogoutDialog() {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: const Text(
            'Logout',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: const Text(
            'Are you sure you want to logout from ShopEasy?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext);

                if (widget.onLogout != null) {
                  widget.onLogout!();
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Please connect your logout function.',
                      ),
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(
            Icons.arrow_back,
            color: Colors.black,
          ),
        ),
        title: const Text(
          'Settings',
          style: TextStyle(
            color: Colors.black,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: isLoading
          ? const Center(
        child: CircularProgressIndicator(
          color: primaryColor,
        ),
      )
          : ListView(
        padding: const EdgeInsets.all(16),
        children: [

          // Profile Header
          _buildProfileHeader(),

          const SizedBox(height: 25),

          // Account Settings
          _buildSectionTitle('ACCOUNT SETTINGS'),

          _buildSettingsCard([
            _buildSettingsTile(
              icon: Icons.person_outline,
              title: 'My Profile',
              subtitle: 'Manage your personal information',
              onTap: () {
                showInformation(
                  'My Profile',
                  'Connect your Profile Screen here.',
                );
              },
            ),

            _buildDivider(),

            _buildSettingsTile(
              icon: Icons.location_on_outlined,
              title: 'Address Book',
              subtitle: 'Manage your delivery addresses',
              onTap: openAddressBook,
            ),

            _buildDivider(),

            _buildSettingsTile(
              icon: Icons.lock_outline,
              title: 'Change Password',
              subtitle: 'Update your account password',
              onTap: () {
                showInformation(
                  'Change Password',
                  'Connect your Change Password Screen here.',
                );
              },
            ),
          ]),

          const SizedBox(height: 25),

          // Preferences
          _buildSectionTitle('PREFERENCES'),

          _buildSettingsCard([
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
              child: Row(
                children: [
                  _buildIcon(Icons.notifications_none),
                  const SizedBox(width: 14),

                  const Expanded(
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Notifications',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Manage app notifications',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),

                  Switch(
                    value: notificationsEnabled,
                    activeThumbColor: primaryColor,
                    onChanged: updateNotification,
                  ),
                ],
              ),
            ),

            _buildDivider(),

            _buildSettingsTile(
              icon: Icons.language_outlined,
              title: 'Language',
              subtitle: 'English',
              onTap: () {
                showInformation(
                  'Language',
                  'English is currently selected.',
                );
              },
            ),
          ]),

          const SizedBox(height: 25),

          // Support
          _buildSectionTitle('SUPPORT & LEGAL'),

          _buildSettingsCard([
            _buildSettingsTile(
              icon: Icons.help_outline,
              title: 'Help & Support',
              subtitle: 'Get help with your orders',
              onTap: () {
                showInformation(
                  'Help & Support',
                  'Contact ShopEasy customer support.',
                );
              },
            ),

            _buildDivider(),

            _buildSettingsTile(
              icon: Icons.privacy_tip_outlined,
              title: 'Privacy Policy',
              subtitle: 'Read our privacy policy',
              onTap: () {
                showInformation(
                  'Privacy Policy',
                  'ShopEasy Privacy Policy',
                );
              },
            ),

            _buildDivider(),

            _buildSettingsTile(
              icon: Icons.description_outlined,
              title: 'Terms & Conditions',
              subtitle: 'Read terms and conditions',
              onTap: () {
                showInformation(
                  'Terms & Conditions',
                  'ShopEasy Terms and Conditions',
                );
              },
            ),

            _buildDivider(),

            _buildSettingsTile(
              icon: Icons.info_outline,
              title: 'About ShopEasy',
              subtitle: 'Version 1.0.0',
              onTap: () {
                showInformation(
                  'About ShopEasy',
                  'ShopEasy E-Commerce App\nVersion 1.0.0',
                );
              },
            ),
          ]),

          const SizedBox(height: 25),

          // Logout
          _buildSettingsCard([
            _buildSettingsTile(
              icon: Icons.logout,
              title: 'Logout',
              subtitle: 'Sign out from your account',
              iconColor: Colors.red,
              titleColor: Colors.red,
              showArrow: false,
              onTap: showLogoutDialog,
            ),
          ]),

          const SizedBox(height: 25),

          const Center(
            child: Column(
              children: [
                Text(
                  'ShopEasy',
                  style: TextStyle(
                    fontSize: 20,
                    color: primaryColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Made for a better shopping experience',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Version 1.0.0',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 25),
        ],
      ),
    );
  }

  // Profile Header
  Widget _buildProfileHeader() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            height: 60,
            width: 60,
            decoration: BoxDecoration(
              color: const Color(0xFFEAF2FF),
              borderRadius: BorderRadius.circular(50),
            ),
            child: const Icon(
              Icons.person,
              color: primaryColor,
              size: 35,
            ),
          ),

          const SizedBox(width: 15),

          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome to ShopEasy',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Manage your account settings',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),

          const Icon(
            Icons.verified_user_outlined,
            color: primaryColor,
          ),
        ],
      ),
    );
  }

  // Section Title
  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, left: 3),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.grey,
          letterSpacing: 1,
        ),
      ),
    );
  }

  // Settings Card
  Widget _buildSettingsCard(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        children: children,
      ),
    );
  }

  // Settings Tile
  Widget _buildSettingsTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color iconColor = primaryColor,
    Color titleColor = Colors.black,
    bool showArrow = true,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 15,
        ),
        child: Row(
          children: [
            _buildIcon(icon, color: iconColor),

            const SizedBox(width: 14),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: titleColor,
                    ),
                  ),

                  const SizedBox(height: 4),

                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),

            if (showArrow)
              const Icon(
                Icons.arrow_forward_ios,
                size: 15,
                color: Colors.grey,
              ),
          ],
        ),
      ),
    );
  }

  // Icon Container
  Widget _buildIcon(
      IconData icon, {
        Color color = primaryColor,
      }) {
    return Container(
      height: 40,
      width: 40,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(
        icon,
        color: color,
        size: 21,
      ),
    );
  }

  // Divider
  Widget _buildDivider() {
    return Padding(
      padding: const EdgeInsets.only(left: 70),
      child: Divider(
        height: 1,
        color: Colors.grey.shade200,
      ),
    );
  }
}