//
//  TimeOverlayView.m
//  PhotoFrame
//

#import "TimeOverlayView.h"
#import "Constants.h"

@interface TimeOverlayView ()

@property (nonatomic, strong) UILabel *timeLabel;
@property (nonatomic, strong) UILabel *dateLabel;
@property (nonatomic, strong) NSTimer *updateTimer;
@property (nonatomic, strong) NSDateFormatter *timeFormatter;
@property (nonatomic, strong) NSDateFormatter *dateFormatter;

@end

@implementation TimeOverlayView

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
    _uses24HourFormat = [defaults boolForKey:kUses24HourFormatKey];
    _showDate = [defaults boolForKey:kShowDateKey];
    
    // Setup formatters
    _timeFormatter = [[NSDateFormatter alloc] init];
    [self updateTimeFormat];
    
    _dateFormatter = [[NSDateFormatter alloc] init];
    _dateFormatter.dateFormat = @"EEE, MMM d";
    
    // Time label
    _timeLabel = [[UILabel alloc] init];
    _timeLabel.font = [UIFont fontWithName:@"HelveticaNeue-Light" size:48.0];
    _timeLabel.textColor = [UIColor whiteColor];
    _timeLabel.textAlignment = NSTextAlignmentCenter;
    _timeLabel.translatesAutoresizingMaskIntoConstraints = NO;
    [self addSubview:_timeLabel];
    
    // Date label
    _dateLabel = [[UILabel alloc] init];
    _dateLabel.font = [UIFont fontWithName:@"HelveticaNeue-Light" size:18.0];
    _dateLabel.textColor = [UIColor colorWithWhite:1.0 alpha:0.8];
    _dateLabel.textAlignment = NSTextAlignmentCenter;
    _dateLabel.translatesAutoresizingMaskIntoConstraints = NO;
    [self addSubview:_dateLabel];
    
    // Layout
    [NSLayoutConstraint activateConstraints:@[
        [_timeLabel.topAnchor constraintEqualToAnchor:self.topAnchor constant:10],
        [_timeLabel.leadingAnchor constraintEqualToAnchor:self.leadingAnchor constant:15],
        [_timeLabel.trailingAnchor constraintEqualToAnchor:self.trailingAnchor constant:-15],
        
        [_dateLabel.topAnchor constraintEqualToAnchor:_timeLabel.bottomAnchor constant:2],
        [_dateLabel.leadingAnchor constraintEqualToAnchor:self.leadingAnchor constant:15],
        [_dateLabel.trailingAnchor constraintEqualToAnchor:self.trailingAnchor constant:-15],
        [_dateLabel.bottomAnchor constraintEqualToAnchor:self.bottomAnchor constant:-10]
    ]];
    
    [self updateDisplay];
}

- (void)updateTimeFormat {
    if (self.uses24HourFormat) {
        self.timeFormatter.dateFormat = @"HH:mm";
    } else {
        self.timeFormatter.dateFormat = @"h:mm a";
    }
}

- (void)setUses24HourFormat:(BOOL)uses24HourFormat {
    _uses24HourFormat = uses24HourFormat;
    [self updateTimeFormat];
    [self updateDisplay];
}

- (void)setShowDate:(BOOL)showDate {
    _showDate = showDate;
    self.dateLabel.hidden = !showDate;
    [self setNeedsLayout];
}

- (void)startUpdating {
    [self updateDisplay];
    
    // Update every second
    self.updateTimer = [NSTimer scheduledTimerWithTimeInterval:1.0
                                                        target:self
                                                      selector:@selector(updateDisplay)
                                                      userInfo:nil
                                                       repeats:YES];
    [[NSRunLoop mainRunLoop] addTimer:self.updateTimer forMode:NSRunLoopCommonModes];
}

- (void)stopUpdating {
    [self.updateTimer invalidate];
    self.updateTimer = nil;
}

- (void)updateDisplay {
    NSDate *now = [NSDate date];
    self.timeLabel.text = [self.timeFormatter stringFromDate:now];
    self.dateLabel.text = [self.dateFormatter stringFromDate:now];
    self.dateLabel.hidden = !self.showDate;
}

- (void)dealloc {
    [self stopUpdating];
}

@end
