<#
.SYNOPSIS
    Modular Windows Bootstrap Script for Development Environment Setup

.DESCRIPTION
    This script automates the setup of a Windows development environment with configurable
    profiles. It installs applications, tools, and configures system settings based on the 
    selected profile (Full, Light, or Custom).
    
    All functionality is delivered through workloads. Want Windows configuration? Add the
    "windows-config" workload. Want cleanup? Add "cleanup" workload. The bootstrap script
    simply initializes package managers and installs the workloads you specify.

.PARAMETER Profile
    Installation profile to use (Full, Light, or Custom).
    - Full: Complete development environment with all tools
    - Light: Essential development tools only
    - Custom: User-defined configuration (requires custom profile file)

.PARAMETER ConfigPath
    Custom path to configuration directory. Defaults to ./config

.PARAMETER CustomConfigPath
    Path to custom profile configuration file (for -Profile Custom).

.PARAMETER UseBoxstarter
    Indicates the script is being run via Boxstarter.

.EXAMPLE
    .\bootstrap.ps1 -Profile Light
    Installs a light development environment with essential tools.

.EXAMPLE
    .\bootstrap.ps1 -Profile Full
    Installs full development environment with all workloads.

.EXAMPLE
    .\bootstrap.ps1 -Profile Custom -CustomConfigPath "C:\MyConfigs\custom.psd1"
    Uses custom configuration from specified path.

.NOTES
    Author: Eric Boyd
    Requires: PowerShell 5.1 or higher, Administrator privileges
    
    Control what gets installed by adding/removing workloads in your profile.
    No need for Skip parameters - if you don't want something, don't add its workload.
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory = $false)]
    [ValidateSet('Full', 'Light', 'Custom')]
    [string]$Profile = 'Light',

    [Parameter(Mandatory = $false)]
    [string]$ConfigPath,

    [Parameter(Mandatory = $false)]
    [string]$CustomConfigPath,

    [Parameter(Mandatory = $false)]
    [switch]$UseBoxstarter
)

#Requires -RunAsAdministrator

# Script setup
$ErrorActionPreference = 'Stop'
$ScriptRoot = $PSScriptRoot
if (-not $ConfigPath) {
    $ConfigPath = Join-Path $ScriptRoot "config"
}

# Display banner
Write-Host "======================================" -ForegroundColor Cyan
Write-Host " Windows Development Environment Setup" -ForegroundColor Cyan
Write-Host " Profile: $Profile" -ForegroundColor Cyan
Write-Host "======================================" -ForegroundColor Cyan
Write-Host ""

# Import library modules
Write-Host "Loading libraries..." -ForegroundColor Green
$libPath = Join-Path $ScriptRoot "lib"
Import-Module (Join-Path $libPath "ConfigLoader.psm1") -Force
Import-Module (Join-Path $libPath "AppInstaller.psm1") -Force
Import-Module (Join-Path $libPath "SystemConfig.psm1") -Force

# Handle Boxstarter mode
if ($UseBoxstarter -and $Boxstarter) {
    Write-Host "Running in Boxstarter mode..." -ForegroundColor Yellow
    # Get the base URI path from the ScriptToCall value
    $bstrappackage = "-bootstrapPackage"
    $helperUri = $Boxstarter['ScriptToCall']
    $strpos = $helperUri.IndexOf($bstrappackage)
    $helperUri = $helperUri.Substring($strpos + $bstrappackage.Length)
    $helperUri = $helperUri.TrimStart("'", " ")
    $helperUri = $helperUri.TrimEnd("'", " ")
    $helperUri = $helperUri.Substring(0, $helperUri.LastIndexOf("/"))
    $helperUri += "/scripts"
    Write-Host "Helper script base URI: $helperUri" -ForegroundColor Green
}

# Load configurations
Write-Host "Loading configuration files..." -ForegroundColor Green

# Load workload-based profile configuration
$profileConfig = Import-ProfileConfig -ProfileName $Profile -ConfigRoot $ConfigPath -CustomConfigPath $CustomConfigPath

