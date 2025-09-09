# ISU E-Map Mobile App

This Flutter application connects to the ISU E-Map Admin Panel to display an interactive campus map with buildings and their details.

## Features

- Interactive campus map showing building locations
- Building images displayed as markers on the map
- Building list with thumbnails for easy navigation
- Detailed building information with images and descriptions
- Pan and zoom functionality for map navigation

## Setup Instructions

### Prerequisites

- Flutter SDK (latest version)
- Dart SDK
- Android Studio or VS Code with Flutter extension
- Android emulator, iOS simulator, or physical device

### Backend Connection

The mobile app connects to the Laravel backend API. You need to ensure:

1. The Laravel backend is running (preferably on `localhost:8000`)
2. The `php artisan storage:link` command has been run on the backend
3. CORS is properly configured to allow requests from the mobile app

### Running the App

1. Clone the repository
2. Update API URLs in `lib/services/api_services.dart` if needed:
   - For emulator: Use `10.0.2.2` to access host machine's localhost
   - For physical device: Use your machine's local IP address

3. Run the following commands:
```bash
flutter pub get
flutter run
```

### Configuration for Physical Devices

If testing on a physical device, update the backend URL in `lib/services/api_services.dart`:

```dart
// Change from
final String baseUrl = 'http://10.0.2.2:8000/api';

// To your computer's local IP
final String baseUrl = 'http://192.168.1.X:8000/api';
```

## Implementation Notes

### Integration with Admin Panel

The mobile app retrieves data from the same Laravel backend used by the admin panel. It shows:

1. The active map set in the admin panel
2. All buildings created in the admin panel
3. Building coordinates as positioned in the admin panel
4. Building images as uploaded in the admin panel

### Future Enhancements

- User authentication
- Building search functionality
- Directions between buildings
- Real-time updates from the backend
- Offline caching of map data

## Troubleshooting

- **Images not loading**: Ensure `php artisan storage:link` has been run on the backend
- **Can't connect to API**: Check the API URL in `api_services.dart` and verify CORS configuration
- **Building markers not appearing**: Verify buildings have been created in the admin panel and coordinates are set correctly
