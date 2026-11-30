<#
.SYNOPSIS
    Reports users with risky sign-ins or risk detections (Identity Protection).

.DESCRIPTION
    Lists recent risk detections. Requires Identity Protection / P2 licensing
    and appropriate Graph permissions.

.PARAMETER Days
    Look-back window in days. Default: 30.

.PARAMETER OutputPath
    Directory for the CSV report.

.EXAMPLE
    .\Get-EntraRiskDetections.ps1 -Days 14 -OutputPath .\reports

.NOTES
    Required Graph permissions:
      IdentityRiskEvent.Read.All
    Connect-MgGraph -Scopes "IdentityRiskEvent.Read.All"
    Note: Availability depends on Entra ID P2 / Identity Protection licensing.
#>

[CmdletBinding()]
param(
    [int]$Days = 30,
    [string]$OutputPath = "."
)

$ErrorActionPreference = 'Stop'

if (-not (Get-MgContext)) {
    Write-Error "Not connected to Microsoft Graph. Run: Connect-MgGraph -Scopes 'IdentityRiskEvent.Read.All'"
    return
}

$cutoff = (Get-Date).AddDays(-$Days).ToString("yyyy-MM-ddTHH:mm:ssZ")
Write-Host "Retrieving risk detections since $cutoff..." -ForegroundColor Cyan

try {
    $detections = Get-MgIdentityProtectionRiskDetection -Filter "detectedDateTime ge $cutoff" -All -ErrorAction Stop
} catch {
    Write-Warning "Unable to retrieve risk detections. Confirm Identity Protection licensing and permissions. Error: $_"
    return
}

$results = $detections | Select-Object `
    Id, UserDisplayName, UserPrincipalName, RiskLevel, RiskState, RiskDetail, `
    @{Name="Detected"; Expression={ $_.DetectedDateTime.ToString("yyyy-MM-dd HH:mm") }}, `
    IpAddress, Location, Activity

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$csvPath = Join-Path $OutputPath "Entra-RiskDetections_${Days}d_$timestamp.csv"
$results | Export-Csv -Path $csvPath -NoTypeInformation -Encoding UTF8

Write-Host "`nRetrieved $($results.Count) risk detection(s)." -ForegroundColor Yellow
Write-Host "Report: $csvPath"
