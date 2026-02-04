# VPN & Remote Access Workload
# VPN clients, SSH, and remote desktop tools

@{
    Packages = @(
        @{Id = "Bitvise.SSH.Client"}
        @{Id = "Microsoft.OpenSSH.Beta"}
        @{Id = "NordVPN"}
        @{Name = "OpenVPN"; Id = "OpenVPNTechnologies.OpenVPN"}
        @{Name = "Microsoft Remote Desktop"; Id = "9WZDNCRFJ3PS"; Source = "msstore"}
    )
}
