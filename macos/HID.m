#import "HID.h"
#import <IOKit/IOKitLib.h>
#import <IOKit/hidsystem/IOHIDEventSystemClient.h>
#import <IOKit/hidsystem/IOHIDServiceClient.h>
#import <IOKit/hidsystem/IOHIDLib.h>
#import <IOKit/hidsystem/IOHIDParameter.h>
#import <IOKit/hidsystem/IOHIDShared.h>

static NSString *const src=@"HIDKeyboardModifierMappingSrc", *const dst=@"HIDKeyboardModifierMappingDst";
static NSNumber *caps(void) { return @(0x700000039ULL); }
static NSNumber *f20(void) { return @(0x70000006fULL); }
static NSDictionary *rule(void) { return @{src:caps(),dst:f20()}; }
NSArray *VTMergedMapping(NSArray *original) {
    for (NSDictionary *r in original) {
        if (![r isKindOfClass:NSDictionary.class] || [r[src] isEqual:caps()] ||
            [r[dst] isEqual:f20()] || [r[src] isEqual:f20()]) return nil;
    }
    return [original arrayByAddingObject:rule()];
}
NSArray *VTRemovedMapping(NSArray *current) {
    NSMutableArray *r=[current mutableCopy];
    [r removeObject:rule()];
    return r;
}
static NSArray *mapping(IOHIDServiceClientRef service) {
    id value=CFBridgingRelease(IOHIDServiceClientCopyProperty(service,CFSTR("UserKeyMapping")));
    return value==nil ? @[] : ([value isKindOfClass:NSArray.class] ? value : nil);
}
static BOOL writeMap(IOHIDServiceClientRef s, NSArray *map) {
    return IOHIDServiceClientSetProperty(s,CFSTR("UserKeyMapping"),(__bridge CFArrayRef)map) &&
        [mapping(s) isEqual:map];
}
@implementation VTHardware {
    IOHIDEventSystemClientRef _client;
    NSMutableSet<NSNumber *> *_owned;
    NSUInteger _count, _conflicts;
}
@synthesize count=_count, conflicts=_conflicts;
- (instancetype)init {
    if ((self=[super init])) {
        _client=IOHIDEventSystemClientCreateSimpleClient(kCFAllocatorDefault);
        _owned=[NSMutableSet setWithArray:[[NSUserDefaults standardUserDefaults] arrayForKey:@"ownedRegistryIDs"] ?: @[]];
    }
    return self;
}
- (void)sync:(BOOL)active {
    NSArray *services=_client ? CFBridgingRelease(IOHIDEventSystemClientCopyServices(_client)) : nil;
    if (!services) { _count=0; return; }
    NSMutableSet *seen=[NSMutableSet set];
    NSSet *before=[_owned copy];
    _count=0; _conflicts=0;
    for (id obj in services) {
        IOHIDServiceClientRef s=(__bridge IOHIDServiceClientRef)obj;
        if (!IOHIDServiceClientConformsTo(s,1,6)) continue;
        NSNumber *uid=(__bridge NSNumber *)IOHIDServiceClientGetRegistryID(s);
        if (!uid) continue;
        [seen addObject:uid];
        NSArray *old=mapping(s);
        if (!old) { ++_conflicts; continue; }
        if ([_owned containsObject:uid] && [old containsObject:rule()]) {
            if (active) ++_count;
            else if (writeMap(s,VTRemovedMapping(old))) [_owned removeObject:uid];
            continue;
        }
        [_owned removeObject:uid];
        if (!active) continue;
        NSArray *next=VTMergedMapping(old);
        if (next && writeMap(s,next)) { [_owned addObject:uid]; ++_count; }
        else ++_conflicts;
    }
    [_owned intersectSet:seen];
    if (![before isEqual:_owned]) {
        [NSUserDefaults.standardUserDefaults setObject:_owned.allObjects forKey:@"ownedRegistryIDs"];
        [NSUserDefaults.standardUserDefaults synchronize];
    }
}
- (void)refresh { [self sync:YES]; }
- (void)restore { [self sync:NO]; }
- (void)dealloc { if (_client) CFRelease(_client); }
@end

BOOL VTFlipCaps(BOOL *newState) {
    io_service_t service=IOServiceGetMatchingService(kIOMainPortDefault,IOServiceMatching("IOHIDSystem"));
    if (!service) return NO;
    io_connect_t c=IO_OBJECT_NULL;
    kern_return_t result=IOServiceOpen(service,mach_task_self(),kIOHIDParamConnectType,&c);
    IOObjectRelease(service);
    if (result!=KERN_SUCCESS) return NO;
    bool old=false, readback=false;
    BOOL ok=IOHIDGetModifierLockState(c,kIOHIDCapsLockState,&old)==KERN_SUCCESS &&
        IOHIDSetModifierLockState(c,kIOHIDCapsLockState,!old)==KERN_SUCCESS &&
        IOHIDGetModifierLockState(c,kIOHIDCapsLockState,&readback)==KERN_SUCCESS && readback!=old;
    IOServiceClose(c);
    if (ok) *newState=readback;
    return ok;
}
