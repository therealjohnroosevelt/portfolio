<#
.SYNOPSIS
    Lists Entra ID application registrations with secrets or certificates expiring within a specified window.

.DESCRIPTION
    Queries Microsoft Graph for app registrations, inspects passwordCredentials and keyCredentials,
    and reports those expiring soon. Outputs a CSV and a console summary.

.PARAMETER DaysUntilExpiry
    Number of days from today to consider a credential "expiring soon". Default: 30.

.PARAMETER OutputPath
    Directory to write the CSV report. Default: current directory.

.PARAMETER IncludeExpired
    Also include credentials that have already expired.

.EXAMPLE
    .\Get-EntraAppRegistrationsWithExpiringSecrets.ps1 -DaysUntilExpiry 45 -OutputPath C:\Reports

.NOTES
    Required Graph permissions (delegated or application):
      Application.Read.All
    Connect first: Connect-MgGraph -Scopes "Application.Read.All"
#>

[CmdletBinding()]
param(
    [int]$DaysUntilExpiry = 30,
    [string]$OutputPath = ".",
    [switch]$IncludeExpired
)

$ErrorActionPreference = 'Stop'

if (-not (Get-MgContext)) {
    Write-Error "Not connected to Microsoft Graph. Run: Connect-MgGraph -Scopes 'Application.Read.All'"
    return
}

Write-Host "Querying application registrations..." -ForegroundColor Cyan
$apps = Get-MgApplication -All -Property Id,AppId,DisplayName,PasswordCredentials,KeyCredentials

$cutoff = (Get-Date).AddDays($DaysUntilExpiry)
$results = [System.Collections.Generic.List[object]]::new()

foreach ($app in $apps) {
    foreach ($cred in $app.PasswordCredentials) {
        $end = $cred.EndDateTime
        if ($null -eq $end) { continue }
        $isExpiring = $end -le $cutoff
        $isExpired = $end -lt (Get-Date)
        if ($isExpiring -or ($IncludeExpired -and $isExpired)) {
            $results.Add([pscustomobject]@{
                AppDisplayName = $app.DisplayName
                AppId          = $app.AppId
                ObjectId       = $app.Id
                CredentialType = "Secret"
                KeyId          = $cred.KeyId
                DisplayName    = $cred.DisplayName
                EndDateTime    = $end.ToString("yyyy-MM-dd")
                DaysRemaining  = [math]::Round(($end - (Get-Date)).TotalDays)
                Status         = if ($isExpired) { "Expired" } else { "Expiring" }
            })
        }
    }
    foreach ($cred in $app.KeyCredentials) {
        $end = $cred.EndDateTime
        if ($null -eq $end) { continue }
        $isExpiring = $end -le $cutoff
        $isExpired = $end -lt (Get-Date)
        if ($isExpiring -or ($IncludeExpired -and $isExpired)) {
            $results.Add([pscustomobject]@{
                AppDisplayName = $app.DisplayName
                AppId          = $app.AppId
                ObjectId       = $app.Id
                CredentialType = "Certificate"
                KeyId          = $cred.KeyId
                DisplayName    = $cred.DisplayName
                EndDateTime    = $end.ToString("yyyy-MM-dd")
                DaysRemaining  = [math]::Round(($end - (Get-Date)).TotalDays)
                Status         = if ($isExpired) { "Expired" } else { "Expiring" }
            })
        }
    }
}

if ($results.Count -eq 0) {
    Write-Host "No credentials expiring within $DaysUntilExpiry days." -ForegroundColor Green
    return
}

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$csvPath = Join-Path $OutputPath "Entra-ExpiringCredentials_$timestamp.csv"
$results | Sort-Object DaysRemaining | Export-Csv -Path $csvPath -NoTypeInformation -Encoding UTF8

Write-Host "`nFound $($results.Count) credential(s) expiring soon." -ForegroundColor Yellow
Write-Host "Report written to: $csvPath" -ForegroundColor Green
$results | Sort-Object DaysRemaining | Format-Table -AutoSize
