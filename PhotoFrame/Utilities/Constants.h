//
//  Constants.h
//  PhotoFrame
//

#ifndef Constants_h
#define Constants_h

#import <Foundation/Foundation.h>

// Google OAuth Configuration
// Get these from Google Cloud Console: https://console.cloud.google.com/
static NSString * const kGoogleClientID = @"YOUR_GOOGLE_CLIENT_ID.apps.googleusercontent.com";

// OpenWeatherMap API
// Get your API key from: https://openweathermap.org/api
static NSString * const kOpenWeatherMapAPIKey = @"YOUR_OPENWEATHERMAP_API_KEY";
static NSString * const kOpenWeatherMapBaseURL = @"https://api.openweathermap.org/data/2.5/weather";

// Google Photos API
static NSString * const kGooglePhotosBaseURL = @"https://photoslibrary.googleapis.com/v1";
static NSString * const kGooglePhotosScope = @"https://www.googleapis.com/auth/photoslibrary.readonly";

// User Defaults Keys
static NSString * const kSelectedAlbumIDKey = @"selectedAlbumID";
static NSString * const kSelectedAlbumTitleKey = @"selectedAlbumTitle";
static NSString * const kSlideshowIntervalKey = @"slideshowInterval";
static NSString * const kUsesCelsiusKey = @"usesCelsius";
static NSString * const kUses24HourFormatKey = @"uses24HourFormat";
static NSString * const kShowDateKey = @"showDate";
static NSString * const kOverlayPositionKey = @"overlayPosition";

// Default Values
static NSTimeInterval const kDefaultSlideshowInterval = 30.0; // seconds
static NSTimeInterval const kWeatherUpdateInterval = 1800.0;  // 30 minutes

// Overlay Positions
typedef NS_ENUM(NSInteger, OverlayPosition) {
    OverlayPositionTopLeft = 0,
    OverlayPositionTopRight = 1,
    OverlayPositionBottomLeft = 2,
    OverlayPositionBottomRight = 3
};

// Notifications
static NSString * const kGoogleAuthDidSignInNotification = @"GoogleAuthDidSignIn";
static NSString * const kGoogleAuthDidSignOutNotification = @"GoogleAuthDidSignOut";
static NSString * const kAlbumDidSelectNotification = @"AlbumDidSelect";
static NSString * const kSettingsDidChangeNotification = @"SettingsDidChange";

#endif /* Constants_h */
