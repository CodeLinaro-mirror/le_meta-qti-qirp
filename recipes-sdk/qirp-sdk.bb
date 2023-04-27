#License applicable to the recipe file only,  not to the packages installed by this recipe.
LICENSE = "BSD-3-Clause-Clear"

inherit psdk-base psdk-package psdk-pickup

SRC_URI = "file://config_oss.json"
SRC_URI =+ "file://script_oss"

# DEPENDS += "qti-qim"
# DEPENDS += "qti-robotics"

SDK_PN = "qirp_sdk"
