<#
.SYNOPSIS
    Installs a custom Windows development environment.

.DESCRIPTION
    This script is a wrapper around bootstrap.ps1 configured for
    a custom development environment. It uses your personalized configuration
    from config/profiles/custom.psd1.

    To create a custom profile:
    1. Copy an existing profile:
       Copy-Item config\profiles\light.psd1 config\profiles\custom.psd1
    2. Edit config/profiles/custom.psd1 to select your workloads
    3. Run this script
    
    All functionality is controlled via workloads - no Skip parameters needed!
    Want to skip something? Just don't add its workload to your custom.psd1

.PARAMETER ConfigPath
    Custom path to configuration directory. Defaults to ./config

.PARAMETER CustomConfigPath
    Full path to custom profile file. If not provided, uses config/profiles/custom.psd1

.EXAMPLE
    .\Install-Custom.ps1
    Installs using config/profiles/custom.psd1

.EXAMPLE
    .\Install-Custom.ps1 -CustomConfigPath "C:\MyConfigs\myprofile.psd1"
    Uses custom configuration from specified location.
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory = $false)]
    [string]$ConfigPath,

    [Parameter(Mandatory = $false)]
    [string]$CustomConfigPath
)

#Requires -RunAsAdministrator

# Determine custom config path
if (-not $CustomConfigPath) {
    if (-not $ConfigPath) {
        $ConfigPath = Join-Path $PSScriptRoot "config"
    }
    $CustomConfigPath = Join-Path $ConfigPath "profiles\custom.psd1"
}

if (-not (Test-Path $CustomConfigPath)) {
    Write-Host "Custom configuration not found!" -ForegroundColor Red
    Write-Host ""
    Write-Host "To create a custom profile:" -ForegroundColor Yellow
    Write-Host "  1. Copy an existing profile:" -ForegroundColor Cyan
    Write-Host "     Copy-Item config\profiles\light.psd1 config\profiles\custom.psd1" -ForegroundColor White
    Write-Host ""
    Write-Host "  2. Edit config/profiles/custom.psd1 to select your workloads" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "  3. Run this script again:" -ForegroundColor Cyan
    Write-Host "     .\Install-Custom.ps1" -ForegroundColor White
    Write-Host ""
    Write-Host "Tip: Everything is a workload - just add/remove from the Workloads array!" -ForegroundColor Yellow
    Write-Host ""
    exit 1
}

Write-Host "Using custom configuration from: $CustomConfigPath" -ForegroundColor Green
Write-Host ""

$bootstrapPath = Join-Path $PSScriptRoot "bootstrap.ps1"
$params = @{
    Profile = 'Custom'
    CustomConfigPath = $CustomConfigPath
}

if ($ConfigPath) {
    $params.ConfigPath = $ConfigPath
}

& $bootstrapPath @params
