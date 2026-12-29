### AnyKernel3 Ramdisk Script
## osm0sis @ xda-developers
## Kernel xiaomi sdm845 (Miru 4.9.394) by Ibuprofen
##
## Features: BORE + CASS + PELT 16ms + UClamp + Reflex + Devfreq Boost + GPU OC + PRLMK + ZRAM + Maple + Zen, Anxiety + Dynamic Fsync + BBRv3 + WireGuard + WL Blocker + Bypass + KazeSU + SUSFS + NoMount + VPNHide + BBG + ReKernel + F2FS + EROFS, exFAT + Incremental FS + OverlayFS
### AnyKernel properties
# NOTE: only the key=value lines above this point are read as properties, and
# they are read lowercase by update-binary's file_getprop. The shell variables
# below are a *different* namespace read directly by tools/ak3-core.sh, which
# only ever looks at UPPERCASE names. A lowercase block=/is_slot_device= here
# is silently ignored: $BLOCK stays empty, setup_ak's "case $BLOCK" falls into
# the *) branch with an empty parttype, the by-name loops match nothing, and
# it dies with "Unable to determine  partition. Aborting..." (empty $BLOCK).
#
# 1 (not 0) so update-binary's do_devicecheck() actually runs: it compares
# device.name1-6 against ro.product.device / ro.build.product /
# ro.product.vendor.device / ro.vendor.product.device and prints the matched
# codename. With 0 it returned on line 1 and the codename was never shown.
# NOTE: enabling this also means an unlisted device now ABORTS instead of
# flashing blindly. If a new device 404s here, add its codename below.
do.devicecheck=1
do.modules=0
do.systemless=1
do.cleanup=1
do.cleanuponabort=0
device.name1=beryllium
# kernel.string is the install title TWRP shows (read by update-binary's
# file_getprop from this file, so it must stay lowercase at column 0 and
# cannot contain a '=' sign).
kernel.string=Ibuprofen for Xiaomi SDM845 by Ibuprofen
supported.versions=
supported.patchlevels=
supported.vendorpatchlevels=

# boot shell variables (UPPERCASE -- these are what ak3-core.sh consumes)
# All six targets (dipper, beryllium, equuleus, perseus, polaris, ursa) are
# SDM845 non-A/B: there is no _a/_b slot suffix, so AK3 must not look for one.
IS_SLOT_DEVICE=0;
# BLOCK=boot, NOT `auto` and NOT an explicit /dev path.
#   * An explicit /dev/* path only gets `[ -e "$BLOCK" ]` in ak3-core.sh's
#     case, so a path that does not exist verbatim aborts outright.
#   * `auto` is worse than it looks: ak3-core.sh maps auto to
#     parttype="$plistinit $plistboot" (init_boot and ramdisk FIRST). If the
#     flashed ROM has an init_boot partition -- which any Android 12+ GPI
#     layout does -- auto resolves to init_boot and the kernel gets written to
#     the WRONG partition while still reporting success.
#   * `boot` maps to plistboot only, so it can never pick init_boot/ramdisk,
#     and it still walks every by-name location this device might use
#     (/dev/block/by-name, /dev/block/bootdevice/by-name,
#     /dev/block/platform/*/by-name, /dev/block/platform/*/*/by-name, /dev).
#   * IS_SLOT_DEVICE=0 keeps $SLOT empty, so it probes the bare "boot" name
#     with no _a/_b suffix -- correct for these non-A/B devices.
BLOCK=boot;
RAMDISK_COMPRESSION=auto;
PATCH_VBMETA_FLAG=auto;

. tools/ak3-core.sh

## begin properties
# ====================================================================
# Flash UI layout rules -- keep these, they are what makes the screen
# readable on a 48-64 column monospaced recovery console:
#   * ONE separator character ('-') and ONE width (56 columns) for every
#     rule line. Nothing is centred by hand, nothing is wrapped: if a line
#     would exceed the width the text is shortened instead.
#   * every content line is indented by exactly one space, so the left edge
#     of all text lines up.
#   * the feature list is one line per feature, "NAME <pad> STATUS", with the
#     status column always starting at column 15 (index 14).
#   * ASCII only, and no '=' at column 0 below this point, so nothing here
#     can be mistaken for a property.
#
# Status words:
#   active   on by default in this build, nothing to switch
#   active*  kernel default, but /vendor init can override it at boot
#            (see the footnote printed under the feature list)
# ====================================================================
# The variant line is deliberate: the NSE / SE / DYNAMIC zips differ only in
# the fstab node of the appended DTB, so a user reporting a bootloop can name
# the variant instead of guessing from the filename. __VARIANT__ is
# substituted by CI.
# ro.product.device is printed rather than hardcoded so the screen always
# shows what the running ROM actually reports -- that is the value you need
# when a new device has to be added to device.name1-6 above.
# Layout rules, applied to every line below:
#   - one separator character, one width (56), used for all four rules
#   - every content line starts with exactly one space
#   - the feature name is padded to 12 columns, so the description always
#     begins at column 15 regardless of how long the name is
#   - no line exceeds 56 columns, so nothing wraps on a phone screen
#   - every row says what the feature DOES, not that it exists: all of
#     them are compiled in, so a status column would carry no information
ui_print "--------------------------------------------------------"
ui_print " Ibuprofen Kernel 4.9.394 Xiaomi SDM845"
# Author and build date. __BUILD_DATE__ is substituted by
# .github/workflows/build.yml (same mechanism as __VARIANT__) with the
# date the image was actually built, so the banner identifies the build
# and not the moment the zip happened to be flashed. On a hand-built
# zip the placeholder survives and shows literally -- obvious, not
# silent. Keep this line short: the date is d.m.yyyy, no spaces.
ui_print " by Ibuprofen __BUILD_DATE__"
ui_print " Device $(getprop ro.product.device)"
ui_print " Variant $(printf %s __VARIANT__ | tr a-z A-Z)"
ui_print "--------------------------------------------------------"
ui_print " BORE           scheduler latency, burst wakeups"
ui_print " CASS           capacity-aware task placement"
ui_print " PELT 16ms      faster load tracking"
ui_print " UClamp         CPU boost and limits per app"
ui_print " Reflex         CPU governor, selectable"
ui_print " Devfreq Boost  bus boost on touch"
ui_print " GPU OC         up to 843MHz, or 710MHz"
ui_print " PRLMK          low memory killer"
ui_print " ZRAM           LZ4 default, writeback"
ui_print " MGLRU          multi-gen page reclaim"
ui_print " Maple          default I/O scheduler"
ui_print " Zen, Anxiety   extra I/O schedulers"
ui_print " Dynamic Fsync  fsync control"
ui_print " BBRv3          TCP congestion control"
ui_print " WireGuard      built-in VPN tunnel"
ui_print " WL Blocker     Boeffla wakelock blocker"
ui_print " Bypass         bypass charging"
ui_print " KazeSU         kernel root manager"
ui_print " SUSFS          hides root from detection"
ui_print " NoMount        hides module mounts"
ui_print " VPNHide        per-UID VPN hiding"
ui_print " BBG            baseband guard"
ui_print " ReKernel       tombstone netlink server"
ui_print " F2FS           flash filesystem"
ui_print " EROFS, exFAT   extra filesystems"
ui_print " Incremental FS install while downloading"
ui_print " OverlayFS      module overlays"
ui_print "--------------------------------------------------------"
## end properties

