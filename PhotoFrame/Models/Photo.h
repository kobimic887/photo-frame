//
//  Photo.h
//  PhotoFrame
//

#import <Foundation/Foundation.h>

@interface Photo : NSObject

@property (nonatomic, strong) NSString *identifier;
@property (nonatomic, strong) NSString *baseUrl;
@property (nonatomic, strong) NSString *mimeType;
@property (nonatomic, assign) NSInteger width;
@property (nonatomic, assign) NSInteger height;
@property (nonatomic, strong) NSDate *creationTime;
@property (nonatomic, strong) NSString *filename;

- (instancetype)initWithDictionary:(NSDictionary *)dict;
- (NSString *)urlForWidth:(NSInteger)width height:(NSInteger)height;

@end
