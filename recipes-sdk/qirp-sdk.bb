#License applicable to the recipe file only,  not to the packages installed by this recipe.
LICENSE = "BSD-3-Clause-Clear"

inherit psdk-base psdk-package psdk-pickup psdk-sample

SRC_URI = "file://${@d.getVar('CONFIG_SELECT')}"
SRC_URI =+ "file://install.sh"
SRC_URI =+ "file://uninstall.sh"

# The path infos of qirp content
SAMPLES_PATH = "${TOPDIR}/workspace/src/vendor/qcom/opensource/qirp-oss"
TOOLCHAIN_PATH = "${TOPDIR}/deploy/sdk"
SETUP_PATH = "${FILE_DIRNAME}/files/setup.sh"

# The name and version of qirp SDK artifact
SDK_PN = "qirp-sdk"
PV = "1.0.0"

DEPENDS += "robotics-sample"

# The functionality of qirp SDK
# DEPENDS += "${@bb.utils.contains_any('MACHINE', 'qcm6490', 'qti-qim', "", d)}"
# DEPENDS += "${@bb.utils.contains_any('MACHINE', '', 'qti-robotics', "", d)}"
