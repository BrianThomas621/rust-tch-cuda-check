$ErrorActionPreference = "Stop"

$env:LIBTORCH_USE_PYTORCH = "1"
$env:LIBTORCH_BYPASS_VERSION_CHECK = "1"

$torchLib = python -c "import torch, os, sys; sys.stdout.write(os.path.join(os.path.dirname(torch.__file__), 'lib'))"
if (-not (Test-Path $torchLib)) { throw "PyTorch lib dir not found: $torchLib" }

# Prepend the path if it's not already in the PATH list
if (-not ($env:Path -split ';' | Where-Object { $_ -eq $torchLib })) {
    $env:Path = "$torchLib;$env:Path"
}

Write-Host "Configured LIBTORCH_USE_PYTORCH=1 and updated Path with $torchLib"


