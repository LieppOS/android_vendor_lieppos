# Semi - complete microG + Aurora Store (microg-common.mk). No personal apps,
# no F-Droid client (Aurora Store is the bundled app store).

$(call inherit-product, vendor/lieppos/flavors/microg-common.mk)

# Sub-screen power-saver (no full TinyDisplay renderer)
PRODUCT_PACKAGES += \
    TinyScreenService

PRODUCT_PRODUCT_PROPERTIES += \
    ro.lieppos.flavor=semi
