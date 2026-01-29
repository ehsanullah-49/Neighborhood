import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/auth/presentation/screens/onboarding_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/signup_screen.dart';
import '../../features/auth/presentation/screens/otp_screen.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/auth/presentation/screens/reset_password_screen.dart';
import '../../features/auth/presentation/screens/password_success_screen.dart';
import '../../features/home/presentation/screens/main_scaffold.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/home/presentation/screens/map_screen.dart';
import '../../features/home/presentation/screens/notifications_screen.dart';
import '../../features/home/presentation/screens/search_screen.dart';
import '../../features/help_requests/presentation/screens/create_request_screen.dart';
import '../../features/help_requests/presentation/screens/request_details_screen.dart';
import '../../features/help_requests/presentation/screens/edit_request_screen.dart';
import '../../features/help_requests/presentation/screens/request_status_screen.dart';
import '../../features/help_requests/presentation/screens/choose_helper_screen.dart';
import '../../features/help_requests/presentation/screens/help_completion_screen.dart';
import '../../features/community/presentation/screens/community_feed_screen.dart';
import '../../features/messaging/presentation/screens/chat_list_screen.dart';
import '../../features/messaging/presentation/screens/chat_screen.dart';
import '../../features/messaging/presentation/screens/image_preview_screen.dart';
import '../../features/community/presentation/screens/create_post_screen.dart';
import '../../features/community/presentation/screens/post_details_screen.dart';
import '../../features/community/presentation/screens/groups_list_screen.dart';
import '../../features/community/presentation/screens/group_details_screen.dart';
import '../../features/community/presentation/screens/create_poll_screen.dart';
import '../../features/community/presentation/screens/edit_post_screen.dart';
import '../../features/community/presentation/screens/friend_requests_screen.dart';
import '../../features/community/presentation/screens/likers_list_screen.dart';
import '../../features/profile/presentation/screens/user_profile_screen.dart';
import '../../features/profile/presentation/screens/edit_profile_screen.dart';
import '../../features/profile/presentation/screens/settings_screen.dart';
import '../../features/profile/presentation/screens/change_password_screen.dart';
import '../../features/profile/presentation/screens/my_badges_screen.dart';
import '../../features/profile/presentation/screens/blocked_users_screen.dart';
import '../../features/profile/presentation/screens/about_app_screen.dart';
import '../../features/profile/presentation/screens/terms_privacy_screen.dart';
import '../../features/admin/presentation/screens/admin_dashboard_screen.dart';
import '../../features/admin/presentation/screens/reported_content_screen.dart';
import '../../features/admin/presentation/screens/user_verification_screen.dart';
import '../../features/admin/presentation/screens/user_management_screen.dart';
import '../../features/admin/presentation/screens/admin_shell.dart';
import '../../features/admin/presentation/screens/admin_active_users_screen.dart';
import '../../features/admin/presentation/screens/admin_all_posts_screen.dart';
import '../../features/admin/presentation/screens/admin_settings_screen.dart';
import '../../features/admin/presentation/screens/admin_user_profile_screen.dart';
import '../../features/admin/presentation/screens/admin_logs_screen.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

final appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (context, state) => const SplashScreen()),
    GoRoute(
      path: '/onboarding',
      builder: (context, state) => const OnboardingScreen(),
    ),
    GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
    GoRoute(path: '/signup', builder: (context, state) => const SignupScreen()),
    GoRoute(path: '/otp', builder: (context, state) => const OtpScreen()),
    GoRoute(
      path: '/forgot-password',
      builder: (context, state) => const ForgotPasswordScreen(),
    ),
    GoRoute(
      path: '/reset-password',
      builder: (context, state) => const ResetPasswordScreen(),
    ),
    GoRoute(
      path: '/password-success',
      builder: (context, state) => const PasswordSuccessScreen(),
    ),

    // Main App Shell with Bottom Navigation
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return MainScaffold(navigationShell: navigationShell);
      },
      branches: [
        // Tab 1: Home
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/home',
              builder: (context, state) => const HomeScreen(),
            ),
          ],
        ),
        // Tab 2: Neighbors (Community)
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/neighbors',
              builder: (context, state) => const CommunityFeedScreen(),
            ),
          ],
        ),
        // Tab 3: Messages
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/messages',
              builder: (context, state) => const ChatListScreen(),
            ),
          ],
        ),
        // Tab 4: Settings
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/settings',
              builder: (context, state) => const SettingsScreen(),
            ),
          ],
        ),
      ],
    ),

    // Other Routes
    GoRoute(path: '/map', builder: (context, state) => const MapScreen()),
    GoRoute(
      path: '/notifications',
      builder: (context, state) => const NotificationsScreen(),
    ),
    GoRoute(path: '/search', builder: (context, state) => const SearchScreen()),

    // Help Request Routes
    GoRoute(
      path: '/create-request',
      builder: (context, state) => const CreateRequestScreen(),
    ),
    GoRoute(
      path: '/request-details',
      builder: (context, state) => const RequestDetailsScreen(),
    ),
    GoRoute(
      path: '/edit-request/:requestId',
      builder: (context, state) =>
          EditRequestScreen(requestId: state.pathParameters['requestId']!),
    ),
    GoRoute(
      path: '/request-status',
      builder: (context, state) => const RequestStatusScreen(),
    ),
    GoRoute(
      path: '/choose-helper',
      builder: (context, state) => const ChooseHelperScreen(),
    ),
    GoRoute(
      path: '/completion',
      builder: (context, state) => const HelpCompletionScreen(),
    ),

    // Messaging Routes
    GoRoute(
      path: '/chat',
      builder: (context, state) {
        final args = state.extra as Map<String, dynamic>?;
        return ChatScreen(
          chatId: args?['chatId'],
          otherUserId: args?['otherUserId'],
          otherUserName: args?['otherUserName'],
          otherUserImage: args?['otherUserImage'],
        );
      },
    ),
    GoRoute(
      path: '/image-preview',
      builder: (context, state) => const ImagePreviewScreen(),
    ),

    // Community Routes
    GoRoute(
      path: '/create-post',
      builder: (context, state) => const CreatePostScreen(),
    ),
    GoRoute(
      path: '/post-details/:postId',
      builder: (context, state) =>
          PostDetailsScreen(postId: state.pathParameters['postId']!),
    ),
    GoRoute(
      path: '/post-likers/:postId',
      builder: (context, state) =>
          LikersListScreen(postId: state.pathParameters['postId']!),
    ),
    GoRoute(
      path: '/edit-post/:postId',
      builder: (context, state) =>
          EditPostScreen(postId: state.pathParameters['postId']!),
    ),
    GoRoute(
      path: '/user-profile/:userId',
      builder: (context, state) =>
          UserProfileScreen(userId: state.pathParameters['userId']!),
    ),
    GoRoute(
      path: '/groups',
      builder: (context, state) => const GroupsListScreen(),
    ),
    GoRoute(
      path: '/group-details',
      builder: (context, state) => const GroupDetailsScreen(),
    ),
    GoRoute(
      path: '/create-poll',
      builder: (context, state) => const CreatePollScreen(),
    ),
    GoRoute(
      path: '/friend-requests',
      builder: (context, state) => const FriendRequestsScreen(),
    ),

    // Profile Routes
    GoRoute(
      path: '/edit-profile',
      builder: (context, state) => const EditProfileScreen(),
    ),
    GoRoute(
      path: '/settings',
      builder: (context, state) => const SettingsScreen(),
    ),
    GoRoute(
      path: '/change-password',
      builder: (context, state) => const ChangePasswordScreen(),
    ),
    GoRoute(
      path: '/my-badges',
      builder: (context, state) => const MyBadgesScreen(),
    ),
    GoRoute(
      path: '/blocked-users',
      builder: (context, state) => const BlockedUsersScreen(),
    ),
    GoRoute(
      path: '/about-app',
      builder: (context, state) => const AboutAppScreen(),
    ),
    GoRoute(
      path: '/terms-privacy',
      builder: (context, state) => const TermsPrivacyScreen(),
    ),

    // Admin Routes with Tabs
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return AdminShell(navigationShell: navigationShell);
      },
      branches: [
        // Tab 0: Dashboard
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/admin-dashboard',
              builder: (context, state) => const AdminDashboardScreen(),
            ),
          ],
        ),
        // Tab 1: Active Users
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/admin-users',
              builder: (context, state) => const AdminActiveUsersScreen(),
            ),
            GoRoute(
              path: '/user-management',
              builder: (context, state) => const UserManagementScreen(),
            ),
          ],
        ),
        // Tab 2: All Posts
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/admin-posts',
              builder: (context, state) => const AdminAllPostsScreen(),
            ),
          ],
        ),
        // Tab 3: Reports
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/reported-content',
              builder: (context, state) => const ReportedContentScreen(),
            ),
          ],
        ),
        // Tab 4: Settings
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/admin-settings',
              builder: (context, state) => const AdminSettingsScreen(),
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: '/user-verification',
      builder: (context, state) => const UserVerificationScreen(),
    ),
    GoRoute(
      path: '/user-profile/:userId',
      builder: (context, state) {
        final userId = state.pathParameters['userId']!;
        return AdminUserProfileScreen(userId: userId);
      },
    ),
    GoRoute(
      path: '/admin-logs',
      builder: (context, state) => const AdminLogsScreen(),
    ),
  ],
);
