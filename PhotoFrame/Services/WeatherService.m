//
//  WeatherService.m
//  PhotoFrame
//

#import "WeatherService.h"
#import "WeatherData.h"
#import "LocationService.h"
#import "Constants.h"
#import <CoreLocation/CoreLocation.h>

@interface WeatherService ()

@property (nonatomic, strong, readwrite) WeatherData *currentWeather;

@end

@implementation WeatherService

+ (instancetype)sharedInstance {
    static WeatherService *instance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        instance = [[WeatherService alloc] init];
    });
    return instance;
}

- (void)fetchWeatherForLocation:(CLLocation *)location
                     completion:(void (^)(WeatherData *weather, NSError *error))completion {
    
    if (!location) {
        NSError *error = [NSError errorWithDomain:@"WeatherService"
                                             code:400
                                         userInfo:@{NSLocalizedDescriptionKey: @"Location is nil"}];
        if (completion) completion(nil, error);
        return;
    }
    
    double lat = location.coordinate.latitude;
    double lon = location.coordinate.longitude;
    
    NSString *urlString = [NSString stringWithFormat:@"%@?lat=%f&lon=%f&appid=%@",
                           kOpenWeatherMapBaseURL, lat, lon, kOpenWeatherMapAPIKey];
    
    NSURL *url = [NSURL URLWithString:urlString];
    NSURLRequest *request = [NSURLRequest requestWithURL:url];
    
    NSURLSession *session = [NSURLSession sharedSession];
    NSURLSessionDataTask *task = [session dataTaskWithRequest:request completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
        if (error) {
            dispatch_async(dispatch_get_main_queue(), ^{
                if (completion) completion(nil, error);
            });
            return;
        }
        
        NSHTTPURLResponse *httpResponse = (NSHTTPURLResponse *)response;
        if (httpResponse.statusCode != 200) {
            NSError *apiError = [NSError errorWithDomain:@"WeatherService"
                                                    code:httpResponse.statusCode
                                                userInfo:@{NSLocalizedDescriptionKey: [NSString stringWithFormat:@"Weather API Error: %ld", (long)httpResponse.statusCode]}];
            dispatch_async(dispatch_get_main_queue(), ^{
                if (completion) completion(nil, apiError);
            });
            return;
        }
        
        NSError *parseError = nil;
        NSDictionary *json = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
        if (parseError) {
            dispatch_async(dispatch_get_main_queue(), ^{
                if (completion) completion(nil, parseError);
            });
            return;
        }
        
        WeatherData *weather = [[WeatherData alloc] initWithDictionary:json];
        self.currentWeather = weather;
        
        dispatch_async(dispatch_get_main_queue(), ^{
            if (completion) completion(weather, nil);
        });
    }];
    
    [task resume];
}

- (void)fetchWeatherForCurrentLocationWithCompletion:(void (^)(WeatherData *weather, NSError *error))completion {
    [[LocationService sharedInstance] getCurrentLocationWithCompletion:^(CLLocation *location, NSError *error) {
        if (error) {
            if (completion) completion(nil, error);
            return;
        }
        
        [self fetchWeatherForLocation:location completion:completion];
    }];
}

@end
