//
//  SSFileSystemTests.m
//  SmallStepLib unit tests for SSFileSystem applicationSupportSubdirectory
//

#import <Foundation/Foundation.h>
#import <AppKit/AppKit.h>
#import "SSTestMacros.h"
#import "../SmallStep/Core/SSFileSystem.h"

static void testApplicationSupportSubdirectory(void)
{
    CREATE_AUTORELEASE_POOL(pool);
    id<SSFileSystem> fs = [SSFileSystem sharedFileSystem];
    SS_TEST_ASSERT(fs != nil, "sharedFileSystem");

    NSError *err = nil;
    NSString *path = [fs applicationSupportSubdirectoryForAppName:@"SmallStepLibTest" subpath:nil create:YES error:&err];
    SS_TEST_ASSERT(path != nil && [path length] > 0, "subdirectory path non-nil");
    SS_TEST_ASSERT([path rangeOfString:@"SmallStepLibTest"].location != NSNotFound, "path contains app name");

    NSString *withSub = [fs applicationSupportSubdirectoryForAppName:@"SmallStepLibTest" subpath:@"Sub" create:YES error:&err];
    SS_TEST_ASSERT(withSub != nil, "subdirectory with subpath");
    SS_TEST_ASSERT([withSub rangeOfString:@"Sub"].location != NSNotFound, "path contains subpath");

    RELEASE(pool);
}

int main(int argc, char **argv)
{
    (void)argc;
    (void)argv;
    CREATE_AUTORELEASE_POOL(pool);
    [NSApplication sharedApplication];
    testApplicationSupportSubdirectory();
    SS_TEST_SUMMARY();
    RELEASE(pool);
    return SS_TEST_RETURN();
}
