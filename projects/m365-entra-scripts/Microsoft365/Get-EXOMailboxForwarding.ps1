<#
.SYNOPSIS
    Lists users with mailbox forwarding rules enabled (Exchange Online).

.DESCRIPTION
    Identifies mailboxes that have forwarding to an external or internal address.
    Requires Exchange Online PowerShell connection.

.PARAMETER OutputPath
    Directory for the CSV report.

.EXAMPLE
    .\Get-EXOMailboxForwarding.ps1 -OutputPath .\reports

.NOTES
    Requires: ExchangeOnlineManagement module
    Connect-ExchangeOnline before running.
#>

[CmdletBinding()]
param(
    [string]$OutputPath = "."
)

$ErrorActionPreference = 'Stop'

if (-not (Get-Module -ListAvailable -Name ExchangeOnlineManagement)) {
    Write-Error "ExchangeOnlineManagement module not installed. Install-Module ExchangeOnlineManagement"
    return
}

if (-not (Get-ConnectionInformation)) {
    Write-Error "Not connected to Exchange Online. Run: Connect-ExchangeOnline"
    return
}

Write-Host "Checking mailbox forwarding settings..." -ForegroundColor Cyan
$mailboxes = Get-Mailbox -ResultSize Unlimited -RecipientTypeDetails UserMailbox,SharedMailbox |
    Where-Object { $_.ForwardingAddress -or $_.ForwardingSmtpAddress }

$results = $mailboxes | Select-Object `
    DisplayName, PrimarySmtpAddress, RecipientTypeDetails, `
    ForwardingAddress, ForwardingSmtpAddress, DeliverToMailboxAndForward

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$csvPath = Join-Path $OutputPath "EXO-MailboxForwarding_$timestamp.csv"
$results | Export-Csv -Path $csvPath -NoTypeInformation -Encoding UTF8

Write-Host "`nFound $($results.Count) mailbox(es) with forwarding enabled." -ForegroundColor Yellow
Write-Host "Report: $csvPath"
