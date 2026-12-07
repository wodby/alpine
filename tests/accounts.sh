#!/usr/bin/env bash
# Compare the image's user and group IDs with the reviewed snapshot for its tag.
#
# Images built on this base create system accounts with the first free IDs, and
# their volumes stay owned by those IDs. A package that adds an account to the
# base moves every derived account up and breaks existing volumes on the next
# rebuild, so any change to the account table must fail until it is reviewed.
# Regenerate a snapshot with: make accounts-snapshot ALPINE_VER=... [ALPINE_DEV=1]

set -euo pipefail

if [[ -n "${DEBUG:-}" ]]; then
    set -x
fi

: "${IMAGE:?Missing IMAGE}" "${ACCOUNTS_FILE:?Missing ACCOUNTS_FILE}"

actual="$(docker run --rm --entrypoint sh "${IMAGE}" -c '
    awk -F: "{ print \"user \" \$1 \" \" \$3 \" \" \$4 }" /etc/passwd
    awk -F: "{ print \"group \" \$1 \" \" \$3 }" /etc/group
' | LC_ALL=C sort)"

if [[ "${UPDATE_ACCOUNTS:-}" == "1" ]]; then
    printf '%s\n' "${actual}" > "${ACCOUNTS_FILE}"
    echo "Wrote ${ACCOUNTS_FILE}"
    exit 0
fi

echo -n "Checking user and group IDs against ${ACCOUNTS_FILE}... "
if [[ ! -f "${ACCOUNTS_FILE}" ]]; then
    echo "FAILED"
    echo "No account snapshot for this image. Review the accounts below and create it with make accounts-snapshot." >&2
    printf '%s\n' "${actual}" >&2
    exit 1
fi

if ! diff_output="$(diff -u "${ACCOUNTS_FILE}" <(printf '%s\n' "${actual}"))"; then
    echo "FAILED"
    echo "The image's users or groups changed. Derived images and existing volumes depend on these IDs." >&2
    echo "If the change is intended, update the snapshot with make accounts-snapshot and explain it in the pull request." >&2
    printf '%s\n' "${diff_output}" >&2
    exit 1
fi
echo "OK"
