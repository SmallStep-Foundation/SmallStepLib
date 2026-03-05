#include <Foundation/NSString.h>
@interface NSFramework_SmallStep : NSObject
+ (NSString *)frameworkVersion;
+ (NSString *const*)frameworkClasses;
@end
@implementation NSFramework_SmallStep
+ (NSString *)frameworkVersion { return @"0"; }
static NSString *allClasses[] = {@"CanvasView", @"SSAboutPanel", @"SSApplicationMenu", @"SSConcurrency", @"SSFileDialog", @"SSFileSystem", @"SSHostApplication", @"SSHostApplicationAdapter", @"SSMainMenu", @"SSMainMenuItem", @"SSPlatform", @"SSWindowStyle", @"SSLinuxPlatform", NULL};
+ (NSString *const*)frameworkClasses { return allClasses; }
@end
