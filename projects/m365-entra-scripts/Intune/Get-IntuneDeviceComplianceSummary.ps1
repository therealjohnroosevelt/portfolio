<#
.SYNOPSIS
    High-level Intune device compliance summary.

.DESCRIPTION
    Groups managed devices by operating system and compliance state.

.PARAMETER OutputPath
    Directory for CSV report.

.EXAMPLE
    .\Get-IntuneDeviceComplianceSummary.ps1 -OutputPath .\reports

.NOTES
    Required Graph permissions:
      DeviceManagementManagedDevices.Read.All
    Connect-MgGraph -Scopes "DeviceManagementManagedDevices.Read.All"
#>

[CmdletBinding()]
param(
    [string]$OutputPath = "."
)

$ErrorActionPreference = 'Stop'

if (-not (Get-MgContext)) {
    Write-Error "Not connected to Microsoft Graph. Run: Connect-MgGraph -Scopes 'DeviceManagementManagedDevices.Read.All'"
    return
}

Write-Host "Retrieving Intune managed devices..." -ForegroundColor Cyan
$devices = Get-MgDeviceManagementManagedDevice -All -Property Id,DeviceName,OperatingSystem,ComplianceState,LastSyncDateTime,UserPrincipalName

$summary = $devices | Group-Object OperatingSystem, ComplianceState | ForEach-Object {
    [pscustomobject]@{
        OperatingSystem  = $_.Group[0].OperatingSystem
        ComplianceState  = $_.Group[0].ComplianceState
        Count            = $_.Count
    }
} | Sort-Object OperatingSystem, ComplianceState

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$csvPath = Join-Path $OutputPath "Intune-DeviceComplianceSummary_$timestamp.csv"
$summary | Export-Csv -Path $csvPath -NoTypeInformation -Encoding UTF8

Write-Host "`nDevice compliance summary:" -ForegroundColor Green
$summary | Format-Table -AutoSize
Write-Host "Full summary written to: $csvPath"
