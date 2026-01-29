# Neighborhood Helper App

A modern, premium Flutter application designed to connect neighbors and build stronger, safer, and more helpful communities. Built with Material 3 design principles, featuring smooth animations, dark mode support, and comprehensive community features.

## 📱 App Overview

The Neighborhood Helper App enables community members to:
- Request and offer help to neighbors
- Share posts and updates within the community
- Join local groups and discussions
- Message neighbors directly
- Track and manage help requests

---

## 🏗️ Architecture

### Project Structure

```
lib/
├── core/
│   ├── presentation/widgets/     # Reusable UI components
│   │   ├── custom_text_field.dart
│   │   └── primary_button.dart
│   ├── providers/               # State management
│   │   └── theme_provider.dart
│   ├── router/                  # Navigation
│   │   └── app_router.dart
│   └── theme/                   # Theming
│       ├── app_colors.dart
│       └── app_theme.dart
├── features/
│   ├── admin/                   # Admin module
│   ├── auth/                    # Authentication
│   ├── community/               # Social features
│   ├── help_requests/           # Help request system
│   ├── home/                    # Home & navigation
│   ├── messaging/               # Chat system
│   └── profile/                 # User profile
└── main.dart
```

### Technologies Used

| Technology | Purpose |
|------------|---------|
| Flutter | Cross-platform framework |
| flutter_riverpod | State management |
| go_router | Navigation & routing |
| google_fonts | Typography (Outfit font) |
| flutter_animate | Micro-animations |
| gap | Spacing widgets |
| pinput | OTP input fields |
| font_awesome_flutter | Icons |

---

## 🚀 Getting Started

### Prerequisites
- Flutter SDK 3.0+
- Dart 2.17+
- Android Studio / VS Code

### Installation

```bash
# Clone the repository
cd neighborhood_app

# Install dependencies
flutter pub get

# Run the app
flutter run
```

---

## 🎯 How to Access ALL Screens

Many screens in the app are part of specific flows. To access and test ALL screens easily:

### Quick Access via Developer Menu

1. **Open the app** → Wait for splash screen
2. **Tap anywhere to skip** splash → Login screen
3. **Tap "Continue"** on login → Home screen
4. **Go to Profile tab** (bottom right)
5. **Tap Settings icon** (gear icon, top right)
6. **Scroll down** to "**Developer Demo**" section

From the Developer Demo menu, you can access:

| Screen | Description |
|--------|-------------|
| 🗺️ Map Screen | Interactive map with request pins |
| 🔧 Admin Dashboard | Admin panel with stats and management |
| 📋 Request Details | View a help request |
| 👤 Choose Helper | Select from available helpers |
| 📊 Request Status | Track request progress |
| ✅ Help Completion | Rate and review helper |
| 👥 Groups List | Browse community groups |
| 📌 Group Details | View group info and feed |
| 📊 Create Poll | Create community polls |
| 🚀 Onboarding | App introduction screens |
| 🔢 OTP Screen | Phone verification |
| 🔐 Reset Password | Password reset flow |

### Main Navigation Paths

| To Access | Path |
|-----------|------|
| **Home Screen** | Bottom Tab 1 (Home) |
| **My Requests** | Bottom Tab 2 (Requests) |
| **Community Feed** | Bottom Tab 3 (Community) |
| **Messages** | Bottom Tab 4 (Messages) |
| **Profile** | Bottom Tab 5 (Profile) |
| **Search** | Home → Tap search icon (top right) |
| **Notifications** | Home → Tap bell icon (top right) |
| **Create Request** | Home → "Request Help" card |
| **Create Post** | Community → Tap FAB (+) |
| **Settings** | Profile → Tap gear icon |
| **Edit Profile** | Profile → "Edit Profile" |
| **My Badges** | Profile → "My Badges" |
| **Dark Mode** | Settings → Toggle "Dark Mode" |

---

## 📄 Screens & Navigation

### 1. Authentication Flow

| Screen | Route | Description |
|--------|-------|-------------|
| Splash Screen | `/` | App logo with loading animation, auto-navigates to onboarding |
| Onboarding | `/onboarding` | 3-slide introduction with skip/next buttons |
| Login | `/login` | Email/phone login with social options (Google, Apple) |
| Signup | `/signup` | Registration with name, email, password, locality |
| OTP Verification | `/otp` | 6-digit PIN input for phone verification |
| Forgot Password | `/forgot-password` | Email/phone input for password reset |
| Reset Password | `/reset-password` | New password with confirmation |
| Password Success | `/password-success` | Success confirmation screen |

