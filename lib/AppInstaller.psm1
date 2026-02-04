# App Installation Library
# Provides functions for installing applications from different sources

function Install-WingetAppsFromConfig {
    <#
    .SYNOPSIS
        Installs applications using winget from a configuration hashtable.
    
    .PARAMETER Apps
        Array of app definitions from configuration file.
    #>
    param(
        [Parameter(Mandatory = $true)]
        [array]$Apps
    )

    # Source the Install-WingetApps function if available
    $functionsPath = Join-Path $PSScriptRoot "..\scripts\functions\Install-WingetApps.ps1"
    if (Test-Path $functionsPath) {
        . $functionsPath
        Install-WingetApps $Apps
    }
    else {
        Write-Warning "Install-WingetApps.ps1 not found at $functionsPath"
    }
}

function Install-ChocolateyPackages {
    <#
    .SYNOPSIS
        Installs packages using Chocolatey.
    
    .PARAMETER Packages
        Array of package definitions with name and optional parameters.
    #>
    param(
        [Parameter(Mandatory = $true)]
        [array]$Packages
    )

    foreach ($package in $Packages) {
        $packageName = $package.name
        $params = $package.params

        Write-Host "Installing $packageName via Chocolatey..." -ForegroundColor Green

        if ($params) {
            choco install -y $packageName --params=$params
        }
        else {
            choco install -y $packageName
        }
    }
}

function Install-PowerShellModulesFromConfig {
    <#
    .SYNOPSIS
        Installs PowerShell modules from configuration.
    
    .PARAMETER Modules
        Array of module names to install.
    .PARAMETER Scope
        Installation scope (CurrentUser or AllUsers).
    #>
    param(
        [Parameter(Mandatory = $true)]
        [array]$Modules,
        
        [Parameter(Mandatory = $false)]
        [ValidateSet('CurrentUser', 'AllUsers')]
        [string]$Scope = 'CurrentUser'
    )

    foreach ($module in $Modules) {
        Write-Host "Installing PowerShell module: $module" -ForegroundColor Green
        
        switch ($module) {
            'PSReadLine' {
                Install-Module -Name $module -AllowPrerelease -Scope $Scope -Force -SkipPublisherCheck
            }
            default {
                Install-Module -Name $module -Force -Scope $Scope
            }
        }
    }
}

function Install-GitHubCliExtensions {
    <#
    .SYNOPSIS
        Installs GitHub CLI extensions.
    
    .PARAMETER Extensions
        Array of extension names (e.g., "github/gh-copilot").
    #>
    param(
        [Parameter(Mandatory = $true)]
        [array]$Extensions
    )

    foreach ($extension in $Extensions) {
        Write-Host "Installing GitHub CLI extension: $extension" -ForegroundColor Green
        gh extension install $extension
    }
}

function Install-VSCodeWithExtensions {
    <#
    .SYNOPSIS
        Installs VS Code and VS Code Insiders with specific settings.
    #>
    param(
        [Parameter(Mandatory = $false)]
        [bool]$InstallStable = $true,
        
        [Parameter(Mandatory = $false)]
        [bool]$InstallInsiders = $true
    )

    $overrideParams = '/VERYSILENT /SP- /MERGETASKS="!runcode,!desktopicon,addcontextmenufiles,addcontextmenufolders,associatewithfiles,addtopath"'

    if ($InstallStable) {
        Write-Host "Installing Visual Studio Code (Stable)..." -ForegroundColor Green
        winget install --force Microsoft.VisualStudioCode --override $overrideParams
    }

    if ($InstallInsiders) {
        Write-Host "Installing Visual Studio Code (Insiders)..." -ForegroundColor Green
        winget install --force Microsoft.VisualStudioCode.Insiders --override $overrideParams
    }
}

function Install-VisualStudioFromConfig {
    <#
    .SYNOPSIS
        Installs Visual Studio with specified workloads.
    
    .PARAMETER Config
        Configuration object containing Visual Studio settings.
    #>
    param(
        [Parameter(Mandatory = $true)]
        [hashtable]$Config
    )

    $workloadsString = ($Config.Workloads | ForEach-Object { "--add $_" }) -join " "

    if ($Config.InstallVS2022) {
        Write-Host "Installing Visual Studio 2022 Enterprise..." -ForegroundColor Green
        winget install --id Microsoft.VisualStudio.2022.Enterprise --override "--quiet $workloadsString"
    }

    if ($Config.InstallVS2022Preview) {
        Write-Host "Installing Visual Studio 2022 Enterprise Preview..." -ForegroundColor Green
        winget install --id Microsoft.VisualStudio.2022.Enterprise.Preview --override "--quiet $workloadsString"
    }
}

