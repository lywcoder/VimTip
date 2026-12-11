#import "Engine.h"
#import "HID.h"
#import "KeyState.h"
#import <Carbon/Carbon.h>
#import <IOKit/hidsystem/IOLLEvent.h>

static const int64_t tag=0x56494d544950;
static NSUserDefaults *prefs(void) { return NSUserDefaults.standardUserDefaults; }
static BOOL physical(CGKeyCode code) { return CGEventSourceKeyState(kCGEventSourceStateHIDSystemState, code); }
static void emit(CGEventTapProxy proxy, CGKeyCode code, bool down, CGEventFlags flags) {
    CGEventRef e=CGEventCreateKeyboardEvent(NULL,code,down);
    if (!e) return;
    if (code==kVK_Control) CGEventSetType(e,kCGEventFlagsChanged);
    CGEventSetFlags(e,flags);
    CGEventSetIntegerValueField(e,kCGEventSourceUserData,tag);
    if (proxy) CGEventTapPostEvent(proxy,e); else CGEventPost(kCGSessionEventTap,e);
    CFRelease(e);
}
static CGEventFlags realControl(CGEventFlags flags) {
    flags &= ~(kCGEventFlagMaskControl | NX_DEVICELCTLKEYMASK | NX_DEVICERCTLKEYMASK);
    if (physical(kVK_Control)) flags |= kCGEventFlagMaskControl | NX_DEVICELCTLKEYMASK;
    if (physical(kVK_RightControl)) flags |= kCGEventFlagMaskControl | NX_DEVICERCTLKEYMASK;
    return flags;
}
@interface VTEngine ()
- (CGEventRef)handle:(CGEventType)type event:(CGEventRef)e proxy:(CGEventTapProxy)proxy;
@end
static CGEventRef callback(CGEventTapProxy proxy,CGEventType type,CGEventRef e,void *context) {
    return [(__bridge VTEngine *)context handle:type event:e proxy:proxy];
}
@implementation VTEngine {
    VTKeys _keys;
    VTHardware *_hardware;
    NSMutableIndexSet *_held;
    CFMachPortRef _tap;
    CFRunLoopSourceRef _source;
    NSString *_status;
}
@synthesize status=_status;
- (instancetype)init {
    if ((self=[super init])) {
        _hardware=[VTHardware new]; _held=[NSMutableIndexSet indexSet];
        _status=@"等待启动";
    }
    return self;
}
- (BOOL)hasMappedKeyboard { return _hardware.count>0; }
- (void)send:(CGKeyCode)key down:(BOOL)down flags:(CGEventFlags)flags proxy:(CGEventTapProxy)proxy {
    emit(proxy,key,down,flags);
}
- (void)reset {
    if ((vtReset(&_keys)&VTCtrlUp) && !physical(kVK_Control)) {
        [self send:kVK_Control down:NO flags:realControl(CGEventSourceFlagsState(kCGEventSourceStateHIDSystemState)) proxy:NULL];
    }
    [_held removeAllIndexes];
}
- (void)stop {
    [self reset];
    [_hardware restore];
    if (_tap) {
        CGEventTapEnable(_tap,false);
        CFRunLoopSourceInvalidate(_source); CFRelease(_source); _source=NULL;
        CFMachPortInvalidate(_tap); CFRelease(_tap); _tap=NULL;
    }
}
- (void)refresh {
    BOOL ready=AXIsProcessTrusted() && CGPreflightListenEventAccess();
    if ([prefs() boolForKey:@"paused"] || !ready) {
        if (_tap || _hardware.count) [self stop];
        else [_hardware restore];
        _status=[prefs() boolForKey:@"paused"] ? @"已暂停映射" : @"等待辅助功能与输入监控授权";
        return;
    }
    if (!_tap) {
        CGEventMask mask=0;
        CGEventType types[]={kCGEventKeyDown,kCGEventKeyUp,kCGEventFlagsChanged,kCGEventLeftMouseDown,
            kCGEventRightMouseDown,kCGEventOtherMouseDown,kCGEventLeftMouseUp,kCGEventRightMouseUp,
            kCGEventOtherMouseUp,kCGEventLeftMouseDragged,kCGEventRightMouseDragged,kCGEventOtherMouseDragged,
            kCGEventMouseMoved,kCGEventScrollWheel};
        for (size_t i=0;i<sizeof(types)/sizeof(*types);++i) mask|=CGEventMaskBit(types[i]);
        _tap=CGEventTapCreate(kCGSessionEventTap,kCGHeadInsertEventTap,kCGEventTapOptionDefault,mask,callback,(__bridge void *)self);
        if (!_tap) { [_hardware restore]; _status=@"无法接管按键，请检查权限后重新打开 VimTip"; return; }
        _source=CFMachPortCreateRunLoopSource(NULL,_tap,0);
        CFRunLoopAddSource(CFRunLoopGetMain(),_source,kCFRunLoopCommonModes); CGEventTapEnable(_tap,true);
    }
    NSUInteger previous=_hardware.count;
    [_hardware refresh];
    if (previous>_hardware.count) [self reset];
    _status=[NSString stringWithFormat:@"已接入 %lu 个键盘%@",(unsigned long)_hardware.count,
        _hardware.conflicts ? @" · 部分键盘有映射冲突或缺少权限" : @""];
}
- (void)report:(NSString *)message {
    if (!self.feedback) return;
    NSString *app=NSWorkspace.sharedWorkspace.frontmostApplication.localizedName;
    self.feedback(app.length ? [NSString stringWithFormat:@"%@ · %@",message,app] : message);
}
- (void)english:(BOOL)enabled label:(NSString *)label {
    if (!enabled) { [self report:label]; return; }
    BOOL ok=VTSelectEnglish();
    [self report:[label stringByAppendingString:ok ? @" · 英文输入源" : @" · 未确认英文输入源"]];
}
- (CGEventRef)handle:(CGEventType)t event:(CGEventRef)e proxy:(CGEventTapProxy)proxy {
    if (t==kCGEventTapDisabledByTimeout || t==kCGEventTapDisabledByUserInput) {
        [self reset]; if (_tap) CGEventTapEnable(_tap,true); return e;
    }
    if (!e || CGEventGetIntegerValueField(e,kCGEventSourceUserData)==tag) return e;
    CGKeyCode code=(CGKeyCode)CGEventGetIntegerValueField(e,kCGKeyboardEventKeycode);
    CGEventFlags flags=CGEventGetFlags(e);
    bool down=t==kCGEventKeyDown, up=t==kCGEventKeyUp;
    bool special=(down || up) && code==kVK_F20 && [self hasMappedKeyboard];
    bool other=(flags & (kCGEventFlagMaskAlternate|kCGEventFlagMaskCommand|kCGEventFlagMaskControl))!=0 || _held.count;
    int action=0;
    uint64_t stamp=CGEventGetTimestamp(e);
    if (special) {
        if (down && !_keys.capsDown) {
            _keys.shifts=((flags&NX_DEVICELSHIFTKEYMASK)?1U:0U)|((flags&NX_DEVICERSHIFTKEYMASK)?2U:0U);
            if (!_keys.shifts && (flags&kCGEventFlagMaskShift)) _keys.shifts=physical(kVK_RightShift)?2U:1U;
        }
        action=vtCaps(&_keys,down,stamp,(unsigned)[prefs() integerForKey:@"threshold"],other);
    } else if (t==kCGEventFlagsChanged && (code==kVK_Shift || code==kVK_RightShift)) {
        bool left=code==kVK_Shift;
        bool pressed=(flags & (left ? NX_DEVICELSHIFTKEYMASK : NX_DEVICERSHIFTKEYMASK))!=0;
        action=vtShift(&_keys,left?1:2,pressed,other);
    } else {
        if (down) [_held addIndex:code];
        if (up) [_held removeIndex:code];
        if (down || up || t==kCGEventFlagsChanged || t==kCGEventLeftMouseDown ||
            t==kCGEventRightMouseDown || t==kCGEventOtherMouseDown || t==kCGEventLeftMouseUp ||
            t==kCGEventRightMouseUp || t==kCGEventOtherMouseUp || t==kCGEventScrollWheel) vtChord(&_keys);
        if (down && code==kVK_Escape && !CGEventGetIntegerValueField(e,kCGKeyboardEventAutorepeat)) {
            dispatch_async(dispatch_get_main_queue(),^{ [self english:[prefs() boolForKey:@"escEnglish"] label:@"Esc"]; });
        }
    }
    CGEventFlags base=(action & (VTCtrlDown|VTCtrlUp|VTEscape)) ? realControl(flags) : flags;
    if ((action&VTCtrlDown) && !physical(kVK_Control))
        [self send:kVK_Control down:YES flags:(base|kCGEventFlagMaskControl|NX_DEVICELCTLKEYMASK) proxy:proxy];
    if ((action&VTCtrlUp) && !physical(kVK_Control)) [self send:kVK_Control down:NO flags:base proxy:proxy];
    if (action&VTEscape) {
        [self send:kVK_Escape down:YES flags:base proxy:proxy]; [self send:kVK_Escape down:NO flags:base proxy:proxy];
        NSString *label=[NSString stringWithFormat:@"CapsLock → Esc · %.0f ms",(stamp-_keys.started)/1e6];
        dispatch_async(dispatch_get_main_queue(),^{ [self english:[prefs() boolForKey:@"capsEnglish"] label:label]; });
    } else if (action&VTCtrlUp) [self report:@"CapsLock → 左 Ctrl"];
    if (action&VTLock) dispatch_async(dispatch_get_main_queue(),^{
        BOOL value=NO;
        if (!VTFlipCaps(&value)) { [self report:@"系统未确认大小写状态"]; return; }
        NSString *symbol=value?@"A":@"a"; [self report:[@"系统大小写 · " stringByAppendingString:symbol]];
        if ([prefs() boolForKey:@"lockHUD"] && self.hud) self.hud(symbol);
    });
    if (action&VTInput) dispatch_after(dispatch_time(DISPATCH_TIME_NOW,120*NSEC_PER_MSEC),dispatch_get_main_queue(),^{
        NSString *symbol=VTCurrentInput(); [self report:symbol ? [@"输入源 · " stringByAppendingString:symbol] : @"输入源状态未知"];
        if (symbol && [prefs() boolForKey:@"inputHUD"] && self.hud) self.hud(symbol);
    });
    if (special) return NULL;
    if (_keys.mode==VTControl) {
        CGEventSetFlags(e,flags|kCGEventFlagMaskControl|NX_DEVICELCTLKEYMASK);
        if (t==kCGEventFlagsChanged && code==kVK_Control) return NULL;
    }
    return e;
}
@end
