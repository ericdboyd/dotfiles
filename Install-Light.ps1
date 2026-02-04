<#
.SYNOPSIS
    Installs a lightweight Windows development environment.

.DESCRIPTION
    This script is a wrapper around bootstrap.ps1 configured for
    a lightweight development environment. It installs essential tools
    and applications without heavy workloads.
    
    Control what gets installed by editing config/profiles/light.psd1
    All functionality is controlled via workloads - no Skip parameters needed!

.EXAMPLE
    .\Install-Light.ps1
    Installs lightweight development environment with workloads from light.psd1
#>

[CmdletBinding()]
param()

#Requires -RunAsAdministrator

$bootstrapPath = Join-Path $PSScriptRoot "bootstrap.ps1"

& $bootstrapPath -Profile 'Light'
