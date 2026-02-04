<#
.SYNOPSIS
    Installs specific workloads without a full bootstrap.

.DESCRIPTION
    Allows installing individual workloads or combinations of workloads
    without running the complete bootstrap process. Useful for adding
    capabilities to an existing installation.

.PARAMETER Workload
    One or more workload names to install. Available workloads:
    
    BASE WORKLOADS:
    - terminal-and-shell: PowerShell, Terminal, shell modules
    - core-tools: 7zip, PowerToys, GitHub CLI
    - azure-core: Azure CLI and core tools
    - browsers: Chrome, Firefox, Edge Dev
    - communication-essential: Teams, Zoom, WhatsApp
    - productivity-essential: Office 365, OneDrive
    - git-tools: TortoiseGit, GitHub Desktop
    - dotnet-runtimes: .NET SDKs and runtimes
    - nodejs-python-base: Node.js, Python 3.12
    - base-utilities: FileZilla, Spotify
    
    ADDITIONAL WORKLOADS:
    - azure-development: Azure emulators and tools
    - containers: Docker, Kubernetes tools
    - python: Multiple Python versions
    - security-tools: Pen-testing tools
    - database: SQL Server tools
    - media-production: Video/audio editing
    - unity-development: Unity game engine
    - ai-tools: AI assistants and ML tools
    - bot-development: Bot Framework tools
    - microsoft-productivity: Power Platform
    - ide-tools: IDEs and build tools
    - utilities: System utilities
    - vpn-remote: VPN and remote access
    - file-management: Cloud storage
    - communication: Discord, Slack
    - edge-channels: Edge Beta/Canary
    - logitech: Logitech device software
    - elgato: Elgato Stream Deck software
    - miscellaneous: Various tools
    
    OPTIONAL EXTRAS:
    - service-fabric: Service Fabric runtime
    - kubernetes-advanced: Minikube, kompose
    - obs-studio: OBS streaming software
    - mysql-tools: MySQL Workbench
    - ai-extended: Copilot CLI, Claude
    - visual-studio-full: Full VS Professional
    - api-development: Insomnia, Hoppscotch
    - remote-advanced: mRemoteNG
    - hardware-tools: Corsair iCUE, NVIDIA
    
    WSL WORKLOADS:
    - wsl-minimal: Ubuntu, Kali Linux
    - wsl-standard: Minimal + Debian, openSUSE
    - wsl-full: All supported distributions

.PARAMETER ConfigPath
    Path to config directory (default: .\config)

.EXAMPLE
    .\Install-Workload.ps1 -Workload containers,python
    Installs Docker, Kubernetes tools, and Python environments

.EXAMPLE
    .\Install-Workload.ps1 -Workload azure-development,service-fabric
    Installs Azure development tools including Service Fabric
    
.EXAMPLE
    .\Install-Workload.ps1 -Workload containers,kubernetes-advanced
    Installs all container tools plus advanced Kubernetes tools

.EXAMPLE
    .\Install-Workload.ps1 -Workload wsl-full
    Installs all WSL distributions
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string[]]$Workload,
    
    [Parameter(Mandatory = $false)]
    [string]$ConfigPath = (Join-Path $PSScriptRoot "config")
)

$ErrorActionPreference = "Stop"

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Workload Installer" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Import required modules
$libPath = Join-Path $PSScriptRoot "lib"
Import-Module (Join-Path $libPath "ConfigLoader.psm1") -Force
Import-Module (Join-Path $libPath "AppInstaller.psm1") -Force

# Create temporary profile config
$tempProfile = @{
    Workloads = $Workload
    Features = @{
        InstallVSCodeExtensions = $false
        ConfigureWinGet = $false
    }
}

# Add WSL tier if specified
if ($WSLTier) {
    $tempProfile.WSL = @{ Tier = $WSLTier }
}

Write-Host "Workloads to install:" -ForegroundColor Green
foreach ($w in $Workload) {
    Write-Host "  - $w" -ForegroundColor White
}
Write-Host ""

# Resolve workloads
$resolved = Resolve-WorkloadApps -ProfileConfig $tempProfile -ConfigRoot $ConfigPath

if ($null -eq $resolved -or $resolved.Apps.Count -eq 0) {
    Write-Warning "No apps resolved from specified workloads."
    exit 1
}

Write-Host "`nResolved:" -ForegroundColor Green
Write-Host "  Apps: $($resolved.Apps.Count)" -ForegroundColor White
if ($resolved.ChocolateyPackages) {
    Write-Host "  Chocolatey packages: $($resolved.ChocolateyPackages.Count)" -ForegroundColor White
}
if ($resolved.PowerShellModules) {
    Write-Host "  PowerShell modules: $($resolved.PowerShellModules.Count)" -ForegroundColor White
}
if ($resolved.GitHubExtensions) {
    Write-Host "  GitHub CLI extensions: $($resolved.GitHubExtensions.Count)" -ForegroundColor White
}
Write-Host ""

# Source helper functions
$functionsPath = Join-Path $PSScriptRoot "scripts\functions"
if (Test-Path $functionsPath) {
    Get-ChildItem -Path $functionsPath -Filter "*.ps1" | ForEach-Object {
        . $_.FullName
    }
}

# Install apps
try {
    Write-Host "`n========================================" -ForegroundColor Cyan
    Write-Host "  Installing Applications" -ForegroundColor Cyan
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host ""
    
    Install-WingetAppsFromConfig -Apps $resolved.Apps
    
    # Install Chocolatey packages if any
    if ($resolved.ChocolateyPackages -and $resolved.ChocolateyPackages.Count -gt 0) {
        Write-Host "`nInstalling Chocolatey packages..." -ForegroundColor Cyan
        Install-ChocolateyPackages -Packages $resolved.ChocolateyPackages
    }
    
    # Install PowerShell modules if any
    if ($resolved.PowerShellModules -and $resolved.PowerShellModules.Count -gt 0) {
        Write-Host "`nInstalling PowerShell modules..." -ForegroundColor Cyan
        Install-PowerShellModulesFromConfig -Modules $resolved.PowerShellModules -Scope CurrentUser
    }
    
    # Install GitHub CLI extensions if any
    if ($resolved.GitHubExtensions -and $resolved.GitHubExtensions.Count -gt 0) {
        Write-Host "`nInstalling GitHub CLI extensions..." -ForegroundColor Cyan
        Install-GitHubCliExtensions -Extensions $resolved.GitHubExtensions
    }
    
    Write-Host "`n========================================" -ForegroundColor Green
    Write-Host "  Workload Installation Complete!" -ForegroundColor Green
    Write-Host "========================================" -ForegroundColor Green
    Write-Host ""
    Write-Host "Installed workloads: $($Workload -join ', ')" -ForegroundColor White
    Write-Host ""
    
} catch {
    Write-Host "`n========================================" -ForegroundColor Red
    Write-Host "  Installation Failed" -ForegroundColor Red
    Write-Host "========================================" -ForegroundColor Red
    Write-Host ""
    Write-Host "Error: $_" -ForegroundColor Red
    Write-Host ""
    exit 1
}
