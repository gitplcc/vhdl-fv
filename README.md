# Entorno VS Code + Docker sobre WSL2 para Verificación VHDL-2008 (`oss-cad-suite-nightly`)

Este proyecto proporciona un **Dev Container** listo para usar en **Windows + WSL2 + Docker + VS Code** con todo el ecosistema open-source de verificación moderna en **VHDL-2008**:

* **`oss-cad-suite-nightly`**: GHDL, Yosys, `ghdl-yosys-plugin`, SymbiYosys (`sby`), Z3 y GTKWave.
* **PSL (IEEE 1850)**: Integrado en simulación (`ghdl -fpsl`) y verificación formal.
* **OSVVM**: Clonado y precompilado en `/opt/vhdl_libs/osvvm` (`RandomPkg`, `CoveragePkg`, `ScoreboardPkg`, etc.).
* **UVVM**: Clonado y precompilado en `/opt/vhdl_libs/uvvm` (`uvvm_util`, `uvvm_vvc_framework`, `bitvis_vip_axilite`, `bitvis_vip_spi`, etc.).
* **Proyecto de ejemplo funcional**: Contador parametrizable con reset/precarga verificado con PSL, OSVVM, UVVM y SymbiYosys.

---

## Requisitos Previos en Windows / WSL2

1. **WSL2** instalado con una distribución Linux (ej. Ubuntu 24.04).
2. **Docker Desktop** con *WSL2 backend* activado (o Docker Engine nativo dentro de WSL2).
3. **Visual Studio Code** con las extensiones:
   * `ms-vscode-remote.remote-wsl` (*WSL*)
   * `ms-vscode-remote.remote-containers` (*Dev Containers*)

---

## Puesta en Marcha Rápida (Paso a Paso)

1. **Descomprime este proyecto dentro del sistema de archivos de WSL2** (no en `/mnt/c/...`, para obtener máximo rendimiento de I/O):
   ```bash
   mkdir -p ~/proyectos
   unzip vscode_wsl2_vhdl_oss_cad_suite.zip -d ~/proyectos
   cd ~/proyectos/vscode_wsl2_vhdl_oss_cad_suite
   ```
2. **Abre el proyecto en VS Code desde WSL2**:
   ```bash
   code .
   ```
3. **Abre en el Contenedor Docker**:
   * Pulsa `F1` (o `Ctrl+Shift+P`) → selecciona **`Dev Containers: Reopen in Container`**.
   * La primera compilación descargará la última `oss-cad-suite-nightly` y compilará automáticamente **OSVVM** y **UVVM** (tarda unos minutos y luego queda en caché de Docker).

---

## Uso desde VS Code (Tareas Integradas)

Pulsa `Ctrl+Shift+P` → **`Tasks: Run Task`** (o `Ctrl+Shift+B` para la simulación por defecto):

| Tarea / Comando | Acción |
| :--- | :--- |
| `make sim` (`Ctrl+Shift+B`) | Compila y simula el ejemplo integrando **GHDL + PSL + OSVVM + UVVM**. Genera `work/contador_tb.ghw` y `log/psl_report.json`. |
| `make formal` | Ejecuta **SymbiYosys + GHDL + Z3** (`prove` BMC + trazas `cover`). |
| `make formal-prove` | Solo demostración matemática de aserciones PSL. |
| `make formal-cover` | Solo generación de trazas testigo `.vcd` de cobertura PSL. |
| `make wave` | Abre `work/contador_tb.ghw` en **GTKWave** (mediante WSLg). |
| `make check-env` | Verifica versiones de GHDL, Yosys, SymbiYosys, Z3 y librerías compiladas. |

> **Consejo para ver ondas sin X11/GTKWave:** El Dev Container incluye la extensión **Surfer** (`surfer-project.surfer`). Solo haz clic en `work/contador_tb.ghw` o en los archivos `.vcd` de `formal/contador_cover/engine_0/` directamente dentro del explorador de VS Code.

---

## Estructura del Proyecto

```text
vscode_wsl2_vhdl_oss_cad_suite/
├── .devcontainer/
│   ├── Dockerfile              # Ubuntu 24.04 + oss-cad-suite-nightly + OSVVM + UVVM
│   └── devcontainer.json       # Configuración VS Code + WSLg + extensiones VHDL
├── .vscode/
│   └── tasks.json              # Tareas listas para Simulación y Formal
├── scripts/
│   └── compile_vhdl_libs.sh    # Script automático de compilación de OSVVM y UVVM
├── rtl/
│   └── contador_load_rst.vhd   # DUT de ejemplo en VHDL-2008
├── psl/
│   └── contador_psl.psl        # Propiedades PSL (vunit independiente)
├── formal/
│   └── contador.sby            # Script SymbiYosys (prove + cover con Z3)
├── tb/
│   ├── contador_th.vhd         # Test Harness UVVM
│   └── contador_tb.vhd         # Secuenciador UVVM + OSVVM + PSL
├── vhdl_ls.toml                # Configuración del Language Server VHDL
├── Makefile                    # Automatización completa
├── .gitignore
└── README.md
```

## Actualizar a una nueva nightly de `oss-cad-suite`

En VS Code, pulsa `F1` → **`Dev Containers: Rebuild Without Cache and Reopen in Container`**. Si deseas fijar una fecha concreta para reproducibilidad en equipo, cambia `"OSS_CAD_TAG": "latest"` en `.devcontainer/devcontainer.json` por la etiqueta deseada (ej. `"2026-12-01"`).
