#import "../HID.h"
#import "../Engine.h"
#include <assert.h>
int main(void) {
    @autoreleasepool {
        NSDictionary *other=@{@"HIDKeyboardModifierMappingSrc":@(0x700000004LL),@"HIDKeyboardModifierMappingDst":@(0x700000005LL)};
        NSArray *base=@[other], *next=VTMergedMapping(base);
        assert(next.count==2 && [next.firstObject isEqual:other]);
        assert(VTMergedMapping(next)==nil && [VTRemovedMapping(next) isEqual:base]);
        NSArray *newUserEdit=[next arrayByAddingObject:@{@"custom":@"external"}];
        assert([VTRemovedMapping(newUserEdit).lastObject isEqual:newUserEdit.lastObject]);
        assert(VTMergedMapping(@[@{@"HIDKeyboardModifierMappingSrc":@(0x700000039LL)}])==nil);
        assert(VTMergedMapping(@[@{@"HIDKeyboardModifierMappingDst":@(0x70000006fLL)}])==nil);
        assert([VTInputLabel(@"com.apple.keylayout.ABC") isEqual:@"英"]);
        assert([VTInputLabel(@"com.apple.inputmethod.SCIM.ITABC") isEqual:@"中"]);
        assert([VTInputLabel(@"com.apple.inputmethod.TCIM.Zhuyin") isEqual:@"中"]);
        assert(!VTInputLabel(@"im.rime.inputmethod.Squirrel") && !VTInputLabel(nil));
        puts("PASS: HID merge/conflict/restore and input-source classification");
    }
}
