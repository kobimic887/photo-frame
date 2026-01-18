//
//  WeatherOverlayView.h
//  PhotoFrame
//

#import <UIKit/UIKit.h>

@class WeatherData;

@interface WeatherOverlayView : UIView

@property (nonatomic, assign) BOOL usesCelsius;

- (void)updateWithWeatherData:(WeatherData *)weather;

@end
