import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_navigation/src/root/get_material_app.dart';
import 'package:get/get_navigation/src/routes/get_route.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:rent_home/controller/host_tab_provider.dart';
import 'package:rent_home/faq_page.dart';
import 'package:rent_home/firebase_options.dart';
import 'package:rent_home/screens/Auth/auth_page.dart';
import 'package:rent_home/screens/Auth/verify_page.dart';
import 'package:rent_home/screens/Home/homescreen.dart';
import 'package:rent_home/screens/Host/chat_page.dart';
import 'package:rent_home/screens/Host/main_screen.dart';
import 'package:rent_home/screens/history_page.dart';
import 'package:rent_home/screens/onboarding.dart';
import 'package:rent_home/screens/profile_screen.dart';
import 'package:rent_home/screens/settings_page.dart';
import 'package:rent_home/screens/splash_screen.dart';
import 'package:rent_home/screens/support_screen.dart';
import 'package:rent_home/service/theme_service.dart';
import 'package:rent_home/screens/negotiation_wrapper.dart';
import 'package:rent_home/middleware/auth_middleware.dart';
import 'package:rent_home/middleware/notification_routing_middleware.dart';
import 'package:rent_home/screens/location_picker.dart';

import 'binding/init_binding.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform)
      .whenComplete(() {});
  Get.put(ThemeService());
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final ThemeService themeService = Get.find();
    return MultiProvider(
      providers: [
        Provider(create: (_) => ChatProvider()),
        ChangeNotifierProvider(create: (_) => HostTabProvider()),
      ],
      child: Obx(() => GetMaterialApp(
            debugShowCheckedModeBanner: false,
            initialRoute: '/',
            getPages: [
              GetPage(name: '/', page: () => const SplashScreen()),
              GetPage(name: '/onboarding', page: () => OnboardingPage()),
              GetPage(
                  name: '/profile',
                  page: () => ProfileScreen(),
                  middlewares: [AuthMiddleware()]),
              GetPage(name: '/login', page: () => const AuthPage()),
              GetPage(
                  name: '/home',
                  page: () => const Homescreen(),
                  middlewares: [AuthMiddleware()]),
              GetPage(
                  name: '/host/home',
                  page: () => const MainScreen(),
                  middlewares: [AuthMiddleware()]),
              GetPage(name: '/verify', page: () => VerifyPage()),
              GetPage(name: '/support', page: () => const SupportScreen()),
              GetPage(
                  name: "/settings",
                  page: () => SettingsPage(),
                  middlewares: [AuthMiddleware()]),
              GetPage(
                  name: "/history",
                  page: () => const HistoryPage(),
                  middlewares: [AuthMiddleware()]),
              GetPage(name: "/faq", page: () => const FaqScren()),
              GetPage(
                  name: "/negotiation",
                  page: () => const NegotiationPageWrapper(),
                  middlewares: [NotificationRoutingMiddleware()]),
              GetPage(
                  name: '/location-picker',
                  page: () => const LocationPickerPage()),
            ],
            initialBinding: InitBinding(),
            theme: ThemeService().lightTheme.copyWith(
                  textTheme: GoogleFonts.montserratTextTheme(
                    ThemeService().lightTheme.textTheme,
                  ),
                ),
            darkTheme: ThemeService().darkTheme.copyWith(
                  textTheme: GoogleFonts.montserratTextTheme(
                    ThemeService().darkTheme.textTheme,
                  ),
                ),
            themeMode: (themeService.isDarkMode.value
                ? ThemeMode.dark
                : ThemeMode.light),
          )),
    );
  }
}
