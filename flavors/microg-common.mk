# Complete microG package set - inherited by the microG flavors (personal and
# semi, both for the GSI products and the device builds via
# config/common_full_phone.mk).
#
#   microG Services (GmsCore)   com.google.android.gms   product/priv-app
#   microG Companion            com.android.vending      product/priv-app
#   GsfProxy                    com.google.android.gsf   product/app
#   Aurora Store                com.aurora.store         product/app (not privileged)
#
# Official upstream releases, pinned and signature-verified in
# prebuilt/prebuilts.lock; fetch them with
#   vendor/lieppos/tools/fetch-prebuilts.sh microg aurora
# (lineage-24.0/build.sh does this automatically).
#
# Network location is microG's built-in provider (beaconDB preselected,
# online lookups opt-in). Legacy UnifiedNlp backends, the standalone DroidGuard
# Helper and F-Droid clients are intentionally not shipped. microG's ROM
# defaults (prebuilt/microg/settings.xml) keep check-in, Cloud Messaging,
# SafetyNet/DroidGuard and every Play/online service off until the user opts in.
#
# Signature spoofing is the restricted LineageOS implementation (only
# com.google.android.gms / com.android.vending, only when signed with the
# microG release key, only with the genuine Google fake-signature), gated on
# ro.lieppos.microg_restricted_spoofing: see the platform_frameworks_base
# patches. Non-microG flavors set the property to false.

LIEPPOS_MICROG_PREBUILTS := \
    vendor/lieppos/prebuilt/microg/GmsCore.apk \
    vendor/lieppos/prebuilt/microg/FakeStore.apk \
    vendor/lieppos/prebuilt/microg/GsfProxy.apk \
    vendor/lieppos/prebuilt/aurora/AuroraStore.apk
LIEPPOS_MICROG_MISSING := $(filter-out $(wildcard $(LIEPPOS_MICROG_PREBUILTS)),$(LIEPPOS_MICROG_PREBUILTS))
ifneq ($(LIEPPOS_MICROG_MISSING),)
$(error LieppOS microG flavor: missing $(LIEPPOS_MICROG_MISSING). Run: vendor/lieppos/tools/fetch-prebuilts.sh microg aurora)
endif

PRODUCT_PACKAGES += \
    MicroGGmsCore \
    MicroGCompanion \
    MicroGGsfProxy \
    AuroraStore

PRODUCT_PRODUCT_PROPERTIES += \
    ro.lieppos.microg_restricted_spoofing=true
