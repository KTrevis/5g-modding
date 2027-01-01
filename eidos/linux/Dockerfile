# The oldest glibc the Linux client supports (2.35), as in the release workflow.
FROM rust:1.91-slim-bullseye AS rust

FROM ubuntu:22.04
RUN apt-get update && apt-get install -y --no-install-recommends \
        build-essential ca-certificates ccache curl file git ninja-build pkg-config python3 python3-pip \
        libasound2-dev libdbus-1-dev libdrm-dev libegl1-mesa-dev libgbm-dev libgl1-mesa-dev \
        libibus-1.0-dev libpulse-dev libudev-dev libusb-1.0-0-dev libwayland-dev libx11-dev libxcursor-dev \
        libxext-dev libxfixes-dev libxi-dev libxkbcommon-dev libxrandr-dev libxss-dev \
        libxtst-dev wayland-protocols \
    && rm -rf /var/lib/apt/lists/*
# lua_ui needs CMake 3.24. Ubuntu 22.04 has 3.22.
RUN pip3 install --no-cache-dir cmake==3.31.6
COPY --from=rust /usr/local/rustup /usr/local/rustup
COPY --from=rust /usr/local/cargo /usr/local/cargo
ENV RUSTUP_HOME=/usr/local/rustup PATH=/usr/local/cargo/bin:$PATH
# linuxdeploy is itself an AppImage. Containers have no FUSE.
ENV APPIMAGE_EXTRACT_AND_RUN=1
ARG TARGETARCH
RUN case "$TARGETARCH" in \
        amd64) arch=x86_64; sha=4648f278ab3ef31f819e67c30d50f462640e5365a77637d7e6f2ad9fd0b4522a ;; \
        arm64) arch=aarch64; sha=06706ac8189797dccd36bd384105892cb5e6e71f784f4df526cc958adc223cd6 ;; \
        *) exit 1 ;; \
    esac \
    && curl -fsSL -o /usr/local/bin/linuxdeploy \
        "https://github.com/linuxdeploy/linuxdeploy/releases/download/1-alpha-20250213-2/linuxdeploy-${arch}.AppImage" \
    && echo "$sha  /usr/local/bin/linuxdeploy" | sha256sum -c - \
    && chmod 755 /usr/local/bin/linuxdeploy
# The build runs as the caller's user, on a volume mounted here.
RUN mkdir -m 1777 /cache
ENV HOME=/cache PYTHONDONTWRITEBYTECODE=1
