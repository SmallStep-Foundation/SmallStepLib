//
//  NSView+SSTag.h
//  SmallStep
//
//  NSView tag support for GNUstep.
//
//  GNUstep gui (≤ 0.30) implements -tag and -viewWithTag: natively, but
//  NOT -setTag: on NSView (only NSControl/NSCell have it). AppKit provides
//  all three natively. This category supplies the missing setter (and a
//  working -tag) via a side-table keyed by view pointer (GCC's libobjc has
//  no objc_setAssociatedObject), so NSView tags behave like AppKit's.
//
//  Caveat: entries are never removed on dealloc (a non-retaining pointer
//  key), so a view whose address is reused after dealloc could inherit a
//  stale tag. In practice tags are always set immediately after view
//  creation, so this is latent rather than active; keep setTag: right after
//  alloc/init and read tags only after setting them.
//

#import <AppKit/AppKit.h>

@interface NSView (SSTag)

/// Set an integer tag on the view (GNUstep; AppKit provides this natively).
- (void)setTag:(NSInteger)tag;

/// The view's tag, or -1 if unset (matches AppKit's default).
- (NSInteger)tag;

@end
