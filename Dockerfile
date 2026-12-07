# check=skip=InvalidDefaultArgInFrom

# The Makefile supplies the required digest-pinned BASE_IMAGE argument.
ARG ALPINE_VER

ARG BASE_IMAGE
FROM ${BASE_IMAGE}

ARG SOURCE_COMMIT
LABEL org.opencontainers.image.revision="${SOURCE_COMMIT}"

ARG ALPINE_DEV

# Upgrade inherited packages even when their existing versions satisfy dependencies.
RUN set -xe; \
    apk upgrade --no-cache; \
    \
    apk add --update --no-cache \
        bash \
        ca-certificates \
        curl \
        gzip \
        p7zip \
        tar \
        unzip \
        wget; \
    \
    if [ -n "${ALPINE_DEV}" ]; then \
        apk add --update git coreutils jq sed gawk grep gnupg python3; \
    fi; \
    \
    # Busybox 1.37.0-r21 and later create a klogd system account from their
    # install and upgrade scripts, taking the first free IDs (uid 100, gid 101).
    # Images built on this base create their own system accounts the same way,
    # so klogd moved those accounts' IDs up by one and broke volumes owned by
    # the previous IDs. Keep klogd on fixed IDs above the range those accounts
    # use. Busybox skips an account that already exists, so package upgrades
    # in derived images leave it here. Containers never run klogd.
    if getent passwd klogd >/dev/null; then deluser klogd; fi; \
    if getent group klogd >/dev/null; then delgroup klogd; fi; \
    addgroup -g 990 -S klogd; \
    adduser -u 990 -S -D -H -h /dev/null -s /sbin/nologin -G klogd -g klogd klogd; \
    \
    rm -rf /var/cache/apk/*

COPY bin /usr/local/bin/
