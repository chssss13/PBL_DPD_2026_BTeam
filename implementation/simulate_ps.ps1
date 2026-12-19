param([Parameter(Mandatory)][string]$RtlDirectory)
$ErrorActionPreference='Stop'
$root=$PSScriptRoot
$bin='C:/Xilinx/Vivado/2024.1/bin'
$rtl=(Resolve-Path -LiteralPath $RtlDirectory).Path
$sim=Join-Path $root 'ps_sim_build'
New-Item -ItemType Directory $sim -Force | Out-Null
foreach($path in @("$rtl/*.dat","$root/v5.1/test/*.hex","$root/generated/*.hex")){
 Copy-Item -Path $path -Destination $sim
}
Set-Location $sim
$files=(Get-ChildItem -Path "$rtl/*.v").FullName
& "$bin/xvlog.bat" -i "$root/generated" @files
if($LASTEXITCODE){exit $LASTEXITCODE}
& "$bin/xvlog.bat" --sv -i "$root/generated" "$root/ps/dpd_axi.sv" "$root/ps/lan_axi_tb.sv"
if($LASTEXITCODE){exit $LASTEXITCODE}
& "$bin/xelab.bat" lan_axi_tb -s lan_axi_tb -timescale 1ns/1ps
if($LASTEXITCODE){exit $LASTEXITCODE}
& "$bin/xsim.bat" lan_axi_tb -runall
exit $LASTEXITCODE

