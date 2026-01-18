//
//  SettingsViewController.m
//  PhotoFrame
//

#import "SettingsViewController.h"
#import "AlbumPickerViewController.h"
#import "GoogleAuthService.h"
#import "Constants.h"
#import <GoogleSignIn/GoogleSignIn.h>

typedef NS_ENUM(NSInteger, SettingsSection) {
    SettingsSectionAccount = 0,
    SettingsSectionAlbum,
    SettingsSectionSlideshow,
    SettingsSectionDisplay,
    SettingsSectionWeather,
    SettingsSectionCount
};

@interface SettingsViewController () <GIDSignInUIDelegate>

@property (nonatomic, strong) NSArray *slideshowIntervals;
@property (nonatomic, strong) NSArray *slideshowIntervalTitles;

@end

@implementation SettingsViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    self.title = @"Settings";
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemDone
                                                                                           target:self
                                                                                           action:@selector(doneButtonTapped)];
    
    self.slideshowIntervals = @[@10, @30, @60, @120, @300];
    self.slideshowIntervalTitles = @[@"10 seconds", @"30 seconds", @"1 minute", @"2 minutes", @"5 minutes"];
    
    self.tableView.rowHeight = 50;
    [self.tableView registerClass:[UITableViewCell class] forCellReuseIdentifier:@"Cell"];
    [self.tableView registerClass:[UITableViewCell class] forCellReuseIdentifier:@"SwitchCell"];
    
    // Set as Google Sign-In UI delegate
    [GIDSignIn sharedInstance].uiDelegate = self;
    
    // Listen for auth changes
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(authStateDidChange)
                                                 name:kGoogleAuthDidSignInNotification
                                               object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(authStateDidChange)
                                                 name:kGoogleAuthDidSignOutNotification
                                               object:nil];
}

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (void)doneButtonTapped {
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (void)authStateDidChange {
    [self.tableView reloadData];
}

#pragma mark - UITableViewDataSource

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return SettingsSectionCount;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    switch (section) {
        case SettingsSectionAccount:
            return 1;
        case SettingsSectionAlbum:
            return [[GoogleAuthService sharedInstance] isSignedIn] ? 1 : 0;
        case SettingsSectionSlideshow:
            return self.slideshowIntervals.count;
        case SettingsSectionDisplay:
            return 2; // 24-hour format, Show date
        case SettingsSectionWeather:
            return 1; // Celsius/Fahrenheit
        default:
            return 0;
    }
}

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    switch (section) {
        case SettingsSectionAccount:
            return @"Google Account";
        case SettingsSectionAlbum:
            return [[GoogleAuthService sharedInstance] isSignedIn] ? @"Album" : nil;
        case SettingsSectionSlideshow:
            return @"Slideshow Interval";
        case SettingsSectionDisplay:
            return @"Display";
        case SettingsSectionWeather:
            return @"Weather";
        default:
            return nil;
    }
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    
    switch (indexPath.section) {
        case SettingsSectionAccount: {
            UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"Cell" forIndexPath:indexPath];
            cell.accessoryType = UITableViewCellAccessoryNone;
            
            if ([[GoogleAuthService sharedInstance] isSignedIn]) {
                GIDGoogleUser *user = [GIDSignIn sharedInstance].currentUser;
                cell.textLabel.text = [NSString stringWithFormat:@"Sign Out (%@)", user.profile.email ?: @"Signed In"];
                cell.textLabel.textColor = [UIColor redColor];
            } else {
                cell.textLabel.text = @"Sign In with Google";
                cell.textLabel.textColor = self.view.tintColor;
            }
            return cell;
        }
            
        case SettingsSectionAlbum: {
            UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"Cell" forIndexPath:indexPath];
            NSString *albumTitle = [defaults stringForKey:kSelectedAlbumTitleKey];
            cell.textLabel.text = albumTitle ?: @"Select Album";
            cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
            cell.textLabel.textColor = [UIColor blackColor];
            return cell;
        }
            
        case SettingsSectionSlideshow: {
            UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"Cell" forIndexPath:indexPath];
            cell.textLabel.text = self.slideshowIntervalTitles[indexPath.row];
            cell.textLabel.textColor = [UIColor blackColor];
            
            NSTimeInterval currentInterval = [defaults doubleForKey:kSlideshowIntervalKey];
            if (currentInterval == 0) currentInterval = kDefaultSlideshowInterval;
            
            NSNumber *rowInterval = self.slideshowIntervals[indexPath.row];
            cell.accessoryType = (currentInterval == rowInterval.doubleValue) ? UITableViewCellAccessoryCheckmark : UITableViewCellAccessoryNone;
            return cell;
        }
            
        case SettingsSectionDisplay: {
            UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"SwitchCell" forIndexPath:indexPath];
            cell.selectionStyle = UITableViewCellSelectionStyleNone;
            cell.accessoryType = UITableViewCellAccessoryNone;
            cell.textLabel.textColor = [UIColor blackColor];
            
            UISwitch *toggle = [[UISwitch alloc] init];
            toggle.tag = indexPath.row;
            [toggle addTarget:self action:@selector(displaySwitchChanged:) forControlEvents:UIControlEventValueChanged];
            cell.accessoryView = toggle;
            
            if (indexPath.row == 0) {
                cell.textLabel.text = @"24-Hour Format";
                toggle.on = [defaults boolForKey:kUses24HourFormatKey];
            } else {
                cell.textLabel.text = @"Show Date";
                toggle.on = [defaults boolForKey:kShowDateKey];
            }
            return cell;
        }
            
        case SettingsSectionWeather: {
            UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"SwitchCell" forIndexPath:indexPath];
            cell.selectionStyle = UITableViewCellSelectionStyleNone;
            cell.accessoryType = UITableViewCellAccessoryNone;
            cell.textLabel.text = @"Use Celsius";
            cell.textLabel.textColor = [UIColor blackColor];
            
            UISwitch *toggle = [[UISwitch alloc] init];
            toggle.on = [defaults boolForKey:kUsesCelsiusKey];
            [toggle addTarget:self action:@selector(celsiusSwitchChanged:) forControlEvents:UIControlEventValueChanged];
            cell.accessoryView = toggle;
            return cell;
        }
            
        default:
            return [[UITableViewCell alloc] init];
    }
}

