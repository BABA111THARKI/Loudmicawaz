TARGET := iphone:clang:latest:11.0
ARCHS = arm64
INSTALL_TARGET_PROCESSES = mediaserverd

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = Loudmicawaz

Loudmicawaz_FILES = Tweak.xm
Loudmicawaz_FRAMEWORKS = AudioToolbox
Loudmicawaz_CFLAGS = -fobjc-arc

include $(THEOS_MAKE_PATH)/tweak.mk
