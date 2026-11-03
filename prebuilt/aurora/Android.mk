#
# Aurora Store (official developer-signed "vanilla" release; see ../prebuilts.lock).
# Regular (non-privileged) product app: it installs through the normal
# PackageInstaller session flow with user confirmation, and can update apps it
# installed itself (UPDATE_PACKAGES_WITHOUT_USER_ACTION). No INSTALL_PACKAGES.
#
LOCAL_PATH := $(call my-dir)

ifneq ($(wildcard $(LOCAL_PATH)/AuroraStore.apk),)
include $(CLEAR_VARS)
LOCAL_MODULE := AuroraStore
LOCAL_SRC_FILES := AuroraStore.apk
LOCAL_MODULE_CLASS := APPS
LOCAL_MODULE_SUFFIX := $(COMMON_ANDROID_PACKAGE_SUFFIX)
LOCAL_CERTIFICATE := PRESIGNED
LOCAL_PRODUCT_MODULE := true
LOCAL_DEX_PREOPT := false
LOCAL_REPLACE_PREBUILT_APK_INSTALLED := $(LOCAL_PATH)/AuroraStore.apk
LOCAL_OPTIONAL_USES_LIBRARIES := androidx.window.extensions androidx.window.sidecar
include $(BUILD_PREBUILT)
endif
