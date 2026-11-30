<#
.SYNOPSIS
    Summarizes subscribed SKUs and license utilization.

.DESCRIPTION
    Reports each subscribed SKU with consumed units, prepaid units, and
    remaining capacity. Useful for license true-ups and budgeting.

.PARAMETER OutputPath
    Directory for the CSV report.

.EXAMPLE
    .\Get-EntraLicenseSkuSummary.ps1 -OutputPath .\reports

.NOTES
    Required Graph permissions:
      Organization.Read.All
    Connect-MgGraph -Scopes "Organization.Read.All"
#>

[CmdletBinding()]
param(
    [string]$OutputPath = "."
)

$ErrorActionPreference = 'Stop'

if (-not (Get-MgContext)) {
    Write-Error "Not connected to Microsoft Graph. Run: Connect-MgGraph -Scopes 'Organization.Read.All'"
    return
}

Write-Host "Retrieving subscribed SKUs..." -ForegroundColor Cyan
$skus = Get-MgSubscribedSku -All

$results = foreach ($sku in $skus) {
    $prepaid = $sku.PrepaidUnits.Enabled
    $consumed = $sku.ConsumedUnits
    $remaining = $prepaid - $consumed
    [pscustomobject]@{
        SkuPartNumber = $sku.SkuPartNumber
        SkuId         = $sku.SkuId
        ConsumedUnits = $consumed
        PrepaidUnits  = $prepaid
        Remaining     = $remaining
        CapabilityStatus = $sku.CapabilityStatus
        AppliesTo     = $sku.AppliesTo
    }
}

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$csvPath = Join-Path $OutputPath "Entra-LicenseSkuSummary_$timestamp.csv"
$results | Sort-Object SkuPartNumber | Export-Csv -Path $csvPath -NoTypeInformation -Encoding UTF8

Write-Host "`nSKU summary:" -ForegroundColor Green
$results | Format-Table SkuPartNumber, ConsumedUnits, PrepaidUnits, Remaining -AutoSize
Write-Host "Report: $csvPath"
