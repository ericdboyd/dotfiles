# Configuration Loader Library
# Provides functions for loading and merging workload-based configuration files

function Import-BootstrapConfig {
    <#
    .SYNOPSIS
        Imports a configuration file (.psd1) and returns the hashtable.
    
    .PARAMETER ConfigPath
        Path to the configuration file.
    #>
    param(
        [Parameter(Mandatory = $true)]
        [string]$ConfigPath
    )

    if (-not (Test-Path $ConfigPath)) {
        throw "Configuration file not found: $ConfigPath"
    }

    Write-Host "Loading configuration from: $ConfigPath" -ForegroundColor Cyan
    $config = Import-PowerShellDataFile -Path $ConfigPath
    return $config
}

function Import-WorkloadConfig {
    <#
    .SYNOPSIS
        Imports a workload configuration file.
    
    .PARAMETER WorkloadName
        Name of the workload (e.g., "azure-development").
    .PARAMETER ConfigRoot
        Root directory containing config files.
    #>
    param(
        [Parameter(Mandatory = $true)]
        [string]$WorkloadName,
        
        [Parameter(Mandatory = $true)]
        [string]$ConfigRoot
    )

    $workloadPath = Join-Path $ConfigRoot "workloads\$WorkloadName.psd1"
    
    if (-not (Test-Path $workloadPath)) {
        Write-Warning "Workload not found: $WorkloadName (expected at $workloadPath)"
        return $null
    }

    Write-Host "  Loading workload: $WorkloadName" -ForegroundColor DarkCyan
    return Import-PowerShellDataFile -Path $workloadPath
}

function Resolve-WorkloadApps {
    <#
    .SYNOPSIS
        Resolves workloads into complete installation units.
    
    .PARAMETER ProfileConfig
        Profile configuration hashtable.
    .PARAMETER ConfigRoot
        Root directory containing config files.
    
    .DESCRIPTION
        Iterates through all workloads in the profile and builds complete workload objects.
        Each workload object contains all its components (WinGet apps, Chocolatey packages, 
        PowerShell modules, GitHub extensions, custom installers) as a cohesive unit.
        This ensures workloads are installed completely before moving to the next one.
    #>
    param(
        [Parameter(Mandatory = $true)]
        [hashtable]$ProfileConfig,
        
        [Parameter(Mandatory = $true)]
        [string]$ConfigRoot
    )

    $resolvedWorkloads = @()
    
    if (-not $ProfileConfig.ContainsKey('Workloads')) {
        throw "Profile does not define Workloads array. Only workload-based profiles are supported."
    }

    Write-Host "`nResolving workloads..." -ForegroundColor Cyan
    
    foreach ($workloadName in $ProfileConfig.Workloads) {
        $workload = Import-WorkloadConfig -WorkloadName $workloadName -ConfigRoot $ConfigRoot
        
        if ($null -eq $workload) {
            continue
        }

        # Build workload object with all components
        $workloadObject = @{
            Name = $workloadName
            WinGetApps = @()
            ChocolateyPackages = @()
            PowerShellModules = @()
            GitHubExtensions = @()
            CustomInstaller = $null
        }

        # Check if this workload has a custom installer
        if ($workload.ContainsKey('CustomInstaller')) {
            $workloadObject.CustomInstaller = @{
                InstallerFunction = $workload.CustomInstaller
                ConfigSection = $workload.ConfigSection
            }
            Write-Host "    → Custom installer: $($workload.CustomInstaller)" -ForegroundColor DarkGray
        }

        # Process packages from the workload and categorize by type
        if ($workload.ContainsKey('Packages')) {
            foreach ($pkg in $workload.Packages) {
                # Determine package type (default to WinGet if not specified)
                $pkgType = if ($pkg.ContainsKey('Type')) { $pkg.Type } else { 'WinGet' }
                
                # Add to appropriate collection within this workload
                switch ($pkgType) {
                    'Chocolatey' {
                        $workloadObject.ChocolateyPackages += $pkg
                    }
                    'PowerShellModule' {
                        $workloadObject.PowerShellModules += $pkg
                    }
                    'GitHubExtension' {
                        $workloadObject.GitHubExtensions += $pkg
                    }
                    default {
                        # WinGet or unrecognized types default to WinGet
                        $workloadObject.WinGetApps += $pkg
                    }
                }
            }
        }

        $resolvedWorkloads += $workloadObject
    }

    return @{
        Workloads = $resolvedWorkloads
    }
}

function Import-ProfileConfig {
    <#
    .SYNOPSIS
        Imports a profile configuration and resolves all workloads.
    
    .PARAMETER ProfileName
        Name of the profile (Full, Light, Custom).
    .PARAMETER ConfigRoot
        Root directory containing config files.
    .PARAMETER CustomConfigPath
        Optional path to custom profile config file.
    #>
    param(
        [Parameter(Mandatory = $true)]
        [ValidateSet('Full', 'Light', 'Custom')]
        [string]$ProfileName,
        
        [Parameter(Mandatory = $true)]
        [string]$ConfigRoot,
        
        [Parameter(Mandatory = $false)]
        [string]$CustomConfigPath
    )

    # Determine profile path
    $profilePath = $null
    if ($ProfileName -eq 'Custom' -and $CustomConfigPath) {
        $profilePath = $CustomConfigPath
    } else {
        $profilePath = Get-ProfilePath -ProfileName $ProfileName -ConfigRoot $ConfigRoot
    }

    Write-Host "Loading profile: $ProfileName" -ForegroundColor Green
    $profileConfig = Import-BootstrapConfig -ConfigPath $profilePath

    # Check if this is a workload-based config
    if (-not $profileConfig.ContainsKey('Workloads')) {
        throw "Profile must be workload-based. Legacy profiles are no longer supported."
    }
    
    # Resolve workloads
    $resolved = Resolve-WorkloadApps -ProfileConfig $profileConfig -ConfigRoot $ConfigRoot
    
    if ($resolved) {
        # Store resolved workloads as complete units
        $profileConfig.ResolvedWorkloads = $resolved.Workloads
    }

    return $profileConfig
}

function Get-ProfilePath {
    <#
    .SYNOPSIS
        Gets the path to a profile configuration file (workload-based format only).
    
    .PARAMETER ProfileName
        Name of the profile (Full, Light, Custom).
    .PARAMETER ConfigRoot
        Root directory containing config files.
    #>
    param(
        [Parameter(Mandatory = $true)]
        [ValidateSet('Full', 'Light', 'Custom')]
        [string]$ProfileName,
        
        [Parameter(Mandatory = $true)]
        [string]$ConfigRoot
    )

    # Workload-based format: config/profiles/*.psd1
    $profileMap = @{
        'Full'   = 'full.psd1'
        'Light'  = 'light.psd1'
        'Custom' = 'custom.psd1'
    }
    $filename = $profileMap[$ProfileName]
    $profilesDir = Join-Path $ConfigRoot "profiles"
    $path = Join-Path $profilesDir $filename

    if (-not (Test-Path $path)) {
        throw "Profile configuration file not found: $path. Only workload-based profiles (config/profiles/*.psd1) are supported."
    }

    return $path
}

Export-ModuleMember -Function @(
    'Import-BootstrapConfig',
    'Get-ProfilePath',
    'Import-WorkloadConfig',
    'Resolve-WorkloadApps',
    'Import-ProfileConfig'
)
