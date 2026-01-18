//
//  WeatherData.m
//  PhotoFrame
//

#import "WeatherData.h"

@implementation WeatherData

- (instancetype)initWithDictionary:(NSDictionary *)dict {
    self = [super init];
    if (self) {
        NSDictionary *main = dict[@"main"];
        if (main) {
            _temperature = [main[@"temp"] doubleValue];
            _temperatureCelsius = _temperature - 273.15;
            _temperatureFahrenheit = (_temperatureCelsius * 9.0 / 5.0) + 32.0;
            _feelsLike = [main[@"feels_like"] doubleValue] - 273.15;
            _humidity = [main[@"humidity"] doubleValue];
        }
        
        NSArray *weather = dict[@"weather"];
        if (weather && weather.count > 0) {
            NSDictionary *weatherInfo = weather[0];
            _conditionMain = weatherInfo[@"main"];
            _conditionDescription = weatherInfo[@"description"];
            _iconCode = weatherInfo[@"icon"];
        }
        
        _cityName = dict[@"name"];
        _lastUpdated = [NSDate date];
    }
    return self;
}

- (NSString *)temperatureStringWithCelsius:(BOOL)useCelsius {
    if (useCelsius) {
        return [NSString stringWithFormat:@"%.0f°C", self.temperatureCelsius];
    } else {
        return [NSString stringWithFormat:@"%.0f°F", self.temperatureFahrenheit];
    }
}

- (NSString *)iconSystemName {
    // Map OpenWeatherMap icon codes to emoji/text for iOS 9 compatibility
    // Icon codes: https://openweathermap.org/weather-conditions
    if (!self.iconCode) return @"☀️";
    
    NSDictionary *iconMap = @{
        @"01d": @"☀️",   // clear sky day
        @"01n": @"🌙",   // clear sky night
        @"02d": @"⛅️",   // few clouds day
        @"02n": @"☁️",   // few clouds night
        @"03d": @"☁️",   // scattered clouds
        @"03n": @"☁️",
        @"04d": @"☁️",   // broken clouds
        @"04n": @"☁️",
        @"09d": @"🌧",   // shower rain
        @"09n": @"🌧",
        @"10d": @"🌦",   // rain day
        @"10n": @"🌧",   // rain night
        @"11d": @"⛈",   // thunderstorm
        @"11n": @"⛈",
        @"13d": @"❄️",   // snow
        @"13n": @"❄️",
        @"50d": @"🌫",   // mist
        @"50n": @"🌫"
    };
    
    NSString *icon = iconMap[self.iconCode];
    return icon ?: @"☀️";
}

@end
