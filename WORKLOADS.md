# Workload-Based Architecture

## Overview

The dotfiles repository has been refactored to use a **workload-based modular architecture** that eliminates code duplication and provides fine-grained control over what gets installed.

## Key Benefits

### 1. Zero Duplication
- Each app is defined once in a workload module
- Profiles reference workloads, not duplicate app lists
- Reduced from 250+ lines of duplicated apps to 0

### 2. Composable
- Mix and match workloads to create custom configurations
- Install individual workloads without full bootstrap
- Easy to add/remove specific capabilities

### 3. Fine-Grained Control
- **Unified package architecture** - all workloads use single `Packages` array
- Optional features are separate workloads (true composability)
- Example: Include Azure development + Service Fabric by adding both workloads

### 4. Clear Organization
- Workloads grouped by purpose/technology
- Easy to understand what each workload provides
- Self-documenting configuration files

## Structure

```
config/
├── workloads/                  # Modular workload definitions (53 total)
│   # Base workloads (10 - essential for all)
│   ├── terminal-and-shell.psd1
│   ├── core-tools.psd1
│   ├── azure-core.psd1
│   ├── browsers.psd1
│   ├── communication-essential.psd1
│   ├── productivity-essential.psd1
│   ├── git-tools.psd1
│   ├── dotnet-runtimes.psd1
│   ├── nodejs-python-base.psd1
│   ├── base-utilities.psd1
│   # Additional workloads (20 - selective capabilities)
│   ├── azure-development.psd1
│   ├── containers.psd1
│   ├── python.psd1
│   ├── security-tools.psd1
│   ├── database.psd1
│   ├── media-production.psd1
│   ├── unity-development.psd1
│   ├── ai-tools.psd1
│   ├── bot-development.psd1
│   ├── microsoft-productivity.psd1
│   ├── ide-tools.psd1
│   ├── utilities.psd1
│   ├── vpn-remote.psd1
│   ├── file-management.psd1
│   ├── communication.psd1
│   ├── edge-channels.psd1
│   ├── logitech.psd1
│   ├── elgato.psd1
│   ├── source-control.psd1
│   ├── miscellaneous.psd1
│   # WSL workloads (3 - choose one)
│   ├── wsl-minimal.psd1
│   ├── wsl-standard.psd1
│   ├── wsl-full.psd1
│   # Optional extras (9 - heavy-weight or specialized)
│   ├── service-fabric.psd1
│   ├── kubernetes-advanced.psd1
│   ├── obs-studio.psd1
│   ├── mysql-tools.psd1
│   ├── ai-extended.psd1
│   ├── visual-studio-full.psd1
│   ├── api-development.psd1
│   ├── remote-advanced.psd1
│   └── hardware-tools.psd1
├── profiles/                   # Profile definitions
│   ├── light.psd1             # 27 workloads (10 base + 16 additional + 1 WSL)
│   ├── full.psd1              # 40 workloads (10 base + 20 additional + 1 WSL + 9 optional)
│   └── example-custom.psd1    # Template for custom profiles
```

## Available Workloads

### Base Workloads (10 - Recommended for All Installations)

These workloads provide essential tools and are included in both light and full profiles:

| Workload | Description | Package Types |
|----------|-------------|---------------|
| terminal-and-shell | PowerShell, Windows Terminal, shell modules, fonts | WinGet, PowerShellModule, Chocolatey |
| core-tools | 7zip, PowerToys, GitHub CLI, gsudo, QuickLook, OhMyPosh | WinGet, GitHubExtension |
| azure-core | Azure CLI, Bicep, Functions Core Tools, azd, Storage Explorer | WinGet |
| browsers | Chrome, Firefox, Edge Dev | WinGet |
| communication-essential | Teams, Zoom, WhatsApp (business communication) | WinGet |
| productivity-essential | Office 365, OneDrive, Notion | WinGet |
| git-tools | TortoiseGit, GitHub Desktop | WinGet |
| dotnet-runtimes | .NET SDKs, runtimes, VC Redistributables | WinGet |
| nodejs-python-base | Node.js LTS, Python 3.12, Postman | WinGet |
| base-utilities | FileZilla, Spotify | Chocolatey |

### Additional Workloads (21 - Selective Capabilities)

These workloads provide specialized capabilities and can be selectively included:

