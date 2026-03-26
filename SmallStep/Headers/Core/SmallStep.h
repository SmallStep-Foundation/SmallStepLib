//
//  SmallStep.h
//  SmallStep
//
//  Main header for SmallStep framework

#import <Foundation/Foundation.h>

// Platform detection (SSPlatform.h pulls in SSPlatformMacros.h)
#import "SSPlatform.h"

// File system
#import "SSFileSystem.h"

// Window style
#import "SSWindowStyle.h"

// Concurrency
#import "SSConcurrency.h"

// File dialogs
#import "SSFileDialog.h"

// Application menu
#import "SSApplicationMenu.h"

// App lifecycle (desktop + iOS)
#import "SSAppDelegate.h"
#import "SSHostApplication.h"

// Generic desktop main menu
#import "SSMainMenu.h"

// About panel (logo + app name + version)
#import "SSAboutPanel.h"

// GNUstep/AppKit compatibility (NSView setTag:/tag/viewWithTag:)
#import "NSView+SSTag.h"

// Canvas (bitmap view with pencil/eraser; shared by SmallPaint, SmallPhotoViewer)
#import "CanvasView.h"

// Version
FOUNDATION_EXPORT double SmallStepVersionNumber;
FOUNDATION_EXPORT const unsigned char SmallStepVersionString[];
