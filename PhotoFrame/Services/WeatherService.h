//
//  WeatherService.h
//  PhotoFrame
//

#import <Foundation/Foundation.h>

@class WeatherData;
@class CLLocation;

@interface WeatherService : NSObject

@property (nonatomic, strong, readonly) WeatherData *currentWeather;

+ (instancetype)sharedInstance;

- (void)fetchWeatherForLocation:(CLLocation *)location
                     completion:(void (^)(WeatherData *weather, NSError *error))completion;

- (void)fetchWeatherForCurrentLocationWithCompletion:(void (^)(WeatherData *weather, NSError *error))completion;

@end
