#!/usr/bin/env bash
# Git Bash / MSYS wrapper; Windows users can double-click start_web.bat.
set -eu
cd "$(dirname "$0")"
if ! command -v cmd.exe >/dev/null 2>&1; then
    echo "This script needs Windows Git Bash / MSYS. On Linux use make all."
    exit 1
fi
MSYS_NO_PATHCONV=1 cmd.exe /d /c 'build.bat --no-pause'
