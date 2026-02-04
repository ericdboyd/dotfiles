# SQL Server Workload
# Installs SQL Server Developer Edition with custom instance configuration
# Configuration via SQLServer section in profile

@{
    # Custom installer function to handle SQL Server instance configuration
    CustomInstaller = "Install-SQLServerFromConfig"
    
    # Profile configuration section that controls this workload
    ConfigSection = "SQLServer"
    
    # Additional SQL tools can be added here as regular packages
    Packages = @(
        @{Id = "Microsoft.SQLServerManagementStudio"}  # SQL Server Management Studio
    )
}
