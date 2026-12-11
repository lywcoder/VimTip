#import <Foundation/Foundation.h>
@interface VTHardware : NSObject
@property(readonly) NSUInteger count;
@property(readonly) NSUInteger conflicts;
- (void)refresh;
- (void)restore;
@end
BOOL VTFlipCaps(BOOL *newState);
NSArray *VTMergedMapping(NSArray *original); // nil signals an existing conflicting rule
NSArray *VTRemovedMapping(NSArray *current);
