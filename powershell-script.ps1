# Define variables
$kodiInstallerUrl = "https://mirrors.kodi.tv/releases/windows/x64/kodi-20.5-Nexus-x64.exe"
$kodiInstallerPath = "$env:TEMP\kodi_installer.exe"
$kodiAddons = @(
    "Rising Tides",
    "The Loop",
    "Full Match TV",
    "Mad Titan Sports",
    "SportsDevil",
    "PPV LIVE",
    "The Crew",
    "Apex Sports"
)
$kodiSendUrl = "https://github.com/emilsvennesson/script.module.inputstreamhelper/releases/download/v1.0.0/kodi-send.zip"
$kodiSendPath = "$env:TEMP\kodi-send.zip"
$kodiSendExtractedPath = "$env:TEMP\kodi-send"

# Function to download a file
function Download-File {
    param (
        [string]$url,
        [string]$outputPath
    )
    Invoke-WebRequest -Uri $url -OutFile $outputPath
}

# Function to install Kodi
function Install-Kodi {
    Download-File -url $kodiInstallerUrl -outputPath $kodiInstallerPath
    Start-Process -FilePath $kodiInstallerPath -ArgumentList "/S" -Wait
}

# Function to install kodi-send and add it to PATH
function Install-KodiSend {
    Download-File -url $kodiSendUrl -outputPath $kodiSendPath
    Expand-Archive -Path $kodiSendPath -DestinationPath $kodiSendExtractedPath
    $kodiSendExePath = "$kodiSendExtractedPath\kodi-send.exe"
    if (-not (Test-Path -Path $kodiSendExePath)) {
        Write-Error "kodi-send executable not found at $kodiSendExePath"
        exit 1
    }
    $currentPath = [System.Environment]::GetEnvironmentVariable('Path', 'Machine')
    if (-not ($currentPath -like "*$kodiSendExtractedPath*")) {
        [System.Environment]::SetEnvironmentVariable('Path', "$currentPath;$kodiSendExtractedPath", 'Machine')
    }
}

# Function to install Kodi add-ons
function Install-KodiAddons {
    param (
        [string[]]$addons
    )
    $kodiPath = "C:\Program Files\Kodi\kodi.exe"
    Start-Process -FilePath $kodiPath -ArgumentList "--standalone" -Wait

    $repositories = @{
        "Rising Tides" = "http://mullafabz.xyz/Repository"
        "The Loop" = "https://loopaddon.uk/loop"
        "Full Match TV" = "https://magnetic.website/repo/"
        "Mad Titan Sports" = "http://www.lvtvv.com/repo/"
        "SportsDevil" = "http://ezzer-mac.com/repo"
        "PPV LIVE" = "https://team-crew.github.io"
        "The Crew" = "https://team-crew.github.io"
        "Apex Sports" = "https://arxtic-ape.github.io"
    }

    foreach ($addon in $addons) {
        if ($repositories.ContainsKey($addon)) {
            $repoUrl = $repositories[$addon]
            $addonId = "plugin.video.$addon"
            # Add the repository
            Invoke-Expression "kodi-send --action='AddonInstallFromRepository($repoUrl)'" -Wait
            # Install the add-on
            Invoke-Expression "kodi-send --action='AddonInstall($addonId)'" -Wait
        } else {
            Write-Warning "No repository URL found for $addon"
        }
    }
}

# Main script execution
try {
    Install-Kodi
    Install-KodiSend
    Install-KodiAddons -addons $kodiAddons
    Write-Host "Kodi and add-ons have been installed successfully."
} catch {
    Write-Error "An error occurred: $_"
    exit 1
}