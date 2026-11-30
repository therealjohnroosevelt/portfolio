<#
.SYNOPSIS
    Lists mailbox permissions (Full Access, Send As, Send on Behalf) for Exchange Online.

.DESCRIPTION
    Reports non-owner mailbox permissions. Useful for access reviews.

.PARAMETER OutputPath
    Directory for the CSV report.

.EXAMPLE
    .\Get-EXOMailboxPermissions.ps1 -OutputPath .\reports

.NOTES
    Requires ExchangeOnlineManagement module and Connect-ExchangeOnline.
#>

[CmdletBinding()]
param(
    [string]$OutputPath = "."
)

$ErrorActionPreference = 'Stop'

if (-not (Get-Module -ListAvailable -Name ExchangeOnlineManagement)) {
    Write-Error "ExchangeOnlineManagement module not installed."
    return
}
if (-not (Get-ConnectionInformation)) {
    Write-Error "Not connected to Exchange Online. Run: Connect-ExchangeOnline"
    return
}

Write-Host "Retrieving mailbox permissions (this can take time)..." -ForegroundColor Cyan
$mailboxes = Get-Mailbox -ResultSize Unlimited -RecipientTypeDetails UserMailbox,SharedMailbox

$results = [System.Collections.Generic.List[object]]::new()

foreach ($mbx in $mailboxes) {
    $perms = Get-MailboxPermission -Identity $mbx.Identity -ErrorAction SilentlyContinue |
        Where-Object { $_.User -notlike "NT AUTHORITY\*" -and $_.IsInherited -eq $false }
    foreach ($p in $perms) {
        $results.Add([pscustomobject]@{
            Mailbox         = $mbx.PrimarySmtpAddress
            MailboxDisplay  = $mbx.DisplayName
            User            = $p.User
            AccessRights    = ($p.AccessRights -join ", ")
            IsInherited     = $p.IsInherited
        })
    }
}

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$csvPath = Join-Path $OutputPath "EXO-MailboxPermissions_$timestamp.csv"
$results | Export-Csv -Path $csvPath -NoTypeInformation -Encoding UTF8

Write-Host "`nFound $($results.Count) non-owner mailbox permission(s)." -ForegroundColor Green
Write-Host "Report: $csvPath"