| Workload | Description | Package Types |
|----------|-------------|---------------|
| azure-development | Azure emulators, tools, CLI | WinGet |
| containers | Docker, Kubernetes, Helm | WinGet |
| python | Python 3.9-3.13, Anaconda | WinGet |
| security-tools | Burp Suite, Wireshark, Nmap, ZAP | WinGet, Chocolatey |
| database | SQL Server tools | WinGet |
| media-production | Camtasia, Snagit, Audacity | WinGet |
| unity-development | Unity Hub, Unity engines | WinGet |
| ai-tools | Promptflow, Cursor | WinGet |
| bot-development | Bot Framework Emulator & Composer | WinGet |
| microsoft-productivity | Power Platform, OneNote, To Do, Whiteboard | WinGet |
| ide-tools | JetBrains, VS Build Tools | WinGet |
| utilities | Sysinternals, Fiddler, Wox, search tools | WinGet, Chocolatey |
| vpn-remote | VPN clients, SSH, Remote Desktop | WinGet |
| file-management | Dropbox, Google Drive, WebDeploy | WinGet |
| communication | Discord, Slack, Messenger (community/optional) | WinGet |
| edge-channels | Edge Beta/Canary | WinGet |
| logitech | Logitech device software | WinGet |
| elgato | Stream Deck, Control Center | WinGet |
| source-control | Sourcetree | WinGet |
| miscellaneous | Various tools | WinGet |

### WSL Workloads (3 - Choose One)

Pick one WSL workload based on your Linux distribution needs:

| Workload | Description | Distributions |
|----------|-------------|---------------|
| wsl-minimal | Essential distributions only | Ubuntu 22.04, Kali Linux |
| wsl-standard | Common distributions | Minimal + Debian, openSUSE Leap |
| wsl-full | All supported distributions | Standard + openSUSE Tumbleweed, SuperTux, Fedora Remix |

### Optional Extras (12 - Heavy-Weight or Specialized)

These workloads are heavy-weight installations or highly specialized tools. Only included in full profile or custom profiles that explicitly add them:

| Workload | Description | Package Types | Custom Installer | Previously |
|----------|-------------|---------------|------------------|------------|
| service-fabric | Service Fabric runtime | WinGet | No | azure-development optional |
| kubernetes-advanced | Minikube, kompose, K8s advanced tools | Chocolatey | No | containers optional |
| obs-studio | OBS Studio for streaming | WinGet | No | media-production optional |
| mysql-tools | MySQL Workbench | Chocolatey | No | database optional |
| ai-extended | GitHub Copilot CLI, Claude Desktop | GitHubExtension, WinGet | No | ai-tools optional |
| vscode | VS Code (stable + insiders) with extensions | Custom | **Yes** | Features.InstallVSCodeExtensions |
| visual-studio-full | Visual Studio 2019/2022 with workloads | WinGet, Custom | **Yes** | VisualStudio config |
| sql-server | SQL Server 2022 Developer + SSMS | WinGet, Custom | **Yes** | SQLServer config |
| api-development | Insomnia, Hoppscotch API tools | WinGet | No | ide-tools optional |
| remote-advanced | mRemoteNG advanced remote tools | WinGet | No | vpn-remote optional |
| hardware-tools | Corsair iCUE, NVIDIA Broadcast | WinGet | No | miscellaneous optional |
| elgato | Elgato Stream Deck software | WinGet | No | New workload |

> **Note:** Workloads marked with **Custom Installer = Yes** require additional configuration in your profile:
> - `vscode`: Requires `Features.InstallVSCodeExtensions = $true`  
> - `visual-studio-full`: Requires `VisualStudio` configuration section with workload list
> - `sql-server`: Requires `SQLServer` configuration section with instance name

## Usage

### Install Full Environment
```powershell
.\Install-Full.ps1
```

### Install Light Environment
```powershell
.\Install-Light.ps1
```

### Install Specific Workloads
```powershell
# Just containers and Python
.\Install-Workload.ps1 -Workload containers,python

# Azure development with Service Fabric
.\Install-Workload.ps1 -Workload azure-development,service-fabric

# Full Kubernetes stack (base + advanced)
.\Install-Workload.ps1 -Workload containers,kubernetes-advanced

# WSL with full distribution set
.\Install-Workload.ps1 -Workload wsl-full

# Elgato Stream Deck software
.\Install-Workload.ps1 -Workload elgato
```

### Create Custom Profile
```powershell
# Copy example
Copy-Item config\profiles\example-custom.psd1 config\profiles\custom.psd1

# Edit to select your workloads
notepad config\profiles\custom.psd1

# Install
.\Install-Custom.ps1
```

## Profile Format

### New Workload-Based Format
```powershell
@{
    # List of workloads to include (base + additional + optional)
    Workloads = @(
        # Base workloads (recommended for all)
        "terminal-and-shell"
        "core-tools"
        "azure-core"
        "browsers"
        "communication-essential"
        "productivity-essential"
        "git-tools"
        "dotnet-runtimes"
        "nodejs-python-base"
        "base-utilities"
        
        # Additional workloads (selective)
        "azure-development"
        "containers"
        "python"
        
        # Optional extras (if needed)
        "service-fabric"           # Add Service Fabric
        "kubernetes-advanced"      # Add K8s advanced tools
        "obs-studio"              # Add OBS streaming
        "wsl-full"                # Add all WSL distributions
        "elgato"                  # Add Elgato Stream Deck
    )
```