function Install-SQLServerFromConfig {
    <#
    .SYNOPSIS
        Installs SQL Server with specified instance name.
    
    .PARAMETER Config
        Configuration object containing SQL Server settings.
    #>
    param(
        [Parameter(Mandatory = $true)]
        [hashtable]$Config
    )

    if ($Config.InstallSQLServer) {
        Write-Host "Installing SQL Server 2022 Developer Edition..." -ForegroundColor Green
        winget install --silent --id "Microsoft.SQLServer.2022.Developer" `
            --override " /INSTANCENAME=`"$($Config.InstanceName)`"" `
            --accept-package-agreements --accept-source-agreements --ignore-security-hash
    }
}

function Invoke-CustomWorkloadInstaller {
    <#
    .SYNOPSIS
        Executes a single custom installer function for a workload.
    
    .PARAMETER Installer
        Custom installer information object with InstallerFunction and optional ConfigSection.
    .PARAMETER ProfileConfig
        Profile configuration hashtable containing configuration sections.
    
    .DESCRIPTION
        Processes a single workload with a custom installer.
        Some installers require configuration from profile (VS, SQL Server).
        Others run without configuration (Hyper-V, WSL, config scripts).
    #>
    param(
        [Parameter(Mandatory = $true)]
        [hashtable]$Installer,
        
        [Parameter(Mandatory = $true)]
        [hashtable]$ProfileConfig
    )

    if ($null -eq $Installer) {
        return
    }
    
    try {
        # Check if this installer needs configuration from profile
        if ($Installer.ConfigSection) {
            $configSection = $ProfileConfig.($Installer.ConfigSection)
            
            # Check if the configuration section exists
            if ($null -eq $configSection) {
                Write-Host "    Skipped: No configuration found in profile ($($Installer.ConfigSection) section)" -ForegroundColor DarkGray
                return
            }
            
            # Invoke with configuration
            & $Installer.InstallerFunction -Config $configSection
        }
        else {
            # Invoke without configuration (e.g., Hyper-V, WSL, config scripts)
            & $Installer.InstallerFunction
        }
    }
    catch {
        Write-Warning "Failed to execute $($Installer.InstallerFunction): $_"
    }
}

function Invoke-CustomWorkloadInstallers {
    <#
    .SYNOPSIS
        Executes custom installer functions for workloads that require special handling.
    
    .PARAMETER CustomInstallers
        Array of custom installer information from workload resolution.
    .PARAMETER ProfileConfig
        Profile configuration hashtable containing configuration sections.
    
    .DESCRIPTION
        Processes workloads with custom installers.
        Some installers require configuration from profile (VS, SQL Server).
        Others run without configuration (Hyper-V, WSL, config scripts).
    #>
    param(
        [Parameter(Mandatory = $true)]
        [array]$CustomInstallers,
        
        [Parameter(Mandatory = $true)]
        [hashtable]$ProfileConfig
    )

    if ($CustomInstallers.Count -eq 0) {
        return
    }

    Write-Host ""
    Write-Host "========================" -ForegroundColor Cyan
    Write-Host " Custom Workload Installers" -ForegroundColor Cyan
    Write-Host "========================" -ForegroundColor Cyan

    foreach ($installer in $CustomInstallers) {
        Write-Host ""
        Write-Host "  Installing $($installer.WorkloadName) via $($installer.InstallerFunction)..." -ForegroundColor Green
        
        try {
            # Check if this installer needs configuration from profile
            if ($installer.ConfigSection) {
                $configSection = $ProfileConfig.($installer.ConfigSection)
                
                # Check if the configuration section exists
                if ($null -eq $configSection) {
                    Write-Host "    Skipped: No configuration found in profile ($($installer.ConfigSection) section)" -ForegroundColor DarkGray
                    continue
                }
                
                # Invoke with configuration
                & $installer.InstallerFunction -Config $configSection
            }
            else {
                # Invoke without configuration (e.g., Hyper-V, WSL, config scripts)
                & $installer.InstallerFunction
            }
        }
        catch {
            Write-Warning "Failed to execute $($installer.InstallerFunction): $_"
        }
    }
}

function Install-HyperVFeature {
    <#
    .SYNOPSIS
        Enables Hyper-V Windows feature.
    #>
    Write-Host "Enabling Hyper-V feature (requires restart)..." -ForegroundColor Green
    
    # Use Install-HyperV.ps1 script
    $scriptPath = Join-Path $PSScriptRoot "..\scripts\Install-HyperV.ps1"
    if (Test-Path $scriptPath) {
        & $scriptPath
    }
    else {
        Write-Warning "Install-HyperV.ps1 not found at $scriptPath"
    }
}

