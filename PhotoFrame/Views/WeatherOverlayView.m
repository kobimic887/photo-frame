//
//  WeatherOverlayView.m
//  PhotoFrame
//

#import "WeatherOverlayView.h"
#import "WeatherData.h"
#import "Constants.h"

@interface WeatherOverlayView ()

@property (nonatomic, strong) UILabel *iconLabel;
@property (nonatomic, strong) UILabel *temperatureLabel;
@property (nonatomic, strong) UILabel *conditionLabel;
@property (nonatomic, strong) WeatherData *weather;

@end

@implementation WeatherOverlayView

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self setupView];
    }
    return self;
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    self = [super initWithCoder:coder];
    if (self) {
        [self setupView];
    }
    return self;
}

- (void)setupView {
    self.backgroundColor = [UIColor colorWithWhite:0.0 alpha:0.5];
    self.layer.cornerRadius = 10.0;
    self.clipsToBounds = YES;
    
    // Load preferences
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    _usesCelsius = [defaults boolForKey:kUsesCelsiusKey];
    
    // Icon label (emoji)
    _iconLabel = [[UILabel alloc] init];
    _iconLabel.font = [UIFont systemFontOfSize:36.0];
    _iconLabel.textAlignment = NSTextAlignmentCenter;
    _iconLabel.translatesAutoresizingMaskIntoConstraints = NO;
    [self addSubview:_iconLabel];
    
    // Temperature label
    _temperatureLabel = [[UILabel alloc] init];
    _temperatureLabel.font = [UIFont fontWithName:@"HelveticaNeue-Light" size:32.0];
    _temperatureLabel.textColor = [UIColor whiteColor];
    _temperatureLabel.textAlignment = NSTextAlignmentCenter;
    _temperatureLabel.translatesAutoresizingMaskIntoConstraints = NO;
    [self addSubview:_temperatureLabel];
    
    // Condition label
    _conditionLabel = [[UILabel alloc] init];
    _conditionLabel.font = [UIFont fontWithName:@"HelveticaNeue-Light" size:14.0];
    _conditionLabel.textColor = [UIColor colorWithWhite:1.0 alpha:0.8];
    _conditionLabel.textAlignment = NSTextAlignmentCenter;
    _conditionLabel.translatesAutoresizingMaskIntoConstraints = NO;
    [self addSubview:_conditionLabel];
    
    // Layout - Horizontal layout: icon | temp | condition
    [NSLayoutConstraint activateConstraints:@[
        [_iconLabel.leadingAnchor constraintEqualToAnchor:self.leadingAnchor constant:15],
        [_iconLabel.centerYAnchor constraintEqualToAnchor:self.centerYAnchor],
        [_iconLabel.widthAnchor constraintEqualToConstant:44],
        
        [_temperatureLabel.leadingAnchor constraintEqualToAnchor:_iconLabel.trailingAnchor constant:8],
        [_temperatureLabel.centerYAnchor constraintEqualToAnchor:self.centerYAnchor],
        
        [_conditionLabel.leadingAnchor constraintEqualToAnchor:_temperatureLabel.trailingAnchor constant:8],
        [_conditionLabel.trailingAnchor constraintEqualToAnchor:self.trailingAnchor constant:-15],
        [_conditionLabel.centerYAnchor constraintEqualToAnchor:self.centerYAnchor],
    ]];
    
    // Default state
    _iconLabel.text = @"--";
    _temperatureLabel.text = @"--°";
    _conditionLabel.text = @"Loading...";
}

- (void)setUsesCelsius:(BOOL)usesCelsius {
    _usesCelsius = usesCelsius;
    [self updateDisplay];
}

- (void)updateWithWeatherData:(WeatherData *)weather {
    self.weather = weather;
    [self updateDisplay];
}

- (void)updateDisplay {
    if (!self.weather) return;
    
    self.iconLabel.text = [self.weather iconSystemName];
    self.temperatureLabel.text = [self.weather temperatureStringWithCelsius:self.usesCelsius];
    
    NSString *condition = self.weather.conditionMain ?: @"";
    self.conditionLabel.text = [condition capitalizedString];
}

@end
