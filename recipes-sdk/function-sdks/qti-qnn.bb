inherit psdk-extract

# License applies to this recipe code, not to the packages installed by this recipe
LICENSE = "BSD-3-clause-clear"

# the information of function sdk package(s)
CONFIGFILE = "${@d.getVar('CONFIG_SELECT')}"

# qnn-sdk should be downloaded before compiling this recipe,
# this recipe will unpack qnn-sdk zip, and pick up the files we needed.
SDKSPATH = "${QIRP_TOP_DIR}/function-sdk/qnn-sdk/qnn-sdk*.zip"

