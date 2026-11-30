<#
.SYNOPSIS
    Reports Intune devices that have not synced recently.

.DESCRIPTION
    Lists managed devices whose last sync is older than the specified threshold.
    Useful for identifying offline or stale devices.

.PARAMETER DaysSinceSync
    Devices not synced in this many days. Default: 14.

.PARAMETER OutputPath
    Directory for the CSV report.

.EXAMPLE
    .\Get-IntuneStaleDevices.ps1 -DaysSinceSync 30 -OutputPath .\reports

.NOTES
    Required Graph permissions:
      DeviceManagementManagedDevices.Read.All
    Connect-MgGraph -Scopes "DeviceManagementManagedDevices.Read.All"
#>

[CmdletBinding()]
param(
    [int]$DaysSinceSync = 14,
    [string]$OutputPath = "."
)

$ErrorActionPreference = 'Stop'

if (-not (Get-MgContext)) {
    Write-Error "Not connected to Microsoft Graph. Run: Connect-MgGraph -Scopes 'DeviceManagementManagedDevices.Read.All'"
    return
}

$cutoff = (Get-Date).AddDays(-$DaysSinceSync)
Write-Host "Finding devices not synced since $($cutoff.ToString('yyyy-MM-dd'))..." -ForegroundColor Cyan

$devices = Get-MgDeviceManagementManagedDevice -All -Property Id,DeviceName,OperatingSystem,LastSyncDateTime,ComplianceState,UserPrincipalName,ManagementAgent

$results = $devices | Where-Object { $_.LastSyncDateTime -lt $cutoff -or $null -eq $_.LastSyncDateTime } | Select-Object `
    DeviceName, OperatingSystem, ComplianceState, UserPrincipalName, ManagementAgent, `
    @{Name="LastSync"; Expression={ if ($_.LastSyncDateTime) { $_.LastSyncDateTime.ToString("yyyy-MM-dd HH:mm") } else { "Never" } }}, `
    @{Name="DaysSinceSync"; Expression={ if ($_.LastSyncDateTime) { [math]::Round(((Get-Date) - $_.LastSyncDateTime).TotalDays) } else { "N/A" } }}

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$csvPath = Join-Path $OutputPath "Intune-StaleDevices_${DaysSinceSync}d_$timestamp.csv"
$results | Export-Csv -Path $csvPath -NoTypeInformation -Encoding UTF8

Write-Host "`nFound $($results.Count) device(s) not synced in $DaysSinceSync+ days." -ForegroundColor Yellow
Write-Host "Report: $csvPath"
