# Dotfiles - Windows Development Environment Setup

A modular and configurable Windows development environment setup using PowerShell, WinGet, and Chocolatey.

## Features

- **Workload-Based Architecture**: Install exactly what you need - no duplication (See [WORKLOADS.md](WORKLOADS.md))
- **Modular**: Organized into reusable libraries, workloads, and configuration files
- **Composable**: Mix and match workloads or install individual capabilities
- **Multiple Profiles**: Choose between Full, Light, or Custom installation profiles
- **Configurable**: Skip specific components via command-line parameters
- **Maintainable**: Single source code with configuration-driven variations
- **Zero Duplication**: Each app defined once in workload modules
- **Comprehensive**: Installs and configures development tools, applications, and system settings

## Quick Start

### Prerequisites

- Windows 10/11
- PowerShell 5.1 or higher
- Administrator privileges

### Installation Profiles

#### Light Profile (Recommended for most users)
Installs essential development tools without bloat:
```powershell
.\Install-Light.ps1
```

#### Full Profile
Complete development environment with all tools:
```powershell
.\Install-Full.ps1
```

#### Custom Profile
Use your own configuration:
1. Copy the example:
```powershell
Copy-Item config\profiles\example-custom.psd1 config\profiles\custom.psd1
```
2. Edit `config/profiles/custom.psd1` to select your workloads
3. Run:
```powershell
.\Install-Custom.ps1
```

#### Install Specific Workloads
Install just the capabilities you need:
```powershell
# Just containers and Python
.\Install-Workload.ps1 -Workload containers,python

# Azure development with Service Fabric
.\Install-Workload.ps1 -Workload azure-development,service-fabric

# Full Kubernetes stack (base + advanced tools)
.\Install-Workload.ps1 -Workload containers,kubernetes-advanced

# All WSL distributions
.\Install-Workload.ps1 -Workload wsl-full
```

See [WORKLOADS.md](WORKLOADS.md) for complete workload documentation.

## Architecture Overview

### Unified, Modular Design

The system is built on **53 independent workload modules** with perfect consistency:

- **10 Base Workloads**: Essential tools (terminal, shell, browsers, Git, Azure CLI, .NET, Node.js, etc.)
- **20 Additional Workloads**: Selective capabilities (containers, Python, security, database, media, AI, etc.)
- **3 WSL Workloads**: Choose minimal, standard, or full Linux distributions
- **9 Optional Extras**: Heavy-weight or specialized tools (Service Fabric, Kubernetes advanced, OBS, etc.)
- **5 Configuration Workloads**: System features and configuration scripts (Hyper-V, WSL base, WinGet config, etc.)

### Key Principles

**Zero Special Cases**: Every workload uses the exact same structure - a single `Packages` array with a `Type` property:

```powershell
@{
    Packages = @(
        @{Id = "Microsoft.PowerShell"}                          # WinGet (default)
        @{Type = "Chocolatey"; Name = "git"}                    # Chocolatey
        @{Type = "PowerShellModule"; Name = "posh-git"}         # PowerShell Gallery
        @{Type = "GitHubExtension"; Name = "github/gh-copilot"} # GitHub CLI extension
    )
}
```

**True Composability**: Profiles are simple arrays of workload names. Want a feature? Just add the workload:

```powershell
@{
    Workloads = @(
        "windows-config"      # System configuration? Just add it!
        "azure-development"  # Base Azure tools
        "service-fabric"     # Want Service Fabric? Just add it!
        "wsl-full"           # Want all WSL distros? Just add it!
        "hyper-v"            # Want Hyper-V? Just add it!
        "vscode"             # Want VS Code? Just add it!
        "azure-powershell"   # Want Azure modules? Just add it!
        "path-config"        # PATH configuration? Just add it!
        "cleanup"            # Cleanup shortcuts? Just add it!
    )
}
```

**Single Source of Truth**: Each app is defined once, in one workload. No duplication anywhere in the system.

See [WORKLOADS.md](WORKLOADS.md) for detailed architecture and all available workloads.  
See [SEQUENCING.md](SEQUENCING.md) for installation ordering and dependency management.

## Repository Structure

