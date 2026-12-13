<#
.SYNOPSIS
    Menu-driven scripts for common Windows IT-support tasks.

.DESCRIPTION
    Collects basic system information, checks disk space and network
    connectivity, lists installed software and running services, creates
    a diagnostic report, and offers cautious cleanup of old user temp files.

.NOTES
    Designed for Windows PowerShell 5.1+.
    Most checks do not require administrator privileges.
    Installed-software results may be incomplete for per-user or portable apps.
#>

$ErrorActionPreference = "Continue"

function Get-SystemInformation {
    Write-Host "`nSystem information" -ForegroundColor Cyan

    try {
        $os = Get-CimInstance -ClassName Win32_OperatingSystem -ErrorAction Stop
        $computer = Get-CimInstance -ClassName Win32_ComputerSystem -ErrorAction Stop
        $processor = Get-CimInstance -ClassName Win32_Processor -ErrorAction Stop |
            Select-Object -First 1

        [pscustomobject]@{
            ComputerName   = $computer.Name
            Manufacturer   = $computer.Manufacturer
            Model          = $computer.Model
            UserName       = $computer.UserName
            OperatingSystem = $os.Caption
            OSVersion      = $os.Version
            LastBoot       = $os.LastBootUpTime
            TotalMemoryGB  = [math]::Round($computer.TotalPhysicalMemory / 1GB, 2)
            Processor      = $processor.Name
        } | Format-List
    }
    catch {
        Write-Warning "Could not collect all system information: $($_.Exception.Message)"
    }
}

function Get-DiskSpace {
    Write-Host "`nDisk space" -ForegroundColor Cyan

    try {
        Get-CimInstance -ClassName Win32_LogicalDisk -Filter "DriveType=3" |
            Select-Object DeviceID,
                @{Name = "SizeGB"; Expression = {
                    if ($_.Size) { [math]::Round($_.Size / 1GB, 2) }
                }},
                @{Name = "FreeGB"; Expression = {
                    if ($_.FreeSpace) { [math]::Round($_.FreeSpace / 1GB, 2) }
                }},
                @{Name = "FreePercent"; Expression = {
                    if ($_.Size -gt 0) {
                        [math]::Round(($_.FreeSpace / $_.Size) * 100, 1)
                    }
                }} |
            Format-Table -AutoSize
    }
    catch {
        Write-Warning "Could not check disk space: $($_.Exception.Message)"
    }
}

function Get-InstalledSoftware {
    Write-Host "`nInstalled software" -ForegroundColor Cyan

    $registryPaths = @(
        "HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*",
        "HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*",
        "HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*"
    )

    try {
        $software = foreach ($path in $registryPaths) {
            Get-ItemProperty -Path $path -ErrorAction SilentlyContinue |
                Where-Object { $_.DisplayName } |
                Select-Object @{Name = "Name"; Expression = { $_.DisplayName }},
                    @{Name = "Version"; Expression = { $_.DisplayVersion }},
                    @{Name = "Publisher"; Expression = { $_.Publisher }}
        }

        $software |
            Sort-Object Name, Version -Unique |
            Format-Table -AutoSize
    }
    catch {
        Write-Warning "Could not list installed software: $($_.Exception.Message)"
    }
}

function Test-NetworkConnectivity {
    param(
        [string[]]$ComputerName = @("1.1.1.1", "example.com")
    )

    Write-Host "`nNetwork connectivity" -ForegroundColor Cyan

    foreach ($target in $ComputerName) {
        try {
            $result = Test-Connection -ComputerName $target -Count 2 -Quiet -ErrorAction Stop
            [pscustomobject]@{
                Target     = $target
                Reachable  = [bool]$result
            }
        }
        catch {
            [pscustomobject]@{
                Target     = $target
                Reachable  = $false
            }
        }
    } | Format-Table -AutoSize
}

function Get-RunningServices {
    Write-Host "`nRunning services" -ForegroundColor Cyan

    try {
        Get-Service |
            Where-Object { $_.Status -eq "Running" } |
            Sort-Object DisplayName |
            Select-Object Status, Name, DisplayName |
            Format-Table -AutoSize
    }
    catch {
        Write-Warning "Could not list services: $($_.Exception.Message)"
    }
}

