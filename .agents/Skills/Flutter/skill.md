---
name: flutter-development
description: Build production-quality Flutter applications using Dart with a simple MVC architecture, Provider state management, reusable widgets, clean UI structure, API integration, and responsive design.
---

# Flutter Development

## Architecture

Use a simple and practical MVC-style architecture.

- Keep screens/pages inside the presentation layer.
- Keep UI logic separate from business/data logic.
- Use Provider for state management.
- Keep API and data-access code separate from UI.
- Avoid unnecessary Clean Architecture layers.
- Avoid over-engineering.
- Keep the project easy to understand and maintain.

Recommended structure:

lib/
├── main.dart
├── app/
│   ├── app.dart
│   ├── routes.dart
│   └── theme.dart
│
├── models/
│   └── user_model.dart
│
├── controllers/
│   └── user_controller.dart
│
├── services/
│   ├── api_service.dart
│   └── storage_service.dart
│
├── providers/
│   └── user_provider.dart
│
├── screens/
│   ├── home_screen.dart
│   ├── login_screen.dart
│   └── profile_screen.dart
│
├── widgets/
│   ├── custom_button.dart
│   ├── custom_text_field.dart
│   ├── app_loader.dart
│   └── empty_state.dart
│
└── utils/
    ├── constants.dart
    ├── validators.dart
    └── helpers.dart

## State Management

Use Provider for application state management.

- Use ChangeNotifier when appropriate.
- Keep state management simple.
- Do not use Riverpod.
- Do not use Bloc unless specifically requested.
- Do not introduce unnecessary state-management libraries.
- Keep business logic out of UI widgets.
- Notify listeners only when state actually changes.

Example:

class UserProvider extends ChangeNotifier {
  UserModel? user;
  bool isLoading = false;

  Future<void> loadUser() async {
    isLoading = true;
    notifyListeners();

    // Load data

    isLoading = false;
    notifyListeners();
  }
}

## MVC Pattern

Follow a simple MVC-style approach:

### Model
Models represent application data.

- Use Dart model classes.
- Use null safety.
- Add fromJson() and toJson() when working with APIs.
- Keep models free from UI logic.

### View
Screens and widgets are responsible for UI.

- Keep widgets focused on presentation.
- Do not put API calls directly inside widgets.
- Do not put complex business logic inside build().
- Extract repeated UI into reusable widgets.

### Controller

Controllers handle application/business operations.

- Handle form operations.
- Coordinate API calls.
- Handle validation and business logic.
- Communicate with services/providers when appropriate.

## Reusable Widgets

Always create reusable widgets for repeated UI elements.

Examples:

- CustomButton
- CustomTextField
- AppBar
- LoadingIndicator
- ErrorView
- EmptyState
- ProductCard
- UserCard
- BottomNavigationBar
- Dialogs
- Form components

Do not duplicate the same UI code across multiple screens.

Prefer:

CustomButton(
  title: 'Login',
  onPressed: () {},
)

instead of repeating button styling throughout the application.

## Flutter

- Use null-safe Dart.
- Prefer const widgets whenever possible.
- Use StatefulWidget only when local mutable state is required.
- Avoid unnecessary rebuilds.
- Keep build() methods clean.
- Use ListView.builder for dynamic lists.
- Use proper keys when needed.
- Dispose controllers, animations, and listeners correctly.
- Avoid memory leaks.
- Follow Flutter and Dart best practices.

## UI Development

- Build responsive Flutter interfaces.
- Support different screen sizes.
- Use MediaQuery or LayoutBuilder when appropriate.
- Avoid excessive hardcoded dimensions.
- Use ThemeData for global styling.
- Keep colors, typography, spacing, and common dimensions centralized.
- Prefer reusable design components.
- Follow Material 3 unless the project requires another design system.
- Maintain consistent spacing and typography.
- Handle loading, error, empty, and success states.

## Navigation

Use Flutter's standard Navigator for simple applications.

For larger applications, use GoRouter only when navigation requirements justify it.

Keep route definitions centralized.

## API Integration

Use Dio or the standard HTTP client when appropriate.

- Keep API calls inside service classes.
- Never put API requests directly inside UI widgets.
- Create typed model classes.
- Handle loading states.
- Handle API errors.
- Handle empty responses.
- Handle network failures.
- Keep API configuration centralized.

Example:

ApiService
    ↓
Controller / Provider
    ↓
Screen
    ↓
Reusable Widgets

## Local Storage

Use appropriate Flutter storage packages when required.

Examples:

- SharedPreferences for simple preferences.
- Secure Storage for sensitive values such as tokens.
- SQLite/Hive/other local databases when persistent structured data is required.

Do not store sensitive credentials in plain text.

## Forms

- Use Form and GlobalKey<FormState>.
- Create reusable form fields.
- Add proper validation.
- Show clear validation messages.
- Disable submit buttons when appropriate.
- Handle loading states during submission.

## Error Handling

Every asynchronous operation should properly handle:

- Loading
- Success
- Empty state
- Error state
- Network failure

Do not silently ignore exceptions.

Show user-friendly error messages.

## Code Quality

Before completing a task:

1. Run dart format.
2. Run dart analyze.
3. Fix analyzer warnings and errors.
4. Run Flutter tests when applicable.
5. Check for unnecessary rebuilds.
6. Check responsive layouts.
7. Check loading and error states.
8. Verify navigation.
9. Remove unused imports and variables.
10. Keep code simple and readable.

## Dependencies

Do not add packages unnecessarily.

Before adding a package:

- Check whether Flutter/Dart already provides the required functionality.
- Prefer stable and well-maintained packages.
- Add only dependencies that provide meaningful value.
- Do not introduce Riverpod, Bloc, GetX, or other state-management frameworks unless explicitly requested.

## Development Rules

- Do not over-engineer simple features.
- Do not create unnecessary folders or abstraction layers.
- Do not create a repository/use-case layer unless the project actually needs it.
- Prefer readable code over complex patterns.
- Reuse existing project components before creating new ones.
- Follow the existing project's coding style.
- Preserve existing functionality when modifying code.
- Do not rewrite unrelated code.

## Performance

- Use const widgets where possible.
- Avoid expensive operations inside build().
- Use lazy lists for large datasets.
- Avoid unnecessary API requests.
- Dispose resources correctly.
- Optimize images appropriately.
- Avoid unnecessary widget rebuilds.

## Testing

Write tests for important functionality.

Prioritize:

- Model parsing
- Validation
- Controllers
- Providers
- Important business logic
- Critical user flows

## Before Completing Any Feature

Verify:

- UI works on different screen sizes.
- Navigation works correctly.
- Loading state works.
- Error state works.
- Empty state works.
- API integration works.
- Form validation works.
- Provider state updates correctly.
- No analyzer errors remain.
- Code is formatted.
- Existing features are not broken.