# Alpine Docker Container Image

[![Build Status](https://github.com/wodby/alpine/workflows/Build%20docker%20image/badge.svg)](https://github.com/wodby/alpine/actions)
[![Docker Pulls](https://img.shields.io/docker/pulls/wodby/alpine.svg)](https://hub.docker.com/r/wodby/alpine)
[![Docker Stars](https://img.shields.io/docker/stars/wodby/alpine.svg)](https://hub.docker.com/r/wodby/alpine)

This is a basic alpine image used in Wodby's docker images

## Docker Images

Use image revision tags such as `wodby/alpine:3.24-rN` to select a Wodby image revision.
Major and minor tags use the repository release number, starting at `r0`. Full-version tags such as
`wodby/alpine:3.24.2-r0` start at `r0` for each exact upstream version.
Every published versioned revision tag has a matching annotated Git tag pointing to its release commit.
Existing tags remain available after support for their major or minor version ends.
See [release tags](https://github.com/wodby/alpine/tags) for available revisions and the [image revision policy](https://github.com/wodby/images#image-revisions) for upgrade guidance.
Previously published image tags remain available.

About images:

* All images are based on Alpine Linux
* Base image: [alpine](https://hub.docker.com/r/_/alpine)
- [GitHub actions builds](https://github.com/wodby/alpine/actions) 
* [Docker Hub](https://hub.docker.com/r/wodby/alpine) 

[_(Dockerfile)_]: https://github.com/wodby/alpine/tree/master/Dockerfile

Supported tags and respective `Dockerfile` links:

* `3.25`, `3`, `latest` [_(Dockerfile)_]
* `3.24` [_(Dockerfile)_]
* `3.23` [_(Dockerfile)_]
* `3.22` [_(Dockerfile)_]
* `3.25-dev`, `3-dev`, `dev` [_(Dockerfile)_]

All images built for `linux/amd64` and `linux/arm64`

## Scripts

This image contains the following helper scripts:

* `compare_semver` - compares two semantic versions
* `exec_init_scripts` - execute all `.sh` scripts from `/docker-entrypoint-init.d/`. Useful to have in every docker image
* `gen_ssh_keys` - generates SSH keys
* `gen_ssl_certs` - generate SSL certificates
* `get_archive` - copies (or downloads) and unpacks an archive
* `gpg_verify` - verify GPG signature from a list of key servers
* `gpg_decrypt` - decrypt an artifact that contains GPG signature
* `wait_for` - executes a command with for N times with N timeout until it return 0

See [`test.sh`](https://github.com/wodby/alpine/blob/master/test.sh) for examples.

## gotpl

The image does not include [gotpl](https://github.com/wodby/gotpl). Earlier
revisions installed it in `/usr/local/bin`. An image that renders templates with
gotpl installs a release itself:

```dockerfile
ARG TARGETPLATFORM
ARG GOTPL_VERSION=0.6.12

RUN set -ex; \
    set -o pipefail; \
    platform="${TARGETPLATFORM:-linux/amd64}"; \
    url="https://github.com/wodby/gotpl/releases/download/${GOTPL_VERSION}/gotpl-${platform/\//-}.tar.gz"; \
    wget -qO- "${url}" | tar xz --no-same-owner -C /usr/local/bin
```

## Building with pinned base images

Build with the Makefile to use the base image digests in `base-images.mk`. Local
builds and CI resolve the same version and variant to the same multi-platform
image. A version without a pin fails before the build starts.

When adding a supported base version or variant, add its image index digest to
`base-images.mk`. For a custom build, override `BASE_IMAGE` with a complete
`repository:tag@sha256:...` reference.

## User and group IDs

Images built on this base create their own system users, such as `nginx`, with
the first free IDs, and existing volumes stay owned by those IDs. The base image
keeps its own accounts fixed so those IDs do not change between rebuilds:
busybox's `klogd` account, added in busybox 1.37.0-r21, uses uid and gid 990.

`make test` compares the image's users and groups with the snapshot for its
version and variant in `tests/accounts`, and fails on any difference. When a
change is intended, update the snapshot with `make accounts-snapshot
ALPINE_VER=<version> [ALPINE_DEV=1]` and explain the change in the pull
request. A new supported version or variant needs its own snapshot.

## Security updates

The supported images are rebuilt and tested daily to pick up Alpine package fixes.
When package upgrades resolve known CVEs since the last image revision, a new
revision is released with the affected packages, versions and CVEs in its Git tag
notes. Digest changes alone do not create a revision. Revision builds verify that
the advertised fixes are present before publishing.
