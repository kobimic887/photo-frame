//
//  LocationService.m
//  PhotoFrame
//

#import "LocationService.h"

@interface LocationService () <CLLocationManagerDelegate>

@property (nonatomic, strong) CLLocationManager *locationManager;
@property (nonatomic, strong, readwrite) CLLocation *currentLocation;
@property (nonatomic, copy) void (^locationCompletion)(CLLocation *location, NSError *error);

@end

@implementation LocationService

+ (instancetype)sharedInstance {
    static LocationService *instance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        instance = [[LocationService alloc] init];
    });
    return instance;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        _locationManager = [[CLLocationManager alloc] init];
        _locationManager.delegate = self;
        _locationManager.desiredAccuracy = kCLLocationAccuracyKilometer; // City-level is fine for weather
    }
    return self;
}

- (BOOL)hasLocationPermission {
    CLAuthorizationStatus status = [CLLocationManager authorizationStatus];
    return status == kCLAuthorizationStatusAuthorizedWhenInUse || status == kCLAuthorizationStatusAuthorizedAlways;
}

- (void)requestLocationPermission {
    CLAuthorizationStatus status = [CLLocationManager authorizationStatus];
    if (status == kCLAuthorizationStatusNotDetermined) {
        [self.locationManager requestWhenInUseAuthorization];
    }
}

- (void)getCurrentLocationWithCompletion:(void (^)(CLLocation *location, NSError *error))completion {
    self.locationCompletion = completion;
    
    if (!self.hasLocationPermission) {
        [self requestLocationPermission];
        // Will call completion when permission is granted and location is obtained
        return;
    }
    
    [self.locationManager startUpdatingLocation];
}

#pragma mark - CLLocationManagerDelegate

- (void)locationManager:(CLLocationManager *)manager didUpdateLocations:(NSArray<CLLocation *> *)locations {
    [self.locationManager stopUpdatingLocation];
    
    CLLocation *location = locations.lastObject;
    self.currentLocation = location;
    
    if (self.locationCompletion) {
        self.locationCompletion(location, nil);
        self.locationCompletion = nil;
    }
}

- (void)locationManager:(CLLocationManager *)manager didFailWithError:(NSError *)error {
    [self.locationManager stopUpdatingLocation];
    
    if (self.locationCompletion) {
        self.locationCompletion(nil, error);
        self.locationCompletion = nil;
    }
}

- (void)locationManager:(CLLocationManager *)manager didChangeAuthorizationStatus:(CLAuthorizationStatus)status {
    if (status == kCLAuthorizationStatusAuthorizedWhenInUse || status == kCLAuthorizationStatusAuthorizedAlways) {
        if (self.locationCompletion) {
            [self.locationManager startUpdatingLocation];
        }
    } else if (status == kCLAuthorizationStatusDenied || status == kCLAuthorizationStatusRestricted) {
        if (self.locationCompletion) {
            NSError *error = [NSError errorWithDomain:@"LocationService"
                                                 code:403
                                             userInfo:@{NSLocalizedDescriptionKey: @"Location permission denied"}];
            self.locationCompletion(nil, error);
            self.locationCompletion = nil;
        }
    }
}

@end
