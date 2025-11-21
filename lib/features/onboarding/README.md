# Onboarding Feature

## Overview
The onboarding feature provides a smooth introduction to the YaBike app with three informative screens that guide users through the app's key features.

## Structure

### Components

#### 1. OnboardingModel (`lib/data/models/onboarding_model.dart`)
A simple data model representing each onboarding page:
- `title`: The headline text
- `description`: Detailed explanation
- `imagePath`: Path to the illustration asset

#### 2. OnboardingPage Widget (`lib/features/onboarding/widgets/onboarding_page.dart`)
Displays a single onboarding page with:
- Image illustration with error handling
- Centered title with custom styling
- Description text with proper line height
- Responsive padding and spacing

#### 3. PageIndicator Widget (`lib/features/onboarding/widgets/page_indicator.dart`)
Visual indicator showing:
- Current page position
- Total number of pages
- Smooth animations between pages
- Active/inactive state styling

#### 4. OnboardingScreen (`lib/features/onboarding/screens/onboarding_screen.dart`)
Main onboarding screen featuring:
- PageView for horizontal swiping
- Skip button (top right)
- Page indicators (bottom center)
- Next/Get Started button (bottom)
- Platform-specific navigation (Android → SMS integration, iOS → Manual wallet creation)
- SharedPreferences to track completion status

## User Flow

1. User sees first onboarding page
2. User can either:
   - Swipe or tap "Next" to view subsequent pages
   - Tap "Skip" to jump to the end
3. On the final page, "Get Started" button appears
4. Upon completion:
   - Android users: Navigate to SMS Terms & Conditions
   - iOS users: Navigate to Manual Wallet Creation
5. Completion status saved to prevent showing onboarding again

## Navigation

The onboarding screen integrates with the app routing system:
- Route: `/onboarding` (defined in `AppRoutes.onboarding`)
- Exits to: `AppRoutes.smsTerms` (Android) or `AppRoutes.createWallet` (iOS)

## Assets

Onboarding illustrations are located in:
```
assets/images/onboarding/
├── onboarding1.png - Financial tracking illustration
├── onboarding2.png - Budget management illustration
└── onboarding3.png - Smart insights illustration
```

## Dependencies

- `shared_preferences`: For saving onboarding completion status
- Platform detection: `defaultTargetPlatform` from `package:flutter/foundation.dart`

## Customization

To modify onboarding content, update the `_pages` list in `OnboardingScreen`:

```dart
final List<OnboardingModel> _pages = const [
  OnboardingModel(
    title: 'Your Title',
    description: 'Your description',
    imagePath: 'assets/images/onboarding/your_image.png',
  ),
  // Add more pages...
];
```

## Future Enhancements

- [ ] Add animation transitions between pages
- [ ] Support for video content
- [ ] Interactive elements on pages
- [ ] A/B testing different onboarding flows
- [ ] Analytics tracking for page views and skip rates
