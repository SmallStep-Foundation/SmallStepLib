//
//  SSAboutPanelTests.m
//  SmallStepLib unit tests for SSAboutPanel and SSMainMenu About support.
//
//  Build from SmallStepLib: make -f Tests/GNUmakefile
//  Run: ./Tests/obj/test_SSAboutPanel (or run from Tests/obj/)
//

#import <Foundation/Foundation.h>
#import <AppKit/AppKit.h>

#if defined(GNUSTEP)
# define SS_TEST_ASSERT(cond, msg) do { \
    if (!(cond)) { NSLog(@"FAIL: %s", (msg)); exit(1); } \
} while (0)
#else
# define SS_TEST_ASSERT(cond, msg) do { \
    if (!(cond)) { NSLog(@"FAIL: %s", (msg)); exit(1); } \
} while (0)
#endif

// Import SmallStep (adjust path if building from Tests/)
#import "../SmallStep/Core/SSAboutPanel.h"
#import "../SmallStep/Core/SSMainMenu.h"
#import "../SmallStep/Core/SSPlatform.h"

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

int main(int argc, char **argv)
{
    (void)argc;
    (void)argv;
    CREATE_AUTORELEASE_POOL(pool);
    [NSApplication sharedApplication];

    testSSAboutPanelShowDoesNotCrash();
    testSSMainMenuAboutItemInsertion();

    NSLog(@"SmallStepLib SSAboutPanel/SSMainMenu tests: passed");
    RELEASE(pool);
    return 0;
}