```
dotfiles/
├── bootstrap.ps1              # Main workload-based bootstrap script
├── Install-Full.ps1            # Wrapper for full installation
├── Install-Light.ps1           # Wrapper for light installation
├── Install-Custom.ps1          # Wrapper for custom installation
├── Install-Workload.ps1        # Install specific workloads
│
├── config/                     # Configuration files
│   ├── workloads/             # Workload modules (53 total)
│   │   ├── windows-config.psd1          # System configuration workload
│   │   ├── terminal-and-shell.psd1      # Base workload
│   │   ├── core-tools.psd1              # Base workload
│   │   ├── azure-core.psd1              # Base workload
│   │   ├── azure-development.psd1       # Additional workload
│   │   ├── containers.psd1              # Additional workload
│   │   ├── vscode.psd1                  # VS Code with custom installer
│   │   ├── visual-studio-full.psd1      # Visual Studio with custom installer
│   │   ├── sql-server.psd1              # SQL Server with custom installer
│   │   ├── service-fabric.psd1          # Optional extra
│   │   ├── wsl-minimal.psd1             # WSL workload
│   │   ├── azure-powershell.psd1        # Azure PowerShell modules
│   │   ├── path-config.psd1             # PATH configuration
│   │   ├── cleanup.psd1                 # Desktop cleanup
│   │   └── ... (42 workloads total)
│   └── profiles/              # Profile definitions
│       ├── light.psd1         # Essential dev tools
│       ├── full.psd1          # Complete environment
│       └── example-custom.psd1 # Template for custom profiles
│
├── lib/                        # Core libraries
│   ├── AppInstaller.psm1      # Application installation functions
│   ├── ConfigLoader.psm1      # Configuration loading & workload resolution
│   └── SystemConfig.psm1      # System configuration functions
│
├── scripts/                    # Configuration scripts
│   ├── Configure-Windows.ps1
│   ├── Configure-Power.ps1
│   ├── Configure-WinGet.ps1
│   ├── Install-HyperV.ps1
│   ├── Install-WSL.ps1
│   └── functions/             # Helper functions
│       ├── Install-WingetApps.ps1
│       └── Set-PathVariable.ps1
│
├── git/                        # Git configuration
├── powershell/                 # PowerShell profile
└── windows terminal/           # Windows Terminal settings
```

## Advanced Usage

### Command-Line Options

The `bootstrap.ps1` script supports minimal parameters:

```powershell
# Light profile
.\bootstrap.ps1 -Profile Light

# Full profile with custom configuration path
.\bootstrap.ps1 -Profile Full -ConfigPath "C:\MyConfigs"

# Custom profile
.\bootstrap.ps1 -Profile Custom -CustomConfigPath "C:\MyProfiles\custom.psd1"
```

**Note:** Everything is controlled by workloads in your profile. Don't want something? Don't add its workload!

### Available Parameters

**Core Parameters:**
- `-Profile`: Installation profile (Full, Light, Custom)
- `-ConfigPath`: Custom config directory path (default: ./config)
- `-CustomConfigPath`: Custom profile config file path (for -Profile Custom)
- `-UseBoxstarter`: Indicates script is run via Boxstarter

## Available Workloads

The system is built on 42 modular workloads that can be installed independently or in combination:

### Base Workloads (10)
Essential for all installations:
- **terminal-and-shell**: PowerShell, Windows Terminal, shell modules, fonts
- **core-tools**: 7zip, PowerToys, GitHub CLI, QuickLook, OhMyPosh
- **azure-core**: Azure CLI, Bicep, Functions Core Tools, azd, Storage Explorer
- **browsers**: Chrome, Firefox, Edge Dev
- **communication-essential**: Teams, Zoom, WhatsApp
- **productivity-essential**: Office 365, OneDrive, Notion
- **git-tools**: TortoiseGit, GitHub Desktop
- **dotnet-runtimes**: .NET SDKs, runtimes, VC Redistributables
- **nodejs-python-base**: Node.js LTS, Python 3.12, Postman
- **base-utilities**: FileZilla, Spotify

