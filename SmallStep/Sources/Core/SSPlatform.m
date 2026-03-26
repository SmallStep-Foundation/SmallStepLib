//
//  SSPlatform.m
//  SmallStep
//

#import "SSPlatform.h"

@implementation SSPlatform

+ (SSPlatformType)currentPlatform {
#if SS_PLATFORM_MACOS
    return SSPlatformTypemacOS;
#elif SS_PLATFORM_IOS
    return SSPlatformTypeiOS;
#elif SS_PLATFORM_LINUX
    return SSPlatformTypeLinux;
#elif SS_PLATFORM_WINDOWS
    return SSPlatformTypeWindows;
#else
    return SSPlatformTypeUnknown;
#endif
}

+ (BOOL)isMacOS {
    return [self currentPlatform] == SSPlatformTypemacOS;
}

+ (BOOL)isiOS {
    return [self currentPlatform] == SSPlatformTypeiOS;
}

+ (BOOL)isLinux {
    return [self currentPlatform] == SSPlatformTypeLinux;
}

+ (BOOL)isWindows {
    return [self currentPlatform] == SSPlatformTypeWindows;
}

+ (NSString *)platformName {
    switch ([self currentPlatform]) {
        case SSPlatformTypemacOS:
            return @"macOS";
        case SSPlatformTypeiOS:
            return @"iOS";
        case SSPlatformTypeLinux:
            return @"Linux";
        case SSPlatformTypeWindows:
            return @"Windows";
        default:
            return @"Unknown";
    }
}

+ (NSString *)platformVersion {
#if SS_PLATFORM_MACOS || SS_PLATFORM_IOS
    NSProcessInfo *processInfo = [NSProcessInfo processInfo];
    if ([processInfo respondsToSelector:@selector(operatingSystemVersionString)]) {
        return [processInfo operatingSystemVersionString];
    }
    return @"Unknown";
#elif SS_PLATFORM_LINUX
    // For Linux, we could read from /etc/os-release or similar
    return @"Linux (GNUStep)";
#elif SS_PLATFORM_WINDOWS
    // For Windows, we could use GetVersionEx or similar
    return @"Windows (WinObjC)";
#else
    return @"Unknown";
#endif
}

@end
