# Pure Vanilla — no GMS, no microG, no app store. Just the LieppOS common base.
# Sub-screen kept off via the minimal power-saver (no full TinyDisplay renderer).

PRODUCT_PACKAGES += \
    TinyScreenService

# No microG here: keep restricted signature spoofing off even on userdebug,
# so a user-installed microG cannot spoof on this flavor.
PRODUCT_PRODUCT_PROPERTIES += \
    ro.lieppos.flavor=vanilla \
    ro.lieppos.microg_restricted_spoofing=false
