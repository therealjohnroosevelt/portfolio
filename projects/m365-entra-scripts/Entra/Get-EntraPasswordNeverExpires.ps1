<#
.SYNOPSIS
    Lists users with password never expires set (or password age info).

.DESCRIPTION
    Reports users whose password is set to never expire. Useful for security hygiene.

.PARAMETER OutputPath
    Directory for the CSV report.

.EXAMPLE
    .\Get-EntraPasswordNeverExpires.ps1 -OutputPath .\reports

.NOTES
    Required Graph permissions:
      User.Read.All
    Note: PasswordPolicies is available via Graph on the user object.
    Connect-MgGraph -Scopes "User.Read.All"
#>

[CmdletBinding()]
param(
    [string]$OutputPath = "."
)

$ErrorActionPreference = 'Stop'

if (-not (Get-MgContext)) {
    Write-Error "Not connected to Microsoft Graph. Run: Connect-MgGraph -Scopes 'User.Read.All'"
    return
}

Write-Host "Checking password policies..." -ForegroundColor Cyan
$users = Get-MgUser -All -Property Id,DisplayName,UserPrincipalName,PasswordPolicies,AccountEnabled,CreatedDateTime

$results = $users | Where-Object { $_.PasswordPolicies -like "*DisablePasswordExpiration*" } | Select-Object `
    DisplayName, UserPrincipalName, AccountEnabled, PasswordPolicies, `
    @{Name="Created"; Expression={ if ($_.CreatedDateTime) { $_.CreatedDateTime.ToString("yyyy-MM-dd") } else { "" } }}

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$csvPath = Join-Path $OutputPath "Entra-PasswordNeverExpires_$timestamp.csv"
$results | Export-Csv -Path $csvPath -NoTypeInformation -Encoding UTF8

Write-Host "`nFound $($results.Count) user(s) with password never expires." -ForegroundColor Yellow
Write-Host "Report: $csvPath"
