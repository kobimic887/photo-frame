//
//  Album.h
//  PhotoFrame
//

#import <Foundation/Foundation.h>

@interface Album : NSObject

@property (nonatomic, strong) NSString *identifier;
@property (nonatomic, strong) NSString *title;
@property (nonatomic, strong) NSString *productUrl;
@property (nonatomic, strong) NSString *coverPhotoBaseUrl;
@property (nonatomic, assign) NSInteger mediaItemsCount;

- (instancetype)initWithDictionary:(NSDictionary *)dict;

@end
