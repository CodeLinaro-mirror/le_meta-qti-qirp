#License applicable to the recipe file only,  not to the packages installed by this recipe.
LICENSE = "BSD-3-Clause-Clear"

inherit psdk-base psdk-package psdk-pickup

CONFIGFILE = "${@d.getVar('CONFIG_SELECT')}"
SRC_URI = "file://${@d.getVar('CONFIG_SELECT')}"
SRC_URI =+ "file://install.sh"
SRC_URI =+ "file://uninstall.sh"
SRC_URI =+ "file://qirp-setup.sh"
SRC_URI =+ "file://qirp-upgrade.sh"

# The path infos of qirp content
OSS_CHANNEL_FLAG = "${@bb.utils.contains_any('BBFILE_COLLECTIONS', 'qti-robotics-prop', 'false', 'true', d)}"
TOOLCHAIN_PATH = "${DEPLOY_DIR}/sdk"
SETUP_PATH = "${FILE_DIRNAME}/files/setup.sh"

# The name and version of qirp SDK artifact
SDK_PN = "qirp-sdk"
PV = "2.0.0"

# The functionality of qirp SDK
DEPENDS:append = " \
    jq-native \
    git-native \
    qti-qirf \
    qti-qnn \
    qti-qim-product-sdk \
    "

DEPENDS:remove:qcom-base-bsp = " \
    qti-qnn \
    qti-qim-product-sdk \
    "

DEPENDS:remove:kalama = " \
    qti-qim-product-sdk \
    "

# The runtime dependency for qirp sdk sample
RDEPENDS:${PN} = "qirf-sdk"
INHIBIT_SYSROOT_STRIP = "1"
EXCLUDE_FROM_SHLIBS = "1"
INHIBIT_PACKAGE_DEBUG_SPLIT = "1"
INHIBIT_PACKAGE_STRIP = "1"

do_fix_hexagon(){
    cd ${D}/opt/qcom/qirp-sdk/lib/aarch64-oe-linux-gcc11.2/
    ln -sf ../hexagon-v73/unsigned/libQnnHtpV73.so libQnnHtpV73.so
    ln -sf ../hexagon-v73/unsigned/libQnnHtpV73Skel.so libQnnHtpV73Skel.so
}
do_install[postfuncs] += "do_fix_hexagon"