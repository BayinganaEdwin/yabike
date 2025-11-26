<div align="center">
  <img src="assets/images/logo.png" alt="YaBike Logo" width="150"/>
</div>

# YaBike - Personal Finance Manager

A comprehensive Flutter mobile application for tracking personal finances, managing budgets, and gaining insights into spending habits. Built with Firebase for authentication and cloud backup, featuring smart SMS transaction parsing and receipt scanning capabilities.

## Demo

Watch the app demo: [YouTube Video](https://youtu.be/ajsykdkXJoU)

## Features

### Core Functionality

**Authentication**: Secure user authentication with Firebase Auth (email/password + Google Auth)

**Smart Transaction Tracking**: Automatic SMS parsing for transaction detection from bank messages

**Multi-Wallet Support**: Manage multiple bank accounts and wallets

**Budget Management**: Set spending limits and track progress by category with visual indicators

**Visual Analytics**:

- Last 7 days income/expense bar charts
- Category breakdown pie charts
- Spending trends and insights

**Transaction Filtering**: Advanced search and filter capabilities

**Category Management**: Customizable expense and income categories

**Cloud Backup**: Automatic backup to Google Drive with Firebase integration

**Notifications**: In-app notification system for important updates

**Security**: PIN/biometric authentication for app access

### Key Screens

**Home Dashboard**: Net balance overview with recent transactions and weekly chart

**Transactions**: Comprehensive transaction list with filtering, analytics, and receipt scanning

**Budget**: Create and monitor spending budgets with visual progress indicators

**Settings**: Manage categories, wallets, notifications, backup, and app preferences

**Auth**: Login, signup, email verification, and password recovery

**Notifications**: Inbox for app notifications and updates

## Getting Started

### Prerequisites

- Flutter SDK (3.9.0 or higher)
- Dart SDK (3.9.0 or higher)
- Android Studio / VS Code with Flutter extensions
- An Android/iOS device or emulator
- Firebase account (for authentication and cloud features)
- Google Cloud account (for Google Drive backup)

### Installation

1. **Clone the repository**

   ```bash
   git clone https://github.com/BayinganaEdwin/yabike.git
   cd yabike
   ```

2. **Install Flutter dependencies**

   ```bash
   flutter pub get
   ```

3. **Fix SMS Advanced Plugin Issues**

   The `sms_advanced` plugin has known compatibility issues. After running `flutter pub get`, run:

   ```bash
   ./scripts/fix_sms_advanced.sh
   ```

   This script fixes:

   - Android namespace declaration issue
   - iOS duplicate interface definition issue

4. **Set up Firebase**

   #### Create Firebase Project

   1. Go to [Firebase Console](https://console.firebase.google.com/)
   2. Create a new project
   3. Enable the following services:
      - **Authentication**: Email/Password provider
      - **Cloud Firestore**: Create database in production mode (we'll add security rules later)

   #### Android Setup

   1. In Firebase Console, go to Project Settings → Add App → Android
   2. Register app with package name: `com.example.yabike`
   3. Download `google-services.json`
   4. Place it in `android/app/google-services.json` (already included in repo)
   5. The Android build configuration is already set up in `android/app/build.gradle.kts`

   #### iOS Setup

   1. In Firebase Console, go to Project Settings → Add App → iOS
   2. Register app with bundle ID: `com.example.yabike`
   3. Download `GoogleService-Info.plist`
   4. Place it in `ios/Runner/GoogleService-Info.plist` (already included in repo)
   5. The iOS configuration is already set up in `ios/Podfile`

   #### Configure Firestore Security Rules

   1. In Firebase Console, go to Firestore Database → Rules
   2. Copy the contents of `firestore.rules` from the project root
   3. Paste and publish the rules in Firebase Console

   #### Verify Firebase Setup

   The app will automatically initialize Firebase on startup. If initialization fails, the app will still launch but Firebase features (auth, cloud backup) will not work.

5. **Run the app**

   ```bash
   flutter run
   ```

   Or run on a specific device:

   ```bash
   flutter run -d <device-id>
   ```

## Project Structure

```
lib/
├── core/                 # Core utilities, constants, and routes
│   ├── constants/       # App colors, strings, themes
│   └── routes/          # Navigation routes
├── data/                # Data layer
│   ├── models/         # Data models (Transaction, Budget, Wallet, etc.)
│   ├── repositories/   # Data repositories
│   └── services/       # Business logic services
└── features/           # Feature modules
    ├── home/           # Home dashboard
    ├── transaction/    # Transaction management
    ├── budget/         # Budget tracking
    ├── settings/       # App settings
    ├── auth/           # Authentication
    └── main/           # Main app navigation
```

## Key Dependencies

**State Management**: `provider` (^6.1.0)

**Firebase**: `firebase_core` (^3.6.0), `firebase_auth` (^5.3.1), `cloud_firestore` (^5.4.4)

**Charts**: `fl_chart` (^1.1.1)

**SMS Parsing**: `sms_advanced` (^1.1.0)

**Security**: `local_auth` (^2.1.7), `crypto` (^3.0.3), `flutter_secure_storage` (^10.0.0-beta.4)

**UI**: `google_fonts` (^6.1.0)

**Backup & Google Drive**: `google_sign_in` (^6.2.1), `googleapis` (^13.2.0), `extension_google_sign_in_as_googleapis_auth` (^2.0.12)

**Receipt Scanning**: `google_mlkit_text_recognition` (^0.15.0), `image_picker` (^1.0.4)

**Notifications**: `flutter_local_notifications` (^19.4.2)

**Utilities**: `intl` (^0.20.2), `uuid` (^4.2.0), `path_provider` (^2.1.1), `shared_preferences` (^2.2.2), `permission_handler` (^12.0.1)

## Design Principles

**Material Design 3**: Modern, intuitive UI following Material Design guidelines

**Green Theme**: Primary color palette centered around financial growth and stability

**Accessibility**: High contrast ratios and readable typography

**Responsive**: Adaptive layouts for various screen sizes

## Permissions

The app requires the following permissions:

- **SMS**: For automatic transaction detection from bank SMS messages
- **Biometric/PIN**: For secure app access (optional)
- **Storage**: For saving receipts and backup files
- **Camera**: For receipt scanning (optional)

### Running Tests

```bash
flutter test
```

## Contributors

**Eddy Uwambaje** - [@uwambajeddy](https://github.com/uwambajeddy)

**Divine Birasa** - [@BirasaDivine](https://github.com/BirasaDivine)

**Milka Keza Isingizwe** - [@milkakeza](https://github.com/milkakeza)

**Lemanzi David** - [@DLOADIN](https://github.com/DLOADIN)

**Edwin Bayingana** - [@BayinganaEdwin](https://github.com/BayinganaEdwin)
