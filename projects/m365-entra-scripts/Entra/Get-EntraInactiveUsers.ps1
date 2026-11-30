<#
.SYNOPSIS
    Finds Entra ID users with no recent interactive sign-in activity.

.DESCRIPTION
    Uses the signInActivity property (requires AuditLog.Read.All) to identify
    users who have not signed in within the specified number of days.

.PARAMETER DaysInactive
    Threshold in days. Default: 90.

.PARAMETER OutputPath
    Directory for CSV report.

.EXAMPLE
    .\Get-EntraInactiveUsers.ps1 -DaysInactive 60 -OutputPath .\reports

.NOTES
    Required Graph permissions:
      User.Read.All, AuditLog.Read.All
    Connect-MgGraph -Scopes "User.Read.All","AuditLog.Read.All"
#>

[CmdletBinding()]
param(
    [int]$DaysInactive = 90,
    [string]$OutputPath = "."
)

$ErrorActionPreference = 'Stop'

if (-not (Get-MgContext)) {
    Write-Error "Not connected to Microsoft Graph. Run: Connect-MgGraph -Scopes 'User.Read.All','AuditLog.Read.All'"
    return
}

$cutoff = (Get-Date).AddDays(-$DaysInactive)
Write-Host "Querying users (this can take a while in large tenants)..." -ForegroundColor Cyan

$users = Get-MgUser -All -Property Id,DisplayName,UserPrincipalName,AccountEnabled,SignInActivity,CreatedDateTime

$results = foreach ($u in $users) {
    $lastSignIn = $u.SignInActivity.LastSignInDateTime
    if ($null -eq $lastSignIn -or $lastSignIn -lt $cutoff) {
        [pscustomobject]@{
            DisplayName       = $u.DisplayName
            UserPrincipalName = $u.UserPrincipalName
            AccountEnabled    = $u.AccountEnabled
            LastSignIn        = if ($lastSignIn) { $lastSignIn.ToString("yyyy-MM-dd") } else { "Never" }
            DaysSinceSignIn   = if ($lastSignIn) { [math]::Round(((Get-Date) - $lastSignIn).TotalDays) } else { "N/A" }
            Created           = $u.CreatedDateTime.ToString("yyyy-MM-dd")
        }
    }
}

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$csvPath = Join-Path $OutputPath "Entra-InactiveUsers_${DaysInactive}d_$timestamp.csv"
$results | Export-Csv -Path $csvPath -NoTypeInformation -Encoding UTF8

Write-Host "`nFound $($results.Count) user(s) inactive for $DaysInactive+ days." -ForegroundColor Yellow
Write-Host "Report: $csvPath"