if (-not $profileConfig.ContainsKey('ResolvedWorkloads')) {
    throw "Profile configuration must be workload-based. Legacy profiles are no longer supported."
}

Write-Host "Loaded profile with $($profileConfig.ResolvedWorkloads.Count) workloads." -ForegroundColor Green
Write-Host ""

# ============================================================================
# Phase 1: Package Manager Initialization
# ============================================================================
Write-Host ""
Write-Host "========================" -ForegroundColor Cyan
Write-Host " Initializing Package Managers" -ForegroundColor Cyan
Write-Host "========================" -ForegroundColor Cyan

Initialize-PackageManagers

# Always initialize WinGet with hash override
# Use winget-config workload for advanced configuration
Initialize-WinGet -EnableHashOverride $true

# ============================================================================
# Phase 2: Workload Installation
# ============================================================================
if ($profileConfig.ResolvedWorkloads -and $profileConfig.ResolvedWorkloads.Count -gt 0) {
    Write-Host ""
    Write-Host "========================" -ForegroundColor Cyan
    Write-Host " Installing Workloads" -ForegroundColor Cyan
    Write-Host "========================" -ForegroundColor Cyan
    
    $workloadNumber = 0
    $totalWorkloads = $profileConfig.ResolvedWorkloads.Count
    
    foreach ($workload in $profileConfig.ResolvedWorkloads) {
        $workloadNumber++
        
        Write-Host ""
        Write-Host "──────────────────────────────────────" -ForegroundColor DarkCyan
        Write-Host "Workload [$workloadNumber/$totalWorkloads]: $($workload.Name)" -ForegroundColor Cyan
        Write-Host "──────────────────────────────────────" -ForegroundColor DarkCyan
        
        # Install PowerShell modules for this workload
        if ($workload.PowerShellModules -and $workload.PowerShellModules.Count -gt 0) {
            Write-Host "  Installing PowerShell modules..." -ForegroundColor Green
            Install-PowerShellModulesFromConfig -Modules $workload.PowerShellModules -Scope CurrentUser
        }
        
        # Install WinGet apps for this workload
        if ($workload.WinGetApps -and $workload.WinGetApps.Count -gt 0) {
            Write-Host "  Installing WinGet applications..." -ForegroundColor Green
            Install-WingetAppsFromConfig -Apps $workload.WinGetApps
        }
        
        # Install Chocolatey packages for this workload
        if ($workload.ChocolateyPackages -and $workload.ChocolateyPackages.Count -gt 0) {
            Write-Host "  Installing Chocolatey packages..." -ForegroundColor Green
            Install-ChocolateyPackages -Packages $workload.ChocolateyPackages
        }
        
        # Install GitHub CLI extensions for this workload
        if ($workload.GitHubExtensions -and $workload.GitHubExtensions.Count -gt 0) {
            Write-Host "  Installing GitHub CLI extensions..." -ForegroundColor Green
            Install-GitHubCliExtensions -Extensions $workload.GitHubExtensions
        }
        
        # Run custom installer for this workload
        if ($workload.CustomInstaller) {
            Write-Host "  Running custom installer..." -ForegroundColor Green
            Invoke-CustomWorkloadInstaller -Installer $workload.CustomInstaller -ProfileConfig $profileConfig
        }
        
        Write-Host "  ✓ Workload complete: $($workload.Name)" -ForegroundColor DarkGreen
    }
}

# ============================================================================
# Completion
# ============================================================================
Write-Host ""
Write-Host "======================================" -ForegroundColor Green
Write-Host " Bootstrap Complete!" -ForegroundColor Green
Write-Host "======================================" -ForegroundColor Green
Write-Host ""
Write-Host "Review the output above for any errors or warnings." -ForegroundColor Yellow
Write-Host "You may need to restart your computer to complete the installation." -ForegroundColor Yellow
Write-Host ""
