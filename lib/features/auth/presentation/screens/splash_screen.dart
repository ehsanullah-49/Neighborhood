import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/theme/app_colors.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkLoginState();
  }

  Future<void> _checkLoginState() async {
    await Future.delayed(const Duration(seconds: 3));

    if (!mounted) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      context.go('/home');
    } else {
      final prefs = await SharedPreferences.getInstance();
      final seenOnboarding = prefs.getBool('seenOnboarding') ?? false;
      if (mounted) {
        if (seenOnboarding) {
          context.go('/login');
        } else {
          context.go('/onboarding');
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        color: AppColors.primary,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Center(
              child: Image.asset(
                'assets/images/app_icon.png',
                width: 150,
                height: 150,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              "NeighborhoodNet",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                height: 1.2,
              ),
            ).animate().fadeIn(delay: 300.ms).moveY(begin: 20, end: 0),
            const SizedBox(height: 40),

            // Option 1: Pulsing Dots Loader
            const BouncingBars(),

            // Option 2: Wave Loader (uncomment to use instead)
            // const WaveLoader(),

            // Option 3: Bouncing Bars (uncomment to use instead)
            // const BouncingBars(),
          ],
        ),
      ),
    );
  }
}

// Option 1: Pulsing Dots Loader
class PulsingDotsLoader extends StatelessWidget {
  const PulsingDotsLoader({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(3, (index) {
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          child:
              Container(
                    width: 12,
                    height: 12,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                  )
                  .animate(onPlay: (controller) => controller.repeat())
                  .scaleXY(
                    begin: 0.5,
                    end: 1.2,
                    duration: 600.ms,
                    delay: (index * 200).ms,
                  )
                  .then()
                  .scaleXY(begin: 1.2, end: 0.5, duration: 600.ms),
        );
      }),
    );
  }
}

// Option 2: Wave Loader
class WaveLoader extends StatelessWidget {
  const WaveLoader({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(5, (index) {
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 3),
          child:
              Container(
                    width: 4,
                    height: 30,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  )
                  .animate(onPlay: (controller) => controller.repeat())
                  .scaleY(
                    begin: 0.3,
                    end: 1.0,
                    duration: 800.ms,
                    delay: (index * 100).ms,
                  )
                  .then()
                  .scaleY(begin: 1.0, end: 0.3, duration: 800.ms),
        );
      }),
    );
  }
}

// Option 3: Bouncing Bars
class BouncingBars extends StatelessWidget {
  const BouncingBars({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(4, (index) {
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          child:
              Container(
                    width: 6,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.9),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  )
                  .animate(onPlay: (controller) => controller.repeat())
                  .moveY(
                    begin: 0,
                    end: -15,
                    duration: 500.ms,
                    delay: (index * 150).ms,
                    curve: Curves.easeInOut,
                  )
                  .then()
                  .moveY(
                    begin: -15,
                    end: 0,
                    duration: 500.ms,
                    curve: Curves.easeInOut,
                  ),
        );
      }),
    );
  }
}
