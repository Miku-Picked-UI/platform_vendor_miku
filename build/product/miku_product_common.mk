#
# Copyright (C) 2018 The Android Open Source Project
# Copyright (C) 2021-2022 Miku UI
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#      http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.
#

# Inherit from custom extra
$(call inherit-product-if-exists, vendor/extra/product.mk)

# Exclude repos from bp scanning
PRODUCT_SOURCE_ROOT_DIRS += -prebuilts/misc/protobuf_vendorcompat

# Inherit from our versioning
$(call inherit-product, vendor/miku/config/versioning.mk)

# Inherit from our overlay
$(call inherit-product, vendor/miku/config/overlay.mk)

# Sign for official build
ifeq ($(TARGET_FORCE_SIGN_CHECK),true)
$(call inherit-product, vendor/miku-secret/keys/sign.mk)
else
$(call inherit-product-if-exists, vendor/miku-secret/keys/sign.mk)
endif

ifneq ($(TARGET_DISABLE_EPPE),true)
# Require all requested packages to exist
$(call enforce-product-packages-exist-internal,$(lastword $(_include_stack)),product_manifest.xml rild Calendar Launcher3 Launcher3Go Launcher3QuickStep Launcher3QuickStepGo android.hidl.memory@1.0-impl.vendor vndk_apex_snapshot_package)
endif

# Applications
ifneq ($(TARGET_NO_GCAM),true)
    ifneq ($(wildcard vendor/miku/gcam/gcam.mk),)
        $(call inherit-product, vendor/miku/gcam/gcam.mk)
    else ifneq ($(TARGET_NO_APERTURE),true)
        PRODUCT_PACKAGES += Aperture
    else
        PRODUCT_PACKAGES += Camera2
    endif
else ifneq ($(TARGET_NO_APERTURE),true)
    PRODUCT_PACKAGES += Aperture
else
    PRODUCT_PACKAGES += Camera2
endif

# Miku UI Music Center
ifneq ($(TARGET_EXCLUDE_MUSIC_CENTER),true)
PRODUCT_PACKAGES += MikuUIMusicCenter
endif

PRODUCT_PACKAGES += \
    Gboard \
    LiveWallpapersPicker \
    MUBB \
    MikuLyricsStub \
    PartnerBookmarksProvider \
    ThemePicker \
    ThemesStub

# Lineage AudioFX
ifneq ($(TARGET_EXCLUDES_AUDIOFX),true)
PRODUCT_PACKAGES += \
    AudioFX
endif

# Fingerprint icons for under-display sensors (Evolution X), see vendor/miku/udfps_icons
PRODUCT_PACKAGES += \
    UdfpsIcons

# Selectable emoji styles
$(call inherit-product, vendor/miku/emoji/emoji.mk)

# AxionFx audio effects (AxionOS), with Clarity and Dynamic System
-include packages/apps/AxionFx/config.mk

# Dynamic island: OneUisland (settings app; the island runs in SystemUI).
# Source: vendor/miku/oneuisland/src, synced from csabaikende-ctrl/OneUisland.
PRODUCT_PACKAGES += \
    OneUisland

# Game Space (Evolution X / chaldeaprjkt): in-game overlay bar, driven by
# GameManagerService's GAME_START/GAME_STOP broadcasts. See packages/apps/GameSpace.
PRODUCT_PACKAGES += \
    GameSpace

# Bootanimation
PRODUCT_PACKAGES += \
    bootanimation.zip \
    bootanimation-dark.zip

# [Miku-Picked UI] Boot animation picker: bundled styles
PRODUCT_PACKAGES += \
    picked_bootanim_pulse \
    picked_bootanim_orbit \
    picked_bootanim_glitch

# [Miku-Picked UI] Reactive live wallpaper, depth wallpaper cut-out (picked/depth_cutout)
PRODUCT_PACKAGES += \
    PickedReactiveWallpaper \
    PickedDepthCutout

# [PenguinOS] Penguin Laboratory (picked/penguin_laboratory), opened from Picked features
PRODUCT_PACKAGES += \
    PenguinLaboratory

# [PenguinOS] PenguinDex (picked/penguin_dex): DeX's touchpad and Control Centre; its dock and
# Launchpad are built into Launcher3 (PenguinDexLauncher)
PRODUCT_PACKAGES += \
    PenguinDex

# [Miku-Picked UI] AirPods controls in Settings' device details (picked/airpods, GPL-3.0,
# protocol from LibrePods)
PRODUCT_PACKAGES += \
    PickedPods

# [Miku-Picked UI] Lyrics: full-screen synced lyrics (lrclib.net) over the album art for the
# active player, Spotify included; opened from SystemUI's Now Bar, also on the lock screen
PRODUCT_PACKAGES += \
    PickedLyrics