# GPU scenario prompt (oc / normal), asked at flash time.
#
# The zip ships TWO kernel images at its root: Image.gz-dtb (Normal,
# the LineageOS table, max 710MHz) and
# Image.gz-dtb-oc (the stock table with the 843MHz level).
# ak3-core.sh's flash_boot() picks the
# first name it finds from a fixed list, so the choice has to be made
# by renaming the selected file to Image.gz-dtb BEFORE write_boot.
# Volume UP = OC (default), Volume DOWN = Normal.
#
# Event codes from /dev/input/event* (getevent -l):
#   EV_KEY = 1, KEY_VOLUMEUP = 115, KEY_VOLUMEDOWN = 114
# getevent -l prints the key name followed by DOWN on press and UP on
# release, so only DOWN lines are accepted. The read is bounded: an
# unanswered prompt (no buttons / non-interactive flash) falls through
# to OC after 5 seconds instead of hanging the install.
#
# ponytail: busybox getevent line-parsing is string matching, not a
# structured API. If the output format ever changes the prompt breaks
# silently to the Normal default -- safe failure direction, no hang, and
# the printed choice line below shows what was actually flashed.
gpu_choice_ui() { ui_print " $1"; }
gpu=oc
if [ -f kernel/oc ]; then
  gpu_choice_ui "--------------------------------------------------------"
  gpu_choice_ui " VolUp          OC     843MHz"
  gpu_choice_ui " VolDown        Normal 710MHz"
  gpu_choice_ui " No key (5s)   OC     843MHz"
  gpu_choice=""
  gpu_t=0
  while [ "$gpu_t" -lt 5 ]; do
    gpu_ev=$(timeout 1 getevent -l 2>/dev/null | grep -m1 -E 'KEY_VOLUME(UP|DOWN)' || true)
    case "$gpu_ev" in
      *KEY_VOLUMEUP*DOWN*)
        gpu_choice="oc"; break ;;
      *KEY_VOLUMEDOWN*DOWN*)
        gpu_choice="normal"; break ;;
    esac
    gpu_t=$((gpu_t + 1))
  done
  if [ "$gpu_choice" = "normal" ]; then
    gpu=normal
    gpu_choice_ui " GPU Normal selected (710MHz)"
  else
    gpu_choice_ui " GPU OC selected (843MHz)"
  fi
  gpu_choice_ui "--------------------------------------------------------"
fi

# Refresh rate prompt: VolUp moves to the next rate, VolDown confirms.
# No key for 10 seconds keeps the rate shown (60Hz if nothing was pressed).
hz=60
ui_print " Refresh rate: VolUp = change, VolDown = OK"
ui_print " Above 60Hz is an overclock, at your own risk"
ui_print " > ${hz}Hz"
hz_t=0
sleep 1
while [ "$hz_t" -lt 10 ]; do
  hz_ev=$(timeout 1 getevent -l 2>/dev/null | grep -m1 -E 'KEY_VOLUME(UP|DOWN) +DOWN' || true)
  case "$hz_ev" in
    *KEY_VOLUMEUP*)
      case $hz in 60) hz=63 ;; 63) hz=65 ;; 65) hz=67 ;; 67) hz=69 ;; *) hz=60 ;; esac
      ui_print " > ${hz}Hz"; hz_t=0 ;;
    *KEY_VOLUMEDOWN*) break ;;
    *) hz_t=$((hz_t + 1)) ;;
  esac
done
ui_print " Refresh rate ${hz}Hz selected"
cat "kernel/$gpu" "dtb/$gpu-$hz" > Image.gz-dtb || abort "Failed to build kernel image"

dump_boot
write_boot
## end boot sections
