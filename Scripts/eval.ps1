#requires -Version 5.1
<#
.SYNOPSIS
    Lance CREval sur un rapport .cr : contrôle, applique les ordres et écrit
    le CR du tour suivant.

.DESCRIPTION
    Les sorties suivent les valeurs par défaut de CREval :
      output\<tour-suivant>-<nom-input>-result.cr
      output\<tour-suivant>-<nom-input>-orders-result.txt
    Le dossier output est créé automatiquement dans le répertoire courant
    (ici, le dossier du script).

.PARAMETER InputCr
    Rapport .cr d'entrée (obligatoire).

.PARAMETER OrderFile
    Fichiers d'ordres facultatifs. Sans eux, CREval utilise les ordres
    confirmés intégrés au rapport d'entrée.

.EXAMPLE
    .\eval.ps1 -InputCr .\1472-tLwn-histo.cr
    .\eval.ps1 -InputCr .\1474-tLwn-test.cr -OrderFile .\orders.txt
    .\eval.ps1 -InputCr .\1474-tLwn-test.cr -EcheckPath "C:\ext\echeck\e3"
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true, Position = 0)]
    [string]   $InputCr,
    [string]   $Hierarchy,
    [string]   $EcheckPath = 'C:\crtools\echeck\e2',
    [string[]] $OrderFile  = @()
)

$ErrorActionPreference = 'Stop'

if (-not $Hierarchy) { $Hierarchy = Join-Path $PSScriptRoot 'eressea.crh' }

Push-Location $PSScriptRoot
try {
    $exe = 'C:\crtools\CREval.exe'

    if (-not (Test-Path $exe))       { throw "CREval.exe introuvable : $exe" }
    if (-not (Test-Path $InputCr))   { throw "Rapport d'entrée introuvable : $InputCr" }
    if (-not (Test-Path $Hierarchy)) { throw "Fichier de hiérarchie introuvable : $Hierarchy" }
    if ([string]::IsNullOrWhiteSpace($EcheckPath)) {
        throw "ECHECKPATH n'est pas défini. Définissez-le ou passez -EcheckPath."
    }

    $crevalArgs = @(
        '-l', '-C', '-w6',
        '-f', $InputCr,
        '-H', $Hierarchy,
        '-P', $EcheckPath,
        '-i', $PSScriptRoot
    )
    $crevalArgs += $OrderFile

    & $exe @crevalArgs
    $rc = $LASTEXITCODE

    # CREval renvoie -42 quand aucune unité avec ordres n'a été lue ; le CR
    # est malgré tout écrit. On recherche donc les nouveaux noms incrémentés.
    $outDir = Join-Path (Get-Location) 'output'
    $base   = [System.IO.Path]::GetFileNameWithoutExtension($InputCr)

    $outCr = Get-ChildItem -Path $outDir -Filter '*-result.cr' -File -ErrorAction SilentlyContinue |
        Where-Object { $_.Name -notmatch '-orders-result\.txt$' } |
        Sort-Object LastWriteTime -Descending |
        Select-Object -First 1

    $outReport = Get-ChildItem -Path $outDir -Filter '*-orders-result.txt' -File -ErrorAction SilentlyContinue |
        Sort-Object LastWriteTime -Descending |
        Select-Object -First 1

    if (-not $outCr) {
        throw "CREval a échoué (code $rc) : aucun *-result.cr n'a été créé dans $outDir."
    }

    $outCr = $outCr.FullName
    $outReport = if ($outReport) { $outReport.FullName } else { $null }

    Write-Host ''
    Write-Host "CR projeté : $outCr"
    Write-Host "Rapport    : $outReport"
    Write-Host "Code       : $rc"
}
finally {
    Pop-Location
}
