# Custom Profile Example
# Copy this file to create your own custom profile
# Pick and choose workloads to suit your needs

@{
    # Select workloads you want (just add them to the array!)
    # 
    # BASE WORKLOADS (recommended for all):
    #   terminal-and-shell       - PowerShell, Terminal, shell modules, fonts
    #   core-tools               - 7zip, PowerToys, GitHub CLI, gsudo, QuickLook
    #   azure-core               - Azure CLI, Bicep, Functions Core Tools
    #   browsers                 - Chrome, Firefox, Edge Dev  
    #   communication-essential  - Teams, Zoom, WhatsApp
    #   productivity-essential   - Office 365, OneDrive, Notion
    #   git-tools                - TortoiseGit, GitHub Desktop
    #   dotnet-runtimes          - .NET SDKs, runtimes, VC Redistributables
    #   nodejs-python-base       - Node.js LTS, Python 3.12, Postman
    #   base-utilities           - FileZilla, Spotify
    #
    # ADDITIONAL WORKLOADS (pick what you need):
    #   azure-development        - Azure emulators and development tools
    #   containers               - Docker, Rancher, kubectl, Helm
    #   python                   - Multiple Python versions + Anaconda
    #   security-tools           - Security analysis and pen testing
    #   database                 - SQL Server management tools
    #   media-production         - Camtasia, Snagit, Audacity
    #   ai-tools                 - AI assistants and ML tools
    #   bot-development          - Bot Framework tools
    #   microsoft-productivity   - Power Platform, OneNote
    #   ide-tools                - JetBrains, VS Build Tools
    #   utilities                - Dev utilities and system tools
    #   vpn-remote               - VPN clients and remote access
    #   file-management          - Cloud storage
    #   communication            - Discord, Slack, Messenger
    #   unity-development        - Unity game engine
    #   edge-channels            - Edge Beta/Canary
    #   logitech                 - Logitech device software
    #   miscellaneous            - Various additional tools
    #
    # OPTIONAL EXTRAS (heavy-weight or specialized):
    #   service-fabric           - Service Fabric runtime
    #   kubernetes-advanced      - Minikube, kompose
    #   obs-studio               - OBS streaming software
    #   mysql-tools              - MySQL Workbench
    #   ai-extended              - Copilot CLI, Claude
    #   visual-studio-full       - Full VS Professional/Enterprise
    #   api-development          - Insomnia, Hoppscotch
    #   remote-advanced          - mRemoteNG
    #   hardware-tools           - Corsair iCUE, NVIDIA tools
    #   elgato                   - Elgato Stream Deck software
    #
    # WSL WORKLOADS (choose one):
    #   wsl-minimal              - Ubuntu, Kali Linux
    #   wsl-standard             - Minimal + Debian, openSUSE
    #   wsl-full                 - All supported distributions
    
    Workloads = @(
        # Base workloads (recommended)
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
        
        # Add additional workloads you want
        "azure-development"
        "containers"
        "python"
        "utilities"
        "wsl-minimal"
        
        # Add these if you need them:
        # "vscode"                 # VS Code with extensions
        # "visual-studio-full"     # Visual Studio (configure below)
        # "sql-server"             # SQL Server (configure below)
        # "hyper-v"                # Hyper-V virtualization
        # "wsl-base"               # WSL feature (plus wsl-minimal/standard/full for distros)
        # "winget-config"          # Advanced WinGet configuration
        # "edge-config"            # Edge browser configuration
        # "git-diff-config"        # Git diff tool configuration
        
        # Add optional extras as needed
        # "service-fabric"
        # "kubernetes-advanced"
        # "obs-studio"
        # "mysql-tools"
        # "elgato"
        # "wsl-full"
    )
    
    # Visual Studio Configuration
    VisualStudio = @{
        InstallVS2022 = $true
        InstallVS2022Preview = $false
        Workloads = @(
            "Microsoft.Visualstudio.Workload.Azure;includeRecommended"
            "Microsoft.VisualStudio.Workload.NetWeb;includeRecommended"
            # Add more workloads as needed
        )
    }

    # SQL Server Configuration
    SQLServer = @{
        InstallSQLServer = $false  # Set to $true if you need SQL Server
        InstanceName = "MSSQLSERVER01"
    }

    # Azure PowerShell Modules (optional)
    # AzurePowerShellModules = @(
    #     "Az"
    #     "Microsoft.Graph"
    # )

    # Features
    Features = @{
        ConfigureWinGet = $false
        InstallVSCodeExtensions = $true
        ConfigureEdge = $false
        ConfigureGitDiff = $false
        InstallHyperV = $false
        InstallWSL = $true
    }
}
