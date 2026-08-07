# GNUmakefile for SmallStep (Linux/GNUStep)

# Must be set before any include: framework.make registers rules using $(DERIVED_SOURCES_DIR)
# while parsing; a late assignment would not change those target names. `override` keeps
# rules.make from resetting this to derived_src.
override DERIVED_SOURCES := SmallStep/Sources/Core/.gnustep_derived

include $(GNUSTEP_MAKEFILES)/common.make

FRAMEWORK_NAME = SmallStep

SmallStep_HEADER_FILES_DIR = SmallStep/Headers

SmallStep_HEADER_FILES = \
	Core/SmallStep.h \
	Core/SSPlatformMacros.h \
	Core/SSPlatform.h \
	Core/SSFileSystem.h \
	Core/SSWindowStyle.h \
	Core/SSConcurrency.h \
	Core/SSFileDialog.h \
	Core/SSApplicationMenu.h \
	Core/SSAppDelegate.h \
	Core/SSHostApplication.h \
	Core/SSMainMenu.h \
	Core/SSAboutPanel.h \
	Core/CanvasView.h \
	Core/NSView+SSTag.h \
	Core/SSWindowIcon.h \
	Platform/Linux/SSLinuxPlatform.h

SmallStep_OBJC_FILES = \
	SmallStep/Sources/Core/SmallStep.m \
	SmallStep/Sources/Core/SSPlatform.m \
	SmallStep/Sources/Core/SSFileSystem.m \
	SmallStep/Sources/Core/SSWindowStyle.m \
	SmallStep/Sources/Core/SSConcurrency.m \
	SmallStep/Sources/Core/SSFileDialog.m \
	SmallStep/Sources/Core/SSApplicationMenu.m \
	SmallStep/Sources/Core/SSHostApplication.m \
	SmallStep/Sources/Core/SSMainMenu.m \
	SmallStep/Sources/Core/SSAboutPanel.m \
	SmallStep/Sources/Core/CanvasView.m \
	SmallStep/Sources/Core/NSView+SSTag.m \
	SmallStep/Sources/Core/SSWindowIcon.m \
	SmallStep/Sources/Platform/Linux/SSLinuxPlatform.m

SmallStep_INCLUDE_DIRS = -I. -ISmallStep/Headers/Core -ISmallStep/Headers/Platform/Linux
SmallStep_LIBRARIES_DEPEND_UPON = -lobjc -lgnustep-gui -lgnustep-base
SmallStep_ADDITIONAL_LDFLAGS = -lobjc

include $(GNUSTEP_MAKEFILES)/framework.make
