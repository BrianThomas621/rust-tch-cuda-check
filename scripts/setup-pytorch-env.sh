#!/usr/bin/env bash
set -euo pipefail

export LIBTORCH_USE_PYTORCH=1
export LIBTORCH_BYPASS_VERSION_CHECK=1

torch_lib=$(python - <<'PY'
import os, sys, torch
sys.stdout.write(os.path.join(os.path.dirname(torch.__file__), 'lib'))
PY
)

if [[ ! -d "$torch_lib" ]]; then
  echo "PyTorch lib dir not found: $torch_lib" >&2
  exit 1
fi

case ":${LD_LIBRARY_PATH-}:" in
  *":$torch_lib:"*) ;;
  *) export LD_LIBRARY_PATH="${torch_lib}:${LD_LIBRARY_PATH-}";;
esac

echo "Configured LIBTORCH_USE_PYTORCH=1 and updated LD_LIBRARY_PATH with ${torch_lib}"


