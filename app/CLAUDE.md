# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Development Commands

### Build and Run
- `flutter run` - Run the app in development mode
- `flutter build apk` - Build Android APK
- `flutter build ios` - Build iOS app
- `flutter clean` - Clean build artifacts

### Testing and Analysis
- `flutter test` - Run unit tests
- `flutter analyze` - Run static analysis
- `flutter doctor` - Check Flutter environment setup

### Dependencies
- `flutter pub get` - Install dependencies
- `flutter pub upgrade` - Upgrade dependencies
- `flutter pub deps` - Show dependency tree

## Architecture Overview

### Core App Structure
This is a Flutter BJJ (Brazilian Jiu-Jitsu) learning app with the following key architectural components:

- **Entry Point**: `main.dart` handles app initialization, Firebase setup, push notifications, and ad configuration
- **App Root**: `jiu_jitsu_app.dart` contains the main MaterialApp with dark theme and navigation setup
- **Server Communication**: `server.dart` provides HTTP client wrapper with Firebase Auth integration

### Key Features
- **Authentication**: Firebase Auth with anonymous and Google Sign-In
- **Push Notifications**: FCM integration with local notifications for foreground handling
- **Video Learning**: Vimeo player integration for course content
- **Monetization**: Google Mobile Ads (AdMob) with multiple ad formats
- **In-App Purchases**: Subscription management for premium content
- **Content Management**: Firebase Remote Config for dynamic content

### Directory Structure
```
lib/
├── auth/                    # Authentication logic
├── dialogs/                 # Reusable dialog components
├── extensions/              # Dart extensions
├── helpers/                 # Navigation and utility helpers
├── models/                  # Data models and enums
├── pages/                   # Screen/page implementations
├── repositories/            # Data access layer
├── utils/                   # Utility functions
└── widgets/                 # Reusable UI components
```

### Navigation Pattern
- Uses global NavigatorState key (`navKey` in main.dart)
- Helper-based navigation pattern with dedicated helpers for each screen
- Deep linking support for push notification handling

### Repository Pattern
- Centralized data access through repository classes
- Singleton pattern for shared state management
- Separate repositories for different domains (ads, subscriptions, courses, etc.)

### Ad Integration
- Multiple ad formats: App Open, Interstitial, Rewarded, Banner, Inline
- Caching repositories for different ad types
- Test device configuration for development

### State Management
- Uses Flutter's built-in StatefulWidget approach
- `LifecycleAwareState` base class for lifecycle management
- Repository singletons for global state

### Firebase Integration
- Firebase Core, Auth, Messaging, Crashlytics, Analytics
- Remote Config for feature flags and dynamic content
- FCM for push notifications with custom handling

## Important Notes

### Push Notification Flow
Push notifications are handled in `main.dart` with a unified approach:
1. Background handler for app-terminated state
2. Foreground handler showing local notifications
3. Tap handling that can navigate to specific content
4. Pending navigation support for app startup scenarios

### Theme Configuration
Dark theme is configured in `jiu_jitsu_app.dart` with BJJ-specific colors:
- Primary: Red (`#B71C1C`)
- Background: Dark gray (`#151612`)
- Surfaces: Various gray shades

### Server Communication
All API calls go through `server.dart` which:
- Automatically adds Firebase Auth tokens
- Includes app version headers
- Points to `https://api.bjj-app.xyz`
- Provides standardized HTTP methods (GET, POST, PUT, DELETE)

### Development Environment
- Uses Firebase for backend services
- Requires Firebase configuration files
- AdMob test device IDs configured for development
- Debug logging enabled for API calls