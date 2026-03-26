//
//  SSApplicationMenu.m
//  SmallStep
//
//  Cross-platform application menu implementation
//

#import "SSApplicationMenu.h"
#import "SSPlatformMacros.h"
#import "SSPlatform.h"
#import "SSAboutPanel.h"

#if SS_PLATFORM_MACOS || SS_PLATFORM_LINUX
#import <AppKit/AppKit.h>
#endif

@interface SSApplicationMenu ()
- (void)buildMacOSMenu;
- (void)buildLinuxMenu;
- (void)updateMacOSMenuStates;
- (void)updateLinuxMenuStates;
- (void)updateSymbologyCheckmarksForSymbology:(int)symbologyId;
@end

@implementation SSApplicationMenu

@synthesize delegate;

- (instancetype)initWithDelegate:(id<SSApplicationMenuDelegate>)menuDelegate {
    self = [super init];
    if (self) {
        self.delegate = menuDelegate;
    }
    return self;
}

- (void)buildMenu {
    if ([SSPlatform isMacOS]) {
        [self buildMacOSMenu];
    } else if ([SSPlatform isLinux]) {
        [self buildLinuxMenu];
    }
    // iOS and Windows don't use traditional menus
}

- (void)buildMacOSMenu {
#if SS_PLATFORM_MACOS
    // Create main menu bar
    mainMenu = [[NSMenu alloc] initWithTitle:@"MainMenu"];
    
    // App menu (macOS convention)
    NSMenu *appMenu = [[NSMenu alloc] initWithTitle:@"Small Barcode Reader"];
    NSMenuItem *appMenuItem = [[NSMenuItem alloc] initWithTitle:@"Small Barcode Reader" action:NULL keyEquivalent:@""];
    [appMenuItem setSubmenu:appMenu];
    [mainMenu addItem:appMenuItem];
    [appMenuItem release];
    
    // About item (forward to delegate so app can show SSAboutPanel with logo)
    NSMenuItem *aboutItem = [[NSMenuItem alloc] initWithTitle:@"About Small Barcode Reader" action:@selector(menuShowAbout:) keyEquivalent:@""];
    [aboutItem setTarget:self];
    [appMenu addItem:aboutItem];
    [aboutItem release];
    
    [appMenu addItem:[NSMenuItem separatorItem]];
    
    // Quit item
    NSMenuItem *quitItem = [[NSMenuItem alloc] initWithTitle:@"Quit Small Barcode Reader" action:@selector(terminate:) keyEquivalent:@"q"];
    [quitItem setTarget:NSApp];
    [appMenu addItem:quitItem];
    [quitItem release];
    [appMenu release];
    
    // File Menu
    fileMenu = [[NSMenu alloc] initWithTitle:@"File"];
    NSMenuItem *openItem = [[NSMenuItem alloc] initWithTitle:@"Open Image..." action:@selector(menuOpenImage:) keyEquivalent:@"o"];
    [openItem setTarget:self];
    [fileMenu addItem:openItem];
    [openItem release];
    
    NSMenuItem *saveItem = [[NSMenuItem alloc] initWithTitle:@"Save Image..." action:@selector(menuSaveImage:) keyEquivalent:@"s"];
    [saveItem setTarget:self];
    [fileMenu addItem:saveItem];
    [saveItem release];
    
    NSMenuItem *fileMenuItem = [[NSMenuItem alloc] initWithTitle:@"File" action:NULL keyEquivalent:@""];
    [fileMenuItem setSubmenu:fileMenu];
    [mainMenu addItem:fileMenuItem];
    [fileMenuItem release];
    
    // Decode Menu
    decodeMenu = [[NSMenu alloc] initWithTitle:@"Decode"];
    NSMenuItem *decodeItem = [[NSMenuItem alloc] initWithTitle:@"Decode Barcode" action:@selector(menuDecodeImage:) keyEquivalent:@"d"];
    [decodeItem setTarget:self];
    [decodeMenu addItem:decodeItem];
    [decodeItem release];
    
    NSMenuItem *decodeMenuItem = [[NSMenuItem alloc] initWithTitle:@"Decode" action:NULL keyEquivalent:@""];
    [decodeMenuItem setSubmenu:decodeMenu];
    [mainMenu addItem:decodeMenuItem];
    [decodeMenuItem release];
    
    // Encode Menu
    encodeMenu = [[NSMenu alloc] initWithTitle:@"Encode"];
    NSMenuItem *encodeItem = [[NSMenuItem alloc] initWithTitle:@"Encode Barcode" action:@selector(menuEncodeBarcode:) keyEquivalent:@"e"];
    [encodeItem setTarget:self];
    [encodeMenu addItem:encodeItem];
    [encodeItem release];
    
    NSMenuItem *encodeMenuItem = [[NSMenuItem alloc] initWithTitle:@"Encode" action:NULL keyEquivalent:@""];
    [encodeMenuItem setSubmenu:encodeMenu];
    [mainMenu addItem:encodeMenuItem];
    [encodeMenuItem release];
    
    // Symbologies Menu (will be populated dynamically)
    symbologiesMenu = [[NSMenu alloc] initWithTitle:@"Symbologies"];
    
    NSMenuItem *symbologiesMenuItem = [[NSMenuItem alloc] initWithTitle:@"Symbologies" action:NULL keyEquivalent:@""];
    [symbologiesMenuItem setSubmenu:symbologiesMenu];
    [mainMenu addItem:symbologiesMenuItem];
    [symbologiesMenuItem release];
    
    // Distortion Menu
    distortionMenu = [[NSMenu alloc] initWithTitle:@"Distortion"];
    NSMenuItem *applyItem = [[NSMenuItem alloc] initWithTitle:@"Apply Distortion" action:@selector(menuApplyDistortion:) keyEquivalent:@""];
    [applyItem setTarget:self];
    [distortionMenu addItem:applyItem];
    [applyItem release];
    
    NSMenuItem *previewItem = [[NSMenuItem alloc] initWithTitle:@"Preview Distortion" action:@selector(menuPreviewDistortion:) keyEquivalent:@""];
    [previewItem setTarget:self];
    [distortionMenu addItem:previewItem];
    [previewItem release];
    
    NSMenuItem *clearItem = [[NSMenuItem alloc] initWithTitle:@"Clear Distortion" action:@selector(menuClearDistortion:) keyEquivalent:@""];
    [clearItem setTarget:self];
    [distortionMenu addItem:clearItem];
    [clearItem release];
    
    NSMenuItem *distortionMenuItem = [[NSMenuItem alloc] initWithTitle:@"Distortion" action:NULL keyEquivalent:@""];
    [distortionMenuItem setSubmenu:distortionMenu];
    [mainMenu addItem:distortionMenuItem];
    [distortionMenuItem release];
    
    // Testing Menu
    testingMenu = [[NSMenu alloc] initWithTitle:@"Testing"];
    NSMenuItem *testItem = [[NSMenuItem alloc] initWithTitle:@"Test Decodability" action:@selector(menuTestDecodability:) keyEquivalent:@""];
    [testItem setTarget:self];
    [testingMenu addItem:testItem];
    [testItem release];
    
    NSMenuItem *progressiveItem = [[NSMenuItem alloc] initWithTitle:@"Run Progressive Test" action:@selector(menuRunProgressiveTest:) keyEquivalent:@""];
    [progressiveItem setTarget:self];
    [testingMenu addItem:progressiveItem];
    [progressiveItem release];
    
    NSMenuItem *exportItem = [[NSMenuItem alloc] initWithTitle:@"Export Test Results..." action:@selector(menuExportTestResults:) keyEquivalent:@""];
    [exportItem setTarget:self];
    [testingMenu addItem:exportItem];
    [exportItem release];
    
    NSMenuItem *testingMenuItem = [[NSMenuItem alloc] initWithTitle:@"Testing" action:NULL keyEquivalent:@""];
    [testingMenuItem setSubmenu:testingMenu];
    [mainMenu addItem:testingMenuItem];
    [testingMenuItem release];
    
    // Library Menu
    libraryMenu = [[NSMenu alloc] initWithTitle:@"Library"];
    NSMenuItem *loadLibraryItem = [[NSMenuItem alloc] initWithTitle:@"Load Library..." action:@selector(menuLoadLibrary:) keyEquivalent:@""];
    [loadLibraryItem setTarget:self];
    [libraryMenu addItem:loadLibraryItem];
    [loadLibraryItem release];
    
    NSMenuItem *libraryMenuItem = [[NSMenuItem alloc] initWithTitle:@"Library" action:NULL keyEquivalent:@""];
    [libraryMenuItem setSubmenu:libraryMenu];
    [mainMenu addItem:libraryMenuItem];
    [libraryMenuItem release];
    
    // Set as main menu
    [NSApp setMainMenu:mainMenu];
#endif
}

- (void)buildLinuxMenu {
#if SS_PLATFORM_LINUX
    // Also create a main menu for GNUstep (for keyboard shortcuts)
    // Even though we use a floating panel, the main menu is needed for key equivalents
    mainMenu = [[NSMenu alloc] initWithTitle:@"MainMenu"];
    
    // About item (first; delegate can show SSAboutPanel with logo)
    NSMenuItem *aboutItem = [[NSMenuItem alloc] initWithTitle:@"About Small Barcode Reader" action:@selector(menuShowAbout:) keyEquivalent:@""];
    [aboutItem setTarget:self];
    [mainMenu addItem:aboutItem];
    [aboutItem release];
    
    [mainMenu addItem:[NSMenuItem separatorItem]];
    
    // File Menu
    fileMenu = [[NSMenu alloc] initWithTitle:@"File"];
    NSMenuItem *openItem = [[NSMenuItem alloc] initWithTitle:@"Open Image..." action:@selector(menuOpenImage:) keyEquivalent:@"o"];
    [openItem setTarget:self];
    [fileMenu addItem:openItem];
    [openItem release];
    
    NSMenuItem *saveItem = [[NSMenuItem alloc] initWithTitle:@"Save Image..." action:@selector(menuSaveImage:) keyEquivalent:@"s"];
    [saveItem setTarget:self];
    [fileMenu addItem:saveItem];
    [saveItem release];
    
    NSMenuItem *fileMenuItem = [[NSMenuItem alloc] initWithTitle:@"File" action:NULL keyEquivalent:@""];
    [fileMenuItem setSubmenu:fileMenu];
    [mainMenu addItem:fileMenuItem];
    [fileMenuItem release];
    
    // Decode Menu
    decodeMenu = [[NSMenu alloc] initWithTitle:@"Decode"];
    NSMenuItem *decodeItem = [[NSMenuItem alloc] initWithTitle:@"Decode Barcode" action:@selector(menuDecodeImage:) keyEquivalent:@"d"];
    [decodeItem setTarget:self];
    [decodeMenu addItem:decodeItem];
    [decodeItem release];
    
    NSMenuItem *decodeMenuItem = [[NSMenuItem alloc] initWithTitle:@"Decode" action:NULL keyEquivalent:@""];
    [decodeMenuItem setSubmenu:decodeMenu];
    [mainMenu addItem:decodeMenuItem];
    [decodeMenuItem release];
    
    // Encode Menu
    encodeMenu = [[NSMenu alloc] initWithTitle:@"Encode"];
    NSMenuItem *encodeItem = [[NSMenuItem alloc] initWithTitle:@"Encode Barcode" action:@selector(menuEncodeBarcode:) keyEquivalent:@"e"];
    [encodeItem setTarget:self];
    [encodeMenu addItem:encodeItem];
    [encodeItem release];
    
    NSMenuItem *encodeMenuItem = [[NSMenuItem alloc] initWithTitle:@"Encode" action:NULL keyEquivalent:@""];
    [encodeMenuItem setSubmenu:encodeMenu];
    [mainMenu addItem:encodeMenuItem];
    [encodeMenuItem release];
    
    // Symbologies Menu (will be populated dynamically)
    symbologiesMenu = [[NSMenu alloc] initWithTitle:@"Symbologies"];
    
    NSMenuItem *symbologiesMenuItem = [[NSMenuItem alloc] initWithTitle:@"Symbologies" action:NULL keyEquivalent:@""];
    [symbologiesMenuItem setSubmenu:symbologiesMenu];
    [mainMenu addItem:symbologiesMenuItem];
    [symbologiesMenuItem release];
    
    // Distortion Menu
    distortionMenu = [[NSMenu alloc] initWithTitle:@"Distortion"];
    NSMenuItem *applyItem = [[NSMenuItem alloc] initWithTitle:@"Apply Distortion" action:@selector(menuApplyDistortion:) keyEquivalent:@""];
    [applyItem setTarget:self];
    [distortionMenu addItem:applyItem];
    [applyItem release];
    
    NSMenuItem *previewItem = [[NSMenuItem alloc] initWithTitle:@"Preview Distortion" action:@selector(menuPreviewDistortion:) keyEquivalent:@""];
    [previewItem setTarget:self];
    [distortionMenu addItem:previewItem];
    [previewItem release];
    
    NSMenuItem *clearItem = [[NSMenuItem alloc] initWithTitle:@"Clear Distortion" action:@selector(menuClearDistortion:) keyEquivalent:@""];
    [clearItem setTarget:self];
    [distortionMenu addItem:clearItem];
    [clearItem release];
    
    NSMenuItem *distortionMenuItem = [[NSMenuItem alloc] initWithTitle:@"Distortion" action:NULL keyEquivalent:@""];
    [distortionMenuItem setSubmenu:distortionMenu];
    [mainMenu addItem:distortionMenuItem];
    [distortionMenuItem release];
    
    // Testing Menu
    testingMenu = [[NSMenu alloc] initWithTitle:@"Testing"];
    NSMenuItem *testItem = [[NSMenuItem alloc] initWithTitle:@"Test Decodability" action:@selector(menuTestDecodability:) keyEquivalent:@""];
    [testItem setTarget:self];
    [testingMenu addItem:testItem];
    [testItem release];
    
    NSMenuItem *progressiveItem = [[NSMenuItem alloc] initWithTitle:@"Run Progressive Test" action:@selector(menuRunProgressiveTest:) keyEquivalent:@""];
    [progressiveItem setTarget:self];
    [testingMenu addItem:progressiveItem];
    [progressiveItem release];
    
    NSMenuItem *exportItem = [[NSMenuItem alloc] initWithTitle:@"Export Test Results..." action:@selector(menuExportTestResults:) keyEquivalent:@""];
    [exportItem setTarget:self];
    [testingMenu addItem:exportItem];
    [exportItem release];
    
    NSMenuItem *testingMenuItem = [[NSMenuItem alloc] initWithTitle:@"Testing" action:NULL keyEquivalent:@""];
    [testingMenuItem setSubmenu:testingMenu];
    [mainMenu addItem:testingMenuItem];
    [testingMenuItem release];
    
    // Library Menu
    libraryMenu = [[NSMenu alloc] initWithTitle:@"Library"];
    NSMenuItem *loadLibraryItem = [[NSMenuItem alloc] initWithTitle:@"Load Library..." action:@selector(menuLoadLibrary:) keyEquivalent:@""];
    [loadLibraryItem setTarget:self];
    [libraryMenu addItem:loadLibraryItem];
    [loadLibraryItem release];
    
    NSMenuItem *libraryMenuItem = [[NSMenuItem alloc] initWithTitle:@"Library" action:NULL keyEquivalent:@""];
    [libraryMenuItem setSubmenu:libraryMenu];
    [mainMenu addItem:libraryMenuItem];
    [libraryMenuItem release];
    
    // Add Quit menu item (following GNUstep guide pattern)
    [mainMenu addItemWithTitle:@"Quit" 
                        action:@selector(terminate:) 
                 keyEquivalent:@"q"];
    
    // Set main menu (following GNUstep guide: [NSApp setMainMenu: menu])
    [NSApp setMainMenu:mainMenu];
#endif
}


- (void)updateMenuStates {
    if (!self.delegate) {
        return;
    }
    
    if ([SSPlatform isMacOS]) {
        [self updateMacOSMenuStates];
    } else if ([SSPlatform isLinux]) {
        [self updateLinuxMenuStates];
    }
}

- (void)updateMacOSMenuStates {
#if SS_PLATFORM_MACOS
    // Update file menu
    if ([self.delegate respondsToSelector:@selector(isSaveImageEnabled)]) {
        NSMenuItem *saveItem = [[fileMenu itemArray] objectAtIndex:1];
        if (saveItem) {
            [saveItem setEnabled:[self.delegate isSaveImageEnabled]];
        }
    }
    
    // Update decode menu
    if ([self.delegate respondsToSelector:@selector(isDecodeImageEnabled)]) {
        NSMenuItem *decodeItem = [[decodeMenu itemArray] objectAtIndex:0];
        if (decodeItem) {
            [decodeItem setEnabled:[self.delegate isDecodeImageEnabled]];
        }
    }
    
    // Update encode menu
    if ([self.delegate respondsToSelector:@selector(isEncodeBarcodeEnabled)]) {
        NSMenuItem *encodeItem = [[encodeMenu itemArray] objectAtIndex:0];
        if (encodeItem) {
            [encodeItem setEnabled:[self.delegate isEncodeBarcodeEnabled]];
        }
    }
    
    // Update distortion menu
    if ([self.delegate respondsToSelector:@selector(isApplyDistortionEnabled)]) {
        NSMenuItem *applyItem = [[distortionMenu itemArray] objectAtIndex:0];
        if (applyItem) {
            [applyItem setEnabled:[self.delegate isApplyDistortionEnabled]];
        }
    }
    
    if ([self.delegate respondsToSelector:@selector(isPreviewDistortionEnabled)]) {
        NSMenuItem *previewItem = [[distortionMenu itemArray] objectAtIndex:1];
        if (previewItem) {
            [previewItem setEnabled:[self.delegate isPreviewDistortionEnabled]];
        }
    }
    
    if ([self.delegate respondsToSelector:@selector(isClearDistortionEnabled)]) {
        NSMenuItem *clearItem = [[distortionMenu itemArray] objectAtIndex:2];
        if (clearItem) {
            [clearItem setEnabled:[self.delegate isClearDistortionEnabled]];
        }
    }
    
    // Update testing menu
    if ([self.delegate respondsToSelector:@selector(isTestDecodabilityEnabled)]) {
        NSMenuItem *testItem = [[testingMenu itemArray] objectAtIndex:0];
        if (testItem) {
            [testItem setEnabled:[self.delegate isTestDecodabilityEnabled]];
        }
    }
    
    if ([self.delegate respondsToSelector:@selector(isRunProgressiveTestEnabled)]) {
        NSMenuItem *progressiveItem = [[testingMenu itemArray] objectAtIndex:1];
        if (progressiveItem) {
            [progressiveItem setEnabled:[self.delegate isRunProgressiveTestEnabled]];
        }
    }
    
    if ([self.delegate respondsToSelector:@selector(isExportTestResultsEnabled)]) {
        NSMenuItem *exportItem = [[testingMenu itemArray] objectAtIndex:2];
        if (exportItem) {
            [exportItem setEnabled:[self.delegate isExportTestResultsEnabled]];
        }
    }
#endif
}

- (void)updateLinuxMenuStates {
#if SS_PLATFORM_LINUX
    // Update menu item states in main menu (same as macOS)
    // File menu
    if ([self.delegate respondsToSelector:@selector(isSaveImageEnabled)]) {
        NSMenuItem *saveItem = [[fileMenu itemArray] objectAtIndex:1];
        if (saveItem) {
            [saveItem setEnabled:[self.delegate isSaveImageEnabled]];
        }
    }
    
    // Decode menu
    if ([self.delegate respondsToSelector:@selector(isDecodeImageEnabled)]) {
        NSMenuItem *decodeItem = [[decodeMenu itemArray] objectAtIndex:0];
        if (decodeItem) {
            [decodeItem setEnabled:[self.delegate isDecodeImageEnabled]];
        }
    }
    
    // Encode menu
    if ([self.delegate respondsToSelector:@selector(isEncodeBarcodeEnabled)]) {
        NSMenuItem *encodeItem = [[encodeMenu itemArray] objectAtIndex:0];
        if (encodeItem) {
            [encodeItem setEnabled:[self.delegate isEncodeBarcodeEnabled]];
        }
    }
    
    // Distortion menu
    if ([self.delegate respondsToSelector:@selector(isApplyDistortionEnabled)]) {
        NSMenuItem *applyItem = [[distortionMenu itemArray] objectAtIndex:0];
        if (applyItem) {
            [applyItem setEnabled:[self.delegate isApplyDistortionEnabled]];
        }
    }
    
    if ([self.delegate respondsToSelector:@selector(isPreviewDistortionEnabled)]) {
        NSMenuItem *previewItem = [[distortionMenu itemArray] objectAtIndex:1];
        if (previewItem) {
            [previewItem setEnabled:[self.delegate isPreviewDistortionEnabled]];
        }
    }
    
    if ([self.delegate respondsToSelector:@selector(isClearDistortionEnabled)]) {
        NSMenuItem *clearItem = [[distortionMenu itemArray] objectAtIndex:2];
        if (clearItem) {
            [clearItem setEnabled:[self.delegate isClearDistortionEnabled]];
        }
    }
    
    // Testing menu
    if ([self.delegate respondsToSelector:@selector(isTestDecodabilityEnabled)]) {
        NSMenuItem *testItem = [[testingMenu itemArray] objectAtIndex:0];
        if (testItem) {
            [testItem setEnabled:[self.delegate isTestDecodabilityEnabled]];
        }
    }
    
    if ([self.delegate respondsToSelector:@selector(isRunProgressiveTestEnabled)]) {
        NSMenuItem *progressiveItem = [[testingMenu itemArray] objectAtIndex:1];
        if (progressiveItem) {
            [progressiveItem setEnabled:[self.delegate isRunProgressiveTestEnabled]];
        }
    }
    
    if ([self.delegate respondsToSelector:@selector(isExportTestResultsEnabled)]) {
        NSMenuItem *exportItem = [[testingMenu itemArray] objectAtIndex:2];
        if (exportItem) {
            [exportItem setEnabled:[self.delegate isExportTestResultsEnabled]];
        }
    }
#endif
}

- (void)showMenu {
    // No-op for GNUstep - main menu is always available
    if ([SSPlatform isLinux]) {
        // Main menu is handled by GNUstep automatically
    }
}

- (void)hideMenu {
    // No-op for GNUstep - main menu is always available
    if ([SSPlatform isLinux]) {
        // Main menu is handled by GNUstep automatically
    }
}

- (void)toggleMenu {
    // No-op for GNUstep - main menu is always available
    if ([SSPlatform isLinux]) {
        // Main menu is handled by GNUstep automatically
    }
}

// Menu action handlers - forward to delegate
- (void)menuOpenImage:(id)sender {
    if ([self.delegate respondsToSelector:@selector(menuOpenImage:)]) {
        [self.delegate menuOpenImage:sender];
    }
}

- (void)menuSaveImage:(id)sender {
    if ([self.delegate respondsToSelector:@selector(menuSaveImage:)]) {
        [self.delegate menuSaveImage:sender];
    }
}

- (void)menuDecodeImage:(id)sender {
    if ([self.delegate respondsToSelector:@selector(menuDecodeImage:)]) {
        [self.delegate menuDecodeImage:sender];
    }
}

- (void)menuEncodeBarcode:(id)sender {
    if ([self.delegate respondsToSelector:@selector(menuEncodeBarcode:)]) {
        [self.delegate menuEncodeBarcode:sender];
    }
}