**Key Points:**
- Just list workloads you want - no complex nested options
- Want Service Fabric? Add `"service-fabric"` to array
- Want advanced Kubernetes? Add `"kubernetes-advanced"`
- Want all WSL distros? Add `"wsl-full"`
- Want Elgato software? Add `"elgato"`
- Simple, intuitive, composable

Note: Special configurations (Visual Studio, SQL Server) are still defined in profile for workload-specific settings.
## Workload Module Format

Each workload uses a **unified package structure**:

```powershell
# Workload with single package type (WinGet is default)
@{
    Packages = @(
        @{Id = "Docker.DockerDesktop"}
        @{Id = "Kubernetes.kubectl"}
        @{Name = "Helm"; Id = "Helm.Helm"}
    )
}

# Workload with multiple package types
@{
    Packages = @(
        # WinGet packages (default type)
        @{Id = "Microsoft.PowerShell"}
        @{Id = "Microsoft.WindowsTerminal"}
        
        # PowerShell modules
        @{Type = "PowerShellModule"; Name = "posh-git"}
        @{Type = "PowerShellModule"; Name = "PSReadLine"}
        
        # Chocolatey packages
        @{Type = "Chocolatey"; Name = "git"}
        @{Type = "Chocolatey"; Name = "cascadia-code-nerd-font"}
        
        # GitHub CLI extensions
        @{Type = "GitHubExtension"; Name = "github/gh-copilot"}
    )
}
```

**Package Types:**
- **WinGet** (default) - Windows Package Manager
- **Chocolatey** - Chocolatey packages
- **PowerShellModule** - PowerShell Gallery modules
- **GitHubExtension** - GitHub CLI extensions

See [UNIFIED-PACKAGE-ARCHITECTURE.md](UNIFIED-PACKAGE-ARCHITECTURE.md) for complete details.

## Adding New Workloads

1. Create `config/workloads/my-workload.psd1`:
```powershell
@{
    Packages = @(
        @{Id = "App1"}
        @{Id = "App2"}
        @{Type = "Chocolatey"; Name = "package1"}
    )
}
```

2. Reference in profile:
```powershell
@{
    Workloads = @(
        "my-workload"  # Just add to array!
    )
}
```

3. Install:
```powershell
.\Install-Workload.ps1 -Workload my-workload
```

**That's it!** No complex nesting, no special configuration. Just add packages to the workload and the workload to your profile.

## Technical Details

### ConfigLoader Functions
- `Import-ProfileConfig` → Loads profile and resolves workloads
- `Import-WorkloadConfig` → Loads individual workload module
- `Resolve-WorkloadApps` → Returns complete workload objects with all packages
- `Get-ProfilePath` → Finds profile file (full.psd1, light.psd1, custom.psd1)

### Bootstrap Integration
- `bootstrap.ps1` requires workload-based profiles
- Loads profile with `Import-ProfileConfig`
- Iterates through `ResolvedWorkloads` array
- Installs each workload's packages (WinGet, Chocolatey, PowerShell, GitHub)
- Executes custom installers (VS Code, Visual Studio, SQL Server, etc.)
- Simple 2-phase design: init package managers, then install workloads

### Profile Structure
```powershell
@{
    Workloads = @(
        "windows-config"
        "terminal-and-shell"
        "core-tools"
        # ... more workloads
        "path-config"
        "cleanup"
    )
    
    # Optional: Workload-specific configurations
    VisualStudio = @{ ... }
    SQLServer = @{ ... }
}
```

## Benefits of Workload Architecture

**Zero Duplication:**
- Each app defined once in its workload
- Profiles just list workload names
- Full profile doesn't duplicate light profile

**Simple Composition:**
- Light: 10 base + 17 additional workloads = 27 total
- Full: 10 base + 20 additional + 9 optional + 14 more = 53 total
- Full includes everything light has, plus extras

**Easy Customization:**
- Copy a profile: `Copy-Item light.psd1 custom.psd1`
- Edit workload list - add/remove workload names
- No need to edit individual app lists

**Clear Intent:**
- Profile shows high-level capabilities
- Want containers? See "containers" workload
- Want everything? See all 53 workloads listed

**Maintainable:**
- Update an app once in its workload
- Change propagates to all profiles using that workload
- No hunting through duplicate definitions

## Migration from Legacy

If you have old `apps-light.psd1` or `apps-full.psd1` files, they're no longer supported. To migrate:

1. **Use existing profiles** - The new `light.psd1` and `full.psd1` profiles include all the apps from the legacy versions
2. **Create custom profile** - Copy `light.psd1` to `custom.psd1` and add/remove workloads
3. **Review workloads** - Check [Available Workloads](#available-workloads-10---recommended-for-all-installations) section for the 53 available workloads

**Why migrate?**
- Zero duplication - apps defined once
- Better organization - grouped by purpose
- Easier customization - add/remove workload names
- Clearer intent - see what you're installing at a glance
