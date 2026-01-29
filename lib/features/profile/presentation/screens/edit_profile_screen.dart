import 'dart:async';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:go_router/go_router.dart';
import 'package:gap/gap.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/presentation/widgets/custom_text_field.dart';
import '../../../../core/presentation/widgets/primary_button.dart';
import '../../../../core/providers/service_providers.dart';
import '../../../../core/services/user_service.dart';
import '../../../../core/services/location_service.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final FocusNode _locationFocusNode = FocusNode();

  LocationModel? _finalLocation;
  List<LocationModel> _locationSuggestions = [];
  bool _isLoadingLocation = false;
  Timer? _debounce;
  bool _showSuggestions = false;
  bool _isSaving = false;
  String _originalName = '';
  String _currentUid = '';
  bool _isInitialized = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _locationController.dispose();
    _locationFocusNode.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _initializeFromUser(dynamic user) {
    if (user == null) return;

    // Only re-initialize if it's a different user or first load
    if (_currentUid != user.uid) {
      _currentUid = user.uid;
      _nameController.text = user.name;
      _emailController.text = user.email;
      _originalName = user.name;

      if (user.location != null) {
        _finalLocation = user.location;
        _locationController.text = user.location!.name;
      } else {
        _finalLocation = null;
        _locationController.text = '';
      }
      _isInitialized = true;
    }
  }

  Future<void> _handleLocationTap() async {
    setState(() => _isLoadingLocation = true);
    final locationService = ref.read(locationServiceProvider);

    try {
      final location = await locationService.getCurrentLocation();
      if (location != null && mounted) {
        setState(() {
          _finalLocation = location;
          _locationController.text = location.name;
          _isLoadingLocation = false;
          _showSuggestions = false;
        });
        return;
      }
    } catch (e) {
      debugPrint('GPS Error: $e');
    }
    if (mounted) setState(() => _isLoadingLocation = false);
  }

  void _onLocationChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();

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

  Future<void> _handleSave() async {
    final name = _nameController.text.trim();

    if (name.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Name cannot be empty')));
      return;
    }

    setState(() => _isSaving = true);

    try {
      // Get current user ID from Firebase Auth directly
      final authUser = FirebaseAuth.instance.currentUser;
      if (authUser == null) {
        throw Exception('User not authenticated');
      }

      // Step 1: Update user profile in database (this is critical)
      await ref
          .read(userServiceProvider)
          .updateUserProfile(
            uid: authUser.uid,
            name: name,
            location: _finalLocation,
          );

      // Step 2: If name changed, update posts and comments
      if (name != _originalName) {
        debugPrint(
          'Name changed from $_originalName to $name, updating posts and comments...',
        );

        try {
          await ref
              .read(postServiceProvider)
              .updateAuthorNameOnPosts(authUser.uid, name);
          debugPrint('Posts updated successfully');
        } catch (e) {
          debugPrint('Warning: Could not update post author names: $e');
        }

        try {
          await ref
              .read(commentServiceProvider)
              .updateAuthorNameOnComments(authUser.uid, name);
          debugPrint('Comments updated successfully');
        } catch (e) {
          debugPrint('Warning: Could not update comment author names: $e');
        }
      }

      // Update the original name to the new one
      _originalName = name;

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile updated successfully')),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error updating profile: $e')));
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Watch the user stream to react to auth changes
    final userAsync = ref.watch(currentUserStreamProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Edit Profile"),

        leading: IconButton(
          icon: const Icon(Iconsax.arrow_left),
          onPressed: () => context.pop(),
        ),
      ),
      body: userAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err')),
        data: (user) {
          if (user == null) {
            return const Center(
              child: Text('Please log in to edit your profile'),
            );
          }

          // Initialize controllers when user data is available
          if (!_isInitialized || _currentUid != user.uid) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _initializeFromUser(user);
              if (mounted) setState(() {});
            });
          }

          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // User name display
                  Text(
                    'Logged in as: ${user.email}',
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                    textAlign: TextAlign.center,
                  ),
                  const Gap(16),

                  CustomTextField(
                    hintText: "Full Name",
                    prefixIcon: Iconsax.user,
                    controller: _nameController,
                  ),
                  const Gap(16),

                  CustomTextField(
                    hintText: "Email",
                    prefixIcon: Iconsax.sms,
                    controller: _emailController,
                    readOnly: true,
                    focusNode: AlwaysDisabledFocusNode(),
                  ),
                  const Gap(16),

                  // Location Field
                  Column(
                    children: [
                      GestureDetector(
                        child: CustomTextField(
                          hintText: "Location",
                          prefixIcon: Iconsax.location,
                          controller: _locationController,
                          onTap: _handleLocationTap,
                          onChanged: _onLocationChanged,
                          focusNode: _locationFocusNode,
                          suffixIcon: _isLoadingLocation
                              ? const Padding(
                                  padding: EdgeInsets.all(12),
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : IconButton(
                                  icon: const Icon(Iconsax.gps),
                                  onPressed: _handleLocationTap,
                                ),
                        ),
                      ),
                      if (_showSuggestions && _locationSuggestions.isNotEmpty)
                        Container(
                          margin: const EdgeInsets.only(top: 8),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            border: Border.all(color: Colors.grey.shade200),
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: const [
                              BoxShadow(color: Colors.black12, blurRadius: 4),
                            ],
                          ),
                          child: Column(
                            children: _locationSuggestions
                                .map(
                                  (loc) => ListTile(
                                    title: Text(loc.name),
                                    onTap: () {
                                      setState(() {
                                        _finalLocation = loc;
                                        _locationController.text = loc.name;
                                        _showSuggestions = false;
                                        _locationFocusNode.unfocus();
                                      });
                                    },
                                  ),
                                )
                                .toList(),
                          ),
                        ),
                    ],
                  ),

                  const Gap(32),
                  PrimaryButton(
                    text: _isSaving ? "Saving..." : "Save Changes",
                    onPressed: _isSaving ? () {} : _handleSave,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class AlwaysDisabledFocusNode extends FocusNode {
  @override
  bool get hasFocus => false;
}
