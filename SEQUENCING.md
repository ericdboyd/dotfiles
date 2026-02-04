# Installation Sequencing

## Overview

The bootstrap system handles installation sequencing through **2 simple phases** and **workload ordering**. The pure workload architecture means everything is controlled by your profile's workload list - no complex phase logic needed.

## Phase-Based Sequencing

The bootstrap script has only 2 phases:

### Phase 1: Package Manager Initialization
- WinGet initialization
- Chocolatey installation (if workloads need it)
- NuGet/PSGallery configuration

**Why first:** Required by all workload installations.

### Phase 2: Workload Installation
- **All workloads install in profile order**
- Each workload installs its packages:
  - WinGet apps (Type = WinGet, default)
  - Chocolatey packages (Type = Chocolatey)
  - PowerShell modules (Type = PowerShellModule)
  - GitHub CLI extensions (Type = GitHubExtension)
  - Custom installers (CustomInstaller = function name)

**Why simple:** Everything is a workload now! Windows config, path config, cleanup, system features - all workloads.

## Workload-Level Sequencing

**Workloads install in the order they appear in your profile:**

```powershell
# config/profiles/full.psd1
@{
    Workloads = @(
        "windows-config"           # Installs first
        "terminal-and-shell"       # Second
        "core-tools"               # Third
        # ... etc
        "cleanup"                  # Installs last
    )
}
```

**Best practice:** Order your workloads logically:
- System configuration workloads first
- Foundation tools early
- Heavy installs (IDEs, databases) later
- Configuration/cleanup workloads last

## Package-Level Sequencing

### Within a Workload

Packages within a workload install in the order they appear:

```powershell
@{
    Packages = @(
        @{Id = "Git.Git"}                    # Installed first
        @{Id = "GitHub.GitHubDesktop"}       # Second (may depend on Git)
        @{Id = "TortoiseGit.TortoiseGit"}    # Third (depends on Git)
    )
}
```

**Best practice:** List dependencies first, dependents after.

### Package Types

Packages are grouped and installed by type:
1. **WinGet packages** (Type = WinGet or default)
2. **Chocolatey packages** (Type = Chocolatey)
3. **PowerShell modules** (Type = PowerShellModule)
4. **GitHub CLI extensions** (Type = GitHubExtension)
5. **Custom installers** (CustomInstaller = function name)

This happens automatically based on the `Type` field.

## Custom Installer Sequencing

Workloads with custom installers run when they're reached in the profile order:

```powershell
Workloads = @(
    "core-tools"           # Standard packages install
    "vscode"               # Custom installer for VS Code + extensions
    "visual-studio-full"   # Custom installer for VS with workloads
    "sql-server"           # Custom installer for SQL with instance config
    "cleanup"              # Custom installer for desktop cleanup
)
```

**Each workload is processed completely** (all packages + custom installer) before moving to the next workload.

## Current Solution

**The pure workload architecture makes sequencing simple:**

- ✅ **Phase 1**: Package managers initialize
- ✅ **Phase 2**: Workloads install in profile order
- ✅ **Each workload**: Packages install in the order listed
- ✅ **Control everything**: Position workloads in your profile's array

**How to sequence workloads:**
1. List foundational workloads first (windows-config, terminal-and-shell)
2. System features in the middle (hyper-v, wsl-base)
3. Heavy installs later (visual-studio-full, sql-server)
4. Configuration last (path-config, cleanup)

## Example: Well-Ordered Profile

```powershell
@{
    Workloads = @(
        # 1. System configuration (run first)
        "windows-config"           # Windows Explorer, power settings
        
        # 2. Base workloads (foundation)
        "terminal-and-shell"       # PowerShell, Terminal, fonts
        "core-tools"               # 7zip, PowerToys, GitHub CLI
        "git-tools"                # TortoiseGit, GitHub Desktop
        "browsers"                 # Chrome, Firefox
        
        # 3. Development platforms
        "dotnet-runtimes"          # .NET SDKs
        "nodejs-python-base"       # Node.js, Python
        
        # 4. Cloud tools (depend on runtimes)
        "azure-core"               # Azure CLI, Bicep
        "azure-development"        # Azure Functions, Storage Explorer
        
        # 5. Advanced tools
        "containers"               # Docker Desktop
        "kubernetes-advanced"      # Kubectl, Minikube
        
        # 6. System features
        "hyper-v"                  # Hyper-V virtualization
        "wsl-base"                 # WSL feature
        "wsl-ubuntu"               # Ubuntu distribution
        
        # 7. IDEs and heavy installs (later, large downloads)
        "vscode"                   # VS Code with extensions
        "visual-studio-full"       # Visual Studio
        "sql-server"               # SQL Server
        
        # 8. Azure PowerShell modules
        "azure-powershell"         # Az, Microsoft.Graph modules
        
        # 9. Post-installation configuration (run last)
        "path-config"              # System PATH setup
        "cleanup"                  # Desktop shortcuts cleanup
    )
}
```

## Summary

**Current sequencing mechanisms:**
1. ✅ **2 Phases** - Package managers, then workloads
2. ✅ **Profile order** - Workloads install in array order
3. ✅ **Package order** - Within workload, packages install in array order
4. ✅ **Package types** - Automatic handling (WinGet, Choco, PowerShell, GitHub extensions)

**Best practice:** Control sequencing through profile workload order. Put foundational workloads first, configuration workloads last.

**Future enhancements (if needed):**
- Priority field for workloads (explicit numeric ordering)
- Dependency declarations (DependsOn = @("other-workload"))
- Topological sorting (automatic dependency resolution)

For now, simple profile ordering handles all sequencing needs!
