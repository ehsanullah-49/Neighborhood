import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gap/gap.dart';
import 'package:iconsax/iconsax.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/presentation/widgets/custom_text_field.dart';
import '../../../../core/presentation/widgets/primary_button.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../../../core/providers/service_providers.dart';
import '../../../../core/services/auth_service.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isPasswordVisible = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showErrorToast(String message) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Iconsax.info_circle,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.red.shade600,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
        elevation: 4,
      ),
    );
  }

  void _showSuccessToast(String message) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Iconsax.tick_circle,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.green.shade600,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
        elevation: 4,
      ),
    );
  }

  Future<void> _showVerificationNeededDialog(AuthService authService) async {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Verify Email'),
        content: const Text(
          'Your email is not verified. Please check your inbox and verify your email to continue.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              try {
                await authService.sendEmailVerification();
                if (mounted) {
                  _showSuccessToast('Verification email sent!');
                }
              } catch (e) {
                if (mounted) {
                  _showErrorToast('Failed to send email.');
                }
              }
            },
            child: const Text('Resend Email'),
          ),
        ],
      ),
    );
  }

  Future<void> _handleLogin() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    // Validate empty fields
    if (email.isEmpty || password.isEmpty) {
      _showErrorToast('Please enter both email and password.');
      return;
    }

    setState(() => _isLoading = true);

    // Regular user login with Firebase
    try {
      final authService = ref.read(authServiceProvider);
      // Get the credential directly to check the specific user object returned by sign in
      final credential = await authService.signIn(
        email: email,
        password: password,
      );

      // Force reload the specific user object to get the latest status
      await credential.user?.reload();

      // Get the refreshed user from the auth instance to ensures we have the latest
      final user = FirebaseAuth.instance.currentUser;

      // BYPASS: Admin login bypass check
      final isAdminEmail = email.toLowerCase() == 'admin@ehsan.com';

      // Check if email is verified (skip if admin)
      if (user != null && !user.emailVerified && !isAdminEmail) {
        if (!mounted) return;

        // Show verification dialog
        await _showVerificationNeededDialog(authService);

        // Sign out since not verified
        await authService.signOut();
        return;
      }

      // Check if user is Admin in DB or via email bypass
      bool isAdmin = isAdminEmail;
      if (user != null) {
        final userService = ref.read(userServiceProvider);
        final userProfile = await userService.getUserById(user.uid);
        if (userProfile?.isAdmin == true) {
          isAdmin = true;
        }

        // Update location on login (regular flow)
        try {
          final locationService = ref.read(locationServiceProvider);
          final location = await locationService.getCurrentLocation();
          if (location != null) {
            await userService.updateUserProfile(
              uid: user.uid,
              location: location,
            );
          }
        } catch (e) {
          debugPrint('Failed to update location on login: $e');
        }
      }

      if (!mounted) return;

      _showSuccessToast(isAdmin ? 'Admin access granted' : 'Welcome back!');

      if (isAdmin) {
        context.go('/admin-dashboard');
      } else {
        context.go('/home');
      }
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
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.loginGradient),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Gap(40),
                Container(
                  height: 70, // Same as the icon size was (60)
                  width: 70,
                  child: Image.asset(
                    'assets/images/app_icon.png', // Your round logo path
                    fit: BoxFit.contain,
                  ),
                ).animate().scale(),
                const Gap(24),
                Text(
                  "Welcome Back!",
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineLarge,
                ).animate().fadeIn().moveY(begin: 10, end: 0),
                const Gap(8),
                Text(
                  "Log in to continue to your neighborhood",
                  textAlign: TextAlign.center,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyLarge?.copyWith(color: Colors.grey.shade600),
                ).animate().fadeIn(delay: 200.ms),
                const Gap(40),

                const Gap(20),

                // Form
                CustomTextField(
                  hintText: "Email",
                  prefixIcon: Iconsax.sms,
                  keyboardType: TextInputType.emailAddress,
                  controller: _emailController,
                ).animate().fadeIn(delay: 300.ms).moveX(begin: -20, end: 0),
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
                    onPressed: () => setState(
                      () => _isPasswordVisible = !_isPasswordVisible,
                    ),
                  ),
                ).animate().fadeIn(delay: 400.ms).moveX(begin: -20, end: 0),

                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => context.push('/forgot-password'),
                    child: Text(
                      "Forgot Password?",
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ).animate().fadeIn(delay: 500.ms),
                const Gap(24),

                PrimaryButton(
                  text: "Login", // Keep text as "Login" always
                  onPressed: _handleLogin, // Pass the login function
                  isLoading: _isLoading, // Pass the loading state
                ).animate().fadeIn(delay: 600.ms).moveY(begin: 20, end: 0),

                const Gap(32),
                Row(
                  children: [
                    const Expanded(child: Divider()),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        "Or continue with",
                        style: TextStyle(color: Colors.grey.shade600),
                      ),
                    ),
                    const Expanded(child: Divider()),
                  ],
                ).animate().fadeIn(delay: 700.ms),
                const Gap(24),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _SocialButton(
                      icon: Icons.g_mobiledata,
                      onPressed: () {},
                      color: Colors.red,
                    ),
                    const Gap(20),
                    _SocialButton(
                      icon: Icons.apple,
                      onPressed: () {},
                      color: Colors.black,
                    ),
                  ],
                ).animate().fadeIn(delay: 800.ms),

                const Gap(40),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Don't have an account? ",
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                    TextButton(
                      onPressed: () => context.push('/signup'),
                      child: const Text("Sign Up"),
                    ),
                  ],
                ).animate().fadeIn(delay: 900.ms),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SocialButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;
  final Color color;

  const _SocialButton({
    required this.icon,
    required this.onPressed,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 56,
        width: 56,
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Theme.of(context).brightness == Brightness.dark
                  ? Colors.black.withOpacity(0.2)
                  : Colors.grey.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
          border: Border.all(color: Theme.of(context).dividerColor),
        ),
        child: Center(child: Icon(icon, color: color)),
      ),
    );
  }
}