#pragma mark - UITableViewDelegate

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    
    switch (indexPath.section) {
        case SettingsSectionAccount:
            if ([[GoogleAuthService sharedInstance] isSignedIn]) {
                [self showSignOutConfirmation];
            } else {
                [self signIn];
            }
            break;
            
        case SettingsSectionAlbum:
            [self showAlbumPicker];
            break;
            
        case SettingsSectionSlideshow:
            [self selectSlideshowInterval:indexPath.row];
            break;
            
        default:
            break;
    }
}

#pragma mark - Actions

- (void)signIn {
    [[GoogleAuthService sharedInstance] signInWithPresentingViewController:self completion:^(BOOL success, NSError *error) {
        if (!success && error) {
            [self showAlertWithTitle:@"Sign In Failed" message:error.localizedDescription];
        }
    }];
}

- (void)showSignOutConfirmation {
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Sign Out"
                                                                   message:@"Are you sure you want to sign out?"
                                                            preferredStyle:UIAlertControllerStyleAlert];
    
    [alert addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
    [alert addAction:[UIAlertAction actionWithTitle:@"Sign Out" style:UIAlertActionStyleDestructive handler:^(UIAlertAction *action) {
        [[GoogleAuthService sharedInstance] signOut];
        
        // Clear saved album
        NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
        [defaults removeObjectForKey:kSelectedAlbumIDKey];
        [defaults removeObjectForKey:kSelectedAlbumTitleKey];
        [defaults synchronize];
    }]];
    
    [self presentViewController:alert animated:YES completion:nil];
}

- (void)showAlbumPicker {
    AlbumPickerViewController *picker = [[AlbumPickerViewController alloc] init];
    [self.navigationController pushViewController:picker animated:YES];
}

- (void)selectSlideshowInterval:(NSInteger)index {
    NSNumber *interval = self.slideshowIntervals[index];
    
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    [defaults setDouble:interval.doubleValue forKey:kSlideshowIntervalKey];
    [defaults synchronize];
    
    [self.tableView reloadSections:[NSIndexSet indexSetWithIndex:SettingsSectionSlideshow]
                  withRowAnimation:UITableViewRowAnimationNone];
    
    [[NSNotificationCenter defaultCenter] postNotificationName:kSettingsDidChangeNotification object:nil];
}

- (void)displaySwitchChanged:(UISwitch *)sender {
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    
    if (sender.tag == 0) {
        [defaults setBool:sender.on forKey:kUses24HourFormatKey];
    } else {
        [defaults setBool:sender.on forKey:kShowDateKey];
    }
    
    [defaults synchronize];
    [[NSNotificationCenter defaultCenter] postNotificationName:kSettingsDidChangeNotification object:nil];
}

- (void)celsiusSwitchChanged:(UISwitch *)sender {
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    [defaults setBool:sender.on forKey:kUsesCelsiusKey];
    [defaults synchronize];
    
    [[NSNotificationCenter defaultCenter] postNotificationName:kSettingsDidChangeNotification object:nil];
}

- (void)showAlertWithTitle:(NSString *)title message:(NSString *)message {
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:title
                                                                   message:message
                                                            preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
    [self presentViewController:alert animated:YES completion:nil];
}

#pragma mark - GIDSignInUIDelegate

- (void)signIn:(GIDSignIn *)signIn presentViewController:(UIViewController *)viewController {
    [self presentViewController:viewController animated:YES completion:nil];
}

- (void)signIn:(GIDSignIn *)signIn dismissViewController:(UIViewController *)viewController {
    [self dismissViewControllerAnimated:YES completion:nil];
}

@end
