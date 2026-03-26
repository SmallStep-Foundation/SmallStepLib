# SmallStepLib unit tests
# Build from SmallStepLib: make -f Tests/GNUmakefile
# Or: cd Tests && make
# Run: ./Tests/obj/test_SmallStepLib (or cd Tests/obj && ./test_SmallStepLib)

include $(GNUSTEP_MAKEFILES)/common.make

TOOL_NAME = test_SmallStepLib
test_SmallStepLib_OBJC_FILES = SSAboutPanelTests.m
test_SmallStepLib_INCLUDE_DIRS = -I. -I.. -I../SmallStep/Headers/Core -I../SmallStep/Headers/Platform/Linux
test_SmallStepLib_TOOL_LIBS = -lSmallStep -lgnustep-gui -lgnustep-base -lobjc
test_SmallStepLib_LDFLAGS = -L../obj -L../SmallStep.framework/Versions/0 -Wl,--allow-shlib-undefined -Wl,-rpath,'$$ORIGIN/../../SmallStep.framework/Versions/0'

# Build framework when run from SmallStepLib (make -f Tests/GNUmakefile): . is SmallStepLib.
# When run from Tests/ (make): .. is SmallStepLib.
SMALLSTEPLIB_DIR = $(shell if [ -f ../SmallStep/Headers/Core/SSFileSystem.h ]; then echo ..; else echo .; fi)
before-all::
	$(MAKE) -C $(SMALLSTEPLIB_DIR)

include $(GNUSTEP_MAKEFILES)/tool.make

all:: test_SmallStepLib
