
# ============================================================
# Windows Daily Security Audit
# Blue Team / Defensive Security
# Requires: Windows PowerShell 5.1+
# Recommended: Run as Administrator
# ============================================================

$ErrorActionPreference = "SilentlyContinue"

$Date = Get-Date -Format "yyyy-MM-dd_HH-mm-ss"
$ReportDir = "$env:USERPROFILE\Desktop\Security-Reports"

New-Item -ItemType Directory -Path $ReportDir -Force | Out-Null

$Results = @()

function Add-Result {
    param(
        [string]$Category,
        [string]$Status,
        [string]$Details
    )

    $script:Results += [PSCustomObject]@{
        Category = $Category
        Status   = $Status
        Details  = $Details
    }
}

# ------------------------------------------------------------
# 1. WINDOWS DEFENDER STATUS
# ------------------------------------------------------------

Write-Host "[+] Checking Windows Defender..." -ForegroundColor Cyan

try {
    $Defender = Get-MpComputerStatus

    Add-Result "Windows Defender" `
        $(if ($Defender.RealTimeProtectionEnabled) {"PASS"} else {"WARNING"}) `
        "Real-time Protection: $($Defender.RealTimeProtectionEnabled)"

    Add-Result "Defender Antivirus" `
        $(if ($Defender.AntivirusEnabled) {"PASS"} else {"WARNING"}) `
        "Antivirus Enabled: $($Defender.AntivirusEnabled)"

} catch {
    Add-Result "Windows Defender" "ERROR" "Unable to retrieve Defender status."
}

# ------------------------------------------------------------
# 2. WINDOWS FIREWALL PROFILES
# ------------------------------------------------------------

Write-Host "[+] Checking Firewall..." -ForegroundColor Cyan

try {
    $FirewallProfiles = Get-NetFirewallProfile

    foreach ($Profile in $FirewallProfiles) {

        Add-Result "Firewall - $($Profile.Name)" `
            $(if ($Profile.Enabled) {"PASS"} else {"WARNING"}) `
            "Firewall Enabled: $($Profile.Enabled)"
    }

} catch {
    Add-Result "Firewall" "ERROR" "Unable to retrieve firewall status."
}

# ------------------------------------------------------------
# 3. FAILED WINDOWS UPDATE INSTALLATIONS
# ------------------------------------------------------------

Write-Host "[+] Checking Windows Update failures..." -ForegroundColor Cyan

