#import <Cocoa/Cocoa.h>
@interface VTEngine : NSObject
@property(copy) void (^feedback)(NSString *);
@property(copy) void (^hud)(NSString *);
@property(readonly) NSString *status;
- (void)refresh;
- (void)stop;
@end
NSString *VTInputLabel(NSString *sid);
NSString *VTCurrentInput(void);
BOOL VTSelectEnglish(void);
