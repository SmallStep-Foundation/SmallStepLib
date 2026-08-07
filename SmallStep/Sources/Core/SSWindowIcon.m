//
//  SSWindowIcon.m
//  SmallStep
//
//  GNUstep xlib backend does not implement the EWMH _NET_WM_ICON property:
//  apps set the correct bundle icon (APPLICATION_ICON / NSIcon) but window
//  managers have no icon data to draw. This class renders the app icon to
//  ARGB and writes it to the _NET_WM_ICON property of every X window owned
//  by this process, using Xlib functions resolved through dlopen so no app
//  needs -lX11. Windows are located via WM_CLASS (GNUstep sets it but not
//  _NET_WM_PID) using a recursive XQueryTree walk, so this works with and
//  without a reparenting window manager.
//

#import "SSWindowIcon.h"
#import "SSPlatformMacros.h"

#if defined(GNUSTEP) && !TARGET_OS_IPHONE

#import <AppKit/AppKit.h>
#import <dlfcn.h>
#import <string.h>

#pragma mark - Minimal X11 interface (resolved from libX11 at runtime)

typedef struct _XDisplay SSDisplay;
typedef unsigned long SSXID;   /* XID / Window */
typedef unsigned long SSAtom;

typedef SSDisplay *(*SSXOpenDisplay)(const char *);
typedef SSAtom (*SSXInternAtom)(SSDisplay *, const char *, int);
typedef int (*SSXChangeProperty)(SSDisplay *, SSXID, SSAtom, SSAtom, int, int,
                                 const unsigned char *, int);
typedef int (*SSXFlush)(SSDisplay *);
typedef int (*SSXCloseDisplay)(SSDisplay *);
typedef SSXID (*SSXDefaultRootWindow)(SSDisplay *);
typedef int (*SSXQueryTree)(SSDisplay *, SSXID, SSXID *, SSXID *,
                            SSXID **, unsigned int *);
typedef int (*SSXGetWindowProperty)(SSDisplay *, SSXID, SSAtom, long, long,
                                    int, SSAtom, SSAtom *, int *,
                                    unsigned long *, unsigned long *,
                                    unsigned char **);
typedef int (*SSXFree)(void *);

/* XErrorEvent is only passed through - the handler ignores it, so an opaque
 * struct (never dereferenced) keeps us independent of the Xlib headers. */
struct SSXErrorEvent { unsigned long _pad[8]; };
typedef int (*SSXErrorHandler)(SSDisplay *, struct SSXErrorEvent *);
typedef SSXErrorHandler (*SSXSetErrorHandler)(SSXErrorHandler);

static SSXOpenDisplay         s_xOpenDisplay;
static SSXInternAtom          s_xInternAtom;
static SSXChangeProperty      s_xChangeProperty;
static SSXFlush               s_xFlush;
static SSXCloseDisplay        s_xCloseDisplay;
static SSXDefaultRootWindow   s_xDefaultRootWindow;
static SSXQueryTree           s_xQueryTree;
static SSXGetWindowProperty   s_xGetWindowProperty;
static SSXFree                s_xFree;
static SSXSetErrorHandler     s_xSetErrorHandler;

/* No-op error handler: XChangeProperty is asynchronous, so a BadWindow from
 * a window closed mid-walk would otherwise reach Xlib's default handler,
 * which prints and exits the process. Installed (scoped) while publishing. */
static int SSIgnoreXErrors(SSDisplay *dpy, struct SSXErrorEvent *ev) {
    (void)dpy; (void)ev;
    return 0;
}

static SSAtom s_atomWmClass;
static SSAtom s_atomNetWmIcon;
static SSAtom s_atomCardinal;

