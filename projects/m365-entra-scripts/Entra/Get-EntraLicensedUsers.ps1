<#
.SYNOPSIS
    Reports Entra ID users with assigned licenses and service plans.

.DESCRIPTION
    Lists users who have licenses assigned, including the SKU and a summary of
    service plans. Useful for license hygiene and true-up reviews.

.PARAMETER OutputPath
    Directory for the CSV report.

.EXAMPLE
    .\Get-EntraLicensedUsers.ps1 -OutputPath .\reports

.NOTES
    Required Graph permissions:
      User.Read.All, Organization.Read.All
    Connect-MgGraph -Scopes "User.Read.All","Organization.Read.All"
#>

[CmdletBinding()]
param(
    [string]$OutputPath = "."
)

$ErrorActionPreference = 'Stop'

if (-not (Get-MgContext)) {
    Write-Error "Not connected to Microsoft Graph. Run: Connect-MgGraph -Scopes 'User.Read.All','Organization.Read.All'"
    return
}

Write-Host "Retrieving subscribed SKUs and licensed users..." -ForegroundColor Cyan
$skus = Get-MgSubscribedSku -All
$skuMap = @{}
foreach ($sku in $skus) { $skuMap[$sku.SkuId] = $sku.SkuPartNumber }

$users = Get-MgUser -All -Property Id,DisplayName,UserPrincipalName,AssignedLicenses,AccountEnabled

$results = foreach ($u in $users) {
    if ($u.AssignedLicenses.Count -gt 0) {
        $skuNames = $u.AssignedLicenses | ForEach-Object { $skuMap[$_.SkuId] }
        [pscustomobject]@{
            DisplayName       = $u.DisplayName
            UserPrincipalName = $u.UserPrincipalName
            AccountEnabled    = $u.AccountEnabled
            LicenseCount      = $u.AssignedLicenses.Count
            SKUs              = ($skuNames -join "; ")
        }
    }
}

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$csvPath = Join-Path $OutputPath "Entra-LicensedUsers_$timestamp.csv"
$results | Export-Csv -Path $csvPath -NoTypeInformation -Encoding UTF8

Write-Host "`nFound $($results.Count) licensed user(s)." -ForegroundColor Green
Write-Host "Report: $csvPath"