**How to Access:**
- Launch app → Splash → Onboarding (first time) → Login/Signup
- Use "Forgot Password?" link on login screen for password recovery

---

### 2. Main Navigation (Bottom Tab Bar)

The app uses a bottom navigation bar with 5 main sections:

| Tab | Icon | Route | Screen |
|-----|------|-------|--------|
| Home | 🏠 | `/home` | HomeScreen |
| Requests | 🤝 | `/my-requests` | MyRequestsScreen |
| Community | 👥 | `/community` | CommunityFeedScreen |
| Messages | 💬 | `/messages` | ChatListScreen |
| Profile | 👤 | `/profile` | ProfileScreen |

---

### 3. Home Module

#### Home Screen (`/home`)
- **Location display**: Shows current locality (e.g., "Sargodha, PK")
- **Search button**: Quick access to search
- **Notifications button**: View all notifications
- **Greeting section**: Personalized greeting with user name
- **Quick Actions**: 
  - "Request Help" → Creates new help request
  - "Create Post" → Creates community post
- **Nearby Requests**: List of help requests in the area

#### Map Screen (`/map`)
- Interactive map placeholder
- Map pins showing different request types
- Floating search bar
- Filter button

#### Search Screen (`/search`)
- Full-text search bar
- Suggested categories (chips)
- Recent searches history
- Nearby people section

#### Notifications Screen (`/notifications`)
- Grouped by "Today" and "This Week"
- Notification types: Request updates, likes, announcements
- Unread indicators

**How to Access:**
- Tap Home tab → Main home feed
- Tap search icon (top right) → Search screen
- Tap bell icon (top right) → Notifications

---

### 4. Help Requests Module

#### My Requests Screen (`/my-requests`)
- **Tabs**: Active / Completed
- Shows user's own requests with status badges

#### Create Request Screen (`/create-request`)
- Title input
- Category selection (chips): General, Fixing, Moving, Tech, Pet Care, Gardening
- Description text area
- Photo upload (camera/gallery)
- Location selector

#### Request Details Screen (`/request-details`)
- Hero image
- Category badge & timestamp
- Requester info with rating
- Description text
- Location display
- Action buttons: Chat / Accept Help

#### Choose Helper Screen (`/choose-helper`)
- List of available helpers
- Helper cards with:
  - Avatar & name
  - Rating & jobs completed
  - Introduction message
  - Select button

#### Request Status Screen (`/request-status`)
- Helper profile card with chat/call buttons
- Status stepper:
  1. Request Pending
  2. Request Accepted
  3. In Progress
  4. Completed
- Mark as Completed button

#### Edit Request Screen (`/edit-request`)
- Edit title and description
- Save changes

#### Help Completion Screen (`/completion`)
- Success message
- Star rating input
- Optional review text
- Submit feedback button

**How to Access:**
- Requests tab → View/manage your requests
- Home → "Request Help" card → Create new request
- Tap any request → View details → Accept/Chat

---

### 5. Community Module

#### Community Feed Screen (`/community`)
- Post cards with:
  - User avatar, name, timestamp
  - Post content (text + optional image)
  - Like, Comment, Share actions
- Floating "New Post" button
- Groups button (top right)
- Poll button (top right)

#### Post Details Screen (`/post-details`)
- Full post content
- Comments section
- Comment input field

#### Create Post Screen (`/create-post`)
- User avatar with privacy selector (Public)
- Text input area
- Media buttons: Image, Camera, Poll, Location

#### Create Poll Screen (`/create-poll`)
- Question input
- Multiple option inputs
- Add option button
- Post Poll button

#### Groups List Screen (`/groups`)
- List of community groups
- Group cards with icon, name, member count
- Join button

#### Group Details Screen (`/group-details`)
- Group header with cover
- Member count & Joined status
- Group feed

**How to Access:**
- Community tab → View feed
- Tap FAB → Create new post
- Tap groups icon → Browse groups
- Tap any post → View details

---

### 6. Messaging Module

#### Chat List Screen (`/messages`)
- Conversation list with:
  - User avatar with online indicator
  - Last message preview
  - Timestamp
  - Unread count badge

