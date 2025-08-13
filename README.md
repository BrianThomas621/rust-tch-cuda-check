## Rust `tch` + CUDA on Windows (using your existing Python PyTorch)

This repo shows how to link the Rust `tch` crate against the PyTorch you already have installed in Python, so you don’t need to download and configure a separate LibTorch build.

### Prerequisites
- **OS**: Windows 10/11 (Linux instructions below)
- **NVIDIA**: Recent driver installed and a CUDA-capable GPU
- **Python**: Python 3.8+ with a CUDA-enabled PyTorch install
  - Quick check:
    ```
    python -c "import torch; print(torch.__version__, torch.cuda.is_available(), torch.version.cuda)"
    ```
    If `torch.cuda.is_available()` is `True`, you’re good.
- **Rust**: `rustup` + MSVC toolchain (`x86_64-pc-windows-msvc`)

### Quick start (Windows PowerShell)
1) Tell `tch` to reuse your Python PyTorch and relax PyTorch’s version check:
```
$env:LIBTORCH_USE_PYTORCH = "1"
$env:LIBTORCH_BYPASS_VERSION_CHECK = "1"
```
2) Add the PyTorch `lib` directory to your `Path` for this session:
```
$torchLib = python -c "import torch, os, sys; sys.stdout.write(os.path.join(os.path.dirname(torch.__file__), 'lib'))"
$env:Path = "$torchLib;$env:Path"
```
3) Run the program:
```
cargo run
```
Expected output if CUDA/cuDNN are available via your PyTorch:
```
CUDA is available!
cuDNN is available!
```

### Linux (bash) quick start
```
export LIBTORCH_USE_PYTORCH=1
export LIBTORCH_BYPASS_VERSION_CHECK=1
export LD_LIBRARY_PATH="$(python -c 'import torch, os; print(os.path.join(os.path.dirname(torch.__file__), "lib"))'):${LD_LIBRARY_PATH}"
cargo run
```

### How it works
- `src/main.rs` uses `tch::Cuda` to query CUDA and cuDNN availability at runtime.
- `build.rs` adds the right linker arguments and uses the path exposed by `tch`’s build script (`DEP_TCH_LIBTORCH_LIB`) so the linker can find LibTorch originating from your Python install.

### Troubleshooting
- **PyTorch lacks CUDA**: Install a CUDA-enabled wheel that matches your driver, e.g. (example for CUDA 12.1):
  - `pip install --index-url https://download.pytorch.org/whl/cu121 torch torchvision torchaudio`
- **Linker can’t find `torch`/DLLs**: Make sure the PyTorch `lib` directory is on `Path` (Windows) or `LD_LIBRARY_PATH` (Linux) in the current shell.
- **Wrong MSVC toolchain**: Ensure you’re on MSVC, not GNU:
  - `rustup target list | Select-String msvc`
  - `rustup default stable-x86_64-pc-windows-msvc`
- **Session persistence**: The environment variables above are shell-session scoped. Add them to your PowerShell profile or a setup script if you want them always set.

### Why use the Python-backed LibTorch?
- **Simpler setup**: No need to download/extract a separate LibTorch and juggle versions/paths.
- **Version alignment**: You link against the exact libraries your Python wheel ships with, reducing ABI mismatch risk.
- **Smaller footprint**: Reuses what you already have installed with `pip`/`conda`.
- **Easy updates**: `pip install -U torch` updates both Python and the libraries Rust links to.

Trade-offs:
- Requires a Python environment present wherever you build/run.
- You still need a CUDA-enabled wheel that matches your GPU/driver.
- For maximum reproducibility across machines/CI, you may prefer a fixed LibTorch download.

### Persisting environment variables (scripts you can source)
You can place these in a `scripts/` directory and source/run them before `cargo run`.

Windows PowerShell (`scripts/setup-pytorch-env.ps1`):
```
$ErrorActionPreference = "Stop"
$env:LIBTORCH_USE_PYTORCH = "1"
$env:LIBTORCH_BYPASS_VERSION_CHECK = "1"
$torchLib = python -c "import torch, os, sys; sys.stdout.write(os.path.join(os.path.dirname(torch.__file__), 'lib'))"
if (-not (Test-Path $torchLib)) { throw "PyTorch lib dir not found: $torchLib" }
$env:Path = "$torchLib;$env:Path"
Write-Host "Configured LIBTORCH_USE_PYTORCH=1 and updated Path with $torchLib"
```
Usage in the current shell:
```
powershell -ExecutionPolicy Bypass -File .\scripts\setup-pytorch-env.ps1
```

Linux/macOS bash (`scripts/setup-pytorch-env.sh`):
```
#!/usr/bin/env bash
set -euo pipefail
export LIBTORCH_USE_PYTORCH=1
export LIBTORCH_BYPASS_VERSION_CHECK=1
torch_lib=$(python - <<'PY'
import os, sys, torch
sys.stdout.write(os.path.join(os.path.dirname(torch.__file__), 'lib'))
PY
)
export LD_LIBRARY_PATH="${torch_lib}:${LD_LIBRARY_PATH:-}"
echo "Configured LIBTORCH_USE_PYTORCH=1 and updated LD_LIBRARY_PATH with ${torch_lib}"
```
Usage in the current shell:
```
source ./scripts/setup-pytorch-env.sh
```

### Alternative: Use a standalone LibTorch
If you prefer not to rely on a Python install, you can download a matching LibTorch build and set `LIBTORCH` to its root, then add its `lib` directory to `Path`/`LD_LIBRARY_PATH`. This repository is optimized for the Python-backed flow to minimize setup.

### License
MIT
