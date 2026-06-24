#!/usr/bin/env pwsh
# Crea el esqueleto Clean Architecture de una feature nueva en lib/features/<name>.
# Reversa conceptual de la feature golden-path 'items'. Nombre en PLURAL (items, orders).
#
#   pwsh ./scripts/create-feature.ps1 -FeatureName orders
#
# Por defecto crea SOLO el esqueleto vacío (no acumula placeholders a medio hacer).
# El contrato OpenAPI del módulo debe existir antes en specs/ (design-first).
[CmdletBinding()]
param(
  [Parameter(Mandatory = $true)]
  [ValidatePattern('^[a-z][a-z0-9_]*$')]
  [string] $FeatureName
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$base = Join-Path $root "lib/features/$FeatureName"

if (Test-Path $base) {
  Write-Error "La feature '$FeatureName' ya existe en $base."
}

$dirs = @(
  'domain/entities', 'domain/repositories', 'domain/usecases',
  'data/datasources', 'data/models', 'data/repositories',
  'presentation/providers', 'presentation/pages', 'presentation/widgets'
)
foreach ($d in $dirs) {
  New-Item -ItemType Directory -Force (Join-Path $base $d) | Out-Null
  New-Item -ItemType File -Force (Join-Path $base "$d/.gitkeep") | Out-Null
}

Write-Host "Feature '$FeatureName' creada en lib/features/$FeatureName." -ForegroundColor Green
Write-Host "Siguiente: genera su cliente (bundle + build_runner) e implementa de adentro hacia afuera." -ForegroundColor Cyan
Write-Host "Ver docs/adding-a-feature.md." -ForegroundColor Cyan
