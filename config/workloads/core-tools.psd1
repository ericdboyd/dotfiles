# Core System Tools Workload
# Essential system utilities everyone needs

@{
    Packages = @(
        # Core Tools (WinGet)
        @{Id = "7zip.7zip"}
        @{Id = "Microsoft.PowerToys"}
        @{Id = "GitHub.cli"}
        @{Id = "gerardog.gsudo"}
        @{Id = "QL-Win.QuickLook"}
        @{Id = "JanDeDobbeleer.OhMyPosh"}
        
        # GitHub CLI Extensions
        @{Type = "GitHubExtension"; Name = "github/gh-copilot"}
        @{Type = "GitHubExtension"; Name = "mislav/gh-branch"}
        @{Type = "GitHubExtension"; Name = "redraw/gh-install"}
        @{Type = "GitHubExtension"; Name = "k1LoW/gh-grep"}
    )
}
