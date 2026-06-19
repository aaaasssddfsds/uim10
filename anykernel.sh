# AnyKernel3 Ramdisk Mod Script
# osm0sis @ xda-developers

## AnyKernel setup
# begin properties
properties() { '
do.devicecheck=1
do.modules=0
do.systemless=1
do.cleanup=1
do.cleanuponabort=0
device.name1=umi
device.name2=umiin
supported.versions=12 - 13
supported.patchlevels=
'; } # end properties

# shell variables
block=boot;
is_slot_device=auto;
ramdisk_compression=auto;
patch_vbmeta_flag=auto;
no_block_display=1

## AnyKernel methods (DO NOT CHANGE)
# import patching functions/variables - see for reference
. tools/ak3-core.sh;

## Kernel flash logic
# 检测 ROM 类型
userflavor="$(file_getprop /system/build.prop "ro.build.flavor")";
case "$userflavor" in
    missi-user|missi_phoneext4_cn-user|missi_phone_cn-user|qssi-user)
        os="miui"; os_string="MIUI/HyperOS ROM";;
    *)
        os="aosp"; os_string="AOSP-based ROM";;
esac;
ui_print "  -> Detected: $os_string";
ui_print "  -> Device: umi (Xiaomi 10)";

# 移动内核镜像到 AnyKernel3 根目录
if [ -f $home/kernels/Image ]; then
    mv $home/kernels/Image $home/Image;
elif [ -f $home/kernels/Image.gz ]; then
    mv $home/kernels/Image.gz $home/Image.gz;
fi;

# 如果有 DTB 文件也一并处理
if [ -f $home/kernels/dtb ]; then
    mv $home/kernels/dtb $home/dtb;
fi;

## AnyKernel boot install
split_boot;

flash_boot;
## end boot install
