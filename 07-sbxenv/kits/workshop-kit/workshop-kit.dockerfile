# syntax=docker/dockerfile:1
# A workload built from scratch: plain Ubuntu plus OpenCode. Nothing else.
# The sference config, network rule and key come from sference-kit (a mixin).
FROM ubuntu:24.04

# What sbx expects from a workload image: bash, curl, git, CA certificates,
# and a non-root `agent` user with UID 1000 and home /home/agent.
# Ubuntu already has a `ubuntu` user with UID 1000, so remove it first.
RUN apt-get update \
 && apt-get install -y --no-install-recommends ca-certificates curl git \
 && rm -rf /var/lib/apt/lists/* \
 && userdel --remove ubuntu \
 && useradd --uid 1000 --create-home --shell /bin/bash agent

# OpenCode is a single binary from its GitHub release.
ARG OPENCODE_VERSION=2.5.0
ARG TARGETARCH
RUN case "$TARGETARCH" in amd64) arch=x64-baseline ;; arm64) arch=arm64 ;; esac \
 && curl -fsSL "https://github.com/anomalyco/opencode/releases/download/v${OPENCODE_VERSION}/opencode-linux-${arch}.tar.gz" \
    | tar -xz -C /usr/local/bin opencode

USER agent

# The command sbx launches as the agent.
ENTRYPOINT ["opencode"]
