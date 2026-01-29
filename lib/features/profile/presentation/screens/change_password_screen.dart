import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:gap/gap.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:neighborhood_app/core/theme/app_colors.dart';
import '../../../../core/presentation/widgets/custom_text_field.dart';
import '../../../../core/presentation/widgets/primary_button.dart';
import 'package:iconsax/iconsax.dart';

class ChangePasswordScreen extends ConsumerStatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  ConsumerState<ChangePasswordScreen> createState() =>
      _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends ConsumerState<ChangePasswordScreen> {
  final _oldPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  // ================================================
  // ADDED: State variables to track password visibility
  bool _isOldPasswordVisible = false;
  bool _isNewPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;
  // ================================================

  @override
  void dispose() {
    _oldPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _updatePassword() async {
    if (!_formKey.currentState!.validate()) return;
    if (_newPasswordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("New passwords do not match")),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        throw Exception("User not logged in");
      }

      final email = user.email;
      if (email == null) {
        throw Exception("User email not found");
      }

      // Re-authenticate user
      final credential = EmailAuthProvider.credential(
        email: email,
        password: _oldPasswordController.text,
      );

      await user.reauthenticateWithCredential(credential);

      // Update password
      await user.updatePassword(_newPasswordController.text);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Password updated successfully")),
        );
        context.pop();
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        String message = "An error occurred";
        if (e.code == 'wrong-password') {
          message = "Incorrect old password";
        } else if (e.code == 'weak-password') {
          message = "Password is too weak";
        } else {
          message = e.message ?? message;
        }
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(message)));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Error: $e")));
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Change Password")),
      body: Form(
        key: _formKey,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              CustomTextField(
                controller: _oldPasswordController,
                hintText: "Old Password",
                obscureText: !_isOldPasswordVisible,
                suffixIcon: IconButton(
                  onPressed: () {
                    setState(() {
                      _isOldPasswordVisible = !_isOldPasswordVisible;
                    });
                  },
                  icon: Icon(
                    // Use Iconsax.eye when visible, Iconsax.eye_slash when hidden
                    _isOldPasswordVisible ? Iconsax.eye : Iconsax.eye_slash,
                    color: Colors.grey[600],
                    size: 20,
                  ),
                ),
                validator: (val) =>
                    val == null || val.isEmpty ? "Required" : null,
              ),
              const Gap(16),
              CustomTextField(
                controller: _newPasswordController,
                hintText: "New Password",
                obscureText: !_isOldPasswordVisible,
                suffixIcon: IconButton(
                  onPressed: () {
                    setState(() {
                      _isOldPasswordVisible = !_isOldPasswordVisible;
                    });
                  },
                  icon: Icon(
                    // Use Iconsax.eye when visible, Iconsax.eye_slash when hidden
                    _isOldPasswordVisible ? Iconsax.eye : Iconsax.eye_slash,
                    color: Colors.grey[600],
                    size: 20,
                  ),
                ),
                validator: (val) =>
                    val == null || val.length < 6 ? "Min 6 chars" : null,
              ),
              const Gap(16),
              CustomTextField(
                controller: _confirmPasswordController,
                hintText: "Confirm New Password",
                obscureText: !_isOldPasswordVisible,
                suffixIcon: IconButton(
                  onPressed: () {
                    setState(() {
                      _isOldPasswordVisible = !_isOldPasswordVisible;
                    });
                  },
                  icon: Icon(
                    // Use Iconsax.eye when visible, Iconsax.eye_slash when hidden
                    _isOldPasswordVisible ? Iconsax.eye : Iconsax.eye_slash,
                    color: Colors.grey[600],
                    size: 20,
                  ),
                ),
                validator: (val) {
                  if (val == null || val.isEmpty) return "Required";
                  if (val != _newPasswordController.text) return "Mismatch";
                  return null;
                },
              ),
              const Gap(40),
              PrimaryButton(
                text: "Update Password",
                isLoading: _isLoading,
                onPressed: _updatePassword,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
