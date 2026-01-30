import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import 'package:rent_home/controller/common_controller.dart';
import '../controller/auth_controller.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final AuthController authController = Get.find<AuthController>();
  final CommonController commonController = Get.find<CommonController>();
  int _currentIndex = 0;
  late Timer _timer;

  // List of hotel-themed quotes/milestones and corresponding images
  final List<Map<String, String>> _hotelContent = [
    {
      'quote': 'Discover Your Perfect Stay with Us',
      'image': 'assets/hotel_welcome.png',
    },
    {
      'quote': 'Luxury and Comfort Await You',
      'image': 'assets/hotel_luxury.png',
    },
    {
      'quote': 'Book Your Dream Vacation Today',
      'image': 'assets/hotel_vacation.png',
    },
    {
      'quote': 'Experience Unmatched Hospitality',
      'image': 'assets/hotel_hospitality.png',
    },
    {
      'quote': 'Creating Memorable Stays Since 2020',
      'image': 'assets/hotel_milestone.png',
    },
  ];

  @override
  void initState() {
    super.initState();
    _initializeApp();
    commonController.fetchAmenities();
    commonController.fetchTags();
    

    // Start timer to cycle through quotes and images
    _timer = Timer.periodic(const Duration(seconds: 2), (timer) {
      if (mounted) {
        setState(() {
          _currentIndex = (_currentIndex + 1) % _hotelContent.length;
        });
      }
    });
  }

  Future<void> _initializeApp() async {
    try {
      final isLoggedIn = await authController.checkLoginStatus();

      if (isLoggedIn) {
        // User is logged in, try to get user details
        await authController.getUserDetails();
      }

      // Navigate based on login status and onboarding status
      if (mounted) {
        final hasSeenOnboarding = await _checkOnboardingStatus();

        if (!hasSeenOnboarding) {
          Get.offAllNamed('/onboarding');
        } else if (!isLoggedIn) {
          Get.offAllNamed('/login');
        } else {
          // Navigate based on user type
          if (authController.userData.value?.isHost == true) {
            Get.offAllNamed('/host/home');
          } else {
            Get.offAllNamed('/home');
          }
        }
      }
    } catch (e) {
      if (mounted) {
        Get.offAllNamed('/login');
      }
    }
  }

  Future<bool> _checkOnboardingStatus() async {
    const storage = FlutterSecureStorage();
    final token = await storage.read(key: authController.TOKEN_KEY);
    if (token == null) {
      return false;
    }
    return true;
  }

  @override
  void dispose() {
    _timer.cancel(); // Cancel the timer to prevent memory leaks
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // lottie animation from networl
            Lottie.asset(
              'assets/Animation - 1750412011914.json',
              width: 200,
              height: 200,
              fit: BoxFit.cover,
            ),
            const SizedBox(height: 30),
            // Animated image carousel

            // Animated quote/milestone text
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 400),
              transitionBuilder: (Widget child, Animation<double> animation) {
                return FadeTransition(opacity: animation, child: child);
              },
              child: Text(
                _hotelContent[_currentIndex]['quote']!,
                textAlign: TextAlign.center,
                key: ValueKey<int>(_currentIndex),
                style: const TextStyle(
                  fontSize: 20,
                  fontFamily: 'Mon',
                  color: Colors.orange,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(height: 20),
            // Loading indicator
          ],
        ),
      ),
    );
  }
}
