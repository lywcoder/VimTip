#import <Cocoa/Cocoa.h>
#import <ServiceManagement/ServiceManagement.h>
#import <QuartzCore/QuartzCore.h>
#import "Engine.h"
#import "HID.h"
#import <sys/file.h>
#import <fcntl.h>
#import <unistd.h>

static NSUserDefaults *settings(void) { return NSUserDefaults.standardUserDefaults; }
static NSTextField *label(NSString *text,CGFloat size,NSFontWeight weight) {
    NSTextField *v=[NSTextField wrappingLabelWithString:text];
    v.font=[NSFont systemFontOfSize:size weight:weight]; v.selectable=NO;
    return v;
}
static NSStackView *stack(NSUserInterfaceLayoutOrientation direction,CGFloat spacing) {
    NSStackView *s=[NSStackView new]; s.orientation=direction; s.spacing=spacing;
    s.alignment=direction==NSUserInterfaceLayoutOrientationVertical ? NSLayoutAttributeLeading : NSLayoutAttributeCenterY;
    return s;
}
@interface VTApp : NSObject <NSApplicationDelegate>
@end
@implementation VTApp {
    VTEngine *_engine;
    NSStatusItem *_item;
    NSWindow *_window;
    NSStackView *_page;
    NSSegmentedControl *_tabs;
    NSTextField *_status,*_latest;
    NSSwitch *_login;
    NSMutableArray<NSPanel *> *_panels;
    NSTimer *_hudTimer;
    NSString *_last;
    BOOL _sleeping;
}
- (void)applicationDidFinishLaunching:(NSNotification *)n {
    if ([NSProcessInfo.processInfo.arguments containsObject:@"--ui-smoke"]) {
        _last=@"测试"; _engine=[VTEngine new]; _panels=[NSMutableArray array];
        [self open:nil];
        for (NSInteger i=0;i<3;i++) {
            _tabs.selectedSegment=i; [self render:nil]; [_window.contentView layoutSubtreeIfNeeded];
            NSRect bounds=[_page convertRect:_page.bounds toView:_window.contentView];
            if (_page.arrangedSubviews.count<3 || NSMinY(bounds)<-1 ||
                NSMaxY(bounds)>NSHeight(_window.contentView.bounds)+1) exit(2);
        }
        [self showHUD:@"中"];
        if (_panels.count!=NSScreen.screens.count) exit(3);
        puts("PASS: three settings pages and HUD creation in the AppKit session");
        exit(0);
    }
    [settings() registerDefaults:@{@"threshold":@260,@"duration":@650,@"escEnglish":@YES,@"capsEnglish":@YES,
        @"inputHUD":@YES,@"lockHUD":@YES}];
    _last=@"尚无按键测试结果"; _panels=[NSMutableArray array]; _engine=[VTEngine new];
    __weak VTApp *weak=self;
    _engine.feedback=^(NSString *message){ [weak feedback:message]; };
    _engine.hud=^(NSString *message){ [weak showHUD:message]; };
    _item=[NSStatusBar.systemStatusBar statusItemWithLength:NSSquareStatusItemLength];
    NSImage *icon=[NSApp.applicationIconImage copy]; icon.size=NSMakeSize(20,20);
    _item.button.image=icon; _item.button.toolTip=@"VimTip";
    NSMenu *menu=[NSMenu new];
    for (NSArray *spec in @[@[@"打开设置",@"open:"],@[@"暂停／恢复映射",@"pause:"],@[@"退出 VimTip",@"quit:"]]) {
        NSMenuItem *m=[menu addItemWithTitle:spec[0] action:NSSelectorFromString(spec[1]) keyEquivalent:@""];
        m.target=self;
    }
    _item.menu=menu;
    NSNotificationCenter *nc=NSWorkspace.sharedWorkspace.notificationCenter;
    for (NSString *name in @[NSWorkspaceWillSleepNotification,NSWorkspaceSessionDidResignActiveNotification])
        [nc addObserver:self selector:@selector(suspend:) name:name object:nil];
    for (NSString *name in @[NSWorkspaceDidWakeNotification,NSWorkspaceSessionDidBecomeActiveNotification])
        [nc addObserver:self selector:@selector(resume:) name:name object:nil];
    [self refresh];
    [NSTimer scheduledTimerWithTimeInterval:4 repeats:YES block:^(NSTimer *t){ [weak refresh]; }];
    if (![settings() boolForKey:@"opened"]) {
        [self open:nil]; [settings() setBool:YES forKey:@"opened"];
    }
}
- (BOOL)applicationShouldHandleReopen:(NSApplication *)app hasVisibleWindows:(BOOL)visible {
    [self open:nil]; return YES;
}
- (void)suspend:(id)n { _sleeping=YES; [_engine stop]; }
- (void)resume:(id)n { _sleeping=NO; [self refresh]; }
- (void)refresh {
    if (_sleeping) return;
    [_engine refresh]; _status.stringValue=_engine.status;
    _item.button.toolTip=[@"VimTip · " stringByAppendingString:_engine.status];
    if (_login) _login.state=SMAppService.mainAppService.status==SMAppServiceStatusEnabled;
}
- (void)applicationWillTerminate:(NSNotification *)n { [_engine stop]; }
- (void)quit:(id)sender { [NSApp terminate:nil]; }
- (void)pause:(id)sender {
    [settings() setBool:![settings() boolForKey:@"paused"] forKey:@"paused"];
    [self refresh]; if (_window) [self render:nil];
}
- (void)feedback:(NSString *)message { _last=[message copy]; _latest.stringValue=message; }
- (void)showHUD:(NSString *)text {
    [_hudTimer invalidate];
    for (NSPanel *p in _panels) [p orderOut:nil]; [_panels removeAllObjects];
    for (NSScreen *screen in NSScreen.screens) {
        NSRect frame=screen.frame;
        NSPanel *p=[[NSPanel alloc] initWithContentRect:NSMakeRect(NSMidX(frame)-52,NSMidY(frame)-42,104,84)
            styleMask:NSWindowStyleMaskBorderless|NSWindowStyleMaskNonactivatingPanel backing:NSBackingStoreBuffered defer:NO];
        p.opaque=NO; p.backgroundColor=NSColor.clearColor; p.ignoresMouseEvents=YES; p.hidesOnDeactivate=NO;
        p.level=NSStatusWindowLevel; p.collectionBehavior=NSWindowCollectionBehaviorCanJoinAllSpaces|NSWindowCollectionBehaviorFullScreenAuxiliary;
        NSView *bg=p.contentView; bg.wantsLayer=YES; bg.layer.cornerRadius=20;
        bg.layer.backgroundColor=[NSColor colorWithWhite:0.08 alpha:0.90].CGColor;
        NSTextField *v=label(text,38,NSFontWeightSemibold); v.textColor=NSColor.whiteColor;
        v.translatesAutoresizingMaskIntoConstraints=NO; [bg addSubview:v];
        [NSLayoutConstraint activateConstraints:@[[v.centerXAnchor constraintEqualToAnchor:bg.centerXAnchor],
            [v.centerYAnchor constraintEqualToAnchor:bg.centerYAnchor]]];
        [p orderFrontRegardless]; [_panels addObject:p];
    }
    _hudTimer=[NSTimer scheduledTimerWithTimeInterval:MAX(0.1,[settings() integerForKey:@"duration"]/1000.0)
        repeats:NO block:^(NSTimer *t){ for (NSPanel *p in self->_panels) [p orderOut:nil]; [self->_panels removeAllObjects]; }];
}
- (void)open:(id)sender {
    if (!_window) {
        _window=[[NSWindow alloc] initWithContentRect:NSMakeRect(0,0,590,465)
            styleMask:NSWindowStyleMaskTitled|NSWindowStyleMaskClosable|NSWindowStyleMaskMiniaturizable
            backing:NSBackingStoreBuffered defer:NO];
        _window.title=@"VimTip 设置"; _window.releasedWhenClosed=NO; [_window center];
        NSStackView *root=stack(NSUserInterfaceLayoutOrientationVertical,14); root.translatesAutoresizingMaskIntoConstraints=NO;
        NSView *cv=_window.contentView; [cv addSubview:root];
        [NSLayoutConstraint activateConstraints:@[[root.topAnchor constraintEqualToAnchor:cv.topAnchor constant:22],
            [root.leadingAnchor constraintEqualToAnchor:cv.leadingAnchor constant:26],
            [root.trailingAnchor constraintEqualToAnchor:cv.trailingAnchor constant:-26]]];
        [root addArrangedSubview:label(@"VimTip",24,NSFontWeightBold)];
        _status=label(_engine.status,13,NSFontWeightMedium); _status.textColor=NSColor.secondaryLabelColor;
        [root addArrangedSubview:_status];
        _tabs=[NSSegmentedControl segmentedControlWithLabels:@[@"键位与测试",@"屏幕提示",@"常规"]
            trackingMode:NSSegmentSwitchTrackingSelectOne target:self action:@selector(render:)];
        _tabs.segmentStyle=NSSegmentStyleRounded; _tabs.controlSize=NSControlSizeLarge; _tabs.selectedSegment=0;
        [_tabs setSegmentDistribution:NSSegmentDistributionFillEqually]; [root addArrangedSubview:_tabs];
        [_tabs.widthAnchor constraintEqualToAnchor:root.widthAnchor].active=YES;
        _page=stack(NSUserInterfaceLayoutOrientationVertical,12); [root addArrangedSubview:_page];
        [_page.widthAnchor constraintEqualToAnchor:root.widthAnchor].active=YES; [self render:nil];
    }
    [NSApp activateIgnoringOtherApps:YES]; [_window makeKeyAndOrderFront:nil];
}
- (void)row:(NSString *)title control:(NSView *)control {
    NSStackView *row=stack(NSUserInterfaceLayoutOrientationHorizontal,12);
    NSTextField *v=label(title,15,NSFontWeightRegular); [row addArrangedSubview:v];
    NSView *spacer=[NSView new]; [spacer setContentHuggingPriority:1 forOrientation:NSLayoutConstraintOrientationHorizontal];
    [row addArrangedSubview:spacer]; [row addArrangedSubview:control]; [_page addArrangedSubview:row];
    [row.widthAnchor constraintEqualToAnchor:_page.widthAnchor].active=YES;
}
- (NSSwitch *)toggle:(NSString *)title key:(NSString *)key {
    NSSwitch *sw=[NSSwitch new]; sw.controlSize=NSControlSizeLarge; sw.target=self;
    sw.identifier=key; sw.action=@selector(change:); sw.state=[settings() boolForKey:key];
    [sw setAccessibilityLabel:title]; [self row:title control:sw]; return sw;
}
- (void)number:(NSString *)title key:(NSString *)key min:(NSInteger)lo max:(NSInteger)hi {
    NSTextField *v=[NSTextField new]; v.identifier=key; v.alignment=NSTextAlignmentRight;
    NSNumberFormatter *fmt=[NSNumberFormatter new]; fmt.allowsFloats=NO; fmt.minimum=@(lo); fmt.maximum=@(hi); v.formatter=fmt;
    v.integerValue=[settings() integerForKey:key]; v.target=self; v.action=@selector(change:);
    [(NSTextFieldCell *)v.cell setSendsActionOnEndEditing:YES]; [v.widthAnchor constraintEqualToConstant:82].active=YES;
    [v setAccessibilityLabel:title]; [self row:title control:v];
}
- (void)change:(NSControl *)c {
    if ([c isKindOfClass:NSSwitch.class]) [settings() setBool:((NSSwitch *)c).state==NSControlStateValueOn forKey:c.identifier];
    else {
        BOOL threshold=[c.identifier isEqual:@"threshold"]; NSInteger lo=threshold?50:100,hi=threshold?1000:5000;
        c.integerValue=MAX(lo,MIN(hi,c.integerValue)); [settings() setInteger:c.integerValue forKey:c.identifier];
    }
}
- (void)render:(id)sender {
    for (NSView *v in [_page.arrangedSubviews copy]) { [_page removeArrangedSubview:v]; [v removeFromSuperview]; }
    _latest=nil; _login=nil;
    if (_tabs.selectedSegment==0) {
        [_page addArrangedSubview:label(@"轻点 CapsLock 发 Esc，按住作左 Ctrl。Shift 先按可切换大小写。",14,NSFontWeightMedium)];
        [self toggle:@"轻点 CapsLock 后切到英文" key:@"capsEnglish"]; [self toggle:@"按 Esc 后切到英文" key:@"escEnglish"];
        [self number:@"短按阈值（50–1000 毫秒）" key:@"threshold" min:50 max:1000];
        NSTextField *test=[NSTextField new]; test.placeholderString=@"在此试打，或回到 Vim 测试"; [_page addArrangedSubview:test];
        [test.widthAnchor constraintEqualToAnchor:_page.widthAnchor].active=YES;
        _latest=label(_last,13,NSFontWeightRegular); [_page addArrangedSubview:_latest];
    } else if (_tabs.selectedSegment==1) {
        [self toggle:@"单按 Shift 后显示输入源（中／英）" key:@"inputHUD"];
        [self toggle:@"切换系统大小写后显示 A／a" key:@"lockHUD"];
        [self number:@"提示时长（100–5000 毫秒）" key:@"duration" min:100 max:5000];
        NSStackView *buttons=stack(NSUserInterfaceLayoutOrientationHorizontal,8);
        for (NSString *s in @[@"中",@"英",@"A",@"a"]) {
            NSButton *b=[NSButton buttonWithTitle:[@"预览 " stringByAppendingString:s] target:self action:@selector(preview:)];
            b.identifier=s; [buttons addArrangedSubview:b];
        }
        [_page addArrangedSubview:buttons];
    } else {
        _login=[self toggle:@"登录 macOS 时启动" key:@"login"]; _login.action=@selector(login:);
        _login.state=SMAppService.mainAppService.status==SMAppServiceStatusEnabled;
        [_page addArrangedSubview:[NSButton buttonWithTitle:[settings() boolForKey:@"paused"]?@"恢复映射":@"暂停映射"
            target:self action:@selector(pause:)]];
        [_page addArrangedSubview:label(@"首次启用需允许「辅助功能」和「输入监控」。授权后可重新打开 VimTip。",13,NSFontWeightRegular)];
        NSStackView *buttons=stack(NSUserInterfaceLayoutOrientationHorizontal,8);
        for (NSString *name in @[@"辅助功能",@"输入监控"]) [buttons addArrangedSubview:
            [NSButton buttonWithTitle:name target:self action:@selector(permission:)]];
        [_page addArrangedSubview:buttons];
        [_page addArrangedSubview:[NSButton buttonWithTitle:@"恢复默认按键与提示设置" target:self action:@selector(defaults:)]];
    }
}
- (void)preview:(NSButton *)b { [self showHUD:b.identifier]; }
- (void)defaults:(id)sender {
    for (NSString *key in @[@"threshold",@"duration",@"capsEnglish",@"escEnglish",@"inputHUD",@"lockHUD"])
        [settings() removeObjectForKey:key];
    [self render:nil];
}
- (void)permission:(NSButton *)b {
    BOOL ax=[b.title isEqual:@"辅助功能"];
    if (ax) AXIsProcessTrustedWithOptions((__bridge CFDictionaryRef)@{(__bridge NSString *)kAXTrustedCheckOptionPrompt:@YES});
    else CGRequestListenEventAccess();
    NSString *pane=ax?@"Privacy_Accessibility":@"Privacy_ListenEvent";
    [NSWorkspace.sharedWorkspace openURL:[NSURL URLWithString:[@"x-apple.systempreferences:com.apple.preference.security?" stringByAppendingString:pane]]];
}
- (void)login:(NSSwitch *)s {
    NSError *error=nil; SMAppService *service=SMAppService.mainAppService;
    if (s.state==NSControlStateValueOn) [service registerAndReturnError:&error]; else [service unregisterAndReturnError:&error];
    if (error) [[NSAlert alertWithError:error] runModal];
    if (service.status==SMAppServiceStatusRequiresApproval) [SMAppService openSystemSettingsLoginItems];
    s.state=service.status==SMAppServiceStatusEnabled;
}
@end

