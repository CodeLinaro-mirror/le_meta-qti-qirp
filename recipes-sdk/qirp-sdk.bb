#License applicable to the recipe file only,  not to the packages installed by this recipe.
LICENSE = "BSD-3-Clause-Clear"

inherit psdk-base psdk-package psdk-pickup

SRC_URI = "file://${@d.getVar('CONFIG_OSS_SELECT')}"
SRC_URI =+ "file://script_oss"

SDK_PN = "qirp_sdk"
PV = "1.2.1"

# DEPENDS += "qti-qim"
# DEPENDS += "qti-robotics"
