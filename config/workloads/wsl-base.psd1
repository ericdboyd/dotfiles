# WSL Base Workload  
# Enables Windows Subsystem for Linux (base feature only)
# Use wsl-minimal, wsl-standard, or wsl-full for distributions

@{
    # Custom installer to enable WSL feature
    CustomInstaller = "Install-WSLFeature"
    
    # Description
    Description = "Windows Subsystem for Linux (no distributions)"
}