// One owner per session. The child sees EOF even if the menu-bar process crashes.
static int lockSession(void) {
    NSURL *base=[NSFileManager.defaultManager URLsForDirectory:NSApplicationSupportDirectory inDomains:NSUserDomainMask].firstObject;
    NSURL *dir=[base URLByAppendingPathComponent:@"VimTip" isDirectory:YES];
    if (![NSFileManager.defaultManager createDirectoryAtURL:dir withIntermediateDirectories:YES attributes:nil error:nil]) return -1;
    int fd=open([[dir URLByAppendingPathComponent:@"engine.lock"] fileSystemRepresentation],O_CREAT|O_RDWR|O_CLOEXEC,0600);
    if (fd>=0 && flock(fd,LOCK_EX|LOCK_NB)!=0) { close(fd); return -1; }
    return fd;
}
int main(int argc,const char **argv) {
    @autoreleasepool {
        if (argc==2 && strcmp(argv[1],"--restore-on-exit")==0) {
            char c;
            while (read(STDIN_FILENO,&c,1)>0) {}
            if (lockSession()>=0) { [NSUserDefaults.standardUserDefaults synchronize]; [[VTHardware new] restore]; }
            return 0;
        }
        BOOL test=argc==2 && strcmp(argv[1],"--ui-smoke")==0;
        __attribute__((objc_precise_lifetime)) NSPipe *pipe=nil;
        if (!test) {
            if (lockSession()<0) return 1;
            pipe=[NSPipe pipe];
            NSTask *child=[NSTask new]; child.executableURL=NSBundle.mainBundle.executableURL;
            child.arguments=@[@"--restore-on-exit"]; child.standardInput=pipe;
            if (![child launchAndReturnError:nil]) return 1;
        }
        NSApplication *app=NSApplication.sharedApplication;
        [app setActivationPolicy:NSApplicationActivationPolicyAccessory];
        __attribute__((objc_precise_lifetime)) VTApp *delegate=[VTApp new]; app.delegate=delegate; [app run]; (void)delegate;
    }
    return 0;
}
