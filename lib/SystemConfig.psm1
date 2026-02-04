# System Configuration Library
# Provides functions for system-level configuration

function Initialize-PackageManagers {
    <#
    .SYNOPSIS
        Initializes and configures package managers (NuGet, PSGallery, Chocolatey).
    #>
    param()

    Write-Host "Configuring PSGallery..." -ForegroundColor Green
    Install-PackageProvider NuGet -MinimumVersion '2.8.5.201' -Force
    Set-PSRepository -Name PSGallery -InstallationPolicy Trusted

    # Check if PowerShellGet needs to be installed
    if (-not (Get-InstalledModule -Name PowerShellGet -ErrorAction SilentlyContinue)) {
        Write-Host "Installing PowerShellGet..." -ForegroundColor Green
        Install-Module -Name "PowerShellGet" -AllowClobber -Force -Scope AllUsers
        Write-Warning "PowerShellGet installed. A reboot may be required."
    }
}

function Initialize-WinGet {
    <#
    .SYNOPSIS
        Configures WinGet settings.
    #>
    param(
        [Parameter(Mandatory = $false)]
        [bool]$EnableHashOverride = $true
    )

    if ($EnableHashOverride) {
        Write-Host "Enabling WinGet InstallerHashOverride..." -ForegroundColor Green
        winget settings --enable InstallerHashOverride
    }
}

function Install-DotNetSDK {
    <#
    .SYNOPSIS
        Installs .NET SDK using the official install script.
    #>
    param()

    Write-Host "Installing .NET SDKs for Windows..." -ForegroundColor Green
    powershell -NoProfile -ExecutionPolicy unrestricted -Command `
        "[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; &([scriptblock]::Create((Invoke-WebRequest -UseBasicParsing 'https://dot.net/v1/dotnet-install.ps1'))) -Channel LTS"
    
    Write-Host "Enabling .NET Framework 3.5..." -ForegroundColor Green
    Enable-WindowsOptionalFeature -Online -FeatureName NetFx3
}

function Configure-SystemPaths {
    <#
    .SYNOPSIS
        Configures system PATH variables.
    #>
    param(
        [Parameter(Mandatory = $false)]
        [string]$SetPathFunctionPath
    )

    if (-not $SetPathFunctionPath) {
        $SetPathFunctionPath = Join-Path $PSScriptRoot "..\scripts\functions\Set-PathVariable.ps1"
    }

    if (Test-Path $SetPathFunctionPath) {
        . $SetPathFunctionPath

        # Add Git binaries to Path
        Write-Host "Adding Git utilities to system PATH..." -ForegroundColor Green
        Set-PathVariable -AddPath "C:\Program Files\Git\usr\bin" -Scope "Machine"

        # Add Python to Path
        try {
            $pythonPath = (py -c "import os, sys; print(os.path.dirname(sys.executable))")
            if ($pythonPath) {
                Write-Host "Adding Python to system PATH..." -ForegroundColor Green
                Set-PathVariable -AddPath $pythonPath -Scope "Machine"
            }
        }
        catch {
            Write-Warning "Could not determine Python path. Skipping Python PATH configuration."
        }
    }
    else {
        Write-Warning "Set-PathVariable.ps1 not found. Skipping PATH configuration."
    }
}

function Update-PythonPip {
    <#
    .SYNOPSIS
        Updates pip to the latest version.
    #>
    param()

    Write-Host "Updating pip..." -ForegroundColor Green
    py -m pip install --upgrade pip
}

function Invoke-ConfigurationScript {
    <#
    .SYNOPSIS
        Executes a configuration script from the scripts folder.
    
    .PARAMETER ScriptName
        Name of the script to execute (e.g., "Configure-Windows.ps1").
    .PARAMETER ScriptsPath
        Path to the scripts folder.
    #>
    param(
        [Parameter(Mandatory = $true)]
        [string]$ScriptName,
        
        [Parameter(Mandatory = $false)]
        [string]$ScriptsPath
    )

    if (-not $ScriptsPath) {
        $ScriptsPath = Join-Path $PSScriptRoot "..\scripts"
    }

    $scriptPath = Join-Path $ScriptsPath $ScriptName

    if (Test-Path $scriptPath) {
        Write-Host "Executing $ScriptName..." -ForegroundColor Green
        Write-Host "------------------------------------" -ForegroundColor Green
        & $scriptPath
    }
    else {
        Write-Warning "Script not found: $scriptPath"
    }
}

Export-ModuleMember -Function @(
    'Initialize-PackageManagers',
    'Initialize-WinGet',
    'Install-DotNetSDK',
    'Configure-SystemPaths',
    'Update-PythonPip',
    'Invoke-ConfigurationScript'
)
