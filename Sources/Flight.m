#import <Cocoa/Cocoa.h>
#import <AVFoundation/AVFoundation.h>
#import "cover.h"
#import "Load.h"
@interface Flight : NSObject <NSApplicationDelegate>
@property(strong) NSWindow *wall;
@property(strong) AVQueuePlayer *player;
@property(strong) AVPlayerLooper *loop;
@property(strong) NSStatusItem *button;
@property(strong) AVPlayerLayer *video;
@property BOOL lastSample, paused, sleeping, locked, inactive, covered, hot, busy, focus;
@property NSInteger high, low;
@property double resumeAfter, coolAfter;
@property(strong) NSMenuItem *status;
@end
@implementation Flight
- (void)layout:(NSNotification *)note {
  NSScreen *s = NSScreen.screens.firstObject;
  if (!s)
    return;
  [self.wall setFrame:s.frame display:YES];
  self.video.frame = self.wall.contentView.bounds;
  self.video.contentsScale = s.backingScaleFactor;
  self.video.minificationFilter = kCAFilterTrilinear;
}
- (void)apply {
  NSString *why = nil;
  if (self.paused)
    why = @"Paused manually";
  else if (self.sleeping || self.locked || self.inactive)
    why = @"Display inactive";
  else if (self.hot)
    why = @"Cooling down";
  else if (self.busy)
    why = @"Giving other apps priority";
  else if (self.covered || !(self.wall.occlusionState & NSWindowOcclusionStateVisible))
    why = @"Desktop covered";
  else if (self.focus && ![NSWorkspace.sharedWorkspace.frontmostApplication.bundleIdentifier
                             isEqualToString:@"com.apple.finder"])
    why = @"Working in another app";
  if (why) {
    if (self.player.rate != 0)
      [self.player pause];
  } else if (self.player.rate == 0)
    [self.player play];
  NSString *status = why ?: @"Playing";
  if (![self.status.title isEqualToString:status]) {
    self.status.title = status;
    self.button.button.toolTip = [@"Matrix Liftoff — " stringByAppendingString:status];
  }
}
- (void)toggle:(NSMenuItem *)sender {
  self.paused = !self.paused;
  sender.title = self.paused ? @"Resume Flight" : @"Pause Flight";
  [self apply];
}
- (void)focusMode:(NSMenuItem *)sender {
  self.focus = !self.focus;
  sender.state = self.focus;
  [NSUserDefaults.standardUserDefaults setBool:self.focus forKey:@"FinderOnly"];
  [self apply];
}
- (void)pressure:(int)cpu gpu:(int)gpu thermal:(NSInteger)thermal time:(double)now {
  if (thermal >= NSProcessInfoThermalStateFair) {
    self.hot = YES;
    self.coolAfter = now + 30;
  } else if (now >= self.coolAfter)
    self.hot = NO;
  if (cpu >= 80 || gpu >= 85) {
    self.high = MIN(3, self.high + 1);
    self.low = 0;
    if (self.high >= 2) {
      self.busy = YES;
      self.resumeAfter = now + 20;
    }
  } else {
    self.high = 0;
    if (cpu < 65 && gpu < 65)
      self.low = MIN(3, self.low + 1);
    else
      self.low = 0;
    if (self.low >= 3 && now >= self.resumeAfter)
      self.busy = NO;
  }
}
- (void)tick:(id)sender {
  if (self.paused || self.sleeping || self.locked || self.inactive ||
      !(self.wall.occlusionState & NSWindowOcclusionStateVisible)) {
    [self apply];
    return;
  }
  self.covered = coverage() >= (self.covered ? .86 : .92);
  if (!self.covered && (sender || !self.lastSample)) {
    self.lastSample = YES;
    [self pressure:cpuLoad()
               gpu:gpuLoad()
           thermal:NSProcessInfo.processInfo.thermalState
              time:CACurrentMediaTime()];
  }
  [self apply];
}
- (void)event:(NSNotification *)note {
  NSString *n = note.name;
  if ([n isEqual:NSWorkspaceScreensDidSleepNotification])
    self.sleeping = YES;
  if ([n isEqual:NSWorkspaceScreensDidWakeNotification])
    self.sleeping = NO;
  if ([n isEqual:NSWorkspaceSessionDidResignActiveNotification])
    self.inactive = YES;
  if ([n isEqual:NSWorkspaceSessionDidBecomeActiveNotification])
    self.inactive = NO;
  if ([n isEqual:@"com.apple.screenIsLocked"])
    self.locked = YES;
  if ([n isEqual:@"com.apple.screenIsUnlocked"])
    self.locked = NO;
  if ([n isEqual:NSProcessInfoThermalStateDidChangeNotification] &&
      NSProcessInfo.processInfo.thermalState >= NSProcessInfoThermalStateFair) {
    self.hot = YES;
    self.coolAfter = CACurrentMediaTime() + 30;
  }
  if ([n isEqual:NSWorkspaceDidActivateApplicationNotification]) {
    [NSObject cancelPreviousPerformRequestsWithTarget:self selector:@selector(tick:) object:nil];
    [self performSelector:@selector(tick:) withObject:nil afterDelay:.35];
  } else
    [self tick:nil];
}
- (void)applicationDidFinishLaunching:(NSNotification *)note {
  NSURL *url = [NSBundle.mainBundle URLForResource:@"Flight" withExtension:@"mp4"];
  if (!url) {
    [NSApp terminate:nil];
    return;
  }
  self.button = [NSStatusBar.systemStatusBar statusItemWithLength:NSSquareStatusItemLength];
  self.button.button.image = [NSImage imageWithSystemSymbolName:@"airplane"
                                       accessibilityDescription:@"Matrix Liftoff"];
  self.button.button.toolTip = @"Matrix Liftoff";
  NSMenu *menu = [NSMenu new];
  self.status = [menu addItemWithTitle:@"Starting" action:nil keyEquivalent:@""];
  [menu addItem:NSMenuItem.separatorItem];
  [NSUserDefaults.standardUserDefaults registerDefaults:@{@"FinderOnly" : @YES}];
  self.focus = [NSUserDefaults.standardUserDefaults boolForKey:@"FinderOnly"];
  NSMenuItem *mode = [menu addItemWithTitle:@"Pause While Using Other Apps"
                                     action:@selector(focusMode:)
                              keyEquivalent:@""];
  mode.target = self;
  mode.state = self.focus;
  [menu addItemWithTitle:@"Pause Flight" action:@selector(toggle:) keyEquivalent:@""].target = self;
  [menu addItemWithTitle:@"Quit Matrix Liftoff" action:@selector(terminate:) keyEquivalent:@"q"];
  self.button.menu = menu;
  self.player = [AVQueuePlayer queuePlayerWithItems:@[]];
  self.player.muted = YES;
  self.loop = [AVPlayerLooper playerLooperWithPlayer:self.player
                                        templateItem:[AVPlayerItem playerItemWithURL:url]];
  self.wall = [[NSWindow alloc] initWithContentRect:NSScreen.screens.firstObject.frame
                                          styleMask:NSWindowStyleMaskBorderless
                                            backing:NSBackingStoreBuffered
                                              defer:NO];
  self.wall.level = CGWindowLevelForKey(kCGDesktopWindowLevelKey) + 1;
  self.wall.collectionBehavior = NSWindowCollectionBehaviorCanJoinAllSpaces |
                                 NSWindowCollectionBehaviorStationary |
                                 NSWindowCollectionBehaviorIgnoresCycle;
  self.wall.ignoresMouseEvents = YES;
  self.wall.hasShadow = NO;
  self.wall.backgroundColor = NSColor.blackColor;
  self.wall.contentView.wantsLayer = YES;
  self.video = [AVPlayerLayer playerLayerWithPlayer:self.player];
  self.video.opaque = YES;
  self.video.videoGravity = AVLayerVideoGravityResizeAspectFill;
  [self.wall.contentView.layer addSublayer:self.video];
  [self layout:nil];
  self.video.autoresizingMask = kCALayerWidthSizable | kCALayerHeightSizable;
  [NSNotificationCenter.defaultCenter addObserver:self
                                         selector:@selector(layout:)
                                             name:NSApplicationDidChangeScreenParametersNotification
                                           object:nil];
  [self.wall orderFrontRegardless];
  NSNotificationCenter *nc = NSNotificationCenter.defaultCenter;
  [nc addObserver:self
         selector:@selector(event:)
             name:NSWindowDidChangeOcclusionStateNotification
           object:self.wall];
  [nc addObserver:self
         selector:@selector(event:)
             name:NSProcessInfoThermalStateDidChangeNotification
           object:nil];
  for (NSString *n in @[
         NSWorkspaceScreensDidSleepNotification, NSWorkspaceScreensDidWakeNotification,
         NSWorkspaceSessionDidResignActiveNotification,
         NSWorkspaceSessionDidBecomeActiveNotification,
         NSWorkspaceDidActivateApplicationNotification
       ])
    [NSWorkspace.sharedWorkspace.notificationCenter addObserver:self
                                                       selector:@selector(event:)
                                                           name:n
                                                         object:nil];
  for (NSString *n in @[ @"com.apple.screenIsLocked", @"com.apple.screenIsUnlocked" ])
    [NSDistributedNotificationCenter.defaultCenter
               addObserver:self
                  selector:@selector(event:)
                      name:n
                    object:nil
        suspensionBehavior:NSNotificationSuspensionBehaviorDeliverImmediately];
  cpuLoad();
  [self tick:nil];
  NSTimer *poll = [NSTimer scheduledTimerWithTimeInterval:3
                                                   target:self
                                                 selector:@selector(tick:)
                                                 userInfo:nil
                                                  repeats:YES];
  poll.tolerance = .6;
}
@end
int main() {
  @autoreleasepool {
    NSApplication *app = NSApplication.sharedApplication;
    Flight *delegate = [Flight new];
    app.delegate = delegate;
    [app run];
    return 0;
  }
}