### Additional Workloads (20)
Selective capabilities:
- **azure-development**: Azure Cosmos DB Emulator, Azure Storage Emulator, IoT Explorer
- **containers**: Docker Desktop, Rancher Desktop, kubectl, Helm
- **python**: Python 3.9, 3.10, 3.11, 3.13, Anaconda
- **security-tools**: Burp Suite, Wireshark, Nmap, ZAP, Amass
- **database**: SQL Server Management Studio
- **media-production**: Camtasia, Snagit, Audacity
- **unity-development**: Unity Hub, Unity 2020/2021/2022
- **ai-tools**: Promptflow, Cursor
- **bot-development**: Bot Framework Emulator, Bot Framework Composer
- **microsoft-productivity**: Power Automate, Power Apps, OneNote, To Do, Whiteboard, Power BI
- **ide-tools**: JetBrains Toolbox, VS Build Tools
- **utilities**: Sysinternals, Fiddler, Wox, Beyond Compare
- **vpn-remote**: NordVPN, OpenVPN, SSH clients, Remote Desktop
- **file-management**: Dropbox, Google Drive, WebDeploy
- **communication**: Discord, Slack, Messenger
- **edge-channels**: Microsoft Edge Beta, Edge Canary
- **logitech**: Logitech G HUB, Options+, Unifying Software
- **elgato**: Stream Deck, Control Center, Camera Hub
- **source-control**: Atlassian Sourcetree
- **miscellaneous**: LastPass, Terraform, Grammarly, qBittorrent

### WSL Workloads (3)
Choose one:
- **wsl-minimal**: Ubuntu, Debian (2 distros)
- **wsl-standard**: Ubuntu, Debian, Kali, Alpine (4 distros)
- **wsl-full**: Ubuntu, Debian, Kali, Alpine, openSUSE, Oracle, Fedora (7 distros)

### Optional Extras (9)
Heavy-weight or specialized:
- **service-fabric**: Service Fabric SDK and runtime
- **kubernetes-advanced**: Minikube, kompose, advanced K8s tools
- **obs-studio**: OBS Studio for streaming
- **mysql-tools**: MySQL Workbench
- **ai-extended**: GitHub Copilot CLI, Claude
- **visual-studio-full**: Visual Studio 2019/2022 Professional
- **api-development**: Insomnia, Hoppscotch
- **remote-advanced**: mRemoteNG
- **hardware-tools**: Corsair iCUE, NVIDIA tools

For details on each workload, see [WORKLOADS.md](WORKLOADS.md).

## Configuration

### System-Level Parameters

These parameters control **how the system is configured**, not which apps are installed:

| Parameter | Description |
|-----------|-------------|
| `-Profile` | Installation profile: Full, Light, or Custom |
| `-ConfigPath` | Custom configuration directory path |
| `-CustomConfigPath` | Path to custom profile configuration file (for -Profile Custom) |

**Everything is controlled by workloads** in your profile configuration file. Want Windows configuration? Add "windows-config" workload. Want cleanup? Add "cleanup" workload. Want PATH config? Add "path-config" workload. No Skip parameters needed!

## Creating Custom Profiles

### 1. Copy the Example
```powershell
Copy-Item config\profiles\example-custom.psd1 config\profiles\custom.psd1
```

### 2. Edit to Select Your Workloads
```powershell
@{
    Workloads = @(
        # System configuration (optional - run first if included)
        "windows-config"       # Windows Explorer, power settings
        
        # Base workloads (recommended)
        "terminal-and-shell"
        "core-tools"
        "azure-core"
        "browsers"
        "git-tools"
        "dotnet-runtimes"
        
        # Select additional workloads for your needs
        "containers"
        "python"
        "ai-tools"
        "kubernetes-advanced"
        "wsl-full"
        
        # Complex tools with custom configuration
        "vscode"               # VS Code with extensions  
        "visual-studio-full"   # Requires VisualStudio configuration
        "sql-server"           # Requires SQLServer configuration
        
        # System features
        "hyper-v"              # Hyper-V virtualization
        "wsl-base"             # WSL feature (required for wsl distros)
        
        # Management and configuration
        "azure-powershell"     # Azure PowerShell modules
        
        # Optional configurations
        # "winget-config"      # Advanced WinGet settings
        # "edge-config"        # Edge browser configuration
        # "git-diff-config"    # Git diff tool setup
        
        # Post-installation (optional - run last if included)
        "path-config"          # System PATH configuration
        "cleanup"              # Desktop shortcuts cleanup
    )
    
    # Visual Studio Configuration (required if using visual-studio-full workload)
    VisualStudio = @{
        InstallVS2022 = $true
        InstallVS2022Preview = $false
        Workloads = @(
            "Microsoft.VisualStudio.Workload.Azure;includeRecommended;includeOptional"
            "Microsoft.VisualStudio.Workload.ManagedDesktop;includeRecommended"
            "Microsoft.VisualStudio.Workload.NetWeb;includeRecommended"
        )
    }
    
    # SQL Server Configuration (required if using sql-server workload)
    SQLServer = @{
        InstallSQLServer = $true
        InstanceName = "MSSQLSERVER01"
    }
}
```

