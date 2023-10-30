#!/bin/bash

# Copyright (c) 2023 Qualcomm Innovation Center, Inc. All rights reserved.
# SPDX-License-Identifier: BSD-3-Clause-Clear

SDK_NAME="QIRP_SDK"

REMOVE_PKGS=()
SDK_INSTALL_PATH="$1"
PKG_LIST_DIR="$SDK_INSTALL_PATH/data/var/lib/sdk"
PKG_LIST_FILE="$PKG_LIST_DIR/$SDK_NAME.list"
OPKG_CONF="/etc/opkg/opkg.conf"
SETUP_PATH="/etc/profile.d"
SETUP_SCRIPT_FILE="qirp-setup.sh"
PICKUP_FILE_OSS="$1/data/pickup_files_list_oss"
PICKUP_FILE_PROP="$1/data/pickup_files_list_prop"
OS_TYPE=""

# check permission for execute this script
function check_permission() {
    if [ "$(whoami)" != "root" ]; then
        echo "ERROR: need root permission"
        exit 1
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

# remove the extra sdk config on device
function rm_extra_config() {
    if [ ! -e "$PICKUP_FILE_OSS" -a ! -e "$PICKUP_FILE_PROP" ]; then
        rm -rf $SETUP_PATH/$SETUP_SCRIPT_FILE
        if [ $OS_TYPE == "LE" ]; then
            sed -i '/sdk/'d $OPKG_CONF
        fi
        rm -rf $SDK_INSTALL_PATH
    fi
}

# check the specific sdk dest on opkg.conf if existed
function check_install_dest() {
    if [ $OS_TYPE == "LU" ]; then
        echo "OS_TYPE= $OS_TYPE" 
        echo ""
    else
        if [ `grep -c "sdk" $OPKG_CONF` -eq '0' ]; then
            echo "#################################################################"
            echo "# sdk installed on /                                            #"
            echo "# removing.........                                             #"
            echo "#################################################################"
            echo
        else
            if [ -z $SDK_INSTALL_PATH ]; then
                echo "##########################################################################################"
                echo "# sdk installed on specified path, pls add the installed path when exec uninstall script #"
                echo "# usage example:                                                                         #"
                echo "#     ./uninstall /data/sdk                                                              #"
                echo "##########################################################################################"
                exit
            fi
            echo "##################################################################"
            echo "# removing.........                                              #"
            echo "##################################################################"
            echo
        fi
    fi
}

function main() {
    echo ">>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>"
    echo ">>> Uninstall scripts for $SDK_NAME"
    echo "<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<"
    echo


    check_permission
    check_os_type
    check_install_dest
    if [ ! -f $PKG_LIST_FILE ]; then
        echo "ERROR: $SDK_NAME has not installed"
        exit 1
    fi

    if [ $OS_TYPE == "LU" ]; then
        uninstall_command="dpkg -r --force-depends"
    else
        uninstall_command="opkg remove --force-depends --force-remove"
    fi

    for pkg in `cat $PKG_LIST_FILE`; do
        REMOVE_PKGS="$REMOVE_PKGS $pkg"
    done

    for PKG_FILE in $REMOVE_PKGS; do
        $uninstall_command $PKG_FILE
    done

    rm -rf $PKG_LIST_FILE
    rm -rf $PICKUP_FILE_OSS
    rm_extra_config
}

main "$@"
