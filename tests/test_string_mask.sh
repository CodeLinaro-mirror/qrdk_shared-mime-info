#!/usr/bin/env bash
# Checks the messages about string masks that don't have the same length as the value
set -euo pipefail

update_mime_database="${1}"
freedesktop_org_xml="${2}"

tmp_dir=$(mktemp -d)
trap 'rm -rf "${tmp_dir}"' EXIT
mkdir -p "${tmp_dir}/mime/packages"
export XDG_DATA_DIRS="${tmp_dir}"
export XDG_DATA_HOME="${tmp_dir}"

check_output() {
    local name="${1}" expected="${2}"

    local output
    output=$("${update_mime_database}" "${tmp_dir}/mime" 2>&1) || {
        echo "${name}: update-mime-database failed: ${output}"
        exit 1
    }

    if [[ -z "${expected}" && -n "${output}" ]] || [[ "${output}" != *"${expected}"* ]]; then
        echo "${name}: expected '${expected}', got '${output}'"
        exit 1
    fi
}

check_mask() {
    local mask="${1}" expected="${2}"

    # The mask of a number can be shorter than the value
    cat > "${tmp_dir}/mime/packages/test.xml" <<EOF
<?xml version="1.0" encoding="utf-8"?>
<mime-info xmlns="http://www.freedesktop.org/standards/shared-mime-info">
  <mime-type type="application/x-test">
    <comment>Test</comment>
    <magic>
      <match type="string" value="REM" mask="${mask}" offset="0"/>
      <match type="big16" value="0x10" mask="0xf0" offset="0"/>
    </magic>
    <glob pattern="*.test"/>
  </mime-type>
</mime-info>
EOF

    check_output "Mask ${mask}" "${expected}"
}

check_type_kept() {
    if ! grep -q 'application/x-test:\*\.test' "${tmp_dir}/mime/globs2" ||
       ! grep -aq 'application/x-test' "${tmp_dir}/mime/magic"; then
        echo "The type lost its glob or its magic"
        exit 1
    fi
}

check_mask 0x5f5f5f ""
check_type_kept
check_mask 0x5f5f "packages/test.xml:6: Mask '0x5f5f' is shorter than value"
check_type_kept
check_mask 0x5f5f5 "packages/test.xml:6: Mask '0x5f5f5' is shorter than value"
check_type_kept
check_mask 0x5f5f5f5f "Mask is longer than value"

# Our own database must compile without any message
rm -f "${tmp_dir}/mime/packages/test.xml"
cp "${freedesktop_org_xml}" "${tmp_dir}/mime/packages/freedesktop.org.xml"
check_output "freedesktop.org.xml" ""
