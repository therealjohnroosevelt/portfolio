<#
.SYNOPSIS
    Lists Entra ID guest users and their recent sign-in activity.

.DESCRIPTION
    Inventories B2B guest users with creation date, invitation status,
    and last interactive sign-in (when available).

.PARAMETER DaysInactive
    Optional filter: only return guests inactive for this many days (or never).

.PARAMETER OutputPath
    Directory for the CSV report.

.EXAMPLE
    .\Get-EntraGuestUsers.ps1 -DaysInactive 90 -OutputPath .\reports

.NOTES
    Required Graph permissions:
      User.Read.All, AuditLog.Read.All
    Connect-MgGraph -Scopes "User.Read.All","AuditLog.Read.All"
#>

[CmdletBinding()]
param(
    [int]$DaysInactive = 0,
    [string]$OutputPath = "."
)

$ErrorActionPreference = 'Stop'

if (-not (Get-MgContext)) {
    Write-Error "Not connected to Microsoft Graph. Run: Connect-MgGraph -Scopes 'User.Read.All','AuditLog.Read.All'"
    return
}

Write-Host "Retrieving guest users..." -ForegroundColor Cyan
$guests = Get-MgUser -Filter "userType eq 'Guest'" -All -Property Id,DisplayName,UserPrincipalName,CreatedDateTime,AccountEnabled,ExternalUserState,SignInActivity

$cutoff = if ($DaysInactive -gt 0) { (Get-Date).AddDays(-$DaysInactive) } else { [datetime]::MinValue }

$results = foreach ($g in $guests) {
    $last = $g.SignInActivity.LastSignInDateTime
    $include = $true
    if ($DaysInactive -gt 0) {
        $include = ($null -eq $last) -or ($last -lt $cutoff)
    }
    if ($include) {
        [pscustomobject]@{
            DisplayName         = $g.DisplayName
            UserPrincipalName   = $g.UserPrincipalName
            AccountEnabled      = $g.AccountEnabled
            ExternalUserState   = $g.ExternalUserState
            Created             = if ($g.CreatedDateTime) { $g.CreatedDateTime.ToString("yyyy-MM-dd") } else { "" }
            LastSignIn          = if ($last) { $last.ToString("yyyy-MM-dd") } else { "Never" }
            DaysSinceSignIn     = if ($last) { [math]::Round(((Get-Date) - $last).TotalDays) } else { "N/A" }
        }
    }
}

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$suffix = if ($DaysInactive -gt 0) { "_Inactive${DaysInactive}d" } else { "" }
$csvPath = Join-Path $OutputPath "Entra-GuestUsers$suffix`_$timestamp.csv"
$results | Export-Csv -Path $csvPath -NoTypeInformation -Encoding UTF8

Write-Host "`nFound $($results.Count) guest user(s)." -ForegroundColor Green
Write-Host "Report: $csvPath"
