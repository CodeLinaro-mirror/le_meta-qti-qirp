#!/bin/bash

# Copyright (c) 2023 Qualcomm Innovation Center, Inc. All rights reserved.
# SPDX-License-Identifier: BSD-3-Clause-Clear


# On LE SP, SDK install support 2 options
# 1.Install to / , dm-verity need disable and need remount / to RW.
# 2.Install to RW specify path, such as /data.


SDK_NAME="QIRP_SDK"
SDK_INSTALL_PATH="$1"
FOUND_PKGS=()
PKG_LIST_DIR="$SDK_INSTALL_PATH/data/var/lib/sdk"
PKG_LIST_FILE="$PKG_LIST_DIR/$SDK_NAME.list"
OPKG_CONF="/etc/opkg/opkg.conf"
SETUP_PATH="/etc/profile.d"
SETUP_SCRIPT_FILE="qirp-setup.sh"
OS_TYPE=""

ALL_PKGS="\
    qirp-sdk \
"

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

# check the SDK install Path is RO or RW, if is RW, then install the packages, if RO, exit.
function check_rw_property() {
    if [ -z "$SDK_INSTALL_PATH" ]; then
        echo "#########################################################################"

        if [ $OS_TYPE == "LE" ]; then
            echo "# not specify sdk install path, sdk will install to / by default        #"
        fi

        echo "#     Checking / if is RW, checking ...                                 #"
        if [ -w "/usr" ]; then
            echo "#     / is RW, SDK will install to /                                    #"
            echo "#########################################################################"
            echo
            install_packages
        else
            echo "# ERROR:                                                                #"
            echo "#     / is RO, please specify the RW PATH to install SDK                #"
            echo "# usage example:                                                        #"
            echo "#     ./install.sh /data/sdk                                            #"
            echo "#                                                                       #"
            echo "# If you prefer install to /, please remount / as RW then run script    #"
            echo "# usage example:                                                        #"
            echo "#     mount -o remount -o rw /                                          #"
            echo "#     ./install.sh                                                      #"
            echo "#########################################################################"
            echo
            exit
        fi
    else
        if [ ! -d $SDK_INSTALL_PATH ]; then
            mkdir -p $SDK_INSTALL_PATH
        fi

        if [ -w $SDK_INSTALL_PATH ]; then
            echo "#########################################################################"
            echo "# $SDK_INSTALL_PATH is RW, SDK will install to $SDK_INSTALL_PATH        "
            echo "# installing.....                                                       #"
            echo "#########################################################################"
            echo
            install_packages
        else
            echo "#########################################################################"
            echo "# $SDK_INSTALL_PATH is RO, please specify the RW PATH to install SDK    #"
            echo "#########################################################################"
            echo
            exit
        fi
    fi
}

# copy setup script to /etc/profile.d
function copy_setup() {
    if [ ! -f "$SETUP_PATH/$SETUP_SCRIPT_FILE" ]; then
        if [ -f "../$SETUP_SCRIPT_FILE" ]; then
            cp ../$SETUP_SCRIPT_FILE $SETUP_PATH
            echo "copy $SETUP_SCRIPT_FILE to $SETUP_PATH"
        else
            echo "$SETUP_SCRIPT_FILE not existed on sdk tar,please check"
            echo
        fi
    else
        #echo "$SETUP_PATH/$SETUP_SCRIPT_FILE existed"
        echo
    fi
}

# check the specific sdk dest on opkg.conf if existed
function check_dest() {
    if [ ! -ef $OPKG_CONF ]; then
        #echo "use dpkg tools to install packages"
        echo
    else
        #echo "use opkg tools to install packages"
        if [ -z "$SDK_INSTALL_PATH" ]; then
            #echo "SDK install to /"
            echo
        else
            if [ `grep -c "sdk" $OPKG_CONF` -eq '0' ]; then
                #echo "no sdk specific dest, add specific dest to opkg config"
                sed -i "/\dest root/a dest sdk $SDK_INSTALL_PATH" $OPKG_CONF
            else
                echo "Already have sdk specific dest,if you want to choose another path to install sdk, pls run uninstall script firstly."
                echo
                exit
            fi
        fi
    fi
}

# scan packages in current path
function scan_packages() {
    FOUND_PKGS=`find . -name "*.ipk" -o -name "*.deb" \
        | grep -v "\-dbg_" \
        | grep -v "\-dev_" \
        | grep -v "\-staticdev_" \
        | tr '\n' ' '`
}

# install packages and save list to file
function install_packages() {
    if [ $OS_TYPE == "LU" ]; then
        install_command="dpkg -i --force-overwrite --force-depends"
    else
        if [ -z "$SDK_INSTALL_PATH" ]; then
            install_command="opkg install --force-reinstall --force-depends --force-overwrite"
        else
            install_command="opkg install --force-reinstall --force-depends --force-overwrite -d sdk"
        fi
    fi

    for PKG_FILE in $FOUND_PKGS; do
        $install_command $PKG_FILE
    done

    if [ ! -d "$PKG_LIST_DIR" ]; then
        mkdir -p "$PKG_LIST_DIR"
    fi

    if [ -f "$PKG_LIST_FILE" ]; then
        rm -f "$PKG_LIST_FILE"
    fi

    for pkg in $FOUND_PKGS; do
        pkg_name=`echo $pkg | awk -F'/' '{print $NF}' | awk -F'_' '{print $1}'`
        echo $pkg_name >> $PKG_LIST_FILE
    done
}

function main() {

    echo ">>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>"
    echo ">>> Install scripts for $SDK_NAME"
    echo "<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<"
    echo

    check_permission
    check_os_type

    if [ $OS_TYPE == "LE" ]; then
        check_dest
    else
        if [ ! -z "$SDK_INSTALL_PATH" ]; then
            echo "Usage error, please run install.sh without parameter"
            echo
            exit
        fi
    fi

    if [ -f $PKG_LIST_FILE ]; then
        printf "WARN: $SDK_NAME has installed, "
        while true; do
            read -p "Do you wish to install anyway? (Y/N)" yn
            case $yn in
                [Yy]* ) break;;
                [Nn]* ) exit 1;;
                * ) echo "Please answer yes or no.";;
            esac
        done
    fi

    scan_packages
    for pkg in $ALL_PKGS; do
        if [[ "$FOUND_PKGS" != *"$pkg"_* ]]; then
            echo "ERROR: not found package: '$pkg'"
            exit 1
        fi
    done

    check_rw_property
    copy_setup
}

main "$@"