- (void)menuApplyDistortion:(id)sender {
    if ([self.delegate respondsToSelector:@selector(menuApplyDistortion:)]) {
        [self.delegate menuApplyDistortion:sender];
    }
}

- (void)menuPreviewDistortion:(id)sender {
    if ([self.delegate respondsToSelector:@selector(menuPreviewDistortion:)]) {
        [self.delegate menuPreviewDistortion:sender];
    }
}

- (void)menuClearDistortion:(id)sender {
    if ([self.delegate respondsToSelector:@selector(menuClearDistortion:)]) {
        [self.delegate menuClearDistortion:sender];
    }
}

- (void)menuTestDecodability:(id)sender {
    if ([self.delegate respondsToSelector:@selector(menuTestDecodability:)]) {
        [self.delegate menuTestDecodability:sender];
    }
}

- (void)menuRunProgressiveTest:(id)sender {
    if ([self.delegate respondsToSelector:@selector(menuRunProgressiveTest:)]) {
        [self.delegate menuRunProgressiveTest:sender];
    }
}

- (void)menuExportTestResults:(id)sender {
    if ([self.delegate respondsToSelector:@selector(menuExportTestResults:)]) {
        [self.delegate menuExportTestResults:sender];
    }
}

- (void)menuLoadLibrary:(id)sender {
    if ([self.delegate respondsToSelector:@selector(menuLoadLibrary:)]) {
        [self.delegate menuLoadLibrary:sender];
    }
}

