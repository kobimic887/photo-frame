# Photo Frame - iOS App

A photo frame app for iOS 9.3.5+ that displays photos from Google Photos with time and weather overlays.

## Features

- **Google Photos Integration**: Sign in with your Google account and select an album to display
- **Slideshow Mode**: Photos automatically cycle with configurable intervals (10s to 5 min)
- **Time Display**: Always-visible clock with optional date (12h/24h format)
- **Weather Display**: Current temperature and conditions via OpenWeatherMap
- **Universal App**: Supports both iPhone and iPad

## Requirements

- iOS 9.3.5 or later
- Xcode 10+ (for building)
- CocoaPods (for dependencies)

## Setup Instructions

### 1. Install Dependencies

```bash
cd PhotoFrame
pod install
```

After running `pod install`, always open `PhotoFrame.xcworkspace` (not `.xcodeproj`).

### 2. Configure Google Photos API

1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Create a new project (or select existing)
3. Enable the **Photos Library API**:
   - Navigate to "APIs & Services" > "Library"
   - Search for "Photos Library API" and enable it
4. Create OAuth credentials:
   - Go to "APIs & Services" > "Credentials"
   - Click "Create Credentials" > "OAuth client ID"
   - Select "iOS" as application type
   - Enter your Bundle ID (default: `com.yourcompany.PhotoFrame`)
   - Download the configuration
5. Update `Constants.h`:
   ```objc
   static NSString * const kGoogleClientID = @"YOUR_CLIENT_ID.apps.googleusercontent.com";
   ```
6. Update `Info.plist`:
   - Replace `com.googleusercontent.apps.YOUR_CLIENT_ID` with your reversed client ID

### 3. Configure OpenWeatherMap API

1. Sign up at [OpenWeatherMap](https://openweathermap.org/api)
2. Get your free API key
3. Update `Constants.h`:
   ```objc
   static NSString * const kOpenWeatherMapAPIKey = @"YOUR_API_KEY";
   ```

### 4. Build & Run

1. Open `PhotoFrame.xcworkspace` in Xcode
2. Select your target device/simulator
3. Build and run (Cmd+R)

## Usage

1. **First Launch**: Tap the gear icon (⚙) to access settings
2. **Sign In**: Tap "Sign In with Google" and authorize the app
3. **Select Album**: Choose which Google Photos album to display
4. **Configure**: Adjust slideshow interval, time format, and weather units
5. **Enjoy**: The app will keep the screen on and cycle through your photos

## Project Structure

```
PhotoFrame/
├── Controllers/
│   ├── PhotoFrameViewController    # Main slideshow view
│   ├── SettingsViewController      # Settings screen
│   └── AlbumPickerViewController   # Album selection
├── Services/
│   ├── GoogleAuthService           # Google OAuth handling
│   ├── GooglePhotosService         # Google Photos API
│   ├── WeatherService              # OpenWeatherMap API
│   └── LocationService             # Location for weather
├── Views/
│   ├── TimeOverlayView             # Clock display
│   └── WeatherOverlayView          # Weather display
├── Models/
│   ├── Photo                       # Photo model
│   ├── Album                       # Album model
│   └── WeatherData                 # Weather model
└── Utilities/
    └── Constants.h                 # API keys & config
```

## Dependencies

| Library | Version | Purpose |
|---------|---------|---------|
| GoogleSignIn | 4.4.0 | Google OAuth (iOS 9 compatible) |
| SDWebImage | 4.4.0 | Image loading & caching |
| AFNetworking | 3.2.0 | Networking (optional) |

## Notes

- **Screen Always On**: The app disables the idle timer while active
- **Photo Limit**: Maximum 1000 photos loaded per album
- **Weather Updates**: Refreshes every 30 minutes
- **iOS 9 Compatibility**: Uses legacy APIs compatible with iOS 9.3.5

## Troubleshooting

### Google Sign-In Issues
- Ensure your Bundle ID matches what's registered in Google Cloud Console
- Check that the URL scheme in Info.plist matches your reversed client ID

### Weather Not Loading
- Verify your OpenWeatherMap API key is correct
- Ensure location permissions are granted
- Check that the API key has been activated (can take a few hours for new keys)

### Photos Not Loading
- Ensure the Google Photos Library API is enabled in your project
- Check that you've authorized the app to access your photos
- Verify the selected album contains images (videos are filtered out)

## License

MIT License
