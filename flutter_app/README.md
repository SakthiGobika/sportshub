# Sports Hub Flutter App

A modern Flutter frontend for the Sports Hub AI agent backend.

## Architecture

### Project Structure
```
lib/
├── main.dart                 # App entry point and routing
├── models/                   # Data models
│   ├── user.dart            # User model
│   ├── tournament.dart      # Tournament model
│   └── api_response.dart    # API response wrapper
├── services/                 # Business logic & API calls
│   ├── api_service.dart     # HTTP client wrapper
│   ├── auth_service.dart    # Authentication & JWT handling
│   └── tournament_service.dart # Tournament API calls
├── providers/                # State management
│   ├── auth_provider.dart   # Authentication state
│   └── tournament_provider.dart # Tournament state
├── screens/                  # UI screens
│   ├── login_screen.dart    # Login screen
│   ├── register_screen.dart # Registration screen
│   ├── dashboard_screen.dart # Main dashboard
│   └── create_tournament_screen.dart # Tournament creation
├── widgets/                  # Reusable widgets
│   ├── custom_button.dart   # Styled button
│   ├── custom_text_field.dart # Styled input field
│   ├── tournament_card.dart  # Tournament display card
│   └── loading_overlay.dart  # Loading indicator
└── theme/                    # App theming
    └── app_theme.dart        # Color scheme and styles
```

## Features

- **User Authentication**: Login and registration with JWT token management
- **Tournament Management**: Create and view tournaments
- **AI Integration**: Smart suggestions from RAG-based backend
- **Offline Support**: Cache user data with SharedPreferences
- **Modern UI**: Material Design 3 with sporty color scheme
- **Responsive Design**: Works on mobile and tablet

## Backend Integration

The app connects to a FastAPI backend with the following endpoints:
- POST `/api/auth/register` - User registration
- POST `/api/auth/login` - User login
- GET `/api/tournaments` - Get all tournaments
- POST `/api/tournaments` - Create tournament
- GET `/api/tournaments/{id}` - Get tournament details
- GET `/api/ai/suggestions` - Get AI-powered suggestions

## Setup

1. Install dependencies:
```bash
flutter pub get
```

2. Configure backend URL in `lib/services/api_service.dart`:
```dart
static const String baseUrl = 'http://your-backend-url:8000';
```

3. Run the app:
```bash
flutter run
```

## State Management

Uses Provider for state management:
- `AuthProvider`: Manages user authentication state
- `TournamentProvider`: Manages tournament data

## Offline Support

User authentication tokens and basic profile data are cached using SharedPreferences for offline access.
