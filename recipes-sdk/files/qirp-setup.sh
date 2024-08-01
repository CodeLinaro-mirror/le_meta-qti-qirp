#!/bin/bash

# Copyright (c) 2023 Qualcomm Innovation Center, Inc. All rights reserved.
# SPDX-License-Identifier: BSD-3-Clause-Clear

OS_TYPE=""
OPKG_CONF="/etc/opkg/opkg.conf"
SDK_PATH="/usr/bin"
SDK_LD_LIBRARY_PATH="/usr/lib"
SDK_LD_LIBRARY_PATH_EX="/lib"
SDK_GST_PLUGIN_PATH="/usr/lib/gstreamer-1.0"
SDK_AMENT_PREFIX_PATH="/usr"

# get prefix
function get_prefix() {
    if [ $OS_TYPE == "LU" ]; then
        #echo "LU"
        echo
    else
        if [ `grep -c "sdk" $OPKG_CONF` -eq '0' ]; then
            #echo "sdk installed to /"
            echo
        else
            if [ `cat $OPKG_CONF | grep "sdk" | awk '{print $3}'` ]; then
                prefix=$(cat $OPKG_CONF | grep "sdk" | awk '{print $3}')
            fi
        fi
    fi
}

# check the device os type
function check_os_type() {
    if lsb_release -a 2>/dev/null | grep -q "Ubuntu"; then
        OS_TYPE="LU"
        #echo "OS type is $OS_TYPE"
    else
        OS_TYPE="LE"
        #echo "OS type is $OS_TYPE"
    fi
}


# only append for non-duplicates
function add_var() {
    if [[ ":${PATH}:" != *":${prefix}${SDK_PATH}:"* ]]; then
        if [ -n "$PATH" ]; then
            export PATH=${prefix}${SDK_PATH}:${PATH}
        else
            export PATH=${prefix}${SDK_PATH}
        fi
    fi

    if [[ ":${LD_LIBRARY_PATH}:" != *":${prefix}${SDK_LD_LIBRARY_PATH}:"* ]]; then
        if [ -n "$LD_LIBRARY_PATH" ]; then
            export LD_LIBRARY_PATH=${prefix}${SDK_LD_LIBRARY_PATH}:${prefix}${SDK_LD_LIBRARY_PATH_EX}:${LD_LIBRARY_PATH}
        else
            export LD_LIBRARY_PATH=${prefix}${SDK_LD_LIBRARY_PATH}:${prefix}${SDK_LD_LIBRARY_PATH_EX}
        fi
    fi

    if [[ ":${GST_PLUGIN_PATH}:" != *":${prefix}${SDK_GST_PLUGIN_PATH}:"* ]]; then
        if [ -n "$GST_PLUGIN_PATH" ]; then
            export GST_PLUGIN_PATH=${prefix}${SDK_GST_PLUGIN_PATH}:${GST_PLUGIN_PATH}
        else
            export GST_PLUGIN_PATH=${prefix}${SDK_GST_PLUGIN_PATH}
        fi
    fi

    if [[ ":${AMENT_PREFIX_PATH}:" != *":${prefix}${SDK_AMENT_PREFIX_PATH}:"* ]]; then
        if [ -n "$AMENT_PREFIX_PATH" ]; then
            export AMENT_PREFIX_PATH=${prefix}${SDK_AMENT_PREFIX_PATH}:${AMENT_PREFIX_PATH}
        else
            export AMENT_PREFIX_PATH=${prefix}${SDK_AMENT_PREFIX_PATH}
        fi
    fi
}

function main() {
    check_os_type
    get_prefix
    add_var
}

main "$@"