> **Note:** The workloads `vscode`, `visual-studio-full`, and `sql-server` use custom installers that require additional configuration sections in your profile. If you add these workloads but don't provide the configuration, they will be skipped with a message.

### 3. Run Your Custom Profile
```powershell
.\Install-Custom.ps1
```

## What Gets Installed

### Core Tools (Base)
- Windows Terminal
- PowerShell 7
- Git + TortoiseGit
- GitHub Desktop
- 7-Zip
- PowerToys
- GitHub CLI
- Oh My Posh
- Azure CLI
- Azure Functions Core Tools
- Azure Developer CLI

### Development (Base)
- .NET SDK (Preview + Framework)
- Node.js LTS
- Python 3.12
- Postman
- Visual C++ Redistributables

### Productivity (Base)
- Microsoft 365
- OneDrive
- Teams
- Zoom
- Notion
- Browsers (Chrome, Firefox, Edge Dev)

### Profile-Specific
See configuration files in `config/` directory for complete lists.

## Post-Installation

### PowerShell Profile
The repository includes PowerShell profile configurations in the `powershell/` directory. You can link them:

```powershell
New-Item -Path $profile -ItemType SymbolicLink -Value "$PSScriptRoot\powershell\Microsoft.PowerShell_profile.ps1" -Force
```

### Windows Terminal
Copy settings from `windows terminal/settings.json` to your Windows Terminal settings.

### Git Configuration
Review and customize configurations in the `git/` directory.

## Installation Sequencing

The bootstrap script is **ultra-simple** with just **2 phases**:

1. **Package Manager Initialization** - NuGet, PSGallery, Chocolatey, WinGet (minimal setup)
2. **Workload Installation** - Each workload installs completely before moving to the next:
   - PowerShell modules for the workload
   - WinGet applications for the workload
   - Chocolatey packages for the workload
   - GitHub CLI extensions for the workload
   - Custom installers for the workload (VS Code, Visual Studio, SQL Server, system configuration, etc.)

**Everything is a workload** - system configuration, cleanup, features, Azure modules - all controlled through workload selection.

### Workload-Based Installation

**Key benefit**: Workloads install as **complete, atomic units**. For example, if you have a "docker" workload with WinGet apps, Chocolatey packages, and custom configuration, all docker components install together before moving to "git-tools".

**Installation order**: Workloads install in the order you list them in your profile:

```powershell
Workloads = @(
    "terminal-and-shell"     # Installs COMPLETELY (all components)
    "git-tools"              # Then this installs COMPLETELY
    "azure-core"             # Then this installs COMPLETELY
    "containers"             # Then this installs COMPLETELY
)
```

**Progress tracking**: You'll see clear progress indicators:
```
──────────────────────────────────────
Workload [3/47]: azure-core
──────────────────────────────────────
  Installing PowerShell modules...
  Installing WinGet applications...
  Installing Chocolatey packages...
  ✓ Workload complete: azure-core
```

**Within a workload**, packages install in array order:

```powershell
Packages = @(
    @{Id = "Git.Git"}                # First - dependency
    @{Id = "GitHub.GitHubDesktop"}   # Second - depends on Git
)
```

See [SEQUENCING.md](SEQUENCING.md) for detailed information on dependency management and advanced sequencing scenarios.

## Maintenance

### Updating Application Lists

1. Edit the appropriate workload file in `config/workloads/`
2. Test with a dry run or on a VM
3. Commit changes

### Adding New Workloads

1. Create `config/workloads/my-workload.psd1`:
```powershell
@{
    Packages = @(
        @{Id = "App1"}
        @{Type = "Chocolatey"; Name = "package1"}
        @{Type = "PowerShellModule"; Name = "Module1"}
    )
}
```

