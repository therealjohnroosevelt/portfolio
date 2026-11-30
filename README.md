# John Roosevelt – Portfolio

Professional portfolio of infrastructure, automation, and AI-assisted operational tooling.

This repository is structured to support multiple independent projects over time.

## Projects

| Project | Description | Status |
|---------|-------------|--------|
| [InfraAI Assistant](./projects/infraai-assistant/) | AI-assisted infrastructure runbook and incident summarizer | Functional |
| [Public Tech Footprint](./projects/public-tech-footprint/) | Repeatable method for mapping an organization’s public technology posture from open sources | Ready |
| [M365 / Entra / Intune Scripts](./projects/m365-entra-scripts/) | Comprehensive collection of primarily read-only PowerShell reporting and inventory scripts for Entra ID, Intune, Microsoft 365, and Active Directory | In progress |

## Structure

```
portfolio/
├── README.md
├── projects/
│   ├── infraai-assistant/
│   ├── public-tech-footprint/
│   └── m365-entra-scripts/
└── .gitignore
```

Each project lives in its own folder under `projects/` so new work can be added cleanly without affecting existing pieces.
