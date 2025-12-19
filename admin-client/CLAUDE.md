# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is a Flutter-based BJJ (Brazilian Jiu-Jitsu) admin client application for managing courses, modules, and lessons. The project is built for web deployment and uses Firebase for hosting.

## Development Commands

### Flutter Commands
- `flutter pub get` - Install dependencies
- `flutter pub upgrade` - Upgrade dependencies
- `flutter run -d chrome` - Run in development mode (web)
- `flutter build web` - Build for production
- `flutter test` - Run tests
- `flutter analyze` - Run static analysis

### Firebase Deployment
- `firebase deploy` - Deploy to Firebase hosting

### Git Operations
- `./git_commit_push_and_tag.sh <tag> "<commit message>"` - Automated git workflow script

## Architecture

### Core Structure
- **Entry Point**: `lib/main.dart` → `lib/app.dart`
- **State Management**: Provider pattern with `AuthNotifier` for authentication state
- **Theme**: Custom dark theme with BJJ/martial arts styling (dark red color scheme)
- **Navigation**: Single-page app with conditional routing based on auth state

### Key Components

#### Authentication System
- **Service**: `AuthService` (singleton) handles JWT token management
- **Storage**: Uses browser localStorage for token persistence
- **API Base URL**: Configurable via environment variable `API_BASE_URL` (defaults to `https://api.admin.bjj-app.xyz`)
- **Auto-logout**: Handles 401 responses and token expiration

#### Data Models
- `CursoModel` - Course with modules and lessons
- `ModuloModel` - Module within a course
- `AulaModel` - Individual lesson
- `CategoriaModel` - Course categories

#### Repository Pattern
- `CursoRepository` - Manages course data with local caching
- `CategoriaRepository` - Handles category operations
- `ImagemRepository` - Manages image uploads

#### Key Features
- Course management with hierarchical structure (Course → Module → Lesson)
- Image upload and management
- Vimeo video integration utilities
- Form dialogs for CRUD operations

### Dependencies
- **HTTP Client**: Dio with JWT interceptors
- **State Management**: Provider
- **JWT Handling**: jwt_decoder package
- **File Operations**: file_picker for uploads
- **UI**: Material Design (Material 3 disabled)

### File Structure
```
lib/
├── main.dart & app.dart          # App entry and configuration
├── auth/                         # Authentication logic
├── services/                     # API services (AuthService)
├── models/                       # Data models
├── repositories/                 # Data access layer
├── pages/                        # Main app pages
├── widgets/                      # Reusable UI components
├── helpers/                      # Navigation helpers
└── utils/                        # Utility functions (Vimeo)
```

### Web-Specific Considerations
- Uses `dart:html` for browser localStorage
- Configured for web deployment with Firebase hosting
- Public assets served from `public/` directory
- Multiple entry points: `admin.html` and `app.html`

## Testing
- Test files should be placed in `test/` directory
- Use `flutter test` to run the test suite
- Follows Flutter testing conventions