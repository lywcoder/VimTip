#import <Carbon/Carbon.h>
#import <Foundation/Foundation.h>
static NSString *sourceID(TISInputSourceRef source) {
    return source ? (__bridge NSString *)TISGetInputSourceProperty(source,kTISPropertyInputSourceID) : nil;
}
NSString *VTInputLabel(NSString *sid) {
    if ([sid hasPrefix:@"com.apple.inputmethod.SCIM"] || [sid hasPrefix:@"com.apple.inputmethod.TCIM"])
        return @"中";
    if ([@[@"com.apple.keylayout.ABC",@"com.apple.keylayout.US",@"com.apple.keylayout.British",
        @"com.apple.keylayout.Australian",@"com.apple.keylayout.Canadian",@"com.apple.keylayout.Dvorak",
        @"com.apple.keylayout.Colemak",@"com.apple.keylayout.USExtended"] containsObject:sid ?: @""])
        return @"英";
    return nil;
}
NSString *VTCurrentInput(void) {
    TISInputSourceRef s=TISCopyCurrentKeyboardInputSource();
    NSString *label=VTInputLabel(sourceID(s));
    if (s) CFRelease(s);
    return label;
}
BOOL VTSelectEnglish(void) {
    if ([VTCurrentInput() isEqual:@"英"]) return YES;
    NSDictionary *filter=@{(__bridge NSString *)kTISPropertyInputSourceIsEnabled:@YES,
                           (__bridge NSString *)kTISPropertyInputSourceIsSelectCapable:@YES};
    NSArray *sources=CFBridgingRelease(TISCreateInputSourceList((__bridge CFDictionaryRef)filter,false));
    for (NSString *preferred in @[@"com.apple.keylayout.ABC",@"com.apple.keylayout.US",@"*"]) {
        for (id obj in sources) {
            TISInputSourceRef s=(__bridge TISInputSourceRef)obj;
            NSString *sid=sourceID(s);
            if ([VTInputLabel(sid) isEqual:@"英"] && ([preferred isEqual:@"*"] || [preferred isEqual:sid]) &&
                TISSelectInputSource(s)==noErr) return [VTCurrentInput() isEqual:@"英"];
        }
    }
    return NO;
}
