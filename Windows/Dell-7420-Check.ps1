# Dell Latitude 7420 - read-only check
# Collects system, battery, SSD, network and device-error info into a text file
# on the Desktop. Changes nothing on the system except writing the two reports.
# No serial numbers / service tags are recorded.

# powershell -ExecutionPolicy Bypass -File .\Dell-7420-Check.ps1

$ErrorActionPreference = 'Continue'
$desktop = [Environment]::GetFolderPath('Desktop')
$outFile = Join-Path $desktop 'Dell-7420-Check-Ergebnis.txt'
$batteryFile = Join-Path $desktop 'Dell-7420-Battery-Report.html'
$lines = New-Object System.Collections.Generic.List[string]

function Add-Line([string]$text = '') { $lines.Add($text) }
function Add-Section([string]$title) {
    Add-Line ''
    Add-Line ('=== ' + $title + ' ===')
}
function Add-Try([string]$label, [scriptblock]$block) {
    try {
        $result = & $block
        if ($null -eq $result -or "$result" -eq '') {
            Add-Line ($label + ': (keine Angabe)')
        } else {
            Add-Line ($label + ': ' + $result)
        }
    } catch {
        Add-Line ($label + ': (nicht auslesbar: ' + $_.Exception.Message + ')')
    }
}

Add-Line 'Dell Latitude 7420 - Check-Ergebnis'
Add-Line ('Erstellt: ' + (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'))
Add-Line 'Hinweis: Seriennummern/Service-Tags werden bewusst nicht erfasst.'

Add-Section 'Geraet und Windows'
Add-Try 'Hersteller' { (Get-CimInstance Win32_ComputerSystem).Manufacturer }
Add-Try 'Modell' { (Get-CimInstance Win32_ComputerSystem).Model }
Add-Try 'Windows' {
    $os = Get-CimInstance Win32_OperatingSystem
    $os.Caption + ' / Version ' + $os.Version + ' / Build ' + $os.BuildNumber
}
Add-Try 'Windows aktiviert (1 = ja)' {
    $lic = Get-CimInstance SoftwareLicensingProduct |
        Where-Object { $_.PartialProductKey -and $_.Name -like 'Windows*' } |
        Select-Object -First 1
    if ($lic) { $lic.LicenseStatus } else { $null }
}
Add-Try 'BIOS-Version' { (Get-CimInstance Win32_BIOS).SMBIOSBIOSVersion }

Add-Section 'CPU und RAM'
Add-Try 'CPU' { (Get-CimInstance Win32_Processor | Select-Object -First 1).Name }
Add-Try 'RAM gesamt (GB)' {
    [math]::Round(((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory / 1GB), 1)
}
try {
    Get-CimInstance Win32_PhysicalMemory | ForEach-Object {
        Add-Line ('RAM-Riegel: ' + [math]::Round($_.Capacity / 1GB, 0) + ' GB, ' +
            $_.Speed + ' MHz, Hersteller: ' + $_.Manufacturer)
    }
} catch { Add-Line 'RAM-Riegel: (nicht auslesbar)' }

Add-Section 'SSD / Laufwerke'
try {
    Get-PhysicalDisk | ForEach-Object {
        Add-Line ('Laufwerk: ' + $_.FriendlyName +
            ' | Typ: ' + $_.MediaType +
            ' | Groesse: ' + [math]::Round($_.Size / 1GB, 0) + ' GB' +
            ' | Health: ' + $_.HealthStatus +
            ' | Status: ' + $_.OperationalStatus)
        try {
            $rel = $_ | Get-StorageReliabilityCounter -ErrorAction Stop
            Add-Line ('  Verschleiss (Wear): ' + $rel.Wear +
                ' | Betriebsstunden: ' + $rel.PowerOnHours +
                ' | Lesefehler unkorrigiert: ' + $rel.ReadErrorsUncorrected +
                ' | Schreibfehler unkorrigiert: ' + $rel.WriteErrorsUncorrected +
                ' | Temperatur: ' + $rel.Temperature)
        } catch {
            Add-Line '  Zuverlaessigkeitswerte: (nicht auslesbar, ggf. CrystalDiskInfo nutzen)'
        }
    }
} catch { Add-Line 'Laufwerke: (nicht auslesbar)' }

Add-Section 'Akku'
try {
    Get-CimInstance Win32_Battery | ForEach-Object {
        Add-Line ('Akku-Status: ' + $_.BatteryStatus +
            ' | Ladestand: ' + $_.EstimatedChargeRemaining + ' %')
    }
} catch { Add-Line 'Akku: (nicht auslesbar)' }
try {
    powercfg /batteryreport /output $batteryFile | Out-Null
    Add-Line ('Battery Report erstellt: ' + $batteryFile)
    Add-Line 'Darin vergleichen: Full Charge Capacity vs. Design Capacity (Ziel: mind. ca. 80 %).'
} catch {
    Add-Line 'Battery Report: (konnte nicht erstellt werden)'
}

Add-Section 'Netzwerk (WLAN / LTE)'
try {
    Get-NetAdapter | Sort-Object Name | ForEach-Object {
        Add-Line ($_.Name + ' | ' + $_.InterfaceDescription + ' | Status: ' + $_.Status)
    }
} catch { Add-Line 'Netzwerkadapter: (nicht auslesbar)' }

Add-Section 'Geraete mit Fehlercode (Treiber-Check)'
try {
    $bad = Get-CimInstance Win32_PnPEntity |
        Where-Object { $_.ConfigManagerErrorCode -ne 0 }
    if ($bad) {
        $bad | ForEach-Object {
            Add-Line ($_.Name + ' | Fehlercode: ' + $_.ConfigManagerErrorCode)
        }
    } else {
        Add-Line 'Keine Geraete mit Fehlercode gefunden.'
    }
} catch { Add-Line 'Geraete-Check: (nicht auslesbar)' }

Add-Section 'Display'
Add-Try 'Aufloesung' {
    $v = Get-CimInstance Win32_VideoController | Select-Object -First 1
    if ($v.CurrentHorizontalResolution) {
        "$($v.CurrentHorizontalResolution) x $($v.CurrentVerticalResolution)"
    } else { $null }
}

$lines | Set-Content -Path $outFile -Encoding UTF8
Write-Host ''
Write-Host 'Fertig. Ergebnis liegt auf dem Desktop:'
Write-Host $outFile
Write-Host $batteryFile
Write-Host 'Beide Dateien kannst Du Flummi schicken, dann schauen wir gemeinsam drauf.'
