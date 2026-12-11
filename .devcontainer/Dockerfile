# ==============================================================================
# DevContainer para Verificación Moderna en VHDL-2008 sobre WSL2
# Incluye: oss-cad-suite-nightly (GHDL + Yosys + ghdl-yosys-plugin + SymbiYosys
#          + Z3 + GTKWave) + librerías precompiladas OSVVM y UVVM
# ==============================================================================
FROM ubuntu:24.04

ARG DEBIAN_FRONTEND=noninteractive
ARG USERNAME=vscode
ARG USER_UID=1001
ARG USER_GID=1001
# Por defecto descarga la última nightly disponible de oss-cad-suite-build.
# Puedes fijar una fecha concreta, ej.: --build-arg OSS_CAD_TAG=2026-01-15
ARG OSS_CAD_TAG=latest

# 1. Dependencias base del sistema y soporte GUI (WSLg / GTKWave)
RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
    curl \
    git \
    make \
    jq \
    build-essential \
    xz-utils \
    tar \
    sudo \
    locales \
    python3 \
    python3-pip \
    libgtk-3-0 \
    libcanberra-gtk3-module \
    x11-apps \
    zlib1g-dev \
    && locale-gen es_ES.UTF-8 en_US.UTF-8 \
    && rm -rf /var/lib/apt/lists/*

ENV LANG=en_US.UTF-8
ENV LC_ALL=en_US.UTF-8

# 2. Descarga e instalación de oss-cad-suite-nightly (Linux x64)
RUN set -eux; \
    if [ "${OSS_CAD_TAG}" = "latest" ]; then \
      API_URL="https://api.github.com/repos/YosysHQ/oss-cad-suite-build/releases/latest"; \
    else \
      API_URL="https://api.github.com/repos/YosysHQ/oss-cad-suite-build/releases/tags/${OSS_CAD_TAG}"; \
    fi; \
    TAR_URL=$(curl -fsSL "${API_URL}" | jq -r '.assets[] | select(.name | test("oss-cad-suite-linux-x64-.*\\.tgz$")) | .browser_download_url' | head -n 1); \
    echo "Descargando oss-cad-suite desde: ${TAR_URL}"; \
    curl -fL "${TAR_URL}" -o /tmp/oss-cad-suite.tgz; \
    tar -xzf /tmp/oss-cad-suite.tgz -C /opt; \
    rm -f /tmp/oss-cad-suite.tgz

# Exportar oss-cad-suite en el PATH global
ENV OSS_CAD_SUITE=/opt/oss-cad-suite
ENV PATH="${OSS_CAD_SUITE}/bin:${OSS_CAD_SUITE}/lib:${PATH}"

# 3. Copiar script de compilación y precompilar OSVVM y UVVM para GHDL (--std=08)
ENV VHDL_LIBS_DIR=/opt/vhdl_libs
ENV OSVVM_SRC_DIR=/opt/vhdl_src/OSVVM
ENV UVVM_SRC_DIR=/opt/vhdl_src/UVVM

COPY scripts/compile_vhdl_libs.sh /usr/local/bin/compile_vhdl_libs.sh
RUN chmod +x /usr/local/bin/compile_vhdl_libs.sh \
    && /usr/local/bin/compile_vhdl_libs.sh

# 4. Crear usuario no-root para VS Code Dev Containers
RUN groupadd --gid ${USER_GID} ${USERNAME} \
    && useradd --uid ${USER_UID} --gid ${USER_GID} -m -s /bin/bash ${USERNAME} \
    && echo "${USERNAME} ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/${USERNAME} \
    && chmod 0440 /etc/sudoers.d/${USERNAME}

# Configure uv to install Python, tools, and binaries globally under /opt/uv
ENV UV_INSTALL_DIR="/usr/local/bin"
ENV UV_PYTHON_INSTALL_DIR="/opt/uv/python"
ENV UV_TOOL_DIR="/opt/uv/tools"
ENV UV_TOOL_BIN_DIR="/opt/uv/bin"
ENV PATH="/opt/uv/bin:${PATH}"
RUN curl -fsSL https://pixi.sh/install.sh | PIXI_NO_PATH_UPDATE=1 bash

# Install uv and install the HDL packages into a shared global tool environment
RUN curl -LsSf https://astral.sh/uv/install.sh | sh \
    && uv tool install --python 3.12 cocotb \
        --with vunit_hdl \
        --with edalize \
        --with yowasp-yosys \
        --with vsg \
        --with-executables-from edalize,yowasp-yosys,vsg

RUN ln -s /opt/uv/tools/cocotb/bin/python /opt/uv/bin/python

USER ${USERNAME}
WORKDIR /workspace
