//
//  GooglePhotosService.m
//  PhotoFrame
//

#import "GooglePhotosService.h"
#import "GoogleAuthService.h"
#import "Album.h"
#import "Photo.h"
#import "Constants.h"

@implementation GooglePhotosService

+ (instancetype)sharedInstance {
    static GooglePhotosService *instance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        instance = [[GooglePhotosService alloc] init];
    });
    return instance;
}

#pragma mark - Albums

- (void)fetchAlbumsWithCompletion:(void (^)(NSArray<Album *> *albums, NSError *error))completion {
    [[GoogleAuthService sharedInstance] refreshTokenIfNeededWithCompletion:^(NSString *accessToken, NSError *error) {
        if (error) {
            if (completion) completion(nil, error);
            return;
        }
        
        [self fetchAlbumsWithToken:accessToken pageToken:nil accumulatedAlbums:@[] completion:completion];
    }];
}

- (void)fetchAlbumsWithToken:(NSString *)accessToken
                   pageToken:(NSString *)pageToken
          accumulatedAlbums:(NSArray<Album *> *)accumulatedAlbums
                  completion:(void (^)(NSArray<Album *> *albums, NSError *error))completion {
    
    NSString *urlString = [NSString stringWithFormat:@"%@/albums?pageSize=50", kGooglePhotosBaseURL];
    if (pageToken) {
        urlString = [urlString stringByAppendingFormat:@"&pageToken=%@", pageToken];
    }
    
    NSURL *url = [NSURL URLWithString:urlString];
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    [request setValue:[NSString stringWithFormat:@"Bearer %@", accessToken] forHTTPHeaderField:@"Authorization"];
    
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
            NSError *apiError = [NSError errorWithDomain:@"GooglePhotosService"
                                                    code:httpResponse.statusCode
                                                userInfo:@{NSLocalizedDescriptionKey: [NSString stringWithFormat:@"API Error: %ld", (long)httpResponse.statusCode]}];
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
        
        NSMutableArray<Album *> *albums = [accumulatedAlbums mutableCopy];
        NSArray *albumsArray = json[@"albums"];
        for (NSDictionary *albumDict in albumsArray) {
            Album *album = [[Album alloc] initWithDictionary:albumDict];
            [albums addObject:album];
        }
        
        NSString *nextPageToken = json[@"nextPageToken"];
        if (nextPageToken) {
            [self fetchAlbumsWithToken:accessToken pageToken:nextPageToken accumulatedAlbums:albums completion:completion];
        } else {
            dispatch_async(dispatch_get_main_queue(), ^{
                if (completion) completion([albums copy], nil);
            });
        }
    }];
    
    [task resume];
}

#pragma mark - Photos

- (void)fetchPhotosForAlbumID:(NSString *)albumID
                   completion:(void (^)(NSArray<Photo *> *photos, NSError *error))completion {
    
    [[GoogleAuthService sharedInstance] refreshTokenIfNeededWithCompletion:^(NSString *accessToken, NSError *error) {
        if (error) {
            if (completion) completion(nil, error);
            return;
        }
        
        [self fetchPhotosWithToken:accessToken
                          albumID:albumID
                        pageToken:nil
               accumulatedPhotos:@[]
                       completion:^(NSArray<Photo *> *photos, NSString *nextPageToken, NSError *error) {
            if (completion) completion(photos, error);
        }];
    }];
}

- (void)fetchPhotosForAlbumID:(NSString *)albumID
                    pageToken:(NSString *)pageToken
                   completion:(void (^)(NSArray<Photo *> *photos, NSString *nextPageToken, NSError *error))completion {
    
    [[GoogleAuthService sharedInstance] refreshTokenIfNeededWithCompletion:^(NSString *accessToken, NSError *error) {
        if (error) {
            if (completion) completion(nil, nil, error);
            return;
        }
        
        [self fetchPhotosWithToken:accessToken albumID:albumID pageToken:pageToken accumulatedPhotos:@[] completion:completion];
    }];
}

- (void)fetchPhotosWithToken:(NSString *)accessToken
                     albumID:(NSString *)albumID
                   pageToken:(NSString *)pageToken
          accumulatedPhotos:(NSArray<Photo *> *)accumulatedPhotos
                  completion:(void (^)(NSArray<Photo *> *photos, NSString *nextPageToken, NSError *error))completion {
    
    NSString *urlString = [NSString stringWithFormat:@"%@/mediaItems:search", kGooglePhotosBaseURL];
    NSURL *url = [NSURL URLWithString:urlString];
    
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    request.HTTPMethod = @"POST";
    [request setValue:[NSString stringWithFormat:@"Bearer %@", accessToken] forHTTPHeaderField:@"Authorization"];
    [request setValue:@"application/json" forHTTPHeaderField:@"Content-Type"];
    
    NSMutableDictionary *body = [@{
        @"albumId": albumID,
        @"pageSize": @100
    } mutableCopy];
    
    if (pageToken) {
        body[@"pageToken"] = pageToken;
    }
    
    NSError *jsonError = nil;
    request.HTTPBody = [NSJSONSerialization dataWithJSONObject:body options:0 error:&jsonError];
    
    if (jsonError) {
        dispatch_async(dispatch_get_main_queue(), ^{
            if (completion) completion(nil, nil, jsonError);
        });
        return;
    }
    
    NSURLSession *session = [NSURLSession sharedSession];
    NSURLSessionDataTask *task = [session dataTaskWithRequest:request completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
        if (error) {
            dispatch_async(dispatch_get_main_queue(), ^{
                if (completion) completion(nil, nil, error);
            });
            return;
        }
        
        NSHTTPURLResponse *httpResponse = (NSHTTPURLResponse *)response;
        if (httpResponse.statusCode != 200) {
            NSError *apiError = [NSError errorWithDomain:@"GooglePhotosService"
                                                    code:httpResponse.statusCode
                                                userInfo:@{NSLocalizedDescriptionKey: [NSString stringWithFormat:@"API Error: %ld", (long)httpResponse.statusCode]}];
            dispatch_async(dispatch_get_main_queue(), ^{
                if (completion) completion(nil, nil, apiError);
            });
            return;
        }
        
        NSError *parseError = nil;
        NSDictionary *json = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
        if (parseError) {
            dispatch_async(dispatch_get_main_queue(), ^{
                if (completion) completion(nil, nil, parseError);
            });
            return;
        }
        
        NSMutableArray<Photo *> *photos = [accumulatedPhotos mutableCopy];
        NSArray *mediaItems = json[@"mediaItems"];
        for (NSDictionary *itemDict in mediaItems) {
            // Only include photos (not videos)
            NSString *mimeType = itemDict[@"mimeType"];
            if ([mimeType hasPrefix:@"image/"]) {
                Photo *photo = [[Photo alloc] initWithDictionary:itemDict];
                [photos addObject:photo];
            }
        }
        
        NSString *nextPageToken = json[@"nextPageToken"];
        
        // Continue fetching all photos
        if (nextPageToken && photos.count < 1000) { // Limit to 1000 photos max
            [self fetchPhotosWithToken:accessToken
                              albumID:albumID
                            pageToken:nextPageToken
                   accumulatedPhotos:photos
                           completion:completion];
        } else {
            dispatch_async(dispatch_get_main_queue(), ^{
                if (completion) completion([photos copy], nextPageToken, nil);
            });
        }
    }];
    
    [task resume];
}

@end