#### Chat Screen (`/chat`)
- App bar with user info (avatar, name, online status)
- Call and menu buttons
- Message bubbles (sent/received)
- Image messages (tappable)
- Date separators
- Message input with:
  - Attachment button
  - Text field
  - Send button

#### Image Preview Screen (`/image-preview`)
- Full-screen image view
- Close button

**How to Access:**
- Messages tab → Conversation list
- Tap any conversation → Full chat
- Tap image in chat → Full preview

---

### 7. Profile Module

#### Profile Screen (`/profile`)
- Profile avatar with edit button
- Name and location
- Stats: Helped, Posted, Groups
- Menu items:
  - Edit Profile
  - My Badges
  - Blocked Users
  - Logout (red)

#### Edit Profile Screen (`/edit-profile`)
- Avatar with edit overlay
- Editable fields: Name, Email, Phone, Bio

#### Settings Screen (`/settings`)
- Toggle options:
  - Notifications
  - **Dark Mode** ← Theme toggle
  - Location Services
- Navigation items:
  - Privacy Policy
  - Terms of Service
  - About App

#### My Badges Screen (`/my-badges`)
- Grid of achievement badges
- Unlocked vs locked states:
  - Helper, Top Rated, Social (unlocked)
  - Voice, Verified, Guardian (locked)

#### Blocked Users Screen (`/blocked-users`)
- List of blocked users
- Unblock button for each

#### About App Screen (`/about`)
- App icon
- App name & version
- Mission statement

**How to Access:**
- Profile tab → Profile overview
- Tap gear icon → Settings
- Tap menu items → Respective screens

---

### 8. Admin Module

#### Admin Dashboard (`/admin`)
- Stats cards: Total Users, Reports, Pending Verifications
- Navigation to:
  - Reported Content
  - User Verification

#### Reported Content Screen (`/reported-content`)
- List of reported items
- Expand to view details
- Ignore / Delete actions

#### User Verification Screen (`/user-verification`)
- Verification requests list
- Expand to view submitted ID
- Reject / Approve actions

**How to Access:**
- (Admin access required) Navigate to `/admin` route

---

## 🎨 Theming

### Light Mode
- Background: `#FAFAFA`
- Primary: `#6C63FF` (Indigo)
- Secondary: `#10B981` (Emerald)
- Surface: White

### Dark Mode
- Background: `#121212`
- Surface: `#1E1E1E`
- Primary: `#9C93FF` (Light Indigo)
- OnSurface: `#FFFFFF`

**Toggle Dark Mode:**
Profile → Settings → Dark Mode toggle

---

## 🔧 Key Components

### Reusable Widgets

#### `PrimaryButton`
```dart
PrimaryButton(
  text: "Submit",
  onPressed: () {},
  isLoading: false, // Optional loading state
  icon: Icons.check, // Optional icon
)
```

#### `CustomTextField`
```dart
CustomTextField(
  hintText: "Enter email",
  prefixIcon: Icons.email,
  suffixIcon: Icons.visibility,
  obscureText: true,
  controller: myController,
)
```

---

## 📁 Assets

Place assets in the `assets/` folder:

```
assets/
├── images/
│   ├── user_avatar.png
│   ├── sample_repair.png
│   ├── map_placeholder.png
│   └── onboarding_*.png (1, 2, 3)
└── icons/
```

---

## 🔄 State Management

The app uses **flutter_riverpod** for state management:

### Theme Provider
```dart
// Toggle theme
ref.read(themeProvider.notifier).toggleTheme();

// Watch theme state
final themeMode = ref.watch(themeProvider);
```

---

## 📱 Running the App

```bash
# Development
flutter run

# Build APK
flutter build apk --release

# Build iOS
flutter build ios --release
```

---

## 📝 Notes

1. **Demo Data**: All data displayed is mock/sample data for UI demonstration
2. **Backend**: No backend integration - UI only implementation
3. **Images**: Use placeholder images in `assets/images/`
4. **Navigation**: All routes are pre-configured in `app_router.dart`

---

## 👨‍💻 Developer

- **Name**: Ehsan Ullah
- **Email**: contactwithehsanullah@gmail.com

---

## 📄 License

This project is for educational purposes as part of a Mobile Application Development course.
