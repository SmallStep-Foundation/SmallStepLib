//
//  SSConcurrency.h
//  SmallStep
//
//  Cross-platform concurrency abstraction
//

#import "SSPlatformMacros.h"
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// Cross-platform concurrency utilities
@interface SSConcurrency : NSObject

/// Execute a selector on a background thread
/// @param selector The selector to execute
/// @param target The target object
/// @param object Optional object to pass to selector
+ (void)performSelectorInBackground:(SEL)selector onTarget:(id)target withObject:(id)object;

/// Execute a selector on the main thread
/// @param selector The selector to execute
/// @param target The target object
/// @param object Optional object to pass to selector
/// @param waitUntilDone Whether to wait for completion
+ (void)performSelectorOnMainThread:(SEL)selector onTarget:(id)target withObject:(id)object waitUntilDone:(BOOL)waitUntilDone;

#if (SS_PLATFORM_MACOS || SS_PLATFORM_LINUX) && __has_feature(blocks) && __has_include(<dispatch/dispatch.h>)
/// Execute a block on a background thread (libdispatch available: macOS and typical GNUstep/Linux)
+ (void)performInBackground:(void (^)(void))block;

/// Execute a block on the main thread
+ (void)performOnMainThread:(void (^)(void))block waitUntilDone:(BOOL)waitUntilDone;
#endif

@end

NS_ASSUME_NONNULL_END
