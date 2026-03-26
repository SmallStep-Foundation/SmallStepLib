//
//  SSPlatformMacros.h
//  SmallStep
//
//  Shared compile-time platform flags for all SmallStep sources.
//  Include this (directly or via SSPlatform.h) before using SS_PLATFORM_* or TARGET_OS_*.
//

#ifndef SSPlatformMacros_h
#define SSPlatformMacros_h

#if __has_include(<TargetConditionals.h>)
#import <TargetConditionals.h>
#endif

#ifndef TARGET_OS_MAC
#define TARGET_OS_MAC 0
#endif
#ifndef TARGET_OS_IPHONE
#define TARGET_OS_IPHONE 0
#endif
#ifndef TARGET_OS_WIN32
#define TARGET_OS_WIN32 0
#endif

#undef SS_PLATFORM_MACOS
#undef SS_PLATFORM_IOS
#undef SS_PLATFORM_LINUX
#undef SS_PLATFORM_WINDOWS

/*
 * Native Apple Cocoa (Xcode) vs GNUstep: GNUstep builds define GNUSTEP / __GNUSTEP__.
 * Use the GNUstep path whenever those are set so gnustep-gui + AppKit code matches the runtime
 * even if TargetConditionals also reports a Mac-like target.
 */
#if defined(__APPLE__) && TARGET_OS_MAC && !TARGET_OS_IPHONE && !defined(GNUSTEP) && !defined(__GNUSTEP__)
#define SS_PLATFORM_MACOS 1
#elif defined(__APPLE__) && TARGET_OS_IPHONE
#define SS_PLATFORM_IOS 1
#elif defined(GNUSTEP) || defined(__GNUSTEP__) || defined(__linux__)
#define SS_PLATFORM_LINUX 1
#elif defined(WINOBJC) || defined(_WIN32)
#define SS_PLATFORM_WINDOWS 1
#endif

#ifndef SS_PLATFORM_MACOS
#define SS_PLATFORM_MACOS 0
#endif
#ifndef SS_PLATFORM_IOS
#define SS_PLATFORM_IOS 0
#endif
#ifndef SS_PLATFORM_LINUX
#define SS_PLATFORM_LINUX 0
#endif
#ifndef SS_PLATFORM_WINDOWS
#define SS_PLATFORM_WINDOWS 0
#endif

#endif /* SSPlatformMacros_h */
