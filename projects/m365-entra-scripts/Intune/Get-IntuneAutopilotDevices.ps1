<#
.SYNOPSIS
    Lists Intune Autopilot registered devices and their enrollment status.

.DESCRIPTION
    Retrieves Windows Autopilot devices with serial number, group tag,
    enrollment state, and last contact.

.PARAMETER OutputPath
    Directory for the CSV report.

.EXAMPLE
    .\Get-IntuneAutopilotDevices.ps1 -OutputPath .\reports

.NOTES
    Required Graph permissions:
      DeviceManagementServiceConfig.Read.All
    Connect-MgGraph -Scopes "DeviceManagementServiceConfig.Read.All"
#>

[CmdletBinding()]
param(
    [string]$OutputPath = "."
)

$ErrorActionPreference = 'Stop'

if (-not (Get-MgContext)) {
    Write-Error "Not connected to Microsoft Graph. Run: Connect-MgGraph -Scopes 'DeviceManagementServiceConfig.Read.All'"
    return
}

Write-Host "Retrieving Autopilot devices..." -ForegroundColor Cyan
$devices = Get-MgDeviceManagementWindowsAutopilotDeviceIdentity -All

$results = foreach ($d in $devices) {
    [pscustomobject]@{
        SerialNumber          = $d.SerialNumber
        Model                 = $d.Model
        Manufacturer          = $d.Manufacturer
        GroupTag              = $d.GroupTag
        PurchaseOrderIdentifier = $d.PurchaseOrderIdentifier
        EnrollmentState       = $d.EnrollmentState
        LastContactedDateTime = if ($d.LastContactedDateTime) { $d.LastContactedDateTime.ToString("yyyy-MM-dd HH:mm") } else { "" }
        UserPrincipalName     = $d.UserPrincipalName
        AddressableUserName   = $d.AddressableUserName
    }
}

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$csvPath = Join-Path $OutputPath "Intune-AutopilotDevices_$timestamp.csv"
$results | Export-Csv -Path $csvPath -NoTypeInformation -Encoding UTF8

Write-Host "`nRetrieved $($results.Count) Autopilot device(s)." -ForegroundColor Green
Write-Host "Report: $csvPath"
