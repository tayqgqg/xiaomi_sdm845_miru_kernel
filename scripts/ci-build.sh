#!/usr/bin/env bash
# Build once, then pack NSE / SE / DYNAMIC zips, each with 843, 820, 805 and 710MHz DTBs.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

export ARCH=arm64 SUBARCH=arm64
KMAKE=(make O=out ARCH=arm64 LLVM=1 LLVM_IAS=1 CC=clang LD=ld.lld AR=llvm-ar NM=llvm-nm
       OBJCOPY=llvm-objcopy OBJDUMP=llvm-objdump STRIP=llvm-strip HOSTCC=gcc HOSTCXX=g++
       CROSS_COMPILE=aarch64-linux-gnu- CROSS_COMPILE_ARM32=arm-linux-gnueabi-
       CLANG_TRIPLE=aarch64-linux-gnu- -j"$(nproc)")
DTS=arch/arm64/boot/dts/qcom
GPU=$DTS/xiaomi-gpu-variant.dtsi
AK3_COMMIT=c072981

"${KMAKE[@]}" beryllium_defconfig
for s in KSU KSU_SUSFS WIREGUARD CPU_FREQ_GOV_REFLEX NOMOUNT VPNHIDE REKERNEL TCP_CONG_BBR; do
    grep -q "^CONFIG_$s=y" out/.config || { echo "::error::CONFIG_$s missing"; exit 1; }
done
"${KMAKE[@]}"

rm -rf AnyKernel3 dist
git clone -q https://github.com/osm0sis/AnyKernel3.git AnyKernel3
git -C AnyKernel3 checkout -q --detach "$AK3_COMMIT"
grep -q 'splitfail=1;;' AnyKernel3/tools/ak3-core.sh
rm -rf AnyKernel3/images AnyKernel3/.git AnyKernel3/README.md
mkdir -p dist

cp "$GPU" /tmp/gpu-variant.orig
dtb_image() { # <output>
    rm -rf out/arch/arm64/boot/dts out/arch/arm64/boot/Image.gz-dtb
    "${KMAKE[@]}" Image.gz-dtb
    cp out/arch/arm64/boot/Image.gz-dtb "$1"
}

for variant in DYNAMIC NSE SE; do
    case $variant in
        NSE) fstab=patches/fstab/sdm845-xiaomi-common_non_system_ext.patch ;;
        SE)  fstab=patches/fstab/sdm845-xiaomi-common_system_ext.patch ;;
        *)   fstab= ;;
    esac
    [ -z "$fstab" ] || patch -p1 < "$fstab"
    rm -rf pack && cp -r AnyKernel3 pack
    dtb_image pack/Image.gz-dtb-843
    for gpu in 820 805 710; do
        table=$gpu
        [ $gpu != 710 ] || table=normal
        echo "#include \"dt-variants/gpu-$table.dtsi\"" > "$GPU"
        dtb_image pack/Image.gz-dtb-$gpu
    done
    cp /tmp/gpu-variant.orig "$GPU"
    for gpu in 843 820 805 710; do
        python3 scripts/check_device_dtb.py pack/Image.gz-dtb-$gpu beryllium "${variant,,}"
        # One shared kernel, one DTB blob per GPU table; the installer joins them.
        python3 scripts/split_dtb.py pack/Image.gz-dtb-$gpu pack $gpu
        rm pack/Image.gz-dtb-$gpu
    done
    [ -z "$fstab" ] || patch -p1 -R < "$fstab"

    sed -e "s/__VARIANT__/$variant/g" -e "s/__BUILD_DATE__/$(date -u +%d.%m.%Y)/g" \
        -e "s/^kernel.string=.*/kernel.string=Ibuprofen Kernel for beryllium - $variant/" \
        anykernel/anykernel.sh > pack/anykernel.sh
    sh -n pack/anykernel.sh
    (cd pack && zip -qr9 "../dist/Ibuprofen-beryllium-$variant-$(date -u +%Y%m%d-%H%M).zip" .)
done
ls -la dist
