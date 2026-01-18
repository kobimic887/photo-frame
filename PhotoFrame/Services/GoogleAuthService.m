//
//  GoogleAuthService.m
//  PhotoFrame
//

#import "GoogleAuthService.h"
#import "Constants.h"
#import <GoogleSignIn/GoogleSignIn.h>

@interface GoogleAuthService () <GIDSignInDelegate, GIDSignInUIDelegate>

@property (nonatomic, strong, readwrite) NSString *accessToken;
@property (nonatomic, assign, readwrite) BOOL isSignedIn;
@property (nonatomic, copy) void (^signInCompletion)(BOOL success, NSError *error);

@end

@implementation GoogleAuthService

+ (instancetype)sharedInstance {
    static GoogleAuthService *instance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        instance = [[GoogleAuthService alloc] init];
    });
    return instance;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        _isSignedIn = NO;
        [self restorePreviousSignIn];
    }
    return self;
}

- (void)configureWithClientID:(NSString *)clientID {
    [GIDSignIn sharedInstance].clientID = clientID;
    [GIDSignIn sharedInstance].delegate = self;
    [GIDSignIn sharedInstance].scopes = @[kGooglePhotosScope];
}

- (void)restorePreviousSignIn {
    if ([GIDSignIn sharedInstance].hasAuthInKeychain) {
        [[GIDSignIn sharedInstance] signInSilently];
    }
}

- (void)signInWithPresentingViewController:(UIViewController *)viewController
                                completion:(void (^)(BOOL success, NSError *error))completion {
    self.signInCompletion = completion;
    [GIDSignIn sharedInstance].uiDelegate = (id<GIDSignInUIDelegate>)viewController;
    [[GIDSignIn sharedInstance] signIn];
}

- (void)signOut {
    [[GIDSignIn sharedInstance] signOut];
    self.accessToken = nil;
    self.isSignedIn = NO;
    [[NSNotificationCenter defaultCenter] postNotificationName:kGoogleAuthDidSignOutNotification object:nil];
}

- (BOOL)handleURL:(NSURL *)url {
    return [[GIDSignIn sharedInstance] handleURL:url
                               sourceApplication:nil
                                      annotation:nil];
}

- (void)refreshTokenIfNeededWithCompletion:(void (^)(NSString *accessToken, NSError *error))completion {
    GIDGoogleUser *user = [GIDSignIn sharedInstance].currentUser;
    if (!user) {
        if (completion) {
            NSError *error = [NSError errorWithDomain:@"GoogleAuthService"
                                                 code:401
                                             userInfo:@{NSLocalizedDescriptionKey: @"User not signed in"}];
            completion(nil, error);
        }
        return;
    }
    
    // Check if token needs refresh (expired or expiring soon)
    NSDate *expirationDate = user.authentication.accessTokenExpirationDate;
    NSTimeInterval timeUntilExpiration = [expirationDate timeIntervalSinceNow];
    
    if (timeUntilExpiration < 300) { // Less than 5 minutes
        [user.authentication refreshTokensWithHandler:^(GIDAuthentication *authentication, NSError *error) {
            if (error) {
                if (completion) completion(nil, error);
            } else {
                self.accessToken = authentication.accessToken;
                if (completion) completion(self.accessToken, nil);
            }
        }];
    } else {
        self.accessToken = user.authentication.accessToken;
        if (completion) completion(self.accessToken, nil);
    }
}

#pragma mark - GIDSignInDelegate

- (void)signIn:(GIDSignIn *)signIn didSignInForUser:(GIDGoogleUser *)user withError:(NSError *)error {
    if (error) {
        self.isSignedIn = NO;
        self.accessToken = nil;
        if (self.signInCompletion) {
            self.signInCompletion(NO, error);
            self.signInCompletion = nil;
        }
        return;
    }
    
    self.accessToken = user.authentication.accessToken;
    self.isSignedIn = YES;
    
    [[NSNotificationCenter defaultCenter] postNotificationName:kGoogleAuthDidSignInNotification object:nil];
    
    if (self.signInCompletion) {
        self.signInCompletion(YES, nil);
        self.signInCompletion = nil;
    }
}

- (void)signIn:(GIDSignIn *)signIn didDisconnectWithUser:(GIDGoogleUser *)user withError:(NSError *)error {
    self.isSignedIn = NO;
    self.accessToken = nil;
    [[NSNotificationCenter defaultCenter] postNotificationName:kGoogleAuthDidSignOutNotification object:nil];
}

@end
