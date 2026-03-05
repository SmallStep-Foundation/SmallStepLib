//
//  SSMainMenu.m
//  SmallStep
//
//  Generic desktop application menu implementation (GNUStep/macOS).
//

#import "SSMainMenu.h"

#if !TARGET_OS_IPHONE

#import "SSPlatform.h"
#import "SSAboutPanel.h"

@implementation SSMainMenuItem
#if defined(GNUSTEP) && !__has_feature(objc_arc)
@synthesize title = _title;
@synthesize action = _action;
@synthesize keyEquivalent = _keyEquivalent;
@synthesize keyEquivalentModifierMask = _keyEquivalentModifierMask;
@synthesize target = _target;
#else
@synthesize title;
@synthesize action;
@synthesize keyEquivalent;
@synthesize keyEquivalentModifierMask;
@synthesize target;
#endif

+ (instancetype)itemWithTitle:(NSString *)title action:(SEL)action keyEquivalent:(NSString *)keyEquiv modifierMask:(NSUInteger)mask target:(id)target {
    SSMainMenuItem *item = [[self alloc] init];
    item.title = title;
    item.action = action;
    item.keyEquivalent = keyEquiv ?: @"";
    item.keyEquivalentModifierMask = mask;
    item.target = target;
    return [item autorelease];
}

@end

@implementation SSMainMenu
#if defined(GNUSTEP) && !__has_feature(objc_arc)
@synthesize appName = _appName;
@synthesize aboutAppName = _aboutAppName;
@synthesize aboutVersion = _aboutVersion;
@synthesize aboutTarget = _aboutTarget;
#else
@synthesize appName;
#endif

- (void)buildMenuWithItems:(NSArray *)items
                 quitTitle:(NSString *)quitTitle
         quitKeyEquivalent:(NSString *)quitKeyEquivalent {
    NSString *appName = [self appName].length ? [self appName] : @"App";
    NSMenu *mainMenu = [[NSMenu alloc] init];
    NSMenuItem *appItem = [[NSMenuItem alloc] init];
    [appItem setTitle:appName];
    NSMenu *appMenu = [[NSMenu alloc] initWithTitle:appName];

    for (SSMainMenuItem *desc in items) {
        NSMenuItem *mi = [[NSMenuItem alloc] initWithTitle:desc.title
                                                     action:desc.action
                                              keyEquivalent:desc.keyEquivalent ?: @""];
        [mi setKeyEquivalentModifierMask:desc.keyEquivalentModifierMask];
        [mi setTarget:desc.target ?: self];
        [appMenu addItem:mi];
        [mi release];
    }

    if ([self aboutAppName].length > 0) {
        id aboutTarget = [self aboutTarget] ?: self;
        NSString *aboutTitle = [NSString stringWithFormat:@"About %@", [self aboutAppName]];
        NSMenuItem *aboutItem = [[NSMenuItem alloc] initWithTitle:aboutTitle
                                                            action:@selector(showAbout:)
                                                     keyEquivalent:@""];
        [aboutItem setTarget:aboutTarget];
        [appMenu insertItem:aboutItem atIndex:0];
        [aboutItem release];
    }

    [appMenu addItem:[NSMenuItem separatorItem]];
    NSMenuItem *quitItem = [[NSMenuItem alloc] initWithTitle:quitTitle
                                                     action:@selector(terminate:)
                                              keyEquivalent:quitKeyEquivalent ?: @"q"];
    [quitItem setTarget:NSApp];
    [appMenu addItem:quitItem];
    [quitItem release];

    [appItem setSubmenu:appMenu];
    [appMenu release];
    [mainMenu addItem:appItem];
    [appItem release];

    [NSApp setMainMenu:mainMenu];
    [mainMenu release];
}

- (void)install {
    // Already installed in buildMenuWithItems: via [NSApp setMainMenu:]
}

- (void)showAbout:(id)sender {
    (void)sender;
    if ([self aboutAppName].length > 0)
        [SSAboutPanel showWithAppName:[self aboutAppName] version:[self aboutVersion]];
}

@end

#endif
