param([Parameter(Mandatory)][string]$Godot, [switch]$ExportWindows)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$binary = (Resolve-Path -LiteralPath $Godot).Path
$project = Join-Path $root 'game'
$build = Join-Path $root 'build'
New-Item -ItemType Directory -Force -Path $build | Out-Null
$oldData=$env:APPDATA
function Invoke-GameCheck {
    param([string[]]$Options)
    $result = & $binary --headless --path $project @Options 2>&1
    $code = $LASTEXITCODE
    $errors = $result | Select-String -Pattern 'SCRIPT ERROR|^\s*ERROR:|^\s*WARNING:'
    if ($code -ne 0 -or $errors) {
        $result | Write-Output
        throw "Godot failed with exit code $code"
    }
    $result | Select-String -Pattern 'CHECKS|FAILED'
}
try {
    $env:APPDATA=$build
    Invoke-GameCheck -Options @('--import')
    Invoke-GameCheck -Options @('--script','res://tests/check.gd','--','--qa')
    Invoke-GameCheck -Options @('--quit-after','120')
    if ($ExportWindows) {
        Invoke-GameCheck -Options @('--export-release','Windows')
        Invoke-GameCheck -Options @('--script',(Join-Path $root 'tools/licenses.gd'))
        $target = Join-Path $build 'Em Tramitacao.exe'
        if (!(Test-Path -LiteralPath $target)) {throw 'No Windows export'}
        $zip = Join-Path $build 'Em-Tramitacao-Windows.zip'
        Compress-Archive -LiteralPath $target,(Join-Path $build 'Godot-LICENSES.txt'),(Join-Path $root 'LEIA-ME.txt') -DestinationPath $zip -Force
        Get-Item -LiteralPath $zip
    }
} finally {
    $env:APPDATA=$oldData
}
