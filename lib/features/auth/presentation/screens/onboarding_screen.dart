import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:gap/gap.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/theme/app_colors.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<Map<String, String>> _pages = [
    {
      "title": "Connect with\nNeighbors",
      "subtitle":
          "Join a trusted community of neighbors ready to help and share.",
      "image": "assets/images/onboarding1.png",
    },
    {
      "title": "Ask for Help\nAnytime",
      "subtitle":
          "Need a hand? Post a request and get help from verified locals.",
      "image": "assets/images/onboarding2.png",
    },
    {
      "title": "Build a Better\nCommunity",
      "subtitle": "Participate in local events, groups, and discussions.",
      "image": "assets/images/onboarding3.png",
    },
  ];

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      appBar: AppBar(backgroundColor: AppColors.background, toolbarHeight: 0),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Column(
                    children: [
                      // Skip Button - Fixed alignment
                      Align(
                        alignment: Alignment.topRight,
                        child: Padding(
                          padding: const EdgeInsets.only(
                            top: 12.0,
                            right: 16.0,
                          ),
                          child: TextButton(
                            onPressed: () async {
                              final prefs =
                                  await SharedPreferences.getInstance();
                              await prefs.setBool('seenOnboarding', true);
                              if (context.mounted) context.go('/login');
                            },
                            child: const Text(
                              "Skip",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      ),

                      // PageView Content
                      Expanded(
                        flex: 1,
                        child: SizedBox(
                          height:
                              screenHeight *
                              0.7, // Fixed height for consistency
                          child: PageView.builder(
                            controller: _pageController,
                            itemCount: _pages.length,
                            onPageChanged: (index) =>
                                setState(() => _currentPage = index),
                            itemBuilder: (context, index) {
                              return Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 32.0,
                                  vertical: 20.0,
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    // Illustration Container with Fixed Aspect Ratio
                                    AspectRatio(
                                      aspectRatio: 1.1,
                                      child: Container(
                                        width: double.infinity,
                                        decoration: BoxDecoration(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .primaryContainer
                                              .withOpacity(0.5),
                                          borderRadius: BorderRadius.circular(
                                            32,
                                          ),
                                        ),
                                        child: ClipRRect(
                                          borderRadius: BorderRadius.circular(
                                            32,
                                          ),
                                          child: Image.asset(
                                            _pages[index]["image"]!,
                                            fit: BoxFit.cover,
                                          ),
                                        ),
                                      ),
                                    ).animate().scale(delay: 200.ms),

                                    const Gap(32),

                                    // Title with proper text scaling
                                    Flexible(
                                      child:
                                          Text(
                                            _pages[index]["title"]!,
                                            textAlign: TextAlign.center,
                                            style: Theme.of(context)
                                                .textTheme
                                                .headlineLarge
                                                ?.copyWith(
                                                  fontSize:
                                                      constraints.maxWidth *
                                                      0.08,
                                                  // Responsive font size
                                                  height: 1.2,
                                                ),
                                            maxLines: 2,
                                          ).animate().fadeIn().moveY(
                                            begin: 20,
                                            end: 0,
                                          ),
                                    ),

                                    const Gap(16),

                                    // Subtitle with proper constraints
                                    Flexible(
                                      child: Text(
                                        _pages[index]["subtitle"]!,
                                        textAlign: TextAlign.center,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyLarge
                                            ?.copyWith(
                                              color: Theme.of(context)
                                                  .textTheme
                                                  .bodyLarge
                                                  ?.color
                                                  ?.withOpacity(0.7),
                                              fontSize:
                                                  constraints.maxWidth * 0.04,
                                              // Responsive font size
                                              height: 1.4,
                                            ),
                                        maxLines: 3,
                                      ).animate().fadeIn(delay: 200.ms),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ),

                      // Bottom Section
                      Padding(
                        padding: EdgeInsets.only(
                          left: 32.0,
                          right: 32.0,
                          bottom: MediaQuery.of(context).padding.bottom + 16,
                          // Account for bottom padding
                          top: 16.0,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // Page Indicators
                            Row(
                              children: List.generate(
                                _pages.length,
                                (index) => AnimatedContainer(
                                  duration: const Duration(milliseconds: 300),
                                  margin: const EdgeInsets.only(right: 8),
                                  height: 8,
                                  width: _currentPage == index ? 24 : 8,
                                  decoration: BoxDecoration(
                                    color: _currentPage == index
                                        ? AppColors.primary
                                        : Colors.grey.shade300,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                              ),
                            ),

                            // Next/Finish Button
                            FloatingActionButton(
                              onPressed: () async {
                                if (_currentPage < _pages.length - 1) {
                                  _pageController.nextPage(
                                    duration: const Duration(milliseconds: 300),
                                    curve: Curves.easeInOut,
                                  );
                                } else {
                                  final prefs =
                                      await SharedPreferences.getInstance();
                                  await prefs.setBool('seenOnboarding', true);
                                  if (context.mounted) context.go('/login');
                                }
                              },
                              backgroundColor: AppColors.primary,
                              elevation: 0,
                              child: Icon(
                                _currentPage == _pages.length - 1
                                    ? Icons.check
                                    : Iconsax.arrow_right_1,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }
}