# [Miku-Picked UI] Speaker Calibrator: measures a speaker with the phone mic, writes an
# AxionFx preset (picked/speaker_cal)
PRODUCT_PACKAGES += \
    PickedSpeakerCal

# Charger mode images
PRODUCT_PACKAGES += \
    charger_res_images \
    product_charger_res_images

# Ringtone
PRODUCT_COPY_FILES += \
    vendor/miku/ringtone/miku_secret.ogg:$(TARGET_COPY_OUT_PRODUCT)/media/audio/ringtones/miku_secret.ogg \
    vendor/miku/ringtone/miku_deep_sea_girl.ogg:$(TARGET_COPY_OUT_PRODUCT)/media/audio/ringtones/miku_deep_sea_girl.ogg \
    vendor/miku/ringtone/miku_noti_msg.ogg:$(TARGET_COPY_OUT_PRODUCT)/media/audio/notifications/miku_noti_msg.ogg

PRODUCT_PRODUCT_PROPERTIES += \
    ro.config.ringtone=miku_secret.ogg \
    ro.config.notification_sound=miku_noti_msg.ogg

# Performance Mode
PRODUCT_COPY_FILES += \
    vendor/miku/prebuilt/common/etc/init/init.miku.performance_mode.rc:$(TARGET_COPY_OUT_SYSTEM)/etc/init/init.miku.performance_mode.rc

# Miku-Picked UI: system-wide Liquid Glass (renderengine, from PenguinOS) on by default;
# Settings > Picked features turns it off or changes the refraction.
PRODUCT_PRODUCT_PROPERTIES += \
    persist.sys.penguin.liquid_glass=1 \
    persist.sys.penguin.liquid_glass_refraction=60 \
    persist.sys.penguin.liquid_glass_style=ios

# Optional private assets (ColorOS animations, Liquid Glass glyphs), only when
# vendor/penguin-assets-extra is synced (manifesto/local_manifests/penguin-assets-extra.xml).
-include vendor/penguin-assets-extra/product.mk

# ColorCC panel style (by Guest), part of vendor/miku. SystemUI's qs-control-centre
# branch links its panel; this adds the ColorCC strings app (package dev.colorcc).
include vendor/miku/colorcc/product.mk

# Miku-Picked UI: GPU driver switch helper (Picked features), for kernels with
# FlopKernel's Mali KMD selector
PRODUCT_PACKAGES += \
    picked_mali_switch

# Miku-Picked UI: custom emoji font directory
PRODUCT_COPY_FILES += \
    vendor/miku/prebuilt/common/etc/init/init.picked.rc:$(TARGET_COPY_OUT_SYSTEM)/etc/init/init.picked.rc

# Enable Material Design 3 ExpressiveAdd commentMore actions
PRODUCT_PRODUCT_PROPERTIES += \
    is_expressive_design_enabled=true

# MikuWallpapers
PRODUCT_PACKAGES += \
    MikuWallpapers

# ThemeOverlays
include packages/overlays/Themes/themes.mk

# Do not include art debug targets
PRODUCT_ART_TARGET_INCLUDE_DEBUG_BUILD := false

# Strip the local variable table and the local variable type table to reduce
# the size of the system image. This has no bearing on stack traces, but will
# leave less information available via JDWP.
PRODUCT_MINIMIZE_JAVA_DEBUG_INFO := true

# Enable whole-program R8 Java optimizations for SystemUI and system_server,
# but also allow explicit overriding for testing and development.
SYSTEM_OPTIMIZE_JAVA ?= true
SYSTEMUI_OPTIMIZE_JAVA ?= true

# SystemUI
PRODUCT_DEXPREOPT_SPEED_APPS += \
    SystemUI

PRODUCT_SYSTEM_DEFAULT_PROPERTIES += \
    dalvik.vm.systemuicompilerfilter=speed

ifeq ($(TARGET_BUILD_VARIANT),userdebug)
PRODUCT_SYSTEM_DEFAULT_PROPERTIES += \
    debug.sf.enable_transaction_tracing=false
endif

# Compile everything
PRODUCT_DEX_PREOPT_DEFAULT_COMPILER_FILTER := everything

# Disable extra StrictMode features on all non-engineering builds
PRODUCT_SYSTEM_DEFAULT_PROPERTIES += persist.sys.strictmode.disable=true

# Boost Framework
ifneq ($(TARGET_MIKU_BOOST_FRAMEWORK_PLATFORM),)
$(call inherit-product, device/qcom/perf/BoostFramework.mk)
endif
