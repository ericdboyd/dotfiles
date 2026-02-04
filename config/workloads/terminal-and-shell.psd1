# Terminal and Shell Workload
# Terminal applications, PowerShell modules, and shell essentials

@{
    Packages = @(
        # Terminal Applications (WinGet)
        @{Id = "Microsoft.PowerShell"}
        @{Id = "Microsoft.WindowsTerminal"}
        @{Id = "Microsoft.WindowsTerminal.Preview"}
        
        # PowerShell Modules
        @{Type = "PowerShellModule"; Name = "z"}
        @{Type = "PowerShellModule"; Name = "posh-git"}
        @{Type = "PowerShellModule"; Name = "Get-ChildItemColor"}
        @{Type = "PowerShellModule"; Name = "PSReadLine"}
        @{Type = "PowerShellModule"; Name = "Terminal-Icons"}
        @{Type = "PowerShellModule"; Name = "posh-sshell"}
        
        # Fonts and Git (Chocolatey)
        @{Type = "Chocolatey"; Name = "cascadia-code-nerd-font"}
        @{Type = "Chocolatey"; Name = "git"; Params = "'/GitAndUnixToolsOnPath /WindowsTerminal'"}
    )
}
