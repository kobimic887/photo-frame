//
//  WeatherData.h
//  PhotoFrame
//

#import <Foundation/Foundation.h>

@interface WeatherData : NSObject

@property (nonatomic, assign) double temperature;          // Kelvin from API
@property (nonatomic, assign) double temperatureCelsius;
@property (nonatomic, assign) double temperatureFahrenheit;
@property (nonatomic, assign) double feelsLike;
@property (nonatomic, assign) double humidity;
@property (nonatomic, strong) NSString *conditionMain;     // "Clear", "Clouds", "Rain", etc.
@property (nonatomic, strong) NSString *conditionDescription;
@property (nonatomic, strong) NSString *iconCode;          // e.g., "01d", "02n"
@property (nonatomic, strong) NSString *cityName;
@property (nonatomic, strong) NSDate *lastUpdated;

- (instancetype)initWithDictionary:(NSDictionary *)dict;
- (NSString *)temperatureStringWithCelsius:(BOOL)useCelsius;
- (NSString *)iconSystemName;

@end
