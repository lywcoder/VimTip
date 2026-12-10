#import "../Engine.h"
#import <Carbon/Carbon.h>
#import <IOKit/hidsystem/IOLLEvent.h>
#include <assert.h>

@interface VTEngine (EventAdapter)
- (CGEventRef)handle:(CGEventType)t event:(CGEventRef)e proxy:(CGEventTapProxy)proxy;
@end
@interface Probe : VTEngine
@property(strong) NSMutableArray<NSString *> *sent;
@end
@implementation Probe
- (BOOL)hasMappedKeyboard { return YES; }
- (void)send:(CGKeyCode)key down:(BOOL)down flags:(CGEventFlags)flags proxy:(CGEventTapProxy)proxy {
    if (key==kVK_Control) assert(!!(flags&kCGEventFlagMaskControl)==!!down);
    [self.sent addObject:[NSString stringWithFormat:@"%u%@",(unsigned)key,down?@"+":@"-"]];
}
@end
static CGEventFlags input(Probe *p, CGEventType type,CGKeyCode code,CGEventFlags flags,unsigned ms,BOOL consumed) {
    CGEventRef e=CGEventCreate(NULL);
    assert(e);
    CGEventSetType(e,type);
    CGEventSetIntegerValueField(e,kCGKeyboardEventKeycode,code);
    CGEventSetTimestamp(e,(uint64_t)ms*1000000);
    CGEventSetFlags(e,flags);
    CGEventRef result=[p handle:type event:e proxy:NULL];
    assert(consumed ? result==NULL : result==e);
    CGEventFlags output=CGEventGetFlags(e);
    CFRelease(e);
    return output;
}
int main(void) {
    @autoreleasepool {
        [NSUserDefaults.standardUserDefaults registerDefaults:@{@"threshold":@260}];
        Probe *p=[Probe new]; p.sent=[NSMutableArray array];
        input(p,kCGEventKeyDown,kVK_F20,0,100,YES);
        input(p,kCGEventKeyUp,kVK_F20,0,360,YES);
        assert(([p.sent isEqual:@[@"59+",@"59-",@"53+",@"53-"]]));
        for (NSNumber *n in @[@(kCGEventKeyDown),@(kCGEventLeftMouseDown),@(kCGEventRightMouseDown),@(kCGEventScrollWheel)]) {
            [p.sent removeAllObjects];
            input(p,kCGEventKeyDown,kVK_F20,0,100,YES);
            CGEventFlags result=input(p,n.unsignedIntValue,kVK_ANSI_C,0,101,NO);
            assert(result&kCGEventFlagMaskControl);
            input(p,kCGEventKeyUp,kVK_F20,0,102,YES);
            if (n.unsignedIntValue==kCGEventKeyDown) input(p,kCGEventKeyUp,kVK_ANSI_C,0,110,NO);
            assert(([p.sent isEqual:@[@"59+",@"59-"]]));
        }
        [p.sent removeAllObjects];
        input(p,kCGEventFlagsChanged,kVK_Shift,kCGEventFlagMaskShift|NX_DEVICELSHIFTKEYMASK,100,NO);
        input(p,kCGEventKeyDown,kVK_F20,kCGEventFlagMaskShift|NX_DEVICELSHIFTKEYMASK,110,YES);
        input(p,kCGEventKeyUp,kVK_F20,kCGEventFlagMaskShift|NX_DEVICELSHIFTKEYMASK,120,YES);
        input(p,kCGEventFlagsChanged,kVK_Shift,0,130,NO);
        assert(p.sent.count==0);
        input(p,kCGEventKeyDown,kVK_Escape,0,200,NO);
        input(p,kCGEventKeyUp,kVK_Escape,0,210,NO);
        assert(p.sent.count==0);
        puts("PASS: Quartz event routing, Control flags on keys/mouse/wheel, Esc ordering and physical Esc passthrough");
    }
}
