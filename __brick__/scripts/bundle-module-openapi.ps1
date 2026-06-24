#!/usr/bin/env pwsh
# Bundle de los contratos OpenAPI por módulo: specs/ -> openapi-bundled/
# Usa @redocly/cli (MISMO bundler que el backend: preserva nombres de componentes).
# El resultado (openapi-bundled/<m>.openapi.json) es la entrada de build_runner
# (swagger_dart_code_generator) para generar lib/api/.
#
# Determinístico: commitea openapi-bundled/ y CI valida que no haya drift contra specs/.
[CmdletBinding()]
param(
  # Módulos a bundlear. El golden-path es 'items'; añade los tuyos aquí.
  [string[]] $Modules = @('items')
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$specsDir = Join-Path $root 'specs'
$outDir = Join-Path $root 'openapi-bundled'

if (-not (Test-Path $specsDir)) {
  Write-Error "No existe '$specsDir'. El submódulo specs/ debe estar montado (ver contrato §4)."
}
New-Item -ItemType Directory -Force $outDir | Out-Null

foreach ($m in $Modules) {
  $src = Join-Path $specsDir "modules/$m/openapi.yaml"
  $dst = Join-Path $outDir "$m.openapi.json"
  if (-not (Test-Path $src)) {
    Write-Warning "Módulo '$m' sin contrato en $src — se omite."
    continue
  }
  Write-Host "Bundling $m ..." -ForegroundColor Cyan
  npx --yes @redocly/cli@2 bundle $src --output $dst --ext json
}

Write-Host "Listo. Ahora: dart run build_runner build" -ForegroundColor Green
