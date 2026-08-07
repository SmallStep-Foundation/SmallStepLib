//
//  NSView+SSTag.m
//  SmallStep
//
//  NSView tag support for GNUstep (see NSView+SSTag.h).
//
//  GNUstep's native -tag always returns -1 and -setTag: does not exist on
//  NSView (gui ≤ 0.30). GCC's Objective-C runtime (used by Debian/Ubuntu
//  GNUstep) has no objc_setAssociatedObject, so tags are stored in a
//  side-table keyed by view pointer. The native -viewWithTag: calls
//  [view tag], so our -tag override makes -viewWithTag: work with tags set
//  here.
//
//  Compile only on GNUstep: on AppKit these methods exist natively and a
//  category must not override class methods.
//

#import "NSView+SSTag.h"

#if defined(GNUSTEP) && !defined(__APPLE__)

static NSMutableDictionary *SSNSViewTagTable = nil;
static NSObject *SSTagTableLock = nil;

static NSMutableDictionary *SSTagTable(void)
{
    /* Create the table and its lock under the same lock so a race between
     * two threads on the first call cannot build two separate dictionaries. */
    @synchronized ([NSObject class]) {
        if (!SSTagTableLock) {
            SSTagTableLock = [[NSObject alloc] init];
        }
    }
    @synchronized (SSTagTableLock) {
        if (!SSNSViewTagTable) {
            SSNSViewTagTable = [[NSMutableDictionary alloc] init];
        }
        return SSNSViewTagTable;
    }
}

static NSValue *SSTagKey(NSView *view)
{
    return [NSValue valueWithPointer: view];
}

@implementation NSView (SSTag)

- (void)setTag:(NSInteger)tag
{
    NSNumber *n = [NSNumber numberWithInteger: tag];
    NSMutableDictionary *table = SSTagTable();
    @synchronized (table) {
        [table setObject: n forKey: SSTagKey(self)];
    }
}

- (NSInteger)tag
{
    NSNumber *n = nil;
    NSMutableDictionary *table = SSTagTable();
    @synchronized (table) {
        n = [table objectForKey: SSTagKey(self)];
    }
    return n ? [n integerValue] : -1;
}

@end

#endif
