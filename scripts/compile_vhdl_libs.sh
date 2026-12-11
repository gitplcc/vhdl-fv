#!/usr/bin/env bash
set -euo pipefail

VHDL_LIBS_DIR="${VHDL_LIBS_DIR:-/opt/vhdl_libs}"
OSVVM_SRC_DIR="${OSVVM_SRC_DIR:-/opt/vhdl_src/OSVVM}"
UVVM_SRC_DIR="${UVVM_SRC_DIR:-/opt/vhdl_src/UVVM}"

mkdir -p "${VHDL_LIBS_DIR}/osvvm" "${VHDL_LIBS_DIR}/uvvm" /opt/vhdl_src

echo "============================================================"
echo "1/2. Clonando y compilando OSVVM (VHDL-2008) con GHDL..."
echo "============================================================"
if [ ! -d "${OSVVM_SRC_DIR}" ]; then
  git clone --depth 1 https://github.com/OSVVM/OSVVM.git "${OSVVM_SRC_DIR}"
fi

# Orden estándar de compilación de OSVVM
OSVVM_FILES=(
  "IfElsePkg.vhd"
  "OsvvmTypesPkg.vhd"
  "SetGetBoundedGenericPkg.vhd"
  "SetGetBoundedPkg_Instances.vhd"
  "OsvvmScriptSettingsPkg.vhd"
  "OsvvmScriptSettingsPkg_default.vhd"
  "OsvvmSettingsPkg.vhd"
  "OsvvmSettingsPkg_default.vhd"
  "TextUtilPkg.vhd"
  "FileUtilPkg.vhd"
  "ResolutionPkg.vhd"
  "NamePkg.vhd"
  "OsvvmGlobalPkg.vhd"
  "CoverageVendorApiPkg_default.vhd"
  "NameStorePkg.vhd"
  "TranscriptBasePkg.vhd"
  "deprecated/LanguageSupport2019Pkg_c.vhd"
  "deprecated/FileLinePathPkg_c.vhd"
  "deprecated/AssertApiPkg_c.vhd"
  "AlertLogPkg.vhd"
  "IdFifoPtPkg.vhd"
  "TbUtilPkg.vhd"
  "MessageListPkg.vhd"
  "MessagePkg.vhd"
  "SortListPkg_int.vhd"
  "RandomBasePkg.vhd"
  "RandomPkg.vhd"
  "RandomProcedurePkg.vhd"
  "CoveragePkg.vhd"
  "CoveragePtPkg.vhd"
  "DelayCoveragePkg.vhd"
  "ResizePkg.vhd"
  "ScoreboardGenericPkg.vhd"
  "ScoreboardPkg_IntV.vhd"
  "ScoreboardPkg_slv.vhd"
  "ScoreboardPkg_int.vhd"
  "ScoreboardPkg_signed.vhd"
  "ScoreboardPkg_unsigned.vhd"
  "MemorySupportPkg.vhd"
  "MemoryGenericPkg.vhd"
  "MemoryPkg.vhd"
  "TranscriptPkg.vhd"
  "ReportPkg.vhd"
  "ClockResetPkg.vhd"
  "deprecated/RandomPkg2019_c.vhd"
  "OsvvmContext.vhd"
)

for f in "${OSVVM_FILES[@]}"; do
  if [ -f "${OSVVM_SRC_DIR}/${f}" ]; then
    echo "  [OSVVM] Compilando ${f}"
    ghdl -a --std=08 -frelaxed --work=osvvm --workdir="${VHDL_LIBS_DIR}/osvvm" "${OSVVM_SRC_DIR}/${f}"
  fi
done

echo "============================================================"
echo "2/2. Clonando y compilando UVVM (VHDL-2008) con GHDL..."
echo "============================================================"
if [ ! -d "${UVVM_SRC_DIR}" ]; then
  git clone --depth 1 https://github.com/UVVM/UVVM.git "${UVVM_SRC_DIR}"
fi

# Librerías clave de UVVM (utilidades, framework VVC y VIPs más usados)
UVVM_LIBS=(
  "uvvm_util"
  "uvvm_vvc_framework"
  "bitvis_vip_scoreboard"
  "bitvis_vip_clock_generator"
  "bitvis_vip_axilite"
  "bitvis_vip_spi"
)

GHDL_UVVM_INCLUDES=""

for lib in "${UVVM_LIBS[@]}"; do
  LIB_SRC="${UVVM_SRC_DIR}/${lib}"
  LIB_OUT="${VHDL_LIBS_DIR}/uvvm/${lib}"
  ORDER_FILE="${LIB_SRC}/script/compile_order.txt"

  if [ -f "${ORDER_FILE}" ]; then
    echo "  [UVVM] Compilando librería: ${lib}"
    mkdir -p "${LIB_OUT}"
    while IFS= read -r line || [ -n "${line}" ]; do
      # Eliminar retornos de carro, espacios y comentarios
      clean_line=$(echo "${line}" | tr -d '\r' | sed 's/#.*//' | xargs)
      if [ -n "${clean_line}" ]; then
        src_file="${LIB_SRC}/script/${clean_line}"
        if [ -f "${src_file}" ]; then
          ghdl -a --std=08 -frelaxed -Wno-hide -Wno-shared \
            --work="${lib}" \
            --workdir="${LIB_OUT}" \
            ${GHDL_UVVM_INCLUDES} \
            "${src_file}"
        fi
      fi
    done < "${ORDER_FILE}"
    GHDL_UVVM_INCLUDES="${GHDL_UVVM_INCLUDES} -P${LIB_OUT}"
  else
    echo "  [UVVM] Aviso: no se encontró ${ORDER_FILE}, omitiendo ${lib}"
  fi
done

echo "============================================================"
echo "Compilación de OSVVM y UVVM completada en ${VHDL_LIBS_DIR}"
echo "============================================================"
