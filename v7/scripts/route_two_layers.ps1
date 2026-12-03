param(
    [string]$Hls = 'C:/Xilinx/Vitis_HLS/2024.1/bin/vitis_hls.bat',
    [string]$Vivado = 'C:/Xilinx/Vivado/2024.1/bin/vivado.bat'
)

$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
Set-Location $root
$training = 'v7/prj_two_layers/training'
$run = 'v7/prj_two_layers_hardware'
if (!(Test-Path "$training/csim.txt") -or !(Test-Path "$training/golden")) {
    throw 'Run the fixed-point evaluation of the trained two-layer checkpoint first.'
}
New-Item -ItemType Directory $run | Out-Null
Copy-Item -LiteralPath v7/prj_two_layers/src -Destination "$run/src" -Recurse
Copy-Item -LiteralPath "$training/golden" -Destination "$run/golden" -Recurse
$env:V62_FEX_RUN = (Resolve-Path $run).Path

& $Hls -f v6/scripts/run_v62_fex_pipeline.tcl
if ($LASTEXITCODE) { throw 'Two-layer HLS synthesis failed.' }
if ((Get-FileHash "$training/csim.txt").Hash -ne (Get-FileHash "$run/candidate_out.txt").Hash) {
    throw 'Hardware-run C-sim output differs from the trained two-layer reference.'
}

$rtl = "$run/hls/sol1/syn/verilog"
Copy-Item -LiteralPath v4/result/v4.7/final_rtl/ResGRU.xdc -Destination "$rtl/ResGRU.xdc"
& $Vivado -mode batch -nojournal -log "$run/vivado.log" -source v5/scripts/route_v52_pynq.tcl -tclargs $rtl "$run/routed"
if ($LASTEXITCODE) { throw 'Two-layer Vivado implementation failed.' }
