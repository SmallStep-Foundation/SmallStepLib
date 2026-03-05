//
//  SSAboutPanel.m
//  SmallStep
//
//  Cross-platform About panel with logo.png from main bundle.
//

#import "SSAboutPanel.h"

#if TARGET_OS_MAC && !TARGET_OS_IPHONE
#import <AppKit/AppKit.h>
#endif

#if defined(__GNUSTEP__) || defined(__linux__)
#import <AppKit/AppKit.h>
#endif

@implementation SSAboutPanel

+ (void)showWithAppName:(NSString *)appName version:(NSString *)version {
    if (!appName) appName = @"";
    NSBundle *bundle = [NSBundle mainBundle];
    NSString *logoPath = [bundle pathForResource:@"logo" ofType:@"png"];
    NSImage *logoImage = nil;
    if (logoPath.length > 0) {
        logoImage = [[NSImage alloc] initWithContentsOfFile:logoPath];
#if defined(GNUSTEP) && !__has_feature(objc_arc)
        [logoImage autorelease];
#endif
    }

    NSRect contentRect = NSMakeRect(0, 0, 320, 140);
    NSPanel *panel = [[NSPanel alloc] initWithContentRect:contentRect
                                                 styleMask:(NSTitledWindowMask | NSClosableWindowMask)
                                                   backing:NSBackingStoreBuffered
                                                     defer:NO];
    [panel setTitle:[NSString stringWithFormat:@"About %@", appName]];
    [panel setReleasedWhenClosed:YES];

    NSView *content = [panel contentView];
    CGFloat y = contentRect.size.height - 20.0;

    if (logoImage) {
        NSImageView *iv = [[NSImageView alloc] initWithFrame:NSMakeRect(20, y - 48, 48, 48)];
        [iv setImage:logoImage];
        [iv setImageScaling:NSImageScaleProportionallyUpOrDown];
        [content addSubview:iv];
#if defined(GNUSTEP) && !__has_feature(objc_arc)
        [iv release];
#endif
    }

    NSTextField *nameField = [[NSTextField alloc] initWithFrame:NSMakeRect(80, y - 24, 220, 24)];
    [nameField setStringValue:appName];
    [nameField setBezeled:NO];
    [nameField setDrawsBackground:NO];
    [nameField setEditable:NO];
    [nameField setSelectable:NO];
    [nameField setFont:[NSFont boldSystemFontOfSize:16]];
    [content addSubview:nameField];
#if defined(GNUSTEP) && !__has_feature(objc_arc)
    [nameField release];
#endif

    if (version.length > 0) {
        NSTextField *versionField = [[NSTextField alloc] initWithFrame:NSMakeRect(80, y - 48, 220, 20)];
        [versionField setStringValue:[NSString stringWithFormat:@"Version %@", version]];
        [versionField setBezeled:NO];
        [versionField setDrawsBackground:NO];
        [versionField setEditable:NO];
        [versionField setSelectable:NO];
        [versionField setFont:[NSFont systemFontOfSize:12]];
        [[versionField cell] setTextColor:[NSColor grayColor]];
        [content addSubview:versionField];
#if defined(GNUSTEP) && !__has_feature(objc_arc)
        [versionField release];
#endif
    }

    [panel center];
    [panel makeKeyAndOrderFront:nil];
#if defined(GNUSTEP) && !__has_feature(objc_arc)
    [panel release];
#endif
}

@end
