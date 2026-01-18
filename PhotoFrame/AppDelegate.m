//
//  AppDelegate.m
//  PhotoFrame
//

#import "AppDelegate.h"
#import "PhotoFrameViewController.h"
#import "GoogleAuthService.h"
#import "LocationService.h"
#import "Constants.h"
#import <GoogleSignIn/GoogleSignIn.h>

@implementation AppDelegate

- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    
    // Configure Google Sign-In
    [[GoogleAuthService sharedInstance] configureWithClientID:kGoogleClientID];
    
    // Request location permission early
    [[LocationService sharedInstance] requestLocationPermission];
    
    // Setup window
    self.window = [[UIWindow alloc] initWithFrame:[UIScreen mainScreen].bounds];
    
    // Set root view controller
    PhotoFrameViewController *mainVC = [[PhotoFrameViewController alloc] init];
    self.window.rootViewController = mainVC;
    
    [self.window makeKeyAndVisible];
    
    return YES;
}

- (BOOL)application:(UIApplication *)application
            openURL:(NSURL *)url
  sourceApplication:(NSString *)sourceApplication
         annotation:(id)annotation {
    
    // Handle Google Sign-In callback
    return [[GoogleAuthService sharedInstance] handleURL:url];
}

// For iOS 9+
- (BOOL)application:(UIApplication *)app
            openURL:(NSURL *)url
            options:(NSDictionary<UIApplicationOpenURLOptionsKey, id> *)options {
    
    return [[GoogleAuthService sharedInstance] handleURL:url];
}

- (void)applicationWillResignActive:(UIApplication *)application {
    // Sent when the application is about to move from active to inactive state.
}

- (void)applicationDidEnterBackground:(UIApplication *)application {
    // Use this method to release shared resources, save user data, etc.
}

- (void)applicationWillEnterForeground:(UIApplication *)application {
    // Called as part of the transition from the background to the active state.
}

- (void)applicationDidBecomeActive:(UIApplication *)application {
    // Restart any tasks that were paused (or not yet started) while the application was inactive.
}

- (void)applicationWillTerminate:(UIApplication *)application {
    // Called when the application is about to terminate.
}

@end
