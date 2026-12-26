<#

 Powershell Windows Setup Script by Andre 

#>

Write-Host "--- PowerShell Windows Setup Skript by Andre ---"
Write-Host "--- WICHTIG!!! ---" -ForegroundColor Red
Write-Host "--- DIESES SCRIPT MUSS ALS ADMINISTRATOR AUSGEFÜHRT WERDEN UND BENÖTIGT DIE NEUSTE WINGET VERSION!!! ---" -ForegroundColor Red
Write-Host "--------------------------------------------------------------------------------------------------------" -ForegroundColor Red

#============================================================================================================================================================================================================
# 1. SYSTEM-CHECKS & LOGGING
#============================================================================================================================================================================================================

#Prüfen, ob Powershell als Administrator ausgeführt wird
if (-not([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
	Write-Warning "Bitte starte dieses PowerShell Script als ADMINISTRATOR!" -ForegroundColor Red
	Pause
	Exit
}

Start-Sleep -Seconds 1

#Logging starten
$LogPath ="$env:USERPROFILE\Desktop\Setup-Log_$(Get-Date -Format 'dd-MM-yyyy_HH-mm').txt"
Start-Transcript -Path $LogPath -Append
Write-Host "=== Einrichtung gestartet am $(Get-Date) ===" -ForegroundColor Cyan

Start-Sleep -Seconds 1

#Wiederherstellungspunkt erstellen
# Computerschutz auf C: sicherheitshalber aktivieren
Enable-ComputerRestore -Drive "C:\" -ErrorAction SilentlyContinue

try {
    Checkpoint-Computer -Description "Vor Setup-Skript" -RestorePointType "MODIFY_SETTINGS" -ErrorAction Stop
    Write-Host " -> Wiederherstellungspunkt erstellt." -ForegroundColor Green
} catch {
    Write-Warning "Wiederherstellungspunkt konnte nicht erstellt werden (evtl. wurde heute schon einer angelegt)." -ForegroundColor Red
}

Start-Sleep -Seconds 1

#============================================================================================================================================================================================================
# 2.KONFIGURATION 
#============================================================================================================================================================================================================

# Liste der zu installierenden Programme (Winget IDs)
$AppsToInstall =@(
	"Mozilla.Firefox",
	"Notepad++.Notepad++",
	"RARLab.WinRAR",
	"Google.AntigravityCLI",
	"Audacity.Audacity",
	"Autodesk.Fusion",
	"AutoHotkey.AutoHotkey",
	"BlenderFoundation.Blender",
	"Canneverbe.CDBurnerXP",
	"ChatterinoTeam.Chatterino",
	"CrystalDewWorld.CrystalDiskInfo",
	"DBBrowserForSQLite.DBBrowserForSQLite",
	"Discord.Discord",
	"Docker.DockerDesktop",
	"Mozilla.Firefox.DeveloperEdition",
	"GeoGebra.CalculatorSuite",
	"Git.Git",
	"GoLang.Go",
	"Google.Chrome",
	"HandBrake.HandBrake",
	"REALiX.HWiNFO",
	"Oracle.JavaRuntimeEnvironment",
	"Logitech.GHUB",
	"Microsoft.VisualStudioCode",
	"Mozilla.Thunderbird",
	"Insecure.Nmap",
	"OpenJS.NodeJS",
	"OBSProject.OBSStudio",
	"dotPDN.PaintDotNet",
	"geeksoftwareGmbH.PDF24Creator",
	"Microsoft.PowerToys",
	"Prusa3D.PrusaSlicer",
	"Python.Python.3.14",
	"qBittorrent.qBittorrent",
	"RaspberryPiFoundation.RaspberryPiImager",
	"RealVNC.VNCViewer",
	"ShareX.ShareX",
	"Rclone.Rclone",
	"Spotify.Spotify",
	"Valve.Steam",
	"SublimeHQ.SublimeText.4",
	"EpicGames.EpicGamesLauncher",
	"TeamSpeakSystems.TeamSpeakClient",
	"WireGuard.WireGuard",
	"IDRIX.VeraCrypt",
	"WiresharkFoundation.Wireshark",
	"WinDirStat.WinDirStat",
	"ApacheFriends.Xampp.8.2",
	"Zoom.Zoom",
	"Microsoft.Teams",
	"File-New-Project.EarTrumpet",
	"Microsoft.Sysinternals.Suite",
	"Microsoft.DotNet.SDK.11",
	"Maxon.CinebenchR23",
	"Microsoft.PowerShell",
	"9PF9RTKMMQ69", # Snapchat
    "9NKSQGP7F2NH", # WhatsApp
    "9NBLGGH5KPQF", # FamilyWall
	#Weitere Programme hier ergänzen...
	"VideoLAN.VLC"
)

#Liste der zu installierenden Optionalen Windows Features
$Features = @(
    "Microsoft-Hyper-V-All",          # Komplettes Hyper-V inkl. Hyper-V-Manager
	#Weitere Optionale Features hier ergänzen...
    "Containers-DisposableClientVM"   # Windows Sandbox
)

#WSL Distro
$WSLDistro ="Debian"
$PCName = "PC-Andre"
$NameAlt = "$env:COMPUTERNAME"

#Ordner-Struktur
$FoldersToCreate =@(
	"$env:USERPROFILE\Projekte",
	"$env:USERPROFILE\Schule",
	"C:\Registry-Backups",
	# Weitere Ordner hier ergänzen...
	"$env:USERPROFILE\Zum Sortieren"
)

#HCKU Backup einstellungen
$SkriptOrdner  = "C:\Registry-Backups"                             
$SkriptName    = "HKCU_Backup.ps1"                         
$BackupZiel    = "C:\Registry-Backups"    
$AufgabenName  = "Woechentliches_HKCU_Backup"              
$Wochentag     = "Sunday"                                  
$Uhrzeit       = "12:00"                                   
$Aufbewahrung  = 30  

#============================================================================================================================================================================================================
# 3. ORDNERSTRUKTUR ERSTELLEN
#============================================================================================================================================================================================================

Start-Sleep -Seconds 1

Write-Host "`n[1/5] Erstelle Ordnerstruktur..." -ForegroundColor Yellow
foreach ($Folder in $FoldersToCreate) {
	if (-not (Test-Path -Path $Folder)) {
	    New-Item -ItemType Directory -Path $Folder -Force | Out-Null
	    Write-Host " -> Order erstellt: $Folder" -ForegroundColor Green
	} else {
	    Write-Host " -> Ordner existiert bereits: $Folder" -ForegroundColor Gray
	}
}

Start-Sleep -Seconds 1

#Schnellzugriff bearbeiten
$Pfad = "$env:USERPROFILE\Projekte"
$Shell = New-Object -ComObject Shell.Application
$Ordner = $Shell.Namespace($Pfad)
$IconPfad = "$env:SystemRoot\System32\cmd.exe,0" 

#Icon über desktop.ini zuweisen
if (Test-Path $Pfad) {
    $Ini = Join-Path $Pfad "desktop.ini"
    if (Test-Path $Ini) { attrib -s -h -r $Ini }

    "[.ShellClassInfo]`r`nIconResource=$IconPfad" | Set-Content -Path $Ini -Encoding Unicode
    attrib +s +h $Ini
    attrib +r $Pfad

    # Explorer-Ansicht sofort aktualisieren
    ie4uinit.exe -show
}

# Prüfen, ob der Ordner existiert, und anpinnen
if ($Ordner) {
    $Ordner.Self.InvokeVerb("pintohome")
}

$Pfad = "$env:USERPROFILE\Schule"
$Shell = New-Object -ComObject Shell.Application
$Ordner = $Shell.Namespace($Pfad)
$IconPfad = "$env:SystemRoot\System32\shell32.dll,66" 

#Icon über desktop.ini zuweisen
if (Test-Path $Pfad) {
    $Ini = Join-Path $Pfad "desktop.ini"
    if (Test-Path $Ini) { attrib -s -h -r $Ini }

    "[.ShellClassInfo]`r`nIconResource=$IconPfad" | Set-Content -Path $Ini -Encoding Unicode
    attrib +s +h $Ini
    attrib +r $Pfad

    # Explorer-Ansicht sofort aktualisieren
    ie4uinit.exe -show
}

# Prüfen, ob der Ordner existiert, und anpinnen
if ($Ordner) {
    $Ordner.Self.InvokeVerb("pintohome")
}

    Write-Host "Schnellzugriff im Explorer sortiert." -ForegroundColor Green

#============================================================================================================================================================================================================
# 4. SOFTWARE INSTALLATION (via Winget)
#============================================================================================================================================================================================================

Start-Sleep -Seconds 1

function WinGet-Überprüfen {
    [CmdletBinding()]
    param ()

    Write-Host "Prüfe, ob WinGet installiert ist..." -ForegroundColor Cyan

    # Prüfen, ob der Befehl 'winget' verfügbar ist
    if (Get-Command winget -ErrorAction SilentlyContinue) {
        $version = winget --version
        Write-Host "WinGet ist bereits installiert (Version: $version)." -ForegroundColor Green
        Write-Host "Suche nach Updates für WinGet (Microsoft.AppInstaller)..." -ForegroundColor Cyan

        # Aktualisiert den App-Installer lautlos, falls eine neuere Version vorliegt
        winget upgrade --id Microsoft.AppInstaller --exact --silent --accept-package-agreements --accept-source-agreements
    }
    else {
        Write-Warning "WinGet wurde nicht gefunden. Starte Installation..."
        try {
            # Lädt das aktuelle Paket über den offiziellen Microsoft-Link und installiert es
            Add-AppxPackage -Path "aka.ms/getwinget" -ErrorAction Stop
            
            # Kurze Pause, damit die Registrierung abgeschlossen wird
            Start-Sleep -Seconds 2

            if (Get-Command winget -ErrorAction SilentlyContinue) {
                $newVersion = winget --version
                Write-Host "WinGet wurde erfolgreich installiert (Version: $newVersion)." -ForegroundColor Green
            }
            else {
                Write-Warning "Installation abgeschlossen, aber 'winget' wird noch nicht erkannt. Bitte PowerShell neu starten."
            }
        }
        catch {
            Write-Error "Fehler bei der Installation von WinGet: $_"
            Write-Host "Hinweis: Auf Systemen ohne Microsoft Store müssen evtl. vorab VCLibs und Microsoft.UI.Xaml installiert werden." -ForegroundColor Yellow
        }
    }
}

# Funktion aufrufen:
WinGet-Überprüfen

Start-Sleep -Seconds 1

Write-Host "`n[2/5] Installiere Software mit winget..." -ForegroundColor Yellow

#Das funktioniert alles nicht, weiß noch nicht warum
#Ich weiß noch nicht ob ich es je fixen werde. Mal sehen 

function Install-WinGetUserFallback {
    param (
        [string]$PackageId,
        [string]$Arguments
    )

    $user = [System.Security.Principal.WindowsIdentity]::GetCurrent().Name
    $taskName = "WinGetUserInstall_$($PackageId -replace '[^a-zA-Z0-9]', '_')"
    $action = New-ScheduledTaskAction -Execute "winget.exe" -Argument $Arguments
    $principal = New-ScheduledTaskPrincipal -UserId $user -LogonType Interactive -RunLevel Limited

    Register-ScheduledTask -TaskName $taskName -Action $action -Principal $principal -Force | Out-Null
    Start-ScheduledTask -TaskName $taskName

    while ((Get-ScheduledTask -TaskName $taskName).State -eq 'Running') {
        Start-Sleep -Seconds 2
    }

    $taskInfo = Get-ScheduledTaskInfo -TaskName $taskName
    Unregister-ScheduledTask -TaskName $taskName -Confirm:$false

    return $taskInfo.LastTaskResult
}

# Prüfen, ob winget verfügbar ist
if (Get-Command winget -ErrorAction SilentlyContinue) {
    foreach ($App in $AppsToInstall) {
        Write-Host "  -> Installiere $App..." -ForegroundColor Cyan
        $wingetArgs = "install --id $App --exact --silent --accept-package-agreements --accept-source-agreements --locale de-DE"
        
        winget install --id $App --exact --silent --accept-package-agreements --accept-source-agreements --locale de-DE

        # -1978335191 = elevationProhibited (darf nicht als Admin laufen)
        if ($LASTEXITCODE -eq -1978335191) {
            Write-Host "     Admin-Rechte blockiert – wechsle in Benutzerkontext..." -ForegroundColor DarkYellow
            $userExit = Install-WinGetUserFallback -PackageId $App -Arguments $wingetArgs
            if ($userExit -ne 0 -and $userExit -ne -1978335189) {
                Write-Warning "     Fehler bei Benutzer-Installation von $App (Code: $userExit)"
            }
        }
        elseif ($LASTEXITCODE -ne 0 -and $LASTEXITCODE -ne -1978335189) {
            Write-Warning "     Fehler bei Installation von $App (Code: $LASTEXITCODE)"
        }

        Start-Sleep -Seconds 1
    }
} else {
    Write-Warning "winget wurde nicht gefunden! Bitte App-Installer über den Microsoft Store aktualisieren."
}

Start-Sleep -Seconds 1

#============================================================================================================================================================================================================
# 5. WINDOWS EINSTELLUNGEN ANPASSEN
#============================================================================================================================================================================================================

Start-Sleep -Seconds 1

Write-Host "`n[3/5] Passe Windows-Einstellunen an..." -ForegroundColor Yellow

#Registry Backup erstellen
$ZielOrdner = "C:\Registry-Backups"
New-Item -Path $ZielOrdner -ItemType Directory -Force | Out-Null

$Datum = Get-Date -Format "dd-MM-yyyy_HH-mm"
$Datei = "$ZielOrdner\HKCU_Backup_Frisch-aufgesetzt_$Datum.reg"

reg export "HKCU" $Datei /y

function Set-RegistryValue {
    param($Path, $Name, $Value, $Type = "DWord")
    if (-not (Test-Path $Path)) {
        New-Item -Path $Path -Force | Out-Null
    }
    Set-ItemProperty -Path $Path -Name $Name -Value $Value -Type $Type -Force
}

# Dateiendungen im Explorer immer anzeigen (0 = anzeigen, 1 = ausblenden)
Set-RegistryValue -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "HideFileExt" -Value 0

	Write-Host "  -> Dateiendungen eingeblendet." -ForegroundColor Green
	Start-Sleep -Seconds 1

# Versteckte Dateien im Explorer anzeigen (1 = anzeigen, 2 = ausblenden)
Set-RegistryValue -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "Hidden" -Value 1

	Write-Host "  -> Versteckte Dateien eingeblendet." -ForegroundColor Green
	Start-Sleep -Seconds 1

# Dark Mode für Apps und System aktivieren (0 = Dark, 1 = Light)
Set-RegistryValue -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" -Name "AppsUseLightTheme" -Value 0
Set-RegistryValue -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" -Name "SystemUsesLightTheme" -Value 0

	Write-Host "  -> Dark Mode aktiviert." -ForegroundColor Green
	Start-Sleep -Seconds 1

# Mauszeigerbeschleunigung deaktivieren (Werte müssen Strings sein)
Set-RegistryValue -Path "HKCU:\Control Panel\Mouse" -Name "MouseSpeed" -Value "0" -Type String
Set-RegistryValue -Path "HKCU:\Control Panel\Mouse" -Name "MouseThreshold1" -Value "0" -Type String
Set-RegistryValue -Path "HKCU:\Control Panel\Mouse" -Name "MouseThreshold2" -Value "0" -Type String

	Write-Host "  -> Mauszeigergeschleunigung deaktiviert." -ForegroundColor Green
	Start-Sleep -Seconds 1

# Suche aus der Taskleiste entfernen (0 = Aus, 1 = Nur Symbol, 2 = Suchfeld)
Set-RegistryValue -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Search" -Name "SearchboxTaskbarMode" -Value 0 -Type DWord

	Write-Host "  -> Suche aus Taskleiste entfernt." -ForegroundColor Green
	Start-Sleep -Seconds 1

# Taskleiste links ausrichten (Windows 11: 0 = Links, 1 = Zentriert)
Set-RegistryValue -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "TaskbarAl" -Value 0 -Type DWord

	Write-Host "  -> Taskleiste Links ausgerichtet." -ForegroundColor Green
	Start-Sleep -Seconds 1

# System-Icons aus Taskleiste entfernen (Widgets, Chat, Aktive Anwendungen)
Set-RegistryValue -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "TaskbarDa" -Value 0 -Type DWord
Set-RegistryValue -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "TaskbarMn" -Value 0 -Type DWord
Set-RegistryValue -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "ShowTaskViewButton" -Value 0 -Type DWord

	Write-Host "  -> System-Icons aus Taskleiste entfernt." -ForegroundColor Green
	Start-Sleep -Seconds 1 

# Klassisches Rechtsklick-Menü 
New-Item -Path "HKCU:\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}\InprocServer32" -Force | Out-Null
Set-RegistryValue -Path "HKCU:\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}\InprocServer32" -Name "(Default)" -Value ""

	Write-Host " -> Klassisches Rechtsklick-Menü aktiviert." -ForegroundColor Green
	Start-Sleep -Seconds 1

# Sekunden in der Taskleisten-Uhr anzeigen
#Set-RegistryValue -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "ShowSecondsInSystemClock" -Value 1 -Type DWord
#
#	Write-Host " -> Uhrzeit in Sekunden aktiviert." -ForegroundColor Green
#	Start-Sleep -Seconds 1

# Datei-Explorer mit "Dieser PC" öffnen
Set-RegistryValue -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "LaunchTo" -Value 1 -Type DWord

	Write-Host " -> Dieser PC Ansicht in Explorer aktiviert." -ForegroundColor Green
	Start-Sleep -Seconds 1

# Bekannte Dateierweiterungen einblenden
Set-RegistryValue -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "HideFileExt" -Value 0 -Type DWord

	Write-Host " -> Dateiendungen eingeblendet." -ForegroundColor Green
	Start-Sleep -Seconds 1

# Versteckte Dateien und Ordner anzeigen
Set-RegistryValue -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "Hidden" -Value 1 -Type DWord

	Write-Host " -> Versteckte Dateien eingeblendet." -ForegroundColor Green
	Start-Sleep -Seconds 1

# Kürzlich verwendete Dateien & Ordner im Schnellzugriff deaktivieren
Set-RegistryValue -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer" -Name "ShowRecent" -Value 0 -Type DWord
Set-RegistryValue -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer" -Name "ShowFrequent" -Value 0 -Type DWord

	Write-Host " -> Kürzlich verwendete Dateien & Ordner im Schnellzugiff deaktiviert." -ForegroundColor Green
	Start-Sleep -Seconds 1

# Bing-Websuche im Startmenü deaktivieren
Set-RegistryValue -Path "HKCU:\Software\Policies\Microsoft\Windows\Explorer" -Name "DisableSearchBoxSuggestions" -Value 1 -Type DWord

	Write-Host " -> Bing-Websuche im Startmenü deaktiviert." -ForegroundColor Green
	Start-Sleep -Seconds 1

# Werbe-ID deaktivieren
Set-RegistryValue -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\AdvertisingInfo" -Name "Enabled" -Value 0 -Type DWord

	Write-Host " -> Werbe-ID deaktiviert." -ForegroundColor Green
	Start-Sleep -Seconds 1

# Vorgeschlagene Apps und Werbung blockieren
Set-RegistryValue -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" -Name "SubscribedContent-338388Enabled" -Value 0 -Type DWord
Set-RegistryValue -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" -Name "SubscribedContent-338389Enabled" -Value 0 -Type DWord
Set-RegistryValue -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" -Name "SystemPaneSuggestionsEnabled" -Value 0 -Type DWord

	Write-Host " -> Vorgeschlagene Apps und Werbung blockiert." -ForegroundColor Green
	Start-Sleep -Seconds 1

# Windows Copilot vollständig deaktivieren
Set-RegistryValue -Path "HKCU:\Software\Policies\Microsoft\Windows\WindowsCopilot" -Name "TurnOffWindowsCopilot" -Value 1 -Type DWord

	Write-Host " -> Windows Copilot vollständig deaktiviert." -ForegroundColor Green
	Start-Sleep -Seconds 1

# Telemetrie-Datensammlung auf Minimum reduzieren 
Set-RegistryValue -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection" -Name "AllowTelemetry" -Value 0 -Type DWord

	Write-Host " -> Telemetrie und Datensammlung auf ein Minimum reduziert." -ForegroundColor Green
	Start-Sleep -Seconds 1

# Menü-Verzögerung auf 0 setzen
Set-RegistryValue -Path "HKCU:\Control Panel\Desktop" -Name "MenuShowDelay" -Value "0" -Type String

	Write-Host " -> Menü-Verzögerung auf 0 gesetzt." -ForegroundColor Green
	Start-Sleep -Seconds 1

# Verknüpfung-Suffix entfernen
Set-RegistryValue -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer" -Name "link" -Value ([byte[]](0x00,0x00,0x00,0x00)) -Type Binary

	Write-Host " -> Verknüpfung Suffix entfernt." -ForegroundColor Green
	Start-Sleep -Seconds 1

# Zeigt detaillierte Infos beim Starten, Herunterfahren, An-/Abmelden und bei Updates 
Set-RegistryValue -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" -Name "VerboseStatus" -Value 1 -Type DWord

	Write-Host " -> Detailliertere Informationen aktiviert." -ForegroundColor Green
	Start-Sleep -Seconds 1

# Startmenü-Layout: Mehr angeheftete Elemente zeigen (1 = Mehr Pins, 0 = Standard, 2 = Mehr Empfehlungen)
Set-RegistryValue -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "Start_Layout" -Value 1 -Type DWord
Set-RegistryValue -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Start" -Name "AllAppsViewMode" -Value 2 -Type DWord
Set-RegistryValue -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "Start_Recommendations" -Value 0 -Type DWord
Set-RegistryValue -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "Start_TrackProgs" -Value 0 -Type DWord
Set-RegistryValue -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "Start_TrackDocs" -Value 0 -Type DWord
Set-RegistryValue -Path "HKCU:\Software\Policies\Microsoft\Windows\Explorer" -Name "HideRecentlyAddedApps" -Value 1 -Type DWord

	Write-Host " -> Startmenü-Layout verändert." -ForegroundColor Green
	Start-Sleep -Seconds 1

# Zuletzt hinzugefügte Apps im Startmenü ausblenden
Set-RegistryValue -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "Start_TrackProgs" -Value 0 -Type DWord

	Write-Host " -> Zuletzt hinzugefügte Apps im Startmenü deaktiviert." -ForegroundColor Green
	Start-Sleep -Seconds 1

# Empfohlene Dateien / zuletzt geöffnete Elemente im Startmenü & Explorer deaktivieren
Set-RegistryValue -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "Start_TrackDocs" -Value 0 -Type DWord

	Write-Host " -> Empfohlene Dateien in Startmenü & Explorer deaktiviert." -ForegroundColor Green
	Start-Sleep -Seconds 1

# Kontobezogene Benachrichtigungen (z.B. Microsoft-Konto-Werbung) im Startmenü ausblenden
Set-RegistryValue -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "Start_AccountNotifications" -Value 0 -Type DWord

	Write-Host " -> Werbebenachichtigungen deaktiviert." -ForegroundColor Green
	Start-Sleep -Seconds 1

# Snap-Flyout deaktivieren, wenn man mit der Maus über das Maximieren-Symbol fährt
Set-RegistryValue -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "EnableSnapAssistFlyout" -Value 0 -Type DWord

	Write-Host " -> Snap-Flyout deaktiviert." -ForegroundColor Green
	Start-Sleep -Seconds 1

# Snap-Leiste am oberen Bildschirmrand deaktivieren, wenn man ein Fenster nach oben zieht
Set-RegistryValue -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "EnableSnapBar" -Value 0 -Type DWord

	Write-Host " -> Snap-Leiste deaktiviert." -ForegroundColor Green
	Start-Sleep -Seconds 1

# Snap-Assistent (Vorschläge für andere offene Fenster nach dem Andocken) deaktivieren
Set-RegistryValue -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "SnapAssist" -Value 0 -Type DWord

	Write-Host " -> Snap-Assistent deaktiviert." -ForegroundColor Green
	Start-Sleep -Seconds 1

# Weitere Einstellungen hier ergänzen...

# DNS-Server ändern
# Findet alle aktiven Netzwerkverbindungen (egal ob LAN oder WLAN)
$ActiveAdapters = Get-NetAdapter | Where-Object { $_.Status -eq "Up" }

foreach ($Adapter in $ActiveAdapters) {
    Set-DnsClientServerAddress -InterfaceAlias $Adapter.Name -ServerAddresses ("1.1.1.1", "1.0.0.1")
    Write-Host " -> DNS auf Cloudflare gesetzt für: $($Adapter.Name)" -ForegroundColor Green
}
Clear-DnsClientCache

	Write-Host " -> DNS-Server auf Cloudflare geändert." -ForegroundColor Green
	Start-Sleep -Seconds 1

#Firewall Regeln ändern
Get-NetConnectionProfile | Set-NetConnectionProfile -NetworkCategory Private
Set-NetFirewallRule -DisplayGroup "Netzwerkerkennung" -Profile Private -Enabled True
Set-NetFirewallRule -DisplayGroup "Datei- und Druckerfreigabe" -Profile Private -Enabled True

	Write-Host "-> Firewall Regeln angepasst." -ForegroundColor Green
	Start-Sleep -Seconds 1

#WSL installieren
wsl --install -d $WSLDistro --no-launch

	Write-Host " -> WSL installiert. Distribution: $WSLDistro" -ForegroundColor Green
	Start-Sleep -Seconds 1

#Optionale Windows Features aktivieren
Write-Host "Aktiviere Hyper-V und Windows Sandbox..." -ForegroundColor Green
	Start-Sleep -Seconds 1

foreach ($Feature in $Features) {
    $State = (Get-WindowsOptionalFeature -Online -FeatureName $Feature).State
    if ($State -ne "Enabled") {
        Write-Host "  -> Aktiviere $Feature..." -ForegroundColor Green
        Enable-WindowsOptionalFeature -Online -FeatureName $Feature -All -NoRestart | Out-Null
    } else {
        Write-Host "  -> $Feature ist bereits aktiv." -ForegroundColor Yellow
    }
}

	Write-Host " -> Optionale Windows Features Aktiviert" -ForegroundColor Green
	Start-Sleep -Seconds 1

#Transparenzeffekte deaktivieren
Set-RegistryValue -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" -Name "EnableTransparency" -Value 0 -Type DWord

	Write-Host " -> Transparenzeffekte deaktiviert." -ForegroundColor Green
	Start-Sleep -Seconds 1

#Ausführliche Bluescreen meldungen aktivieren
Set-RegistryValue -Path "HKLM:\SYSTEM\CurrentControlSet\Control\CrashControl" -Name "DisplayParameters" -Value 1 -Type DWord

	Write-Host " -> Ausführliche Bluescreen meldungen aktiviert." -ForegroundColor Green
	Start-Sleep -Seconds 1

#Schnellstart deaktivieren
Set-RegistryValue -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Power" -Name "HiberbootEnabled" -Value 0 -Type DWord

	Write-Host " -> Schnellstart deaktiviert." -ForegroundColor Green
	Start-Sleep -Seconds 1

#Unternehmensname aus Winver entfernen
Set-RegistryValue -Path "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion" -Name "RegisteredOrganization" -Value "0" -Type String

	Write-Host " -> Winver aufgeräumt." -ForegroundColor Green
	Start-Sleep -Seconds 1

#Computernamen ändern
Rename-Computer -NewName $PCName -Force -PassThru -ErrorAction Stop

	Write-Host " -> Computername von $($NameAlt) auf $($PCName) geändert." -ForegroundColor Green
	Start-Sleep -Seconds 1

#Sticky Keys deaktivieren
Set-RegistryValue -Path "HKCU:\Control Panel\Accessibility\StickyKeys" -Name "Flags" -Value "506"

	Write-Host " -> Sticky Keys deaktiviert." -ForegroundColor Green
	Start-Sleep -Seconds 1

#Zwischenablageverlauf aktivieren
Set-RegistryValue -Path "HKCU:\Software\Microsoft\Clipboard" -Name "EnableClipboardHistory" -Value "1" -Type DWord

	Write-Host " -> Zwischenablageverlauf aktiviert." -ForegroundColor Green
	Start-Sleep -Seconds 1

#Lange Dateipfade erlauben
Set-RegistryValue -Path "HKLM:\SYSTEM\CurrentControlSet\Control\FileSystem" -Name "LongPathsEnabled" -Value "1" -Type DWord

	Write-Host " -> Lange Dateipfade erlaubt." -ForegroundColor Green
	Start-Sleep -Seconds 1

#Entwicklermodus aktivieren
#Set-RegistryValue -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\AppModelUnlock" -Name "AllowDevelopmentWithoutDevLicense" -Value "1" -Type DWord
	
#	Write-Host " -> Entwicklermodus aktiviert." -ForegroundColor Green
#	Start-Sleep -Seconds 1

#ExecutionPolicy ändern
Set-ExecutionPolicy RemoteSigned -Scope CurrentUser

	Write-Host " -> ExicutionPolicy angepasst." -ForegroundColor Green
	Start-Sleep -Seconds 1

#Energiespar einstellungen
#Energiesparplan ändern 
powercfg /setactive 8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c

	Write-Host " -> Energiesparplan auf Höchstleistung geändert." -ForegroundColor Green
	Start-Sleep -Seconds 1

#Bildschirm aus nach 15min
powercfg /change monitor-timeout-ac 15

	Write-Host " -> Bildschirm geht nach 15 Minuten inaktivität aus." -ForegroundColor Green
	Start-Sleep -Seconds 1

#Standby nach 30min
powercfg /change standby-timeout-ac 30

	Write-Host " -> Standby nach 30 Minuten." -ForegroundColor Green
	Start-Sleep -Seconds 1

#Ruhezustand abschalten
powercfg /h off

	Write-Host " -> Ruhezustand abgeschalten." -ForegroundColor Green
	Start-Sleep -Seconds 1

#Festplatten Timeout von 30min
powercfg /change disk-timeout-ac 30

	Write-Host " -> Festplatten Timeout (Nur HDDs keine SSDs) nach 30 Minuten inaktivität aktiviert." -ForegroundColor Green
	Start-Sleep -Seconds 1

#Tasklisten Icons verändern
# 1. SYSPIN.EXE AUTOMATISCH HERUNTERLADEN & PRÜFEN
$SyspinUrl = "http://www.technosys.net/download.aspx?file=syspin.exe"
$SyspinPath = "$env:TEMP\syspin.exe"
$ExpectedHash = "07D6C3A19A8E3E243E9545A41DD30A9EE1E9AD79CDD6D446C229D689E5AB574A"

Write-Host "Lade syspin.exe herunter..." -ForegroundColor Cyan
try {
    Invoke-WebRequest -Uri $SyspinUrl -OutFile $SyspinPath -UseBasicParsing -ErrorAction Stop
    
    # Sicherheitsprüfung (SHA256-Hash abgleichen)
    $ActualHash = (Get-FileHash -Path $SyspinPath -Algorithm SHA256).Hash
    if ($ActualHash -ne $ExpectedHash) {
        Write-Host "WARNUNG: Prüfsumme stimmt nicht überein! Skript wird aus Sicherheitsgründen abgebrochen." -ForegroundColor Red
        Remove-Item -Path $SyspinPath -Force -ErrorAction SilentlyContinue
        exit
    }
    Write-Host "Download erfolgreich und verifiziert." -ForegroundColor Green

	#
	# 2. ALLE AKTUELLEN TASKLEISTEN-ICONS ENTFERNEN
	Write-Host "Entferne bestehende Taskleisten-Icons..." -ForegroundColor Yellow

	$PinnedFolder = "$env:APPDATA\Microsoft\Internet Explorer\Quick Launch\User Pinned\TaskBar"
	Get-ChildItem -Path $PinnedFolder -Filter "*.lnk" | Remove-Item -Force -ErrorAction SilentlyContinue
	Remove-Item -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Taskband" -Recurse -Force -ErrorAction SilentlyContinue

	# Explorer neu starten
	Stop-Process -Name explorer -Force
	Start-Sleep -Seconds 3

	# Hilfsfunktion für winget-, Standard- und Store-Apps
	function Pin-AppSmart {
 	   param ([string]$AppName, [string[]]$FallbackPaths)

	    # 1. Suche in den Startmenü-Verknüpfungen
	    $StartMenuPaths = @(
	        "$env:APPDATA\Microsoft\Windows\Start Menu\Programs",
	        "$env:ProgramData\Microsoft\Windows\Start Menu\Programs"
	    )
	    $Shortcut = Get-ChildItem -Path $StartMenuPaths -Recurse -Filter "*$AppName*.lnk" -ErrorAction SilentlyContinue | Select-Object -First 1

	    if ($Shortcut) {
	        Write-Host "Pinne (via Startmenü): $($Shortcut.BaseName)" -ForegroundColor Green
	        Start-Process -FilePath $SyspinPath -ArgumentList "`"$($Shortcut.FullName)`" 5386" -Wait
	        return
	    }

	    # 2. Direkte .exe-Pfade prüfen
	    foreach ($Path in $FallbackPaths) {
	        if (Test-Path $Path) {
	            Write-Host "Pinne (via Pfad): $AppName" -ForegroundColor Green
 	           Start-Process -FilePath $SyspinPath -ArgumentList "`"$Path`" 5386" -Wait
	            return
	        }
	    }

 	   # 3. Store/MSIX-Apps prüfen (z. B. neues Teams oder Store-Spotify)
 	   $StoreApp = Get-StartApps | Where-Object { $_.Name -like "*$AppName*" } | Select-Object -First 1
	    if ($StoreApp) {
	        Write-Host "Pinne (via Store-App): $($StoreApp.Name)" -ForegroundColor Green
	        Start-Process -FilePath $SyspinPath -ArgumentList "`"shell:AppsFolder\$($StoreApp.AppID)`" 5386" -Wait
 	       return
	    }

	    Write-Host "Nicht gefunden: $AppName" -ForegroundColor Red
	}

	# 3. GEWÜNSCHTE REIHENFOLGE ANPINNEN
	Write-Host "Starte Anpinnen in Wunsch-Reihenfolge..." -ForegroundColor Cyan

	Pin-AppSmart -AppName "Firefox"            -FallbackPaths @("$env:ProgramFiles\Mozilla Firefox\firefox.exe")
	Pin-AppSmart -AppName "Explorer"           -FallbackPaths @("$env:WINDIR\explorer.exe")
	Pin-AppSmart -AppName "Thunderbird"        -FallbackPaths @("$env:ProgramFiles\Mozilla Thunderbird\thunderbird.exe")
	Pin-AppSmart -AppName "Discord"            -FallbackPaths @()
	Pin-AppSmart -AppName "Steam"              -FallbackPaths @("${env:ProgramFiles(x86)}\Steam\steam.exe")
	Pin-AppSmart -AppName "Teams"              -FallbackPaths @()
	Pin-AppSmart -AppName "OneNote"            -FallbackPaths @("$env:ProgramFiles\Microsoft Office\root\Office16\ONENOTE.EXE", "${env:ProgramFiles(x86)}\Microsoft Office\root\Office16\ONENOTE.EXE")
	Pin-AppSmart -AppName "Visual Studio Code" -FallbackPaths @("$env:LOCALAPPDATA\Programs\Microsoft VS Code\Code.exe", "$env:ProgramFiles\Microsoft VS Code\Code.exe")
	Pin-AppSmart -AppName "Sublime Text"       -FallbackPaths @("$env:ProgramFiles\Sublime Text\sublime_text.exe")
	Pin-AppSmart -AppName "Spotify"            -FallbackPaths @("$env:APPDATA\Spotify\Spotify.exe")

	# 4. AUFRÄUMEN (Temporäre Datei löschen)
	Remove-Item -Path $SyspinPath -Force -ErrorAction SilentlyContinue
	Clear-RecycleBin -Force
	Write-Host "Fertig! Temporäre Dateien wurden bereinigt." -ForegroundColor Cyan

	Write-Host "`n[4/5] Starte Windows-Explorer neu, um Änderungen zu übernehmen..." -ForegroundColor Yellow
	Start-Sleep -Seconds 1
	Stop-Process -Name explorer -Force
	Start-Process explorer
	#
}

catch {
    Write-Host "Fehler beim Herunterladen von syspin.exe: $_" -ForegroundColor Red
	Write-Host "Skript geht mit dem nächsten Teil weiter" -ForegroundColor Red
	Start-Sleep -Seconds 2   
}

#Registry Backup erstellen
$ZielOrdner = "C:\Registry-Backups"
New-Item -Path $ZielOrdner -ItemType Directory -Force | Out-Null

$Datum = Get-Date -Format "dd-MM-yyyy_HH-mm"
$Datei = "$ZielOrdner\HKCU_Backup_Änderungen-Vorgenommen_$Datum.reg"

reg export "HKCU" $Datei /y

Start-Sleep -Seconds 1

#========================================================
# 6.WÖCHENTLICHES HKCU REGISTRY BACKUP
#=======================================================

# 1. KONFIGURATION in Teil 2 (Konfiguration)
 
# 2. ORDNER ERSTELLEN
New-Item -Path $SkriptOrdner -ItemType Directory -Force | Out-Null
$VollstaendigerSkriptPfad = Join-Path -Path $SkriptOrdner -ChildPath $SkriptName

# 3. BACKUP-SKRIPT GENERIEREN 
$BackupSkriptInhalt = @'
$ZielOrdner = "__BACKUP_ZIEL__"
New-Item -Path $ZielOrdner -ItemType Directory -Force | Out-Null

#Registry-Backup er
$Datum = Get-Date -Format "yyyy-MM-dd_HH-mm"
$Datei = "$ZielOrdner\HKCU_Backup_$Datum.reg"

reg export "HKCU" $Datei /y | Out-Null

# Alte Registry-Backups aufräumen
Get-ChildItem -Path $ZielOrdner -Filter "HKCU_Backup_*.reg" |
    Where-Object { $_.LastWriteTime -lt (Get-Date).AddDays(-__AUFBEWAHRUNG__) } |
    Remove-Item -Force

# WinGet Auto-Update inklusive Protokoll im Backup-Ordner
$LogDatei = "$ZielOrdner\WinGet_Update_$Datum.log"
#winget upgrade --all --silent --accept-package-agreements --accept-source-agreements | Out-File -FilePath $LogDatei -Encoding UTF8

# Alte WinGet-Logs ebenfalls aufräumen
Get-ChildItem -Path $ZielOrdner -Filter "WinGet_Update_*.log" |
    Where-Object { $_.LastWriteTime -lt (Get-Date).AddDays(-__AUFBEWAHRUNG__) } |
    Remove-Item -Force
'@

# Platzhalter im generierten Skript durch Konfigurationswerte ersetzen
$BackupSkriptInhalt = $BackupSkriptInhalt.Replace("__BACKUP_ZIEL__", $BackupZiel)
$BackupSkriptInhalt = $BackupSkriptInhalt.Replace("__AUFBEWAHRUNG__", $Aufbewahrung)

# Datei als UTF-8 speichern
Set-Content -Path $VollstaendigerSkriptPfad -Value $BackupSkriptInhalt -Encoding UTF8 -Force

# 4. AUFGABENPLANUNG REGISTRIEREN
$Aktion    = New-ScheduledTaskAction -Execute "powershell.exe" -Argument "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$VollstaendigerSkriptPfad`""
$Trigger   = New-ScheduledTaskTrigger -Weekly -DaysOfWeek $Wochentag -At $Uhrzeit
$Principal = New-ScheduledTaskPrincipal -UserId "$env:USERDOMAIN\$env:USERNAME" -LogonType Interactive -RunLevel Highest
$Settings  = New-ScheduledTaskSettingsSet -StartWhenAvailable

Register-ScheduledTask -TaskName $AufgabenName -Action $Aktion -Trigger $Trigger -Principal $Principal -Settings $Settings -Force | Out-Null

Write-Host "[OK] Wöchentliches HKCU-Backup wurde unter '$VollstaendigerSkriptPfad' eingerichtet." -ForegroundColor Green
Start-Sleep -Seconds 1

#============================================================================================================================================================================================================
# 7. WINDOWS-UPDATE
#============================================================================================================================================================================================================

Write-Host "`n[5/5] Installiere alle ausstehenden Windows Updates" -ForegroundColor Cyan

Write-Host "Starte Vorbereitung für Windows Updates..." -ForegroundColor Cyan

# 1. TLS 1.2 für sichere Verbindung zur PowerShell Gallery erzwingen
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

# 2. NuGet PackageProvider prüfen und bei Bedarf installieren 
if (-not (Get-PackageProvider -Name NuGet -ListAvailable -ErrorAction SilentlyContinue)) {
    Write-Host "Installiere NuGet PackageProvider..." -ForegroundColor Yellow
    Install-PackageProvider -Name NuGet -MinimumVersion 2.8.5.201 -Force | Out-Null
}

# 3. PSGallery als vertrauenswürdig einstufen
$repo = Get-PSRepository -Name PSGallery -ErrorAction SilentlyContinue
if ($repo -and $repo.InstallationPolicy -ne 'Trusted') {
    Write-Host "Setze PSGallery auf 'Trusted'..." -ForegroundColor Yellow
    Set-PSRepository -Name PSGallery -InstallationPolicy Trusted
}

# 4. PSWindowsUpdate Modul prüfen, ggf. installieren und importieren
if (-not (Get-Module -ListAvailable -Name PSWindowsUpdate)) {
    Write-Host "Installiere Modul 'PSWindowsUpdate'..." -ForegroundColor Yellow
    Install-Module -Name PSWindowsUpdate -Force -AllowClobber
}
Import-Module PSWindowsUpdate

# 5. Nach Updates suchen und installieren
Write-Host "Suche nach Windows- und Microsoft-Updates..." -ForegroundColor Cyan
$Updates = Get-WindowsUpdate -MicrosoftUpdate

if ($Updates.Count -eq 0) {
    Write-Host "Das System ist auf dem neuesten Stand. Keine Updates gefunden." -ForegroundColor Green
} else {
    Write-Host "$($Updates.Count) Update(s) gefunden. Starte Download und Installation..." -ForegroundColor Yellow
    
    Install-WindowsUpdate -MicrosoftUpdate -AcceptAll -IgnoreReboot
}

Start-Sleep -Seconds 1

#============================================================================================================================================================================================================
# 8. ABSCHLUSS & AUFRÄUMEN
#============================================================================================================================================================================================================

Write-Host "Alle Programme erfolgreich installiert!" -ForegroundColor Green
Write-Host "Alle Ordner erfolgreich erstellt!" -ForegroundColor Green
Write-Host "Alle Einstellungen erfolgreich übernommen!" -ForegroundColor Green
Start-Sleep -Seconds 1

Write-Host "`n=== Einrichtung abgeschlossen! ===" -ForegroundColor Cyan
Write-Host "Das Protokoll wurde gespeichert unter: $LogPath" -ForegroundColor Cyan
Stop-Transcript
Start-Sleep -Seconds 1

Write-Host "Der Computer startet jetzt neu um alle änderungen sauber zu übernehmen!" -ForegroundColor Red
Write-Host "Viel Spaß mit einem voll Eingerichteten sauberen Windows!" -ForegroundColor Green

Start-Sleep -Seconds 10
Restart-Computer -Force
