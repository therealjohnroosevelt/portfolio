<#
.SYNOPSIS
    Lists recently created or modified Entra ID users.

.DESCRIPTION
    Useful for onboarding reviews and detecting unexpected account creation.
    Filters by creation date within the last N days.

.PARAMETER Days
    Look-back window in days. Default: 14.

.PARAMETER OutputPath
    Directory for the CSV report.

.EXAMPLE
    .\Get-EntraRecentlyCreatedUsers.ps1 -Days 7 -OutputPath .\reports

.NOTES
    Required Graph permissions:
      User.Read.All
    Connect-MgGraph -Scopes "User.Read.All"
#>

[CmdletBinding()]
param(
    [int]$Days = 14,
    [string]$OutputPath = "."
)

$ErrorActionPreference = 'Stop'

if (-not (Get-MgContext)) {
    Write-Error "Not connected to Microsoft Graph. Run: Connect-MgGraph -Scopes 'User.Read.All'"
    return
}

$cutoff = (Get-Date).AddDays(-$Days)
Write-Host "Finding users created since $($cutoff.ToString('yyyy-MM-dd'))..." -ForegroundColor Cyan

$users = Get-MgUser -All -Property Id,DisplayName,UserPrincipalName,CreatedDateTime,AccountEnabled,JobTitle,Department

$results = $users | Where-Object { $_.CreatedDateTime -ge $cutoff } | Select-Object `
    DisplayName, UserPrincipalName, AccountEnabled, JobTitle, Department, `
    @{Name="Created"; Expression={ $_.CreatedDateTime.ToString("yyyy-MM-dd HH:mm") }}

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$csvPath = Join-Path $OutputPath "Entra-RecentlyCreatedUsers_${Days}d_$timestamp.csv"
$results | Export-Csv -Path $csvPath -NoTypeInformation -Encoding UTF8

Write-Host "`nFound $($results.Count) user(s) created in the last $Days days." -ForegroundColor Green
Write-Host "Report: $csvPath"
