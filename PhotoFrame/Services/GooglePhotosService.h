//
//  GooglePhotosService.h
//  PhotoFrame
//

#import <Foundation/Foundation.h>

@class Album;
@class Photo;

@interface GooglePhotosService : NSObject

+ (instancetype)sharedInstance;

// Albums
- (void)fetchAlbumsWithCompletion:(void (^)(NSArray<Album *> *albums, NSError *error))completion;

// Photos
- (void)fetchPhotosForAlbumID:(NSString *)albumID
                   completion:(void (^)(NSArray<Photo *> *photos, NSError *error))completion;

- (void)fetchPhotosForAlbumID:(NSString *)albumID
                    pageToken:(NSString *)pageToken
                   completion:(void (^)(NSArray<Photo *> *photos, NSString *nextPageToken, NSError *error))completion;

@end
