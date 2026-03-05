# SmallStepLib unit tests
# Build from SmallStepLib root: make -f Tests/GNUmakefile
# Run: ./Tests/obj/test_SSAboutPanel

include $(GNUSTEP_MAKEFILES)/common.make

TOOL_NAME = test_SSAboutPanel
test_SSAboutPanel_OBJC_FILES = SSAboutPanelTests.m
test_SSAboutPanel_INCLUDE_DIRS = -I.. -I../SmallStep/Core -I../SmallStep/Platform/Linux
test_SSAboutPanel_TOOL_LIBS = -lSmallStep -lgnustep-gui -lgnustep-base -lobjc
test_SSAboutPanel_LDFLAGS = -L../obj -L../SmallStep.framework/Versions/0

before-all::
	$(MAKE) -C ..

include $(GNUSTEP_MAKEFILES)/tool.make
