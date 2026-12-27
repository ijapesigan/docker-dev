#!/bin/bash

# ShellCheck, a pinned release binary (not Ubuntu's package): every image
# built from this one has the version that the "Shell Check" workflow names
# (rProject: inst/template/*/dot-github/workflows/shellcheck.yml, `version:`),
# so `make lint` and the public run agree. Change the two together.

set -e

shellcheck_version=0.12.0
case "$(dpkg --print-architecture)" in
    amd64)
        shellcheck_arch=x86_64
        shellcheck_sha256=28827970d4166f58329182a0593f506ea54b40e34f18414ff43392baff9dc754
        ;;
    arm64)
        shellcheck_arch=aarch64
        shellcheck_sha256=ce1d8583a588c1065afc6808ee2d80746d463228323281e625300b3c5df35491
        ;;
    *)
        echo "shellcheck.sh: no ShellCheck binary for this architecture" >&2
        exit 1
        ;;
esac
shellcheck_tar="shellcheck-v${shellcheck_version}.linux.${shellcheck_arch}.tar.xz"
curl -fsSL "https://github.com/koalaman/shellcheck/releases/download/v${shellcheck_version}/${shellcheck_tar}" \
    -o "/tmp/${shellcheck_tar}"
echo "${shellcheck_sha256}  /tmp/${shellcheck_tar}" | sha256sum -c -
tar -xJf "/tmp/${shellcheck_tar}" -C /tmp "shellcheck-v${shellcheck_version}/shellcheck"
install -m 0755 "/tmp/shellcheck-v${shellcheck_version}/shellcheck" /usr/local/bin/shellcheck
rm -rf "/tmp/${shellcheck_tar}" "/tmp/shellcheck-v${shellcheck_version}"

# check: the pinned version, and it is the one on PATH
shellcheck --version | head -n 2
[ "$(shellcheck --version | sed -n 's/^version: //p')" = "${shellcheck_version}" ]