function New-DiagnosticReport {
    $reportFolder = Join-Path -Path $PSScriptRoot -ChildPath "reports"
    $timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
    $reportPath = Join-Path -Path $reportFolder -ChildPath "diagnostic-report-$timestamp.txt"

    try {
        New-Item -ItemType Directory -Path $reportFolder -Force | Out-Null

        $report = @(
            "IT Support Diagnostic Report"
            "Generated: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')"
            "Computer: $env:COMPUTERNAME"
            " "
            "=== System Information ==="
            (Get-CimInstance Win32_OperatingSystem |
                Select-Object Caption, Version, LastBootUpTime |
                Format-List | Out-String)
            "=== Disk Space ==="
            (Get-CimInstance Win32_LogicalDisk -Filter "DriveType=3" |
                Select-Object DeviceID,
                    @{Name = "SizeGB"; Expression = {
                        if ($_.Size) { [math]::Round($_.Size / 1GB, 2) }
                    }},
                    @{Name = "FreeGB"; Expression = {
                        if ($_.FreeSpace) { [math]::Round($_.FreeSpace / 1GB, 2) }
                    }} |
                Format-Table -AutoSize | Out-String)
            "=== Network Connectivity ==="
            (Test-Connection -ComputerName "example.com" -Count 2 -ErrorAction SilentlyContinue |
                Select-Object Address, ResponseTime |
                Format-Table -AutoSize | Out-String)
            "=== Running Services (first 50) ==="
            (Get-Service |
                Where-Object Status -eq "Running" |
                Sort-Object DisplayName |
                Select-Object -First 50 Status, Name, DisplayName |
                Format-Table -AutoSize | Out-String)
        )

        $report | Set-Content -Path $reportPath -Encoding UTF8
        Write-Host "Report saved to: $reportPath" -ForegroundColor Green
    }
    catch {
        Write-Warning "Could not create report: $($_.Exception.Message)"
    }
}

function Remove-OldUserTempFiles {
    param(
        [int]$OlderThanDays = 7
    )

    $tempPath = [System.IO.Path]::GetFullPath($env:TEMP)
    $cutoff = (Get-Date).AddDays(-$OlderThanDays)

    Write-Host "`nTemporary-file cleanup" -ForegroundColor Cyan
    Write-Host "Target folder: $tempPath"
    Write-Host "Only files last modified before $cutoff will be considered."
    Write-Host "Folders and files that are in use may be skipped."

    $confirmation = Read-Host "Type CLEAN to continue"
    if ($confirmation -cne "CLEAN") {
        Write-Host "Cleanup cancelled."
        return
    }

    try {
        $files = Get-ChildItem -LiteralPath $tempPath -File -Recurse -Force -ErrorAction SilentlyContinue |
            Where-Object { $_.LastWriteTime -lt $cutoff }

        $removed = 0
        foreach ($file in $files) {
            try {
                Remove-Item -LiteralPath $file.FullName -ErrorAction Stop
                $removed++
            }
            catch {
                Write-Verbose "Skipped '$($file.FullName)': $($_.Exception.Message)"
            }
        }

        Write-Host "Removed $removed old file(s). Some files may have been skipped because they were in use or inaccessible."
    }
    catch {
        Write-Warning "Cleanup did not complete: $($_.Exception.Message)"
    }
}

function Show-Menu {
    Clear-Host
    Write-Host "Windows IT Support Toolkit" -ForegroundColor Cyan
    Write-Host "1. Collect system information"
    Write-Host "2. Check disk space"
    Write-Host "3. List installed software"
    Write-Host "4. Test network connectivity"
    Write-Host "5. List running services"
    Write-Host "6. Create diagnostic report"
    Write-Host "7. Clean old user temporary files"
    Write-Host "Q. Quit"
}

do {
    Show-Menu
    $choice = Read-Host "`nSelect an option"

    switch ($choice.ToUpperInvariant()) {
        "1" { Get-SystemInformation }
        "2" { Get-DiskSpace }
        "3" { Get-InstalledSoftware }
        "4" { Test-NetworkConnectivity }
        "5" { Get-RunningServices }
        "6" { New-DiagnosticReport }
        "7" { Remove-OldUserTempFiles }
        "Q" { break }
        default { Write-Host "Choose an option from the menu." -ForegroundColor Yellow }
    }

    if ($choice.ToUpperInvariant() -ne "Q") {
        [void](Read-Host "`nPress Enter to return to the menu")
    }
} while ($true)
