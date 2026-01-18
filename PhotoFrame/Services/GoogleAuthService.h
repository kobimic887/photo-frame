//
//  GoogleAuthService.h
//  PhotoFrame
//

#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>

@class UIViewController;

@interface GoogleAuthService : NSObject

@property (nonatomic, strong, readonly) NSString *accessToken;
@property (nonatomic, assign, readonly) BOOL isSignedIn;

+ (instancetype)sharedInstance;

- (void)configureWithClientID:(NSString *)clientID;
- (void)signInWithPresentingViewController:(UIViewController *)viewController
                                completion:(void (^)(BOOL success, NSError *error))completion;
- (void)signOut;
- (BOOL)handleURL:(NSURL *)url;
- (void)refreshTokenIfNeededWithCompletion:(void (^)(NSString *accessToken, NSError *error))completion;

@end
