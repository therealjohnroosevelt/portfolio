<#
.SYNOPSIS
    Lists Intune enrollment restrictions and device limit settings.

.DESCRIPTION
    Retrieves device enrollment restrictions (platform limits, personal device blocking, etc.).

.PARAMETER OutputPath
    Directory for the CSV report.

.EXAMPLE
    .\Get-IntuneEnrollmentRestrictions.ps1 -OutputPath .\reports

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

Write-Host "Retrieving enrollment restrictions..." -ForegroundColor Cyan
$restrictions = Get-MgDeviceManagementDeviceEnrollmentConfiguration -All

$results = foreach ($r in $restrictions) {
    [pscustomobject]@{
        DisplayName = $r.DisplayName
        Id          = $r.Id
        Type        = $r.AdditionalProperties.'@odata.type' -replace '#microsoft.graph.',''
        Priority    = $r.Priority
        Created     = if ($r.CreatedDateTime) { $r.CreatedDateTime.ToString("yyyy-MM-dd") } else { "" }
    }
}

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$csvPath = Join-Path $OutputPath "Intune-EnrollmentRestrictions_$timestamp.csv"
$results | Export-Csv -Path $csvPath -NoTypeInformation -Encoding UTF8

Write-Host "`nRetrieved $($results.Count) enrollment configuration(s)." -ForegroundColor Green
Write-Host "Report: $csvPath"
