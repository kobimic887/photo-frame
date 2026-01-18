//
//  TimeOverlayView.h
//  PhotoFrame
//

#import <UIKit/UIKit.h>

@interface TimeOverlayView : UIView

@property (nonatomic, assign) BOOL uses24HourFormat;
@property (nonatomic, assign) BOOL showDate;

- (void)startUpdating;
- (void)stopUpdating;

@end
