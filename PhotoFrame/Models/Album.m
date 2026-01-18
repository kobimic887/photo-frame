//
//  Album.m
//  PhotoFrame
//

#import "Album.h"

@implementation Album

- (instancetype)initWithDictionary:(NSDictionary *)dict {
    self = [super init];
    if (self) {
        _identifier = dict[@"id"];
        _title = dict[@"title"];
        _productUrl = dict[@"productUrl"];
        _coverPhotoBaseUrl = dict[@"coverPhotoBaseUrl"];
        _mediaItemsCount = [dict[@"mediaItemsCount"] integerValue];
    }
    return self;
}

@end