try {
    $UpdateEvents = Get-WinEvent -FilterHashtable @{
        LogName = "System"
        ProviderName = "Microsoft-Windows-WindowsUpdateClient"
        Id = 20
        StartTime = (Get-Date).AddDays(-7)
    } -MaxEvents 20

    if ($UpdateEvents) {
        foreach ($Event in $UpdateEvents) {
            Add-Result "Windows Updates" "WARNING" `
                "Failed update event: $($Event.TimeCreated) - $($Event.Message -replace '\s+', ' ')"
        }
    } else {
        Add-Result "Windows Updates" "PASS" `
            "No matching failed update events found in the last 7 days."
    }

} catch {
    Add-Result "Windows Updates" "ERROR" "Unable to query update events."
}

# ------------------------------------------------------------
# 4. STARTUP PROGRAMS
# ------------------------------------------------------------

Write-Host "[+] Checking startup programs..." -ForegroundColor Cyan

try {
    $StartupPrograms = Get-CimInstance Win32_StartupCommand

    foreach ($Program in $StartupPrograms) {

        Add-Result "Startup Program" "REVIEW" `
            "Name: $($Program.Name) | Command: $($Program.Command) | Location: $($Program.Location)"
    }

    if (-not $StartupPrograms) {
        Add-Result "Startup Programs" "PASS" "No startup programs found."
    }

} catch {
    Add-Result "Startup Programs" "ERROR" "Unable to inspect startup programs."
}

# ------------------------------------------------------------
# 5. FAILED LOGIN ATTEMPTS
# ------------------------------------------------------------

Write-Host "[+] Checking failed login attempts..." -ForegroundColor Cyan

try {
    $FailedLogins = Get-WinEvent -FilterHashtable @{
        LogName = "Security"
        Id = 4625
        StartTime = (Get-Date).AddDays(-1)
    } -MaxEvents 100

    if ($FailedLogins) {

        Add-Result "Failed Logins" "WARNING" `
            "Found $($FailedLogins.Count) failed login events in the last 24 hours."

        foreach ($Event in ($FailedLogins | Select-Object -First 10)) {
            Add-Result "Failed Login Event" "REVIEW" `
                "Time: $($Event.TimeCreated) | Event ID: 4625"
        }

    } else {
        Add-Result "Failed Logins" "PASS" `
            "No failed login events found in the last 24 hours."
    }

} catch {
    Add-Result "Failed Logins" "ERROR" "Unable to access Security event log."
}

# ------------------------------------------------------------
# 6. ANTIVIRUS SIGNATURE AGE
# ------------------------------------------------------------

Write-Host "[+] Checking antivirus signatures..." -ForegroundColor Cyan

try {
    $Signature = Get-MpComputerStatus

    $SignatureAge = (New-TimeSpan `
        -Start $Signature.AntivirusSignatureLastUpdated `
        -End (Get-Date)).TotalHours

    Add-Result "Antivirus Signatures" `
        $(if ($SignatureAge -gt 48) {"WARNING"} else {"PASS"}) `
        "Last Updated: $($Signature.AntivirusSignatureLastUpdated) | Age: $([math]::Round($SignatureAge,1)) hours"

} catch {
    Add-Result "Antivirus Signatures" "ERROR" `
        "Unable to retrieve antivirus signature information."
}

# ------------------------------------------------------------
# 7. GENERATE REPORTS
# ------------------------------------------------------------

Write-Host "[+] Generating reports..." -ForegroundColor Cyan

$TxtReport = "$ReportDir\Security-Audit_$Date.txt"
$HtmlReport = "$ReportDir\Security-Audit_$Date.html"

$Header = @"
WINDOWS DAILY SECURITY AUDIT
Computer: $env:COMPUTERNAME
User: $env:USERNAME
Date: $(Get-Date)
============================================================

"@

$TxtContent = $Header

foreach ($Result in $Results) {
    $TxtContent += @"

Category: $($Result.Category)
Status:   $($Result.Status)
Details:  $($Result.Details)
------------------------------------------------------------

"@
}

$TxtContent | Out-File -FilePath $TxtReport -Encoding UTF8

$HtmlRows = foreach ($Result in $Results) {

    $Color = switch ($Result.Status) {
        "PASS"    { "#d4edda" }
        "WARNING" { "#fff3cd" }
        "ERROR"   { "#f8d7da" }
        "REVIEW"  { "#d1ecf1" }
        default   { "#ffffff" }
    }

    $Category = [System.Net.WebUtility]::HtmlEncode($Result.Category)
    $Status = [System.Net.WebUtility]::HtmlEncode($Result.Status)
    $Details = [System.Net.WebUtility]::HtmlEncode($Result.Details)

    "<tr style='background-color:$Color'>
        <td>$Category</td>
        <td><b>$Status</b></td>
        <td>$Details</td>
    </tr>"
}

$Html = @"
<!DOCTYPE html>
<html>
<head>
<title>Windows Security Audit</title>
<style>
body { font-family: Arial; margin: 30px; background: #f4f4f4; }
h1 { color: #17365d; }
table { border-collapse: collapse; width: 100%; background: white; }
th, td { padding: 12px; border: 1px solid #ddd; text-align: left; }
th { background: #17365d; color: white; }
</style>
</head>
<body>
<h1>Windows Daily Security Audit</h1>
<p>Computer: $env:COMPUTERNAME</p>
<p>Date: $(Get-Date)</p>
<table>
<tr><th>Category</th><th>Status</th><th>Details</th></tr>
$($HtmlRows -join "`n")
</table>
</body>
</html>
"@

$Html | Out-File -FilePath $HtmlReport -Encoding UTF8

Write-Host "`n===================================="
Write-Host " SECURITY AUDIT COMPLETED"
Write-Host "===================================="
Write-Host "TXT:  $TxtReport"
Write-Host "HTML: $HtmlReport"
Write-Host "Total findings: $($Results.Count)"
Write-Host "====================================" -ForegroundColor Green

# Open HTML report
Start-Process $HtmlReport
