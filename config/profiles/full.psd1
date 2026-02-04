# Full Profile
# Complete development environment with all workloads
# Uses workload composition - no duplication

@{
    # All workloads (base + additional + optional extras)
    Workloads = @(
        # System configuration (run first)
        "windows-config"           # Windows Explorer, power settings
        
        # Configuration, system features, and management
        "hyper-v"                  # Hyper-V virtualization
        "wsl-base"                 # WSL feature (required for wsl distributions)
        "winget-config"            # Advanced WinGet configuration
        
        "azure-powershell"         # Azure PowerShell modules
        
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
        
        # Additional workloads
        "azure-development"
        "containers"
        "python"
        "security-tools"
        "database"
        "media-production"
        "unity-development"
        "ai-tools"
        "bot-development"
        "microsoft-productivity"
        "ide-tools"
        "utilities"
        "vpn-remote"
        "file-management"
        "communication"
        "edge-channels"
        "logitech"
        "miscellaneous"
        
        # Optional workloads (full profile includes everything)
        "service-fabric"           # Service Fabric runtime
        "kubernetes-advanced"      # Minikube, kompose
        "obs-studio"               # OBS streaming software
        "mysql-tools"              # MySQL Workbench
        "ai-extended"              # Copilot CLI, Claude
        "visual-studio-full"       # Full VS 2019/2022 with custom workloads
        "vscode"                   # VS Code (stable + insiders) with extensions
        "sql-server"               # SQL Server Developer + SSMS
        "api-development"          # Insomnia, Hoppscotch
        "remote-advanced"          # mRemoteNG
        "hardware-tools"           # Corsair iCUE, NVIDIA
        "elgato"                   # Elgato Stream Deck software
        "wsl-full"                 # WSL: All distributions
        
        # Post-installation configuration (run last)
        "path-config"              # System PATH configuration
        "cleanup"                  # Desktop shortcuts cleanup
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
