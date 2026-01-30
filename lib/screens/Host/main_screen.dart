import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:ionicons/ionicons.dart';
import 'package:provider/provider.dart';
import 'package:rent_home/controller/host_tab_provider.dart';
import 'package:rent_home/controller/host_controller.dart';
import 'package:rent_home/screens/Host/booking_history_screen.dart';
import 'package:rent_home/screens/Host/host_support_screen.dart';
import 'package:rent_home/screens/Host/invoice_page.dart';
import 'package:rent_home/screens/Host/payout_page.dart';
import 'package:rent_home/screens/notification_screen.dart';
import 'package:rent_home/screens/privacy-policy_page.dart';
import 'package:rent_home/service/notification_service.dart';

import '../../constants.dart';
import '../../controller/auth_controller.dart';
import 'cart_screen.dart';
import 'home_screen.dart';
import 'host_profile.dart';
import 'new_property_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  List<Widget> screens = [
    HostPropertyListingScreen(),
    const BookingHistoryScreen(),
    const HostHomeScreen(),
    const CartScreen(),
    const PrivacyPolicyPage(),
    HostProfilePage(),
    PayoutPage(),
    InvoicePage()
  ];

  final HostController hostController = Get.put(HostController());

  final authController = Get.find<AuthController>();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    // hostController.getHostOngoing(authController.userData.value!.userId);
    NotificationService().init();
  }

  void switchMode() {
    final isCurrentlyHost = authController.userData.value!.isHost;
    final targetMode = isCurrentlyHost ? 'Guest' : 'Host';
    final targetIcon = isCurrentlyHost ? Iconsax.user : Iconsax.profile_2user;

    // Show confirmation dialog
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Row(
          children: [
            Icon(targetIcon, color: kprimaryColor, size: 24),
            const SizedBox(width: 8),
            const Text('Switch Mode',
                style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        content: Text(
          'Are you sure you want to switch to $targetMode mode?',
          style: const TextStyle(fontSize: 16, color: Colors.black87),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Colors.grey, fontSize: 16),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              // Update isHost value

              // authController.userData.refresh(); // Notify listeners of change
              authController.switchMode(
                authController.userData.value!.isHost ? false : true,
              );
              // Show success snackbar
              //  Close dialog
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: kprimaryColor,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Confirm', style: TextStyle(fontSize: 16)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hostTabProvider = context.watch<HostTabProvider>();
    final currentTab = hostTabProvider.currentTab;
    return PopScope(
      onPopInvoked: (didPop) {
        if (didPop) {
          hostTabProvider.resetToHome();
        }
      },
      child: Scaffold(
        key: _scaffoldKey,
        appBar: AppBar(
          actions: [
            IconButton(
              icon: const Icon(Ionicons.notifications_outline),
              onPressed: () {
                Get.to(() => NotificationsScreen());
              },
            ),
          ],
          toolbarHeight: 80,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              currentTab == 6
                  ? Text("Payout",
                      style: TextStyle(color: Colors.white, fontSize: 30))
                  : currentTab == 4
                      ? Text("Privacy Policy",
                          style: TextStyle(color: Colors.white, fontSize: 30))
                      : const Text("Welcome,",
                          style: TextStyle(color: Colors.white, fontSize: 15)),
              Visibility(
                visible: currentTab != 6 && currentTab != 4,
                child: Text(authController.userData.value!.fullName,
                    style: const TextStyle(color: Colors.white, fontSize: 30)),
              ),
            ],
          ),
          backgroundColor: kprimaryColor,
          foregroundColor: kcontentColor,
          leading: IconButton(
            icon: const Icon(Ionicons.grid_outline),
            onPressed: () {
              if (_scaffoldKey.currentState!.isDrawerOpen) {
                _scaffoldKey.currentState!.closeDrawer();
              } else {
                _scaffoldKey.currentState!.openDrawer();
              }
            },
          ),
        ),
        drawer: Drawer(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              DrawerHeader(
                decoration: const BoxDecoration(color: kprimaryColor),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 10),
                    const Text("Welcome,",
                        style: TextStyle(color: Colors.white, fontSize: 20)),
                    Text(authController.userData.value!.fullName,
                        style:
                            const TextStyle(color: Colors.white, fontSize: 40)),
                  ],
                ),
              ),
              ListTile(
                leading: const Icon(Ionicons.person_outline),
                title: const Text("Profile"),
                onTap: () {
                  hostTabProvider.setTab(5);
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(Iconsax.home),
                title: const Text("Home"),
                onTap: () {
                  hostTabProvider.setTab(2);
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.add_home_outlined),
                title: const Text("Add Property"),
                onTap: () {
                  hostTabProvider.setTab(0);
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(Ionicons.list),
                title: const Text("Booking History"),
                onTap: () {
                  hostTabProvider.setTab(1);
                  Navigator.pop(context);
                },
              ),
              ListTile(
                  leading: const Icon(Iconsax.document4),
                  title: const Text("Invoices"),
                  onTap: () {
                    hostTabProvider.setTab(7);
                    Navigator.pop(context);
                  }),
              ListTile(
                leading: const Icon(Iconsax.money_recive4),
                title: const Text("Payout"),
                onTap: () {
                  hostTabProvider.setTab(6);
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(Iconsax.shield),
                title: const Text("Privacy Policy"),
                onTap: () {
                  hostTabProvider.setTab(4);
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.support_agent),
                title: const Text("Host Support"),
                onTap: () {
                  Navigator.pop(context);
                  Get.to(() => const HostSupportScreen());
                },
              ),
              ListTile(
                leading: const Icon(Icons.settings),
                title: const Text('Settings'),
                onTap: () => Get.toNamed('/settings'),
              ),
              // ListTile(
              //     leading: Icon(Iconsax.arrow_swap_horizontal4),
              //     title: Text(
              //         'Switch to ${authController.userData.value!.isHost ? 'Renter' : ' Host'}'),
              //     onTap: () {
              //       switchMode();
              //     }),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Container(
                  decoration: BoxDecoration(
                    // color: kprimaryColor.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: ListTile(
                    // tileColor: kprimaryColor.withOpacity(0.3),
                    leading: const Icon(Iconsax.logout),
                    title: const Text("Logout"),
                    onTap: () {
                      authController.logout();
                      Navigator.pop(context);
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
        body: RefreshIndicator(
          onRefresh: () async {
            hostController
                .getHostOngoing(authController.userData.value!.userId);
            hostController.getHostProperties();
            hostController.getTransactionHistory();
            hostController.getHostBookingHistory();
          },
          child: Consumer<HostTabProvider>(
            builder: (context, hostTabProvider, child) {
              return IndexedStack(
                  index: hostTabProvider.currentTab, children: screens);
            },
          ),
        ),
      ),
    );
  }
}
