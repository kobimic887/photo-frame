//
//  LocationService.h
//  PhotoFrame
//

#import <Foundation/Foundation.h>
#import <CoreLocation/CoreLocation.h>

@interface LocationService : NSObject

@property (nonatomic, strong, readonly) CLLocation *currentLocation;
@property (nonatomic, assign, readonly) BOOL hasLocationPermission;

+ (instancetype)sharedInstance;

- (void)requestLocationPermission;
- (void)getCurrentLocationWithCompletion:(void (^)(CLLocation *location, NSError *error))completion;

@end
