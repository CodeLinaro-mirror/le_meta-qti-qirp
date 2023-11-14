#Copyright (c) 2023 Qualcomm Innovation Center, Inc. All rights reserved.
#SPDX-License-Identifier: BSD-3-Clause-Clear

def check_and_sync_sample_codes(d):
    samples_path = d.getVar('SAMPLES_PATH')
    sample_code_link = d.getVar('SAMPLE_CODE_LINK')
    if samples_path and  os.path.exists(samples_path):
        bb.note("************ get sample code in local path, from github************")
        pass
    elif sample_code_link:
        bb.note("*************get sample code in local path, from github************")
        return "sync_sample_codes"
    else :
        bb.warn("*************no qirp sample code************")
        pass

do_install[postfuncs] += "${@check_and_sync_sample_codes(d)}"

sync_sample_codes() {
    
    bbnote "******  git clone sample codes now : sync path is :*******"
    pwd
    
    #orgnanize sample codes
    install -d ${SAMPLES_PATH}
    cd ${SAMPLES_PATH}

    #get all sample code link and assign to LINK array
    tempfile_a=$(mktemp)
    echo "${SAMPLE_CODE_LINK}" | tr ' ' '\n' > $tempfile_a
    mapfile -t LINK < $tempfile_a

    #sync every sample git project
    for link in "${LINK[@]}"; do
        echo "$link"
        url=$(echo $link | cut -d';' -f1)
        branch=$(echo $link | cut -d';' -f2 | cut -d'=' -f2)
        git clone -b $branch $url
    done
}

def check_sample_codes(d):
    samples_path = d.getVar('ROBOTICS_SAMPLES_PATH')
    if samples_path and os.path.exists(samples_path):
        bb.note("********get robotics sample code in local path********")
        return samples_path
    else :
        bb.note("*********not get robotics sample code in local path, from github*********")
        return d.getVar('ROBOTICS_SAMPLE_CODE_LINK')

SRC_URI += "${@check_sample_codes(d)}"
