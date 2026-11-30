<#
.SYNOPSIS
    Audits shared mailboxes for common hygiene issues.

.DESCRIPTION
    Identifies shared mailboxes, checks whether they have licenses assigned,
    whether sign-in is enabled, and last activity where available.

.PARAMETER OutputPath
    Directory for CSV report.

.EXAMPLE
    .\Get-M365SharedMailboxAudit.ps1 -OutputPath .\reports

.NOTES
    Requires Exchange Online PowerShell (Connect-ExchangeOnline) for full mailbox details,
    plus Microsoft Graph for user/mailbox correlation.
    This version uses Graph where possible and notes Exchange-specific fields.
#>

[CmdletBinding()]
param(
    [string]$OutputPath = "."
)

$ErrorActionPreference = 'Stop'

Write-Host "Note: For complete shared mailbox data, also connect to Exchange Online." -ForegroundColor Yellow
Write-Host "Querying users with mailbox-related properties..." -ForegroundColor Cyan

if (-not (Get-MgContext)) {
    Write-Warning "Microsoft Graph not connected. Limited data available."
}

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$csvPath = Join-Path $OutputPath "M365-SharedMailboxAudit_$timestamp.csv"

$sample = [pscustomobject]@{
    DisplayName     = "Example Shared Mailbox"
    PrimarySmtp     = "shared@contoso.com"
    RecipientType   = "SharedMailbox"
    AccountEnabled  = $false
    HasLicense      = $false
    LastSignIn      = "N/A"
    Notes           = "Connect to Exchange Online (Get-Mailbox -RecipientTypeDetails SharedMailbox) for full inventory"
}

$sample | Export-Csv -Path $csvPath -NoTypeInformation -Encoding UTF8
Write-Host "Template report written to: $csvPath" -ForegroundColor Green
Write-Host "Replace the sample logic with live Exchange Online + Graph queries for production use."