function Install-WSLFeature {
    <#
    .SYNOPSIS
        Enables WSL Windows feature.
    #>
    Write-Host "Enabling WSL feature (requires restart)..." -ForegroundColor Green
    
    # Use Install-WSL.ps1 script
    $scriptPath = Join-Path $PSScriptRoot "..\scripts\Install-WSL.ps1"
    if (Test-Path $scriptPath) {
        & $scriptPath
    }
    else {
        Write-Warning "Install-WSL.ps1 not found at $scriptPath"
    }
}

function Invoke-WinGetConfiguration {
    <#
    .SYNOPSIS
        Runs WinGet configuration script.
    #>
    Write-Host "Configuring WinGet settings..." -ForegroundColor Green
    
    $scriptPath = Join-Path $PSScriptRoot "..\scripts\Configure-WinGet.ps1"
    if (Test-Path $scriptPath) {
        & $scriptPath
    }
    else {
        Write-Warning "Configure-WinGet.ps1 not found at $scriptPath"
    }
}

function Invoke-EdgeConfiguration {
    <#
    .SYNOPSIS
        Runs Edge configuration script.
    #>
    Write-Host "Configuring Microsoft Edge..." -ForegroundColor Green
    
    $scriptPath = Join-Path $PSScriptRoot "..\scripts\Configure-Edge.ps1"
    if (Test-Path $scriptPath) {
        & $scriptPath
    }
    else {
        Write-Warning "Configure-Edge.ps1 not found at $scriptPath"
    }
}

function Invoke-GitDiffConfiguration {
    <#
    .SYNOPSIS
        Runs Git diff tool configuration script.
    #>
    Write-Host "Configuring Git diff tools..." -ForegroundColor Green
    
    $scriptPath = Join-Path $PSScriptRoot "..\scripts\Configure-Git-Diff.ps1"
    if (Test-Path $scriptPath) {
        & $scriptPath
    }
    else {
        Write-Warning "Configure-Git-Diff.ps1 not found at $scriptPath"
    }
}

function Invoke-WindowsConfiguration {
    <#
    .SYNOPSIS
        Runs Windows system configuration scripts.
    #>
    Write-Host "Configuring Windows settings..." -ForegroundColor Green
    
    # Configure Windows
    $scriptPath = Join-Path $PSScriptRoot "..\scripts\Configure-Windows.ps1"
    if (Test-Path $scriptPath) {
        & $scriptPath
    }
    else {
        Write-Warning "Configure-Windows.ps1 not found at $scriptPath"
    }
    
    # Configure Power settings
    $scriptPath = Join-Path $PSScriptRoot "..\scripts\Configure-Power.ps1"
    if (Test-Path $scriptPath) {
        & $scriptPath
    }
    else {
        Write-Warning "Configure-Power.ps1 not found at $scriptPath"
    }
}

function Invoke-PathConfiguration {
    <#
    .SYNOPSIS
        Configures system PATH environment variable.
    #>
    Write-Host "Configuring system PATH..." -ForegroundColor Green
    
    # Import SystemConfig module which has Configure-SystemPaths
    $systemConfigPath = Join-Path $PSScriptRoot "SystemConfig.psm1"
    if (Test-Path $systemConfigPath) {
        Import-Module $systemConfigPath -Force
        Configure-SystemPaths
    }
    else {
        Write-Warning "SystemConfig.psm1 not found at $systemConfigPath"
    }
}

function Invoke-DesktopCleanup {
    <#
    .SYNOPSIS
        Removes desktop shortcuts.
    #>
    Write-Host "Cleaning up desktop shortcuts..." -ForegroundColor Green
    
    $scriptPath = Join-Path $PSScriptRoot "..\scripts\Remove-DesktopShortcuts.ps1"
    if (Test-Path $scriptPath) {
        & $scriptPath
    }
    else {
        Write-Warning "Remove-DesktopShortcuts.ps1 not found at $scriptPath"
    }
}

Export-ModuleMember -Function @(
    'Install-WingetAppsFromConfig',
    'Install-ChocolateyPackages',
    'Install-PowerShellModulesFromConfig',
    'Install-GitHubCliExtensions',
    'Install-VSCodeWithExtensions',
    'Install-VisualStudioFromConfig',
    'Install-SQLServerFromConfig',
    'Invoke-CustomWorkloadInstaller',
    'Invoke-CustomWorkloadInstallers',
    'Install-HyperVFeature',
    'Install-WSLFeature',
    'Invoke-WinGetConfiguration',
    'Invoke-EdgeConfiguration',
    'Invoke-GitDiffConfiguration',
    'Invoke-WindowsConfiguration',
    'Invoke-PathConfiguration',
    'Invoke-DesktopCleanup'
)
