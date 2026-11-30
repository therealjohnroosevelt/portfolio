# M365 / Entra / Intune PowerShell Scripts

Practical, primarily read-only reporting and inventory scripts for Microsoft Entra ID, Microsoft Intune, Microsoft 365, and Active Directory.

Designed as a clean, portfolio-ready collection of tools that solve common operational and audit tasks. Every script includes a clear header documenting purpose, required permissions, and usage.

## Philosophy
- **Non-destructive by default** — reporting and inventory first.
- **Explicit permissions** — each script lists the Microsoft Graph (or other) permissions it needs.
- **Consistent output** — CSV or structured console/Markdown reports.
- **Safe to share** — no tenant-specific hardcoding; parameters for everything that matters.
- **Production-minded** — error handling, progress indicators, and clear comments.

## Requirements
- PowerShell 7+ recommended (Windows PowerShell 5.1 supported for most scripts)
- [Microsoft Graph PowerShell SDK](https://learn.microsoft.com/en-us/powershell/microsoftgraph/installation)
  ```powershell
  Install-Module Microsoft.Graph -Scope CurrentUser
  ```
- Appropriate Entra ID / Graph permissions for the signed-in account (or app registration)

## Quick Start
```powershell
cd projects/m365-entra-scripts
Import-Module Microsoft.Graph.Authentication
Connect-MgGraph -Scopes "Application.Read.All","Directory.Read.All"

# Example
.\Entra\Get-EntraAppRegistrationsWithExpiringSecrets.ps1 -DaysUntilExpiry 30 -OutputPath .\reports
```

## Script Index

### Entra ID
| Script | Purpose |
|--------|---------|
| `Get-EntraAppRegistrationsWithExpiringSecrets.ps1` | Lists app registrations with secrets or certificates expiring soon |
| `Get-EntraConditionalAccessSummary.ps1` | Summarizes Conditional Access policies (state, users, apps, controls) |
| `Get-EntraAdminRoleHolders.ps1` | Inventory of privileged role assignments |
| `Get-EntraInactiveUsers.ps1` | Users with no recent sign-in activity |
| `Get-EntraEnterpriseAppsInventory.ps1` | Enterprise applications with key metadata |
| `Get-EntraGroupInventory.ps1` | Groups with owner and member counts |
| `Get-EntraLicensedUsers.ps1` | Users with assigned licenses and SKUs |
| `Get-EntraRecentlyCreatedUsers.ps1` | Users created within a look-back window |
| `Get-EntraGuestUsers.ps1` | Guest (B2B) users with sign-in activity |
| `Get-EntraAppRoleAssignments.ps1` | App role assignments across enterprise apps |
| `Get-EntraPasswordNeverExpires.ps1` | Users with password never expires set |
| `Get-EntraLicenseSkuSummary.ps1` | Subscribed SKUs with consumed/prepaid/remaining units |
| `Get-EntraGroupMembers.ps1` | Export members of a specified group |
| `Get-EntraRiskDetections.ps1` | Recent Identity Protection risk detections |
| `Get-EntraServicePrincipalExpiringCredentials.ps1` | Service principal secrets/certs expiring soon |
| `Get-EntraStalePrivilegedUsers.ps1` | Privileged role holders with no recent sign-in |

### Intune
| Script | Purpose |
|--------|---------|
| `Get-IntuneDeviceComplianceSummary.ps1` | Device compliance overview by platform and state |
| `Get-IntuneAutopilotDevices.ps1` | Autopilot device inventory and enrollment status |
| `Get-IntuneCompliancePolicySummary.ps1` | Compliance policies with assignment counts |
| `Get-IntuneAppInventory.ps1` | Mobile apps with assignment counts |
| `Get-IntuneStaleDevices.ps1` | Devices that have not synced recently |
| `Get-IntuneDeviceConfigurationProfiles.ps1` | Device configuration profiles with assignment counts |
| `Get-IntuneEnrollmentRestrictions.ps1` | Device enrollment restrictions and limits |
| `Get-IntuneCompliancePolicyAssignments.ps1` | Compliance policies expanded by assignment target |

### Microsoft 365
| Script | Purpose |
|--------|---------|
| `Get-M365SharedMailboxAudit.ps1` | Shared mailboxes: licenses, sign-in status, last activity |
| `Get-M365GroupsWithoutOwners.ps1` | Microsoft 365 groups that currently have no owners |
| `Get-EXOMailboxForwarding.ps1` | Mailboxes with forwarding rules enabled (Exchange Online) |
| `Get-EXOMailboxPermissions.ps1` | Non-owner mailbox permissions (Full Access, etc.) |
| `Get-M365GroupSharingSettings.ps1` | Microsoft 365 groups with visibility and membership stats |

### Active Directory
| Script | Purpose |
|--------|---------|
| `Get-ADStaleComputers.ps1` | Domain computers with no recent logon (requires RSAT) |
| `Get-ADPasswordHygiene.ps1` | Users with password never expires or old passwords |
| `Get-ADGroupInventory.ps1` | Groups with member counts and category |
| `Get-ADUserInventory.ps1` | User inventory with key attributes and password info |

## Output
Most scripts accept `-OutputPath` and write timestamped CSV files. Console summaries are also provided.

## Disclaimer
Scripts are provided as-is. Always review and test in a non-production tenant before use. Permissions should follow least privilege.

## Status
Scaffold complete with robust starter scripts. Ready for extension and real-world refinement.
