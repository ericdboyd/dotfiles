<#
.SYNOPSIS
    Installs a full Windows development environment.

.DESCRIPTION
    This script is a wrapper around bootstrap.ps1 configured for
    a complete development environment installation. It includes all tools,
    applications, and configurations for comprehensive development work.
    
    Control what gets installed by editing config/profiles/full.psd1
    All functionality is controlled via workloads - no Skip parameters needed!

.EXAMPLE
    .\Install-Full.ps1
    Installs complete environment with all workloads from full.psd1
#>

[CmdletBinding()]
param()

#Requires -RunAsAdministrator

$bootstrapPath = Join-Path $PSScriptRoot "bootstrap.ps1"

& $bootstrapPath -Profile 'Full'