- (void)menuShowAbout:(id)sender {
    if ([self.delegate respondsToSelector:@selector(showAbout:)]) {
        [self.delegate showAbout:sender];
    } else {
#if SS_PLATFORM_MACOS
        [NSApp orderFrontStandardAboutPanel:nil];
#endif
    }
}

- (void)menuSelectSymbology:(id)sender {
    if ([sender isKindOfClass:[NSMenuItem class]]) {
        NSMenuItem *item = (NSMenuItem *)sender;
        int symbologyId = [item tag];
        
        // Update checkmarks
        [self updateSymbologyCheckmarksForSymbology:symbologyId];
        
        // Notify delegate
        if ([self.delegate respondsToSelector:@selector(menuSelectSymbology:)]) {
            [self.delegate menuSelectSymbology:sender];
        }
    }
}

- (void)populateSymbologiesMenu {
    if (!symbologiesMenu) {
        return;
    }
    
    // Clear existing items
    [symbologiesMenu removeAllItems];
    
    // Get symbologies from delegate
    if ([self.delegate respondsToSelector:@selector(getSupportedSymbologies)]) {
        NSArray *symbologies = [self.delegate getSupportedSymbologies];
        
        if (symbologies && symbologies.count > 0) {
            NSInteger i;
            for (i = 0; i < symbologies.count; i++) {
                NSDictionary *symbology = [symbologies objectAtIndex:i];
                if (!symbology) continue;
                
                NSString *name = [symbology objectForKey:@"name"];
                NSNumber *symbologyId = [symbology objectForKey:@"id"];
                
                if (name && name.length > 0 && symbologyId) {
                    NSMenuItem *item = [[NSMenuItem alloc] initWithTitle:name 
                                                                  action:@selector(menuSelectSymbology:) 
                                                           keyEquivalent:@""];
                    [item setTarget:self];
                    [item setTag:[symbologyId intValue]];
                    [item setState:NSOffState]; // Initially unchecked
                    [symbologiesMenu addItem:item];
                    [item release];
                }
            }
        }
    }
    
    // Update checkmarks after populating
    [self updateSymbologyCheckmarks];
}

- (void)updateSymbologyCheckmarks {
    // Get current symbology from delegate
    int currentSymbology = -1;
    if ([self.delegate respondsToSelector:@selector(getCurrentSymbology)]) {
        currentSymbology = [self.delegate getCurrentSymbology];
    }
    
    [self updateSymbologyCheckmarksForSymbology:currentSymbology];
}

- (void)updateSymbologyCheckmarksForSymbology:(int)symbologyId {
    if (!symbologiesMenu) {
        return;
    }
    
    NSArray *items = [symbologiesMenu itemArray];
    for (NSMenuItem *item in items) {
        if ([item tag] == symbologyId) {
            [item setState:NSOnState]; // Checkmark
        } else {
            [item setState:NSOffState]; // No checkmark
        }
    }
}

- (void)dealloc {
    [mainMenu release];
    [fileMenu release];
    [decodeMenu release];
    [encodeMenu release];
    [symbologiesMenu release];
    [distortionMenu release];
    [testingMenu release];
    [libraryMenu release];
    [super dealloc];
}

@end
