//
//  AlbumPickerViewController.m
//  PhotoFrame
//

#import "AlbumPickerViewController.h"
#import "GooglePhotosService.h"
#import "Album.h"
#import "Constants.h"
#import <SDWebImage/UIImageView+WebCache.h>

@interface AlbumPickerViewController ()

@property (nonatomic, strong) NSArray<Album *> *albums;
@property (nonatomic, strong) UIActivityIndicatorView *activityIndicator;
@property (nonatomic, strong) UILabel *emptyLabel;

@end

@implementation AlbumPickerViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    self.title = @"Select Album";
    
    self.tableView.rowHeight = 70;
    [self.tableView registerClass:[UITableViewCell class] forCellReuseIdentifier:@"AlbumCell"];
    
    // Activity indicator
    self.activityIndicator = [[UIActivityIndicatorView alloc] initWithActivityIndicatorStyle:UIActivityIndicatorViewStyleGray];
    self.activityIndicator.center = self.view.center;
    self.activityIndicator.hidesWhenStopped = YES;
    [self.view addSubview:self.activityIndicator];
    
    // Empty state label
    self.emptyLabel = [[UILabel alloc] init];
    self.emptyLabel.text = @"No albums found";
    self.emptyLabel.textColor = [UIColor grayColor];
    self.emptyLabel.textAlignment = NSTextAlignmentCenter;
    self.emptyLabel.hidden = YES;
    self.emptyLabel.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:self.emptyLabel];
    
    [NSLayoutConstraint activateConstraints:@[
        [self.emptyLabel.centerXAnchor constraintEqualToAnchor:self.view.centerXAnchor],
        [self.emptyLabel.centerYAnchor constraintEqualToAnchor:self.view.centerYAnchor],
    ]];
    
    [self loadAlbums];
}

- (void)loadAlbums {
    [self.activityIndicator startAnimating];
    self.emptyLabel.hidden = YES;
    
    [[GooglePhotosService sharedInstance] fetchAlbumsWithCompletion:^(NSArray<Album *> *albums, NSError *error) {
        [self.activityIndicator stopAnimating];
        
        if (error) {
            [self showErrorAlert:error];
            return;
        }
        
        self.albums = albums;
        self.emptyLabel.hidden = (albums.count > 0);
        [self.tableView reloadData];
    }];
}

- (void)showErrorAlert:(NSError *)error {
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Error"
                                                                   message:error.localizedDescription
                                                            preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
    [self presentViewController:alert animated:YES completion:nil];
}

#pragma mark - UITableViewDataSource

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.albums.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"AlbumCell" forIndexPath:indexPath];
    
    Album *album = self.albums[indexPath.row];
    
    cell.textLabel.text = album.title;
    cell.detailTextLabel.text = [NSString stringWithFormat:@"%ld photos", (long)album.mediaItemsCount];
    
    // Load cover photo
    if (album.coverPhotoBaseUrl) {
        NSString *thumbURL = [NSString stringWithFormat:@"%@=w64-h64-c", album.coverPhotoBaseUrl];
        [cell.imageView sd_setImageWithURL:[NSURL URLWithString:thumbURL]
                          placeholderImage:[self placeholderImage]
                                 completed:^(UIImage *image, NSError *error, SDImageCacheType cacheType, NSURL *imageURL) {
            [cell setNeedsLayout];
        }];
    } else {
        cell.imageView.image = [self placeholderImage];
    }
    
    // Check if this album is currently selected
    NSString *selectedID = [[NSUserDefaults standardUserDefaults] stringForKey:kSelectedAlbumIDKey];
    cell.accessoryType = [album.identifier isEqualToString:selectedID] ? UITableViewCellAccessoryCheckmark : UITableViewCellAccessoryNone;
    
    return cell;
}

- (UIImage *)placeholderImage {
    static UIImage *placeholder = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        CGSize size = CGSizeMake(64, 64);
        UIGraphicsBeginImageContextWithOptions(size, NO, 0);
        [[UIColor lightGrayColor] setFill];
        UIRectFill(CGRectMake(0, 0, size.width, size.height));
        placeholder = UIGraphicsGetImageFromCurrentImageContext();
        UIGraphicsEndImageContext();
    });
    return placeholder;
}

#pragma mark - UITableViewDelegate

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    
    Album *album = self.albums[indexPath.row];
    
    // Save selection
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    [defaults setObject:album.identifier forKey:kSelectedAlbumIDKey];
    [defaults setObject:album.title forKey:kSelectedAlbumTitleKey];
    [defaults synchronize];
    
    // Post notification
    [[NSNotificationCenter defaultCenter] postNotificationName:kAlbumDidSelectNotification
                                                        object:nil
                                                      userInfo:@{@"albumID": album.identifier}];
    
    // Reload to show checkmark
    [tableView reloadData];
    
    // Go back
    [self.navigationController popViewControllerAnimated:YES];
}

@end
