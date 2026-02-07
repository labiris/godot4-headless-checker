#!/bin/bash

# ============================================================
#  Godot 4 Headless Checker (Linux/macOS version)
#
#  Purpose:
#    - Run Godot headless to parse all scripts in THIS project folder
#    - Save logs with timestamp under this project's logs/ folder
#    - Detect "Parse Error:" even if Godot exits with code 0
# ============================================================

# === Configure this once ===================================

# Path to the Godot executable
# If 'godot' is in your PATH, you can just use "godot"
GODOT_EXE="godot"

# ============================================================

PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
LOG_DIR="${PROJECT_DIR}/logs"
DATETIME=$(date +%Y%m%d_%H%M%S)
LOG_FILE="${LOG_DIR}/build_log_${DATETIME}.txt"

mkdir -p "${LOG_DIR}"

echo ""
echo "============================================================"
echo "Running Godot Headless Parse Check"
echo "Project: ${PROJECT_DIR}"
echo "Godot:   ${GODOT_EXE}"
echo "Output:  ${LOG_FILE}"
echo "============================================================"
echo ""

cd "${PROJECT_DIR}"
"${GODOT_EXE}" --headless --quit > "${LOG_FILE}" 2>&1
ERRLEVEL_GODOT=$?

# Detect "Parse Error:" in the captured log
grep "Parse Error:" "${LOG_FILE}" > /dev/null 2>&1
ERRLEVEL_PARSE=$?

echo ""
echo "============================================================"
echo "Parse Check Finished"

if [ $ERRLEVEL_GODOT -eq 0 ]; then
    if [ $ERRLEVEL_PARSE -eq 0 ]; then
        echo "Errors were detected (Parse Error found)." | tee -a "${LOG_FILE}"
    else
        echo "No errors detected." | tee -a "${LOG_FILE}"
    fi
else
    echo "Errors were detected (Godot exit code ${ERRLEVEL_GODOT})." | tee -a "${LOG_FILE}"
fi

echo "============================================================"
echo "Log file saved to: ${LOG_FILE}"
echo ""
