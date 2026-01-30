import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rent_home/constants.dart';
import 'package:rent_home/controller/auth_controller.dart';
import 'package:rent_home/faq_page.dart';
import 'package:rent_home/screens/about_page.dart';
import 'package:rent_home/screens/privacy-policy_page.dart';
import 'package:rent_home/screens/terms_condition_user_page.dart';
import 'package:rent_home/service/theme_service.dart';

class SettingsPage extends StatefulWidget {
  @override
  _SettingsPageState createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final ThemeService _themeService = ThemeService();
  final authController = Get.find<AuthController>();
  void _handleLogout() async {
    final confirm = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: const Text('Logout'),
            style: TextButton.styleFrom(
              foregroundColor: Colors.red,
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await authController.logout();
    }
  }

  void _handleDeleteAccount() async {
    // First confirmation dialog
    final firstConfirm = await Get.dialog<bool>(
      AlertDialog(
        title: Row(
          children: [
            Icon(Icons.warning, color: Colors.red, size: 28),
            SizedBox(width: 8),
            Text('Delete Account', style: TextStyle(color: Colors.red)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Are you sure you want to delete your account?',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
            ),
            SizedBox(height: 12),
            Text(
              'This action will permanently:',
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
            SizedBox(height: 8),
            Text('• Delete all your property listings'),
            Text('• Remove your booking history'),
            Text('• Delete your profile and personal data'),
            Text('• Cancel any pending reservations'),
            SizedBox(height: 12),
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.red.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Icon(Icons.error_outline, color: Colors.red, size: 20),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'This action cannot be undone!',
                      style: TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Get.back(result: true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Continue'),
          ),
        ],
      ),
    );

    if (firstConfirm != true) return;

    // Second confirmation dialog with text input
    final TextEditingController confirmController = TextEditingController();
    final secondConfirm = await Get.dialog<bool>(
      AlertDialog(
        title: Text(
          'Final Confirmation',
          style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'To confirm account deletion, please type "DELETE" below:',
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
            SizedBox(height: 16),
            TextField(
              controller: confirmController,
              decoration: InputDecoration(
                hintText: 'Type DELETE here',
                border: OutlineInputBorder(),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.red),
                ),
              ),
              textCapitalization: TextCapitalization.characters,
            ),
            SizedBox(height: 12),
            Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.orange, size: 18),
                  SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Your account will be deleted immediately',
                      style: TextStyle(
                        color: Colors.orange[800],
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Cancel'),
          ),
          Obx(() => ElevatedButton(
                onPressed: authController.isLoading.value
                    ? null
                    : () {
                        if (confirmController.text.trim().toUpperCase() ==
                            'DELETE') {
                          Get.back(result: true);
                        } else {
                          Get.snackbar(
                            'Error',
                            'Please type "DELETE" to confirm',
                            backgroundColor: Colors.red,
                            colorText: Colors.white,
                          );
                        }
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
                child: authController.isLoading.value
                    ? SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Text('Delete Account'),
              )),
        ],
      ),
    );

    if (secondConfirm == true) {
      await authController.deleteAccount();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kcontentColor,
      appBar: AppBar(
        title: Text('Settings'),
        backgroundColor: kprimaryColor,
        foregroundColor: kcontentColor,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
          ),
          onPressed: () {
            Get.back();
          },
        ),
      ),
      body: ListView(
        padding: EdgeInsets.all(16.0),
        children: [
          // Container(
          //   margin: const EdgeInsets.symmetric(vertical: 4),
          //   padding: const EdgeInsets.symmetric(vertical: 5),
          //   decoration: BoxDecoration(
          //       color: kscaffoldColor,
          //       boxShadow: [
          //         BoxShadow(
          //           color: Colors.grey.withOpacity(0.1),
          //           spreadRadius: 1,
          //           blurRadius: 3,
          //           offset: const Offset(0, 3),
          //         )
          //       ],
          //       borderRadius: BorderRadius.circular(10)),
          //   child: Obx(
          //     () => SwitchTile(
          //       title: "Dark Mode",
          //       value: _themeService.isDarkMode.value,
          //       onChanged: (value) {
          //         // _themeService.toggleTheme();
          //         //comming soon
          //         Get.snackbar(
          //           "Feature Coming Soon",
          //           "Dark mode will be available in the next update.",
          //           snackPosition: SnackPosition.BOTTOM,
          //           backgroundColor: Colors.black54,
          //           colorText: Colors.white,
          //         );
          //       },
          //     ),
          //   ),
          // ),
          // SizedBox(height: 20),
          SectionHeader(title: "Application"),
          SettingsTile(
            title: "About Us",
            onTap: () {
              // Handle About Us action
              Navigator.push(context,
                  MaterialPageRoute(builder: (context) => AboutPage()));
            },
          ),
          SettingsTile(
            title: "Terms and Conditions",
            onTap: () {
              // Handle Terms and Conditions action
              Navigator.push(context,
                  MaterialPageRoute(builder: (context) => TermsPage()));
            },
          ),
          SettingsTile(
            title: "Privacy Policy",
            onTap: () {
              // Handle Privacy Policy action
              Navigator.push(
                  context,
                  CupertinoPageRoute(
                      builder: (context) => const PrivacyPolicyPage()));
            },
          ),
          SettingsTile(
            title: "FAQ",
            onTap: () {
              Navigator.push(
                  context, MaterialPageRoute(builder: (context) => FaqScren()));
            },
          ),
          SettingsTile(
            title: "Contact Us",
            onTap: () => Get.toNamed('/support'),
          ),
          SettingsTile(
            title: "Rate App",
            onTap: () {
              // Handle Rate App action
            },
          ),
          SizedBox(height: 20),
          SectionHeader(title: "Version 1.0.0"),
          LogoutTile(
            onTap: _handleLogout,
          ),
          SizedBox(height: 20),
          DeleteMyAccoutTile(
            onTap: _handleDeleteAccount,
          ),
        ],
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  final String title;

  const SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 10.0, bottom: 10.0),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Colors.grey[700],
        ),
      ),
    );
  }
}

class SettingsTile extends StatelessWidget {
  final String title;
  final Widget? trailing;
  final VoidCallback onTap;

  const SettingsTile({required this.title, this.trailing, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
          color: kscaffoldColor,
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              spreadRadius: 1,
              blurRadius: 3,
              offset: const Offset(0, 3),
            )
          ],
          borderRadius: BorderRadius.circular(10)),
      child: ListTile(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 6),
        tileColor: kscaffoldColor,
        title: Text(title),
        trailing: trailing ??
            Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
        onTap: onTap,
      ),
    );
  }
}

class SwitchTile extends StatelessWidget {
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  const SwitchTile({
    required this.title,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(title),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeColor: kprimaryColor,
      ),
    );
  }
}

class LogoutTile extends StatelessWidget {
  final VoidCallback onTap;

  const LogoutTile({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(
        "Log Out",
        style: TextStyle(color: Colors.red),
      ),
      onTap: onTap,
    );
  }
}

class DeleteMyAccoutTile extends StatelessWidget {
  final VoidCallback onTap;

  const DeleteMyAccoutTile({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(
        "Delete My Account",
        style: TextStyle(color: Colors.red),
      ),
      onTap: onTap,
    );
  }
}