static BOOL SSXResolve(void) {
    static BOOL sResolved = NO;
    if (sResolved) return YES;
    void *h = dlopen("libX11.so.6", RTLD_LAZY | RTLD_GLOBAL);
    if (h == NULL) h = dlopen("libX11.so", RTLD_LAZY | RTLD_GLOBAL);
    if (h == NULL) return NO;
    s_xOpenDisplay       = (SSXOpenDisplay)dlsym(h, "XOpenDisplay");
    s_xInternAtom        = (SSXInternAtom)dlsym(h, "XInternAtom");
    s_xChangeProperty    = (SSXChangeProperty)dlsym(h, "XChangeProperty");
    s_xFlush             = (SSXFlush)dlsym(h, "XFlush");
    s_xCloseDisplay      = (SSXCloseDisplay)dlsym(h, "XCloseDisplay");
    s_xDefaultRootWindow = (SSXDefaultRootWindow)dlsym(h, "XDefaultRootWindow");
    s_xQueryTree         = (SSXQueryTree)dlsym(h, "XQueryTree");
    s_xGetWindowProperty = (SSXGetWindowProperty)dlsym(h, "XGetWindowProperty");
    s_xFree              = (SSXFree)dlsym(h, "XFree");
    s_xSetErrorHandler   = (SSXSetErrorHandler)dlsym(h, "XSetErrorHandler");
    sResolved = (s_xOpenDisplay && s_xInternAtom && s_xChangeProperty &&
                 s_xFlush && s_xCloseDisplay && s_xDefaultRootWindow &&
                 s_xQueryTree && s_xGetWindowProperty && s_xFree);
    return sResolved;
}

#pragma mark - Window discovery (WM_CLASS match) + icon publishing

static BOOL SSWindowIsOwnedByProcess(SSDisplay *dpy, SSXID w,
                                     const char *procName) {
    unsigned char *prop = NULL;
    SSAtom actualType = 0;
    int actualFormat = 0;
    unsigned long nitems = 0;
    unsigned long bytesAfter = 0;
    if (s_xGetWindowProperty(dpy, w, s_atomWmClass, 0, 1024, 0, 0,
                             &actualType, &actualFormat, &nitems, &bytesAfter,
                             &prop) != 0 || prop == NULL || nitems == 0) {
        if (prop != NULL) s_xFree(prop);
        return NO;
    }
    /* WM_CLASS is a NUL-terminated list of strings: instance, class. */
    BOOL match = (strcmp((const char *)prop, procName) == 0);
    s_xFree(prop);
    return match;
}

static void SSPublishRecurse(SSDisplay *dpy, SSXID w, const char *procName,
                             unsigned long *data, int nItems) {
    SSXID root = 0;
    SSXID parent = 0;
    SSXID *children = NULL;
    unsigned int nChildren = 0;
    if (s_xQueryTree(dpy, w, &root, &parent, &children, &nChildren) == 0) return;
    if (children != NULL) {
        for (unsigned int i = 0; i < nChildren; i++) {
            SSXID c = children[i];
            if (SSWindowIsOwnedByProcess(dpy, c, procName)) {
                /* format 32, mode 0 = PropModeReplace */
                s_xChangeProperty(dpy, c, s_atomNetWmIcon, s_atomCardinal, 32,
                                  0, (const unsigned char *)data, nItems);
            }
            SSPublishRecurse(dpy, c, procName, data, nItems);
        }
        s_xFree(children);
    }
}

