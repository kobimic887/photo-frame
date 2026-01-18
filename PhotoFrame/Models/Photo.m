//
//  Photo.m
//  PhotoFrame
//

#import "Photo.h"

@implementation Photo

- (instancetype)initWithDictionary:(NSDictionary *)dict {
    self = [super init];
    if (self) {
        _identifier = dict[@"id"];
        _baseUrl = dict[@"baseUrl"];
        _mimeType = dict[@"mimeType"];
        _filename = dict[@"filename"];
        
        NSDictionary *mediaMetadata = dict[@"mediaMetadata"];
        if (mediaMetadata) {
            _width = [mediaMetadata[@"width"] integerValue];
            _height = [mediaMetadata[@"height"] integerValue];
            
            NSString *creationTimeStr = mediaMetadata[@"creationTime"];
            if (creationTimeStr) {
                NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
                [formatter setDateFormat:@"yyyy-MM-dd'T'HH:mm:ss'Z'"];
                [formatter setTimeZone:[NSTimeZone timeZoneWithName:@"UTC"]];
                _creationTime = [formatter dateFromString:creationTimeStr];
            }
        }
    }
    return self;
}

- (NSString *)urlForWidth:(NSInteger)width height:(NSInteger)height {
    // Google Photos API requires appending dimensions to baseUrl
    // Format: baseUrl=w{width}-h{height}
    if (self.baseUrl) {
        return [NSString stringWithFormat:@"%@=w%ld-h%ld", self.baseUrl, (long)width, (long)height];
    }
    return nil;
}

@end
