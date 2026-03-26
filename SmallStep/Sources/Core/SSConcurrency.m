//
//  SSConcurrency.m
//  SmallStep
//
//  Cross-platform concurrency implementation
//

#import "SSConcurrency.h"
#import "SSPlatformMacros.h"
#import "SSPlatform.h"

#if (SS_PLATFORM_MACOS || SS_PLATFORM_LINUX) && __has_include(<dispatch/dispatch.h>)
#import <dispatch/dispatch.h>
#define SS_SMALLSTEP_HAS_DISPATCH 1
#endif


@implementation SSConcurrency

#if defined(SS_SMALLSTEP_HAS_DISPATCH) && __has_feature(blocks)
+ (void)performInBackground:(void (^)(void))block {
    if (!block) {
        return;
    }
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), block);
}

+ (void)performOnMainThread:(void (^)(void))block waitUntilDone:(BOOL)waitUntilDone {
    if (!block) {
        return;
    }
    if (waitUntilDone) {
        dispatch_sync(dispatch_get_main_queue(), block);
    } else {
        dispatch_async(dispatch_get_main_queue(), block);
    }
}
#endif

+ (void)performSelectorInBackground:(SEL)selector onTarget:(id)target withObject:(id)object {
    if (!target || !selector) {
        return;
    }
    
#if defined(SS_SMALLSTEP_HAS_DISPATCH)
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        [target performSelector:selector withObject:object];
    });
#else
    [target performSelectorInBackground:selector withObject:object];
#endif
}

+ (void)performSelectorOnMainThread:(SEL)selector onTarget:(id)target withObject:(id)object waitUntilDone:(BOOL)waitUntilDone {
    if (!target || !selector) {
        return;
    }
    
    [target performSelectorOnMainThread:selector withObject:object waitUntilDone:waitUntilDone];
}

@end