static void SSPublishAppIcon(void) {
    NSImage *icon = [NSApp applicationIconImage];
    if (icon == nil) return;

    if (!SSXResolve()) return;

    /* Use the icon's own bitmap representation (the PNG decode) so we can
     * read the raw RGBA pixels without drawing into a graphics context.
     * (GNUstep's graphicsContextWithBitmapImageRep: can be unavailable, and
     * drawing into a nil context segfaults.) */
    NSBitmapImageRep *rep = nil;
    NSArray *reps = [icon representations];
    for (NSImageRep *r in reps) {
        if ([r isKindOfClass:[NSBitmapImageRep class]]) {
            rep = (NSBitmapImageRep *)r;
            break;
        }
    }
    if (rep == nil) {
        NSData *tiff = [icon TIFFRepresentation];
        if (tiff != nil) rep = [NSBitmapImageRep imageRepWithData:tiff];
    }
    if (rep == nil) return;
    /* The pixel loop below assumes 8-bit samples. A 16-bit source PNG (e.g.
     * one saved by an ImageMagick Q16 build) decodes to a 16-bit rep whose
     * raw bytes would be misread; try the TIFF re-decode (8-bit), else skip. */
    if ([rep bitsPerSample] != 8) {
        rep = nil;
        NSData *tiff2 = [icon TIFFRepresentation];
        if (tiff2 != nil) rep = [NSBitmapImageRep imageRepWithData:tiff2];
        if (rep == nil || [rep bitsPerSample] != 8) return;
    }

    int width = (int)[rep pixelsWide];
    int height = (int)[rep pixelsHigh];
    if (width <= 0 || height <= 0 || width > 512 || height > 512) return;

    unsigned char *base = [rep bitmapData];
    NSUInteger bpr = [rep bytesPerRow];
    int spp = (int)[rep samplesPerPixel];
    if (base == NULL || spp < 3) return;

    size_t nPixels = (size_t)width * (size_t)height;
    unsigned long *data = (unsigned long *)malloc(sizeof(unsigned long) * (nPixels + 2));
    if (data == NULL) return;
    data[0] = (unsigned long)width;
    data[1] = (unsigned long)height;
    /* _NET_WM_ICON is an array of CARD32 ARGB values, top-left first; the
     * high byte is alpha (network byte order as used by XImage). */
    for (int y = 0; y < height; y++) {
        unsigned char *row = base + (size_t)y * bpr;
        for (int x = 0; x < width; x++) {
            unsigned char *p = row + (size_t)x * spp;   /* R G B [A] */
            unsigned long alpha = (spp >= 4) ? p[3] : 255;
            data[2 + (size_t)y * width + x] =
                (alpha << 24) |
                ((unsigned long)p[0] << 16) |   /* R */
                ((unsigned long)p[1] << 8) |    /* G */
                (unsigned long)p[2];            /* B */
        }
    }

    const char *procName = [[[NSProcessInfo processInfo] processName] UTF8String];
    if (procName == NULL || procName[0] == '\0') {
        free(data);
        return;
    }

    SSDisplay *dpy = s_xOpenDisplay(NULL);
    if (dpy != NULL) {
        /* Suppress async X errors (e.g. a window closed between the tree walk
         * and the property write) for our short-lived connection only; the
         * default Xlib handler would exit the process. */
        SSXErrorHandler prevHandler = NULL;
        if (s_xSetErrorHandler != NULL) {
            prevHandler = s_xSetErrorHandler(SSIgnoreXErrors);
        }
        s_atomWmClass   = s_xInternAtom(dpy, "WM_CLASS", 0);
        s_atomNetWmIcon = s_xInternAtom(dpy, "_NET_WM_ICON", 0);
        s_atomCardinal  = s_xInternAtom(dpy, "CARDINAL", 0);
        SSXID root = s_xDefaultRootWindow(dpy);
        SSPublishRecurse(dpy, root, procName, data, (int)(nPixels + 2));
        s_xFlush(dpy);
        s_xCloseDisplay(dpy);
        if (prevHandler != NULL) {
            s_xSetErrorHandler(prevHandler);
        }
    }
    free(data);
}

#pragma mark - Installation

@implementation SSWindowIcon

+ (void)install {
    static BOOL sInstalled = NO;
    if (sInstalled) return;
    sInstalled = YES;

    NSNotificationCenter *nc = [NSNotificationCenter defaultCenter];
    [nc addObserver:self
           selector:@selector(iconDidBecomeKey:)
               name:NSWindowDidBecomeKeyNotification
             object:nil];
    [nc addObserver:self
           selector:@selector(iconAppDidFinishLaunching:)
               name:NSApplicationDidFinishLaunchingNotification
             object:nil];

    /* Publish immediately in case windows already exist. */
    SSPublishAppIcon();
}

+ (void)iconAppDidFinishLaunching:(NSNotification *)note {
    (void)note;
    SSPublishAppIcon();
    /* The backend may create windows lazily at first display; re-publish
     * shortly after so they get their icon too. */
    [self performSelector:@selector(iconRepublish)
               withObject:nil
               afterDelay:1.0];
}

+ (void)iconDidBecomeKey:(NSNotification *)note {
    (void)note;
    SSPublishAppIcon();
}

+ (void)iconRepublish {
    SSPublishAppIcon();
}

@end

#else

@implementation SSWindowIcon

+ (void)install {
    /* macOS/iOS handle the dock icon natively; nothing to do. */
}

@end

#endif
