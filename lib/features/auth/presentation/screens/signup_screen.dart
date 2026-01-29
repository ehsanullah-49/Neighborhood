import 'dart:async';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gap/gap.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/presentation/widgets/custom_text_field.dart';
import '../../../../core/presentation/widgets/primary_button.dart';

import '../../../../core/providers/auth_provider.dart';
import '../../../../core/providers/service_providers.dart';
import '../../../../core/services/auth_service.dart';
import '../../../../core/services/location_service.dart';
import '../../../../core/services/user_service.dart';

class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key});

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  // Location specific
  final TextEditingController _locationController = TextEditingController();
  final FocusNode _locationFocusNode = FocusNode();
  LocationModel? _finalLocation;
  List<LocationModel> _locationSuggestions = [];
  bool _isLoadingLocation = false;
  Timer? _debounce;
  bool _showSuggestions = false;

  bool _isPasswordVisible = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _locationController.dispose();
    _locationFocusNode.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _showErrorToast(String message) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red.shade600,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showSuccessToast(String message) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green.shade600,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // Handle Location Logic
  Future<void> _handleLocationTap() async {
    // Only try GPS if the field is empty or user explicitly taps icon (logic below)
    // But requirement says: "When the user taps on the field: Request location permission"

    // We strictly follow: Tap -> Request Permission -> Get GPS
    // If they deny, they can type.

    if (_finalLocation != null && _finalLocation!.source == 'gps') {
      // Already got GPS location, maybe don't force re-fetch unless cleared
      return;
    }

    setState(() => _isLoadingLocation = true);
    final locationService = ref.read(locationServiceProvider);

    try {
      final location = await locationService.getCurrentLocation();

      if (location != null) {
        setState(() {
          _finalLocation = location;
          _locationController.text = location.name;
          _isLoadingLocation = false;
          _showSuggestions = false; // Hide suggestions if GPS found
        });
        return;
      }
    } catch (e) {
      debugPrint('GPS Error: $e');
    }

    setState(() => _isLoadingLocation = false);
    // If we reach here, GPS failed or denied. User can type manually.
  }

  void _onLocationChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();

    // Reset final location if user changes text manually
    if (_finalLocation != null && _finalLocation!.name != query) {
      setState(() => _finalLocation = null);
    }

    if (query.length < 3) {
      setState(() => _locationSuggestions = []);
      return;
    }

    _debounce = Timer(const Duration(milliseconds: 500), () async {
      final locationService = ref.read(locationServiceProvider);
      final results = await locationService.searchPlaces(query);
      if (mounted) {
        setState(() {
          _locationSuggestions = results;
          _showSuggestions = true;
        });
      }
    });
  }

  void _selectSuggestion(LocationModel location) {
    setState(() {
      _finalLocation = location;
      _locationController.text = location.name;
      _locationSuggestions = [];
      _showSuggestions = false;
      _locationFocusNode.unfocus();
    });
  }

  Future<void> _handleSignUp() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    // Validate fields
    if (name.isEmpty) {
      _showErrorToast('Please enter your full name.');
      return;
    }
    if (email.isEmpty) {
      _showErrorToast('Please enter your email address.');
      return;
    }
    if (!email.contains('@')) {
      _showErrorToast('Please enter a valid email address.');
      return;
    }

    // Location Validation: Must have a resolved location (either GPS or Selected Manual)
    // OR if user typed something but didn't select, we treat it as manual with 0,0 coords?
    // Requirement says: "Save Location name, Latitude, Longitude, source".
    // So we really need a resolved location.

    if (_finalLocation == null) {
      // If they typed something but didn't select from autocomplete, we can try to search top 1 result?
      // Or just force them to select. Let's force select or GPS for data integrity.
      if (_locationController.text.isNotEmpty) {
        _showErrorToast(
          'Please select a valid location from suggestions or use GPS.',
        );
      } else {
        _showErrorToast('Please set your location.');
      }
      return;
    }

    if (password.length < 6) {
      _showErrorToast('Password must be at least 6 characters.');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final authService = ref.read(authServiceProvider);
      final userCredential = await authService.signUp(
        email: email,
        password: password,
        name: name,
      );

      // Save to Realtime Database
      final userService = ref.read(userServiceProvider);
      await userService.createUserProfile(
        uid: userCredential.user!.uid,
        name: name,
        email: email,
        location: _finalLocation!,
      );

      // Send verification email
      try {
        final user = FirebaseAuth.instance.currentUser;
        if (user != null && !user.emailVerified) {
          await user.sendEmailVerification();
        }
      } catch (e) {
        debugPrint('Failed to send verification email: $e');
      }

      // Sign out to ensure clean state
      await authService.signOut();

      if (!mounted) return;

      _showSuccessToast(
        'Account created! A verification email has been sent to $email.',
      );

      context.go('/login');
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      _showErrorToast(AuthService.getErrorMessage(e));
    } catch (e) {
      if (!mounted) return;
      _showErrorToast('An error occurred. Please try again.');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Iconsax.arrow_left),
          onPressed: () => context.pop(),
        ),
        title: const Text("Create Account"),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                "Join your neighborhood\ncommunity today.",
                style: Theme.of(context).textTheme.headlineMedium,
              ).animate().fadeIn().moveY(begin: 10, end: 0),
              const Gap(32),

              CustomTextField(
                hintText: "Full Name",
                prefixIcon: Iconsax.user,
                controller: _nameController,
              ).animate().fadeIn(delay: 200.ms),
              const Gap(16),

              CustomTextField(
                hintText: "Email Address",
                prefixIcon: Iconsax.sms,
                keyboardType: TextInputType.emailAddress,
                controller: _emailController,
              ).animate().fadeIn(delay: 300.ms),
              const Gap(16),

              // Smart Location Field
              Column(
                children: [
                  GestureDetector(
                    // We interpret "Tap on field" as tapping the text field
                    // But standard TextField focus brings up keyboard.
                    // We'll wrap logic: On Focus -> Try GPS first time?
                    // Or strict onTap.
                    // User requirement: "When the user taps on the field: Request location permission..."
                    child: CustomTextField(
                      hintText: "Location (City / Area)",
                      prefixIcon: Iconsax.location,
                      controller: _locationController,
                      // We handle focus/tap logic via a dedicated tap handler if possible,
                      // or just leverage the suffix icon for explicit GPS,
                      // but user said "Tap on the field".
                      // Best UX: On Focus, we try GPS. If deny, keyboard opens.
                      onTap: _handleLocationTap,
                      onChanged: _onLocationChanged,
                      focusNode: _locationFocusNode,
                      suffixIcon: _isLoadingLocation
                          ? const Padding(
                              padding: EdgeInsets.all(12),
                              child: SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                            )
                          : IconButton(
                              icon: const Icon(Iconsax.gps),
                              onPressed: _handleLocationTap,
                              tooltip: "Use GPS",
                            ),
                    ),
                  ),

                  // Autocomplete Suggestions
                  if (_showSuggestions && _locationSuggestions.isNotEmpty)
                    Container(
                      margin: const EdgeInsets.only(top: 8),
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color:
                                Theme.of(context).brightness == Brightness.dark
                                ? Colors.black.withOpacity(0.2)
                                : Colors.grey.withOpacity(0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                        border: Border.all(
                          color: Theme.of(context).dividerColor,
                        ),
                      ),
                      child: Column(
                        children: _locationSuggestions.map((loc) {
                          return ListTile(
                            leading: const Icon(
                              Iconsax.location,
                              size: 20,
                              color: Colors.grey,
                            ),
                            title: Text(
                              loc.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            onTap: () => _selectSuggestion(loc),
                          );
                        }).toList(),
                      ),
                    ).animate().fadeIn(),
                ],
              ).animate().fadeIn(delay: 400.ms),

              const Gap(16),

              CustomTextField(
                hintText: "Password",
                prefixIcon: Iconsax.lock,
                obscureText: !_isPasswordVisible,
                controller: _passwordController,
                suffixIcon: IconButton(
                  icon: Icon(
                    _isPasswordVisible ? Iconsax.eye : Iconsax.eye_slash,
                    color: Colors.grey,
                  ),
                  onPressed: () =>
                      setState(() => _isPasswordVisible = !_isPasswordVisible),
                ),
              ).animate().fadeIn(delay: 500.ms),
              const Gap(32),

              PrimaryButton(
                text: "Sign Up", // Keep text as "Login" always
                onPressed: _handleSignUp, // Pass the login function
                isLoading: _isLoading, // Pass the loading state
              ).animate().fadeIn(delay: 600.ms).moveY(begin: 20, end: 0),

              const Gap(24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Already have an account? ",
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                  TextButton(
                    onPressed: () => context.go('/login'),
                    child: const Text("Login"),
                  ),
                ],
              ).animate().fadeIn(delay: 700.ms),
            ],
          ),
        ),
      ),
    );
  }
}
