FROM ubuntu:resolute
ARG CUDA_VERSION=13.5
ENV CUDA_VERSION=${CUDA_VERSION}
ENV DEBIAN_FRONTEND=noninteractive TZ=Europe/Berlin
WORKDIR /opt/setup

# Separate COPY/RUN pairs keep successful installations cached when a later
# installer changes or fails. Do not COPY all installers before the first RUN.

COPY install/install_base.sh /opt/setup/install_base.sh
RUN bash /opt/setup/install_base.sh

COPY install/install_compiler.sh /opt/setup/install_compiler.sh
RUN bash /opt/setup/install_compiler.sh

COPY install/install_compress.sh /opt/setup/install_compress.sh
RUN bash /opt/setup/install_compress.sh

COPY install/install_tui_tools.sh /opt/setup/install_tui_tools.sh
RUN bash /opt/setup/install_tui_tools.sh

COPY install/install_embedded.sh /opt/setup/install_embedded.sh
RUN bash /opt/setup/install_embedded.sh

COPY install/install_kernel_related.sh /opt/setup/install_kernel_related.sh
RUN bash /opt/setup/install_kernel_related.sh

COPY install/install_python.sh /opt/setup/install_python.sh
RUN bash /opt/setup/install_python.sh

COPY install/install_java.sh /opt/setup/install_java.sh
RUN bash /opt/setup/install_java.sh

COPY install/install_go.sh /opt/setup/install_go.sh
RUN bash /opt/setup/install_go.sh

COPY install/install_nodejs.sh /opt/setup/install_nodejs.sh
RUN bash /opt/setup/install_nodejs.sh

COPY install/install_lean.sh /opt/setup/install_lean.sh
RUN bash /opt/setup/install_lean.sh

COPY install/install_lua.sh /opt/setup/install_lua.sh
RUN bash /opt/setup/install_lua.sh

COPY install/install_tools.sh /opt/setup/install_tools.sh
RUN bash /opt/setup/install_tools.sh

COPY install/install_rust.sh /opt/setup/install_rust.sh
RUN bash /opt/setup/install_rust.sh

COPY install/install_rust_apps.sh /opt/setup/install_rust_apps.sh
RUN bash /opt/setup/install_rust_apps.sh

COPY install/install_rust_toolchains.sh /opt/setup/install_rust_toolchains.sh
RUN bash /opt/setup/install_rust_toolchains.sh

COPY install/install_neovim.sh /opt/setup/install_neovim.sh
RUN bash /opt/setup/install_neovim.sh

# CUDA from NVIDIA (no kernel drivers); graphics libraries from Ubuntu.
COPY install/install_cuda.sh /opt/setup/install_cuda.sh
RUN bash /opt/setup/install_cuda.sh
COPY install/install_graphics.sh /opt/setup/install_graphics.sh
RUN bash /opt/setup/install_graphics.sh

RUN set -eu; \
    nss_lib="$(find /usr/lib -name libnss_wrapper.so -print -quit)"; \
    test -n "$nss_lib"; \
    ln -s "$nss_lib" /usr/local/lib/libnss_wrapper.so

# Optional agents are installed on demand and must not invalidate toolchain layers.
COPY install/install_codex.sh install/install_opencode.sh install/install_claude.sh /usr/local/share/devcontainer/
RUN chmod +x /usr/local/share/devcontainer/install_*.sh && \
    ln -s /usr/local/share/devcontainer/install_codex.sh /usr/local/bin/install-codex && \
    ln -s /usr/local/share/devcontainer/install_opencode.sh /usr/local/bin/install-opencode && \
    ln -s /usr/local/share/devcontainer/install_claude.sh /usr/local/bin/install-claude && \
    true

# Final cleanup: discard package indexes, download caches and temporary build files.
COPY install/install_cleanup.sh /opt/setup/install_cleanup.sh
RUN bash /opt/setup/install_cleanup.sh

# Persistent toolchain settings used by the installation scripts.
ENV LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8
ENV RUSTUP_HOME=/opt/rust CARGO_HOME=/opt/rust
ENV ELAN_HOME=/opt/lean LAKE_HOME=/opt/lean/lake
ENV PIPX_HOME=/opt/pipx PIPX_BIN_DIR=/usr/local/bin
ENV CUDA_HOME=/usr/local/cuda CUDA_PATH=/usr/local/cuda
ENV JAVA_HOME=/usr/lib/jvm/java-25-openjdk-amd64
ENV PATH=/usr/local/cuda/bin:/opt/rust/bin:/opt/lean/bin:/usr/local/bin:${PATH}
WORKDIR /workspace
CMD ["/bin/bash"]
