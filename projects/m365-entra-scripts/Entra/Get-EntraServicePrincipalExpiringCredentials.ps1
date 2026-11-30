<#
.SYNOPSIS
    Lists Entra ID service principals with expiring credentials.

.DESCRIPTION
    Similar to the app registration script but focused on enterprise applications
    (service principals) and their passwordCredentials / keyCredentials.

.PARAMETER DaysUntilExpiry
    Days until expiry to flag. Default: 30.

.PARAMETER OutputPath
    Directory for the CSV report.

.EXAMPLE
    .\Get-EntraServicePrincipalExpiringCredentials.ps1 -DaysUntilExpiry 45 -OutputPath .\reports

.NOTES
    Required Graph permissions:
      Application.Read.All
    Connect-MgGraph -Scopes "Application.Read.All"
#>

[CmdletBinding()]
param(
    [int]$DaysUntilExpiry = 30,
    [string]$OutputPath = "."
)

$ErrorActionPreference = 'Stop'

if (-not (Get-MgContext)) {
    Write-Error "Not connected to Microsoft Graph. Run: Connect-MgGraph -Scopes 'Application.Read.All'"
    return
}

$cutoff = (Get-Date).AddDays($DaysUntilExpiry)
Write-Host "Querying service principals for expiring credentials..." -ForegroundColor Cyan
$sps = Get-MgServicePrincipal -All -Property Id,AppId,DisplayName,PasswordCredentials,KeyCredentials

$results = [System.Collections.Generic.List[object]]::new()

foreach ($sp in $sps) {
    foreach ($cred in $sp.PasswordCredentials) {
        if ($cred.EndDateTime -and $cred.EndDateTime -le $cutoff) {
            $results.Add([pscustomobject]@{
                DisplayName    = $sp.DisplayName
                AppId          = $sp.AppId
                ObjectId       = $sp.Id
                CredentialType = "Secret"
                EndDateTime    = $cred.EndDateTime.ToString("yyyy-MM-dd")
                DaysRemaining  = [math]::Round(($cred.EndDateTime - (Get-Date)).TotalDays)
            })
        }
    }
    foreach ($cred in $sp.KeyCredentials) {
        if ($cred.EndDateTime -and $cred.EndDateTime -le $cutoff) {
            $results.Add([pscustomobject]@{
                DisplayName    = $sp.DisplayName
                AppId          = $sp.AppId
                ObjectId       = $sp.Id
                CredentialType = "Certificate"
                EndDateTime    = $cred.EndDateTime.ToString("yyyy-MM-dd")
                DaysRemaining  = [math]::Round(($cred.EndDateTime - (Get-Date)).TotalDays)
            })
        }
    }
}

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$csvPath = Join-Path $OutputPath "Entra-SPExpiringCredentials_$timestamp.csv"
$results | Sort-Object DaysRemaining | Export-Csv -Path $csvPath -NoTypeInformation -Encoding UTF8

Write-Host "`nFound $($results.Count) expiring service principal credential(s)." -ForegroundColor Yellow
Write-Host "Report: $csvPath"
