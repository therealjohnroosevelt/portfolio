<#
.SYNOPSIS
    Finds Active Directory computers that have not logged on recently.

.DESCRIPTION
    Queries domain computers for lastLogonTimestamp and reports those older than the threshold.
    Requires the ActiveDirectory PowerShell module (RSAT).

.PARAMETER DaysInactive
    Number of days since last logon. Default: 90.

.PARAMETER OutputPath
    Directory for CSV report.

.EXAMPLE
    .\Get-ADStaleComputers.ps1 -DaysInactive 120 -OutputPath .\reports

.NOTES
    Requires: ActiveDirectory module
    Run on a domain-joined machine or with appropriate credentials.
#>

[CmdletBinding()]
param(
    [int]$DaysInactive = 90,
    [string]$OutputPath = "."
)

if (-not (Get-Module -ListAvailable -Name ActiveDirectory)) {
    Write-Error "ActiveDirectory module not available. Install RSAT or run on a domain controller / management server."
    return
}

Import-Module ActiveDirectory

$cutoff = (Get-Date).AddDays(-$DaysInactive)
Write-Host "Querying AD computers inactive since $($cutoff.ToString('yyyy-MM-dd'))..." -ForegroundColor Cyan

$computers = Get-ADComputer -Filter * -Properties LastLogonDate,OperatingSystem,Enabled |
    Where-Object { $_.LastLogonDate -lt $cutoff -or $null -eq $_.LastLogonDate }

$results = $computers | Select-Object Name, Enabled, OperatingSystem, LastLogonDate, DistinguishedName

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$csvPath = Join-Path $OutputPath "AD-StaleComputers_${DaysInactive}d_$timestamp.csv"
$results | Export-Csv -Path $csvPath -NoTypeInformation -Encoding UTF8

Write-Host "`nFound $($results.Count) stale computer(s)." -ForegroundColor Yellow
Write-Host "Report: $csvPath"
