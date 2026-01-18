//
//  PhotoFrameViewController.m
//  PhotoFrame
//

#import "PhotoFrameViewController.h"
#import "SettingsViewController.h"
#import "TimeOverlayView.h"
#import "WeatherOverlayView.h"
#import "GoogleAuthService.h"
#import "GooglePhotosService.h"
#import "WeatherService.h"
#import "Photo.h"
#import "Constants.h"
#import <SDWebImage/UIImageView+WebCache.h>

@interface PhotoFrameViewController ()

// Photo display
@property (nonatomic, strong) UIImageView *currentImageView;
@property (nonatomic, strong) UIImageView *nextImageView;
@property (nonatomic, strong) NSArray<Photo *> *photos;
@property (nonatomic, assign) NSUInteger currentPhotoIndex;
@property (nonatomic, strong) NSTimer *slideshowTimer;
@property (nonatomic, assign) NSTimeInterval slideshowInterval;

// Overlays
@property (nonatomic, strong) TimeOverlayView *timeOverlay;
@property (nonatomic, strong) WeatherOverlayView *weatherOverlay;
@property (nonatomic, strong) NSTimer *weatherTimer;

// UI
@property (nonatomic, strong) UIButton *settingsButton;
@property (nonatomic, strong) UIView *setupView;
@property (nonatomic, strong) UILabel *statusLabel;
@property (nonatomic, strong) UIActivityIndicatorView *activityIndicator;

// State
@property (nonatomic, assign) BOOL isShowingSetup;

@end

@implementation PhotoFrameViewController

#pragma mark - Lifecycle

- (void)viewDidLoad {
    [super viewDidLoad];
    
    self.view.backgroundColor = [UIColor blackColor];
    
    [self loadPreferences];
    [self setupImageViews];
    [self setupOverlays];
    [self setupSettingsButton];
    [self setupSetupView];
    
    // Register for notifications
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(handleAlbumSelected:)
                                                 name:kAlbumDidSelectNotification
                                               object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(handleSettingsChanged:)
                                                 name:kSettingsDidChangeNotification
                                               object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(handleAuthStateChanged:)
                                                 name:kGoogleAuthDidSignInNotification
                                               object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(handleAuthStateChanged:)
                                                 name:kGoogleAuthDidSignOutNotification
                                               object:nil];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    
    // Keep screen on
    [UIApplication sharedApplication].idleTimerDisabled = YES;
    
    // Hide status bar
    [self setNeedsStatusBarAppearanceUpdate];
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    
    [self checkAuthAndLoadPhotos];
    [self.timeOverlay startUpdating];
    [self startWeatherUpdates];
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    
    [UIApplication sharedApplication].idleTimerDisabled = NO;
    [self stopSlideshow];
    [self.timeOverlay stopUpdating];
    [self stopWeatherUpdates];
}

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (BOOL)prefersStatusBarHidden {
    return YES;
}

#pragma mark - Setup

- (void)loadPreferences {
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    
    self.slideshowInterval = [defaults doubleForKey:kSlideshowIntervalKey];
    if (self.slideshowInterval < 5.0) {
        self.slideshowInterval = kDefaultSlideshowInterval;
    }
}

- (void)setupImageViews {
    // Current image view
    self.currentImageView = [[UIImageView alloc] initWithFrame:self.view.bounds];
    self.currentImageView.contentMode = UIViewContentModeScaleAspectFill;
    self.currentImageView.clipsToBounds = YES;
    self.currentImageView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    [self.view addSubview:self.currentImageView];
    
    // Next image view (for crossfade)
    self.nextImageView = [[UIImageView alloc] initWithFrame:self.view.bounds];
    self.nextImageView.contentMode = UIViewContentModeScaleAspectFill;
    self.nextImageView.clipsToBounds = YES;
    self.nextImageView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    self.nextImageView.alpha = 0.0;
    [self.view addSubview:self.nextImageView];
}