2. Reference in your profile:
```powershell
@{
    Workloads = @(
        "my-workload"
    )
}
```

3. Install:
```powershell
.\Install-Workload.ps1 -Workload my-workload
```

### Adding New Modules

1. Create new module in `lib/`
2. Import in `bootstrap.ps1`
3. Use functions in appropriate installation phase

### Adding New Scripts

1. Add script to `scripts/` directory
2. Call via `Invoke-ConfigurationScript` function
3. Add to appropriate phase in bootstrap script

## Evolution of Bootstrap Architecture

This repository has been refactored from a monolithic approach to a pure workload-based architecture:

**Old approach (removed):**
- Multiple bootstrap scripts (`bootstrap.ps1`, `bootstrap-light.ps1`)
- Skip parameters to control installation
- Type-based installation phases (apps, then modules, then features)
- Duplication between profiles

**Current approach:**
- Single `bootstrap.ps1` with profile selection
- Wrapper scripts for convenience (`Install-Full.ps1`, `Install-Light.ps1`, `Install-Custom.ps1`)
- Pure workload composition - everything is a workload
- 53 modular workloads, zero duplication
- 2 simple phases: init package managers, install workloads
- Control via workload selection, not Skip parameters

**To use:**
```powershell
.\Install-Full.ps1    # Complete environment (53 workloads)
.\Install-Light.ps1   # Essential tools (27 workloads)
.\Install-Custom.ps1  # Your custom selection
```

## Troubleshooting

### WinGet Issues
If WinGet installation fails:
1. Ensure Windows is updated
2. Install App Installer from Microsoft Store
3. Run: `winget settings --enable InstallerHashOverride`

### Permission Errors
Ensure you're running PowerShell as Administrator:
```powershell
Start-Process powershell -Verb RunAs
```

### Module Import Errors
If library modules fail to import:
```powershell
# Unblock all scripts
Get-ChildItem -Path . -Recurse | Unblock-File

# Set execution policy
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

### Configuration File Errors
Validate PowerShell data files:
```powershell
Test-ModuleManifest -Path .\config\workloads\my-workload.psd1
```

## Contributing

Contributions are welcome! Please:
1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test thoroughly
5. Submit a pull request

## License

MIT License - Feel free to use and modify for your needs.

## Credits

Created and maintained by Eric Boyd

## Version History

### v2.0.0 (2026-02-03)
- Complete modular rewrite with workload-based architecture
- Unified package structure across all 42 workloads
- Zero duplication, zero special cases
- Configuration-driven approach
- Support for multiple profiles
- True composability - mix and match workloads
- Improved maintainability

### v1.0.0 (Previous)
- Initial monolithic bootstrap scripts
- Separate scripts for full and light installations

## Additional Resources

- [Boxstarter](https://boxstarter.org/) - For automated remote installations
- [WinGet](https://github.com/microsoft/winget-cli) - Windows Package Manager
- [Chocolatey](https://chocolatey.org/) - Package Manager for Windows
- [Windows Terminal](https://github.com/microsoft/terminal) - Modern terminal application
- [PowerShell Gallery](https://www.powershellgallery.com/) - PowerShell module repository

## Manual Steps

### Login apps and configure

#### LastPass Edge Extension

#### Dropbox
Configure Dropbox directory to secondary drive.  
Configure Dropbox Backup.  

#### OneDrive  
Configure OneDrive directory to secondary drive.
Disable OneDrive Backup.  

#### Docker  

#### TechSmith
Login and authorize SnagIt and Camtasia  

#### Outlook
Setup Outlook profile, email accounts, and manually point OST to appropriate location  
These are now synced with Outlook cloud settings  

#### Edge
Copy Profiles to `%USERPROFILE%\AppData\Local\Microsoft\Edge\User Data\Default`

#### Elgato Stream Deck
Install Icons  
Install Plugins  
Restore Backup  

### Manual Install

#### Edge Apps
[Launch Edge Apps](edge://apps)

#### Microsoft Project

#### Microsoft Visio

#### Adobe Creative Cloud

#### DaVinci Resolve

#### Contour Design ShuttlePro v2
Driver  
Camtasia Profile  

#### Utils
MOBZHunt, Cerebrata Cerulean, OWASP Zed Attack Proxy, USBPcap, Roland GT1000, Line6, qFlipper
