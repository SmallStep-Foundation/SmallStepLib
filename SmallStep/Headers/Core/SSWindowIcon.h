//
//  SSWindowIcon.h
//  SmallStep
//
//  Publishes the application icon to the window manager on GNUstep/Linux.
//
//  GNUstep's xlib backend never sets the EWMH _NET_WM_ICON property, so
//  window managers draw a generic fallback icon in title bars and taskbars
//  even though the bundle icon is correct. SSWindowIcon installs an observer
//  that publishes [NSApp applicationIconImage] on every window, using Xlib
//  functions resolved at runtime via dlopen (no new link dependencies).
//  It is a no-op elsewhere (macOS/iOS handle the dock icon natively).
//

#import <Foundation/Foundation.h>

@interface SSWindowIcon : NSObject

/// Install the icon publisher. Safe to call multiple times (idempotent);
/// typically invoked once from SSHostApplication before the run loop starts.
+ (void)install;

@end