- (void)setupOverlays {
    // Time overlay (top-left by default)
    self.timeOverlay = [[TimeOverlayView alloc] initWithFrame:CGRectZero];
    self.timeOverlay.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:self.timeOverlay];
    
    // Weather overlay (top-right by default)
    self.weatherOverlay = [[WeatherOverlayView alloc] initWithFrame:CGRectZero];
    self.weatherOverlay.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:self.weatherOverlay];
    
    // Layout
    [NSLayoutConstraint activateConstraints:@[
        // Time overlay - top left
        [self.timeOverlay.topAnchor constraintEqualToAnchor:self.view.topAnchor constant:40],
        [self.timeOverlay.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:20],
        
        // Weather overlay - top right  
        [self.weatherOverlay.topAnchor constraintEqualToAnchor:self.view.topAnchor constant:40],
        [self.weatherOverlay.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-20],
        [self.weatherOverlay.heightAnchor constraintEqualToConstant:60],
    ]];
}

- (void)setupSettingsButton {
    self.settingsButton = [UIButton buttonWithType:UIButtonTypeSystem];
    [self.settingsButton setTitle:@"⚙" forState:UIControlStateNormal];
    self.settingsButton.titleLabel.font = [UIFont systemFontOfSize:28];
    [self.settingsButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    self.settingsButton.backgroundColor = [UIColor colorWithWhite:0.0 alpha:0.5];
    self.settingsButton.layer.cornerRadius = 25;
    self.settingsButton.translatesAutoresizingMaskIntoConstraints = NO;
    [self.settingsButton addTarget:self action:@selector(settingsButtonTapped) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:self.settingsButton];
    
    [NSLayoutConstraint activateConstraints:@[
        [self.settingsButton.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor constant:-40],
        [self.settingsButton.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-20],
        [self.settingsButton.widthAnchor constraintEqualToConstant:50],
        [self.settingsButton.heightAnchor constraintEqualToConstant:50],
    ]];
}

- (void)setupSetupView {
    self.setupView = [[UIView alloc] init];
    self.setupView.backgroundColor = [UIColor colorWithWhite:0.1 alpha:0.95];
    self.setupView.translatesAutoresizingMaskIntoConstraints = NO;
    self.setupView.layer.cornerRadius = 20;
    [self.view addSubview:self.setupView];
    
    self.statusLabel = [[UILabel alloc] init];
    self.statusLabel.text = @"Welcome to Photo Frame";
    self.statusLabel.textColor = [UIColor whiteColor];
    self.statusLabel.font = [UIFont fontWithName:@"HelveticaNeue-Light" size:24];
    self.statusLabel.textAlignment = NSTextAlignmentCenter;
    self.statusLabel.numberOfLines = 0;
    self.statusLabel.translatesAutoresizingMaskIntoConstraints = NO;
    [self.setupView addSubview:self.statusLabel];
    
    self.activityIndicator = [[UIActivityIndicatorView alloc] initWithActivityIndicatorStyle:UIActivityIndicatorViewStyleWhiteLarge];
    self.activityIndicator.translatesAutoresizingMaskIntoConstraints = NO;
    self.activityIndicator.hidesWhenStopped = YES;
    [self.setupView addSubview:self.activityIndicator];
    
    [NSLayoutConstraint activateConstraints:@[
        [self.setupView.centerXAnchor constraintEqualToAnchor:self.view.centerXAnchor],
        [self.setupView.centerYAnchor constraintEqualToAnchor:self.view.centerYAnchor],
        [self.setupView.widthAnchor constraintEqualToConstant:300],
        [self.setupView.heightAnchor constraintEqualToConstant:200],
        
        [self.statusLabel.topAnchor constraintEqualToAnchor:self.setupView.topAnchor constant:40],
        [self.statusLabel.leadingAnchor constraintEqualToAnchor:self.setupView.leadingAnchor constant:20],
        [self.statusLabel.trailingAnchor constraintEqualToAnchor:self.setupView.trailingAnchor constant:-20],
        
        [self.activityIndicator.topAnchor constraintEqualToAnchor:self.statusLabel.bottomAnchor constant:30],
        [self.activityIndicator.centerXAnchor constraintEqualToAnchor:self.setupView.centerXAnchor],
    ]];
    
    self.isShowingSetup = YES;
}

#pragma mark - Auth & Data Loading

- (void)checkAuthAndLoadPhotos {
    if (![[GoogleAuthService sharedInstance] isSignedIn]) {
        [self showSetupWithMessage:@"Tap ⚙ to sign in\nwith Google Photos"];
        return;
    }
    
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    NSString *albumID = [defaults stringForKey:kSelectedAlbumIDKey];
    
    if (!albumID) {
        [self showSetupWithMessage:@"Tap ⚙ to select\nan album"];
        return;
    }
    
    [self loadPhotosForAlbumID:albumID];
}

- (void)loadPhotosForAlbumID:(NSString *)albumID {
    [self showSetupWithMessage:@"Loading photos..."];
    [self.activityIndicator startAnimating];
    
    [[GooglePhotosService sharedInstance] fetchPhotosForAlbumID:albumID completion:^(NSArray<Photo *> *photos, NSError *error) {
        [self.activityIndicator stopAnimating];
        
        if (error) {
            [self showSetupWithMessage:[NSString stringWithFormat:@"Error loading photos:\n%@", error.localizedDescription]];
            return;
        }
        
        if (photos.count == 0) {
            [self showSetupWithMessage:@"No photos found\nin this album"];
            return;
        }
        
        self.photos = [self shuffleArray:photos];
        self.currentPhotoIndex = 0;
        [self hideSetupView];
        [self displayCurrentPhoto];
        [self startSlideshow];
    }];
}

- (NSArray *)shuffleArray:(NSArray *)array {
    NSMutableArray *mutableArray = [array mutableCopy];
    NSUInteger count = mutableArray.count;
    for (NSUInteger i = 0; i < count - 1; i++) {
        NSUInteger remaining = count - i;
        NSUInteger exchangeIndex = i + arc4random_uniform((uint32_t)remaining);
        [mutableArray exchangeObjectAtIndex:i withObjectAtIndex:exchangeIndex];
    }
    return [mutableArray copy];
}

#pragma mark - Slideshow

- (void)displayCurrentPhoto {
    if (self.photos.count == 0) return;
    
    Photo *photo = self.photos[self.currentPhotoIndex];
    CGFloat screenWidth = CGRectGetWidth(self.view.bounds);
    CGFloat screenHeight = CGRectGetHeight(self.view.bounds);
    CGFloat scale = [UIScreen mainScreen].scale;
    
    NSString *photoURL = [photo urlForWidth:(NSInteger)(screenWidth * scale) 
                                     height:(NSInteger)(screenHeight * scale)];
    
    [self.currentImageView sd_setImageWithURL:[NSURL URLWithString:photoURL]
                             placeholderImage:nil
                                      options:SDWebImageHighPriority];
}

- (void)startSlideshow {
    [self stopSlideshow];
    
    self.slideshowTimer = [NSTimer scheduledTimerWithTimeInterval:self.slideshowInterval
                                                           target:self
                                                         selector:@selector(advanceToNextPhoto)
                                                         userInfo:nil
                                                          repeats:YES];
    [[NSRunLoop mainRunLoop] addTimer:self.slideshowTimer forMode:NSRunLoopCommonModes];
}

- (void)stopSlideshow {
    [self.slideshowTimer invalidate];
    self.slideshowTimer = nil;
}

- (void)advanceToNextPhoto {
    if (self.photos.count == 0) return;
    
    self.currentPhotoIndex = (self.currentPhotoIndex + 1) % self.photos.count;
    
    Photo *photo = self.photos[self.currentPhotoIndex];
    CGFloat screenWidth = CGRectGetWidth(self.view.bounds);
    CGFloat screenHeight = CGRectGetHeight(self.view.bounds);
    CGFloat scale = [UIScreen mainScreen].scale;
    
    NSString *photoURL = [photo urlForWidth:(NSInteger)(screenWidth * scale) 
                                     height:(NSInteger)(screenHeight * scale)];
    
    // Preload next image
    [self.nextImageView sd_setImageWithURL:[NSURL URLWithString:photoURL]
                          placeholderImage:nil
                                 completed:^(UIImage *image, NSError *error, SDImageCacheType cacheType, NSURL *imageURL) {
        if (image) {
            [self crossfadeToNextImage];
        }
    }];
}

- (void)crossfadeToNextImage {
    [UIView animateWithDuration:1.0 animations:^{
        self.nextImageView.alpha = 1.0;
        self.currentImageView.alpha = 0.0;
    } completion:^(BOOL finished) {
        // Swap image views
        UIImageView *temp = self.currentImageView;
        self.currentImageView = self.nextImageView;
        self.nextImageView = temp;
        
        self.nextImageView.alpha = 0.0;
    }];
}

#pragma mark - Weather

- (void)startWeatherUpdates {
    [self fetchWeather];
    
    self.weatherTimer = [NSTimer scheduledTimerWithTimeInterval:kWeatherUpdateInterval
                                                         target:self
                                                       selector:@selector(fetchWeather)
                                                       userInfo:nil
                                                        repeats:YES];
}

- (void)stopWeatherUpdates {
    [self.weatherTimer invalidate];
    self.weatherTimer = nil;
}

- (void)fetchWeather {
    [[WeatherService sharedInstance] fetchWeatherForCurrentLocationWithCompletion:^(WeatherData *weather, NSError *error) {
        if (weather) {
            [self.weatherOverlay updateWithWeatherData:weather];
        }
    }];
}

#pragma mark - UI Helpers

- (void)showSetupWithMessage:(NSString *)message {
    self.statusLabel.text = message;
    self.setupView.hidden = NO;
    self.isShowingSetup = YES;
}

- (void)hideSetupView {
    self.setupView.hidden = YES;
    self.isShowingSetup = NO;
}

#pragma mark - Actions

- (void)settingsButtonTapped {
    SettingsViewController *settingsVC = [[SettingsViewController alloc] init];
    UINavigationController *navController = [[UINavigationController alloc] initWithRootViewController:settingsVC];
    navController.modalPresentationStyle = UIModalPresentationFormSheet;
    [self presentViewController:navController animated:YES completion:nil];
}

#pragma mark - Notifications

- (void)handleAlbumSelected:(NSNotification *)notification {
    NSString *albumID = notification.userInfo[@"albumID"];
    if (albumID) {
        [self stopSlideshow];
        [self loadPhotosForAlbumID:albumID];
    }
}

- (void)handleSettingsChanged:(NSNotification *)notification {
    [self loadPreferences];
    
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    self.timeOverlay.uses24HourFormat = [defaults boolForKey:kUses24HourFormatKey];
    self.timeOverlay.showDate = [defaults boolForKey:kShowDateKey];
    self.weatherOverlay.usesCelsius = [defaults boolForKey:kUsesCelsiusKey];
    
    // Restart slideshow with new interval
    if (self.photos.count > 0) {
        [self startSlideshow];
    }
}

- (void)handleAuthStateChanged:(NSNotification *)notification {
    if ([notification.name isEqualToString:kGoogleAuthDidSignOutNotification]) {
        [self stopSlideshow];
        self.photos = nil;
        self.currentImageView.image = nil;
        [self showSetupWithMessage:@"Tap ⚙ to sign in\nwith Google Photos"];
    } else {
        [self checkAuthAndLoadPhotos];
    }
}

@end
