# Visual Studio Full Workload
# Complete Visual Studio IDE installation with custom workload configuration
# Configuration via VisualStudio section in profile

@{
    # Custom installer function to handle Visual Studio workload arguments
    CustomInstaller = "Install-VisualStudioFromConfig"
    
    # Profile configuration section that controls this workload
    ConfigSection = "VisualStudio"
    
    # Also includes Build Tools as a standard package
    Packages = @(
        @{Id = "Microsoft.VisualStudio.2022.BuildTools"}
    )
}
