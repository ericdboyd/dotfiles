# Light Profile
# Essential development tools without heavy/specialized workloads
# Uses workload composition - no duplication

@{
    # Workloads to include
    Workloads = @(
        # System configuration (run first)
        "windows-config"           # Windows Explorer, power settings
        "hyper-v"                  # Hyper-V virtualization
        "winget-config"            # Advanced WinGet configuration
        "wsl-base"                 # WSL feature (required for wsl distributions)
        
        # Base workloads (essential for all installations)
        "terminal-and-shell"       # PowerShell, Terminal, shell modules, fonts
        "core-tools"               # 7zip, PowerToys, GitHub CLI, gsudo, QuickLook
        "azure-core"               # Azure CLI, Bicep, Functions Core Tools, azd
        "browsers"                 # Chrome, Firefox, Edge Dev
        "communication-essential"  # Teams, Zoom, WhatsApp
        "productivity-essential"   # Office 365, OneDrive, Notion
        "git-tools"                # TortoiseGit, GitHub Desktop
        "dotnet-runtimes"          # .NET SDKs, runtimes, VC Redistributables
        "nodejs-python-base"       # Node.js LTS, Python 3.12, Postman
        "base-utilities"           # FileZilla, Spotify
        
        # Additional workloads for Light profile
        "azure-development"        # Azure emulators and tools
        "containers"               # Docker, Rancher, kubectl, Helm
        "python"                   # Multiple Python versions + Anaconda
        "security-tools"           # Security analysis and penetration testing
        "database"                 # SQL Server management tools
        "media-production"         # Camtasia, Snagit, Audacity
        "ai-tools"                 # AI assistants and ML tools
        "microsoft-productivity"   # Power Platform, OneNote, ToDo
        "ide-tools"                # JetBrains Toolbox, VS Build Tools
        "utilities"                # Dev utilities and system tools
        "vpn-remote"               # VPN clients and remote access
        "file-management"          # Cloud storage and file tools
        "communication"            # Discord, Slack, Messenger
        "edge-channels"            # Edge Beta/Canary
        "logitech"                 # Logitech devices
        "miscellaneous"            # Various additional tools
        
        # Complex applications and system features
        "vscode"                   # VS Code (stable + insiders) with extensions
        "visual-studio-full"       # Visual Studio with custom workloads
        "sql-server"               # SQL Server Developer + SSMS
        "wsl-minimal"              # WSL: Ubuntu, Kali Linux
        
        # Configuration and management
        "azure-powershell"         # Azure PowerShell modules
        
        # Post-installation configuration (run last)
        "path-config"              # System PATH configuration
        "cleanup"                  # Desktop shortcuts cleanup
        
        # Optional separate workloads (not included in light)
        # "service-fabric"         # Service Fabric runtime
        # "mysql-tools"            # MySQL Workbench
        # "obs-studio"             # OBS streaming
        # "kubernetes-advanced"    # Minikube, kompose
        # "ai-extended"            # Copilot CLI, Claude
        # "api-development"        # Insomnia, Hoppscotch
        # "remote-advanced"        # mRemoteNG
        # "hardware-tools"         # Corsair iCUE, NVIDIA
        # "elgato"                 # Elgato Stream Deck software
        # "wsl-standard"           # WSL: Minimal + Debian, openSUSE
        # "wsl-full"               # WSL: All distributions
        # "winget-config"          # Advanced WinGet configuration
        # "edge-config"            # Edge browser configuration
        # "git-diff-config"        # Git diff tool configuration
    )
    
    # Visual Studio Configuration
    VisualStudio = @{
        InstallVS2022 = $true
        InstallVS2022Preview = $true
        Workloads = @(
            "Microsoft.Visualstudio.Workload.Azure;includeRecommended;includeOptional"
            "Microsoft.VisualStudio.Workload.Data;includeRecommended;includeOptional"
            "Microsoft.VisualStudio.Workload.DataScience;includeRecommended;includeOptional"
            "Microsoft.VisualStudio.Workload.ManagedDesktop;includeRecommended;includeOptional"
            "Microsoft.VisualStudio.Workload.ManagedGame;includeRecommended;includeOptional"
            "Microsoft.VisualStudio.Workload.NetCrossPlat;includeRecommended;includeOptional"
            "Microsoft.VisualStudio.Workload.NetWeb;includeRecommended;includeOptional"
            "Microsoft.VisualStudio.Workload.Node;includeRecommended;includeOptional"
            "Microsoft.VisualStudio.Workload.Python;includeRecommended;includeOptional"
            "Microsoft.VisualStudio.Workload.Universal;includeRecommended;includeOptional"
        )
    }

    # SQL Server Configuration
    SQLServer = @{
        InstallSQLServer = $true
        InstanceName = "MSSQLSERVER01"
    }
}
