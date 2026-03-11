//
//  SSAboutPanelTests.m
//  SmallStepLib unit tests for SSAboutPanel, SSMainMenu, SSFileSystem.
//
//  Build: cd SmallStepLib/Tests && make test_SmallStepLib
//  Run: ./obj/test_SmallStepLib
//

#import <Foundation/Foundation.h>
#import <AppKit/AppKit.h>
#import "SSTestMacros.h"

#import "../SmallStep/Core/SSAboutPanel.h"
#import "../SmallStep/Core/SSMainMenu.h"
#import "../SmallStep/Core/SSPlatform.h"
#import "../SmallStep/Core/SSFileSystem.h"

static void testSSAboutPanelShowDoesNotCrash(void)
{
    [SSAboutPanel showWithAppName:@"TestApp" version:@"1.0"];
    [SSAboutPanel showWithAppName:@"TestApp" version:nil];
    SS_TEST_ASSERT(YES, "SSAboutPanel show did not crash");
}

static void testSSMainMenuAboutItemInsertion(void)
{
    SSMainMenu *menu = [[SSMainMenu alloc] init];
    [menu setAppName:@"TestApp"];
    [menu setAboutAppName:@"TestApp"];
    [menu setAboutVersion:@"1.0"];
    [menu setAboutTarget:nil]; // no target - we only check build doesn't crash
    NSArray *items = [NSArray array];
    [menu buildMenuWithItems:items quitTitle:@"Quit" quitKeyEquivalent:@"q"];
    SS_TEST_ASSERT(YES, "SSMainMenu with about built without crash");
#if defined(GNUSTEP) && !__has_feature(objc_arc)
    [menu release];
#endif
}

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

    testSSAboutPanelShowDoesNotCrash();
    testSSMainMenuAboutItemInsertion();
    testApplicationSupportSubdirectory();

    SS_TEST_SUMMARY();
    RELEASE(pool);
    return SS_TEST_RETURN();
}
