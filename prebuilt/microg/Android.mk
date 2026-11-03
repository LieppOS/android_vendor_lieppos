#
# microG (official, unmodified, microG-signed releases; see ../prebuilts.lock).
# Modelled on lineageos4microg/android_vendor_partner_gms. Module names are
# LieppOS-specific so a tree that also carries vendor/partner_gms cannot end up
# with two copies; the partner_gms names are listed in LOCAL_OVERRIDES_PACKAGES.
#
# The APKs are fetched by vendor/lieppos/tools/fetch-prebuilts.sh. Modules are
# only defined when the verified payload is present, so flavors without microG
# never need the download; flavors/microg-common.mk fails early otherwise.
#
LOCAL_PATH := $(call my-dir)

ifneq ($(wildcard $(LOCAL_PATH)/GmsCore.apk),)

include $(CLEAR_VARS)
LOCAL_MODULE := MicroGGmsCore
LOCAL_MODULE_STEM := GmsCore
LOCAL_SRC_FILES := GmsCore.apk
LOCAL_MODULE_CLASS := APPS
LOCAL_MODULE_SUFFIX := $(COMMON_ANDROID_PACKAGE_SUFFIX)
LOCAL_CERTIFICATE := PRESIGNED
LOCAL_PRODUCT_MODULE := true
LOCAL_PRIVILEGED_MODULE := true
LOCAL_DEX_PREOPT := false
LOCAL_REPLACE_PREBUILT_APK_INSTALLED := $(LOCAL_PATH)/GmsCore.apk
LOCAL_USES_LIBRARIES := com.android.location.provider
LOCAL_OPTIONAL_USES_LIBRARIES := org.apache.http.legacy androidx.window.extensions androidx.window.sidecar
LOCAL_OVERRIDES_PACKAGES := GmsCore com.qualcomm.location
LOCAL_REQUIRED_MODULES := \
    privapp-permissions-com.google.android.gms.xml \
    default-permissions-com.google.android.gms.xml \
    sysconfig-com.google.android.gms.xml \
    lieppos-microg-settings.xml
include $(BUILD_PREBUILT)

include $(CLEAR_VARS)
LOCAL_MODULE := privapp-permissions-com.google.android.gms.xml
LOCAL_MODULE_CLASS := ETC
LOCAL_PRODUCT_MODULE := true
LOCAL_MODULE_RELATIVE_PATH := permissions
LOCAL_SRC_FILES := $(LOCAL_MODULE)
include $(BUILD_PREBUILT)

include $(CLEAR_VARS)
LOCAL_MODULE := default-permissions-com.google.android.gms.xml
LOCAL_MODULE_CLASS := ETC
LOCAL_PRODUCT_MODULE := true
LOCAL_MODULE_RELATIVE_PATH := default-permissions
LOCAL_SRC_FILES := $(LOCAL_MODULE)
include $(BUILD_PREBUILT)

include $(CLEAR_VARS)
LOCAL_MODULE := sysconfig-com.google.android.gms.xml
LOCAL_MODULE_CLASS := ETC
LOCAL_PRODUCT_MODULE := true
LOCAL_MODULE_RELATIVE_PATH := sysconfig
LOCAL_SRC_FILES := $(LOCAL_MODULE)
include $(BUILD_PREBUILT)

# ROM defaults read by microG's SettingsProvider from
# /product/etc/com.google.android.gms/settings.xml (it prefers this
# package-specific file over the shared /product/etc/microg.xml).
include $(CLEAR_VARS)
LOCAL_MODULE := lieppos-microg-settings.xml
LOCAL_MODULE_STEM := settings.xml
LOCAL_MODULE_CLASS := ETC
LOCAL_PRODUCT_MODULE := true
LOCAL_MODULE_RELATIVE_PATH := com.google.android.gms
LOCAL_SRC_FILES := settings.xml
include $(BUILD_PREBUILT)

endif # GmsCore.apk

ifneq ($(wildcard $(LOCAL_PATH)/FakeStore.apk),)

# microG Companion (com.android.vending), formerly FakeStore.
include $(CLEAR_VARS)
LOCAL_MODULE := MicroGCompanion
LOCAL_MODULE_STEM := FakeStore
LOCAL_SRC_FILES := FakeStore.apk
LOCAL_MODULE_CLASS := APPS
LOCAL_MODULE_SUFFIX := $(COMMON_ANDROID_PACKAGE_SUFFIX)
LOCAL_CERTIFICATE := PRESIGNED
LOCAL_PRODUCT_MODULE := true
LOCAL_PRIVILEGED_MODULE := true
LOCAL_DEX_PREOPT := false
LOCAL_REPLACE_PREBUILT_APK_INSTALLED := $(LOCAL_PATH)/FakeStore.apk
LOCAL_OPTIONAL_USES_LIBRARIES := androidx.window.extensions androidx.window.sidecar
LOCAL_OVERRIDES_PACKAGES := FakeStore
LOCAL_REQUIRED_MODULES := \
    privapp-permissions-com.android.vending.xml \
    default-permissions-com.android.vending.xml
include $(BUILD_PREBUILT)

include $(CLEAR_VARS)
LOCAL_MODULE := privapp-permissions-com.android.vending.xml
LOCAL_MODULE_CLASS := ETC
LOCAL_PRODUCT_MODULE := true
LOCAL_MODULE_RELATIVE_PATH := permissions
LOCAL_SRC_FILES := $(LOCAL_MODULE)
include $(BUILD_PREBUILT)

include $(CLEAR_VARS)
LOCAL_MODULE := default-permissions-com.android.vending.xml
LOCAL_MODULE_CLASS := ETC
LOCAL_PRODUCT_MODULE := true
LOCAL_MODULE_RELATIVE_PATH := default-permissions
LOCAL_SRC_FILES := $(LOCAL_MODULE)
include $(BUILD_PREBUILT)

endif # FakeStore.apk

ifneq ($(wildcard $(LOCAL_PATH)/GsfProxy.apk),)

# Legacy GCM (C2DM) compatibility; requests no privileged permissions.
include $(CLEAR_VARS)
LOCAL_MODULE := MicroGGsfProxy
LOCAL_MODULE_STEM := GsfProxy
LOCAL_SRC_FILES := GsfProxy.apk
LOCAL_MODULE_CLASS := APPS
LOCAL_MODULE_SUFFIX := $(COMMON_ANDROID_PACKAGE_SUFFIX)
LOCAL_CERTIFICATE := PRESIGNED
LOCAL_PRODUCT_MODULE := true
LOCAL_DEX_PREOPT := false
LOCAL_REPLACE_PREBUILT_APK_INSTALLED := $(LOCAL_PATH)/GsfProxy.apk
LOCAL_OVERRIDES_PACKAGES := GsfProxy
include $(BUILD_PREBUILT)

endif # GsfProxy.apk
