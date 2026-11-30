<#
.SYNOPSIS
    Inventories Active Directory users with password never expires or stale passwords.

.DESCRIPTION
    Reports AD users whose password is set to never expire, or whose password
    last set date is older than a threshold.

.PARAMETER DaysSincePasswordSet
    Optional: also include users whose password was last set more than this many days ago.

.PARAMETER OutputPath
    Directory for the CSV report.

.EXAMPLE
    .\Get-ADPasswordHygiene.ps1 -DaysSincePasswordSet 365 -OutputPath .\reports

.NOTES
    Requires ActiveDirectory module (RSAT).
#>

[CmdletBinding()]
param(
    [int]$DaysSincePasswordSet = 0,
    [string]$OutputPath = "."
)

if (-not (Get-Module -ListAvailable -Name ActiveDirectory)) {
    Write-Error "ActiveDirectory module not available."
    return
}
Import-Module ActiveDirectory

$cutoff = if ($DaysSincePasswordSet -gt 0) { (Get-Date).AddDays(-$DaysSincePasswordSet) } else { $null }

Write-Host "Querying AD users for password hygiene..." -ForegroundColor Cyan
$users = Get-ADUser -Filter * -Properties PasswordNeverExpires,PasswordLastSet,Enabled,LastLogonDate

$results = foreach ($u in $users) {
    $never = $u.PasswordNeverExpires
    $old = $false
    if ($cutoff -and $u.PasswordLastSet -and $u.PasswordLastSet -lt $cutoff) { $old = $true }
    if ($never -or $old) {
        [pscustomobject]@{
            SamAccountName    = $u.SamAccountName
            Name              = $u.Name
            Enabled           = $u.Enabled
            PasswordNeverExpires = $never
            PasswordLastSet   = if ($u.PasswordLastSet) { $u.PasswordLastSet.ToString("yyyy-MM-dd") } else { "Never" }
            LastLogonDate     = if ($u.LastLogonDate) { $u.LastLogonDate.ToString("yyyy-MM-dd") } else { "" }
        }
    }
}

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$csvPath = Join-Path $OutputPath "AD-PasswordHygiene_$timestamp.csv"
$results | Export-Csv -Path $csvPath -NoTypeInformation -Encoding UTF8

Write-Host "`nFound $($results.Count) user(s) matching password hygiene criteria." -ForegroundColor Yellow
Write-Host "Report: $csvPath"
