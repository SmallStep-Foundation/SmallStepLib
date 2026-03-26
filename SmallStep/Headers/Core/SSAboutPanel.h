//
//  SSAboutPanel.h
//  SmallStep
//
//  Cross-platform About panel showing app name, version, and logo.png from the main bundle.
//

#import "SSPlatformMacros.h"
#import <Foundation/Foundation.h>

#if !TARGET_OS_IPHONE
#import <AppKit/AppKit.h>
#endif

#if defined(GNUSTEP)
#  define SS_ASSUME_NONNULL_BEGIN
#  define SS_ASSUME_NONNULL_END
#else
#  define SS_ASSUME_NONNULL_BEGIN NS_ASSUME_NONNULL_BEGIN
#  define SS_ASSUME_NONNULL_END NS_ASSUME_NONNULL_END
#endif

SS_ASSUME_NONNULL_BEGIN

#if !TARGET_OS_IPHONE

/// Shows a modal About panel with logo (logo.png from main bundle), app name, and version.
@interface SSAboutPanel : NSObject

/// Show the About panel. Loads logo from [NSBundle mainBundle] resource "logo.png".
/// @param appName Display name (e.g. @"SmallClipboard")
/// @param version Version string (e.g. @"1.0" or nil to hide)
+ (void)showWithAppName:(NSString *)appName version:(NSString *)version;

@end

#endif

SS_ASSUME_NONNULL_END
