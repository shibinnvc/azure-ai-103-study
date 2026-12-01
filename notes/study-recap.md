# Study Recap - Weeks 1-3 (Azure fundamentals)

Short status and key points. The long explained version is `reference-guide.md` / `.pdf`; day-by-day notes are in `week1.md`, `week2.md`, `week3.md`. Goal: the AI-103 exam (Developing AI Apps and Agents on Azure); Weeks 1-3 are the fundamentals underneath it.

## Status

| Week | Topic | Status |
|---|---|---|
| 1 | Cloud concepts, regions, Policy, resource groups, locks, Bicep basics, pricing | Done |
| 2 | Compute, networking, storage, SAS + lifecycle, identity + RBAC, Key Vault + managed identity | Done (quiz retested in Week 3) |
| 3 | Monitoring, databases, networking II, security, governance II + tools, cost + SLAs | Done (Day 7 combined lab skipped) |
| 4 | AI-103 starts: Foundry, first model deployment, calling it from code | **Next** |

**Azure right now:** 0 resource groups, 0 resources in Study Subscription. Total spend so far: about **$0.24** (November). "Azure subscription 1" (unknown, empty) was cancelled.

## Week 1 - Cloud basics
- Cloud = rent computing, pay for use. Public / private / **hybrid** (on-prem + cloud connected). **CapEx** (buy upfront) vs **OpEx** (pay as you go).
- IaaS (you manage the OS) / PaaS (you bring code) / SaaS (you just use it). Shared responsibility.
- Region (Central India), **availability zones** (separate datacenters in a region), **region pairs** (Central India - South India).
- **Policy** blocks what may exist (`RequestDisallowedByPolicy`); **locks** stop delete/change even for an Owner; resource groups are folders; ARM is the API under the portal, CLI and Bicep.

## Week 2 - Core services
- **Compute:** VM (full control) / containers / App Service (steady web) / **Functions** (event-driven, pay per run).
- **Networking:** VNet, subnets, NSG rules (lowest priority number wins).
- **Storage:** blob/files/queue/table; LRS/ZRS/GRS; Hot/Cool/Cold/Archive. **Lifecycle** rules count from **last modification**.
- **SAS:** user delegation SAS (signed with an Entra key; stop it early by **revoking delegation keys** or removing the signer's role). Account-key SAS stops only by rotating the key.
- **Identity:** Entra ID (who you are), RBAC (what you may do, at a scope), assign roles to **groups** at the **smallest scope**. Control plane (Owner/Contributor/Reader) vs data plane (Storage Blob Data ..., Key Vault Secrets ...).
- **Key Vault + managed identity:** the app gets an identity automatically **plus** a role (Key Vault Secrets User) = secrets with no password. Soft delete (restore, 7-90 days) vs **purge protection** (no early purge, irreversible; off in labs).

## Week 3 - Operations and cost
| Day | Topic | Key takeaway |
|---|---|---|
| 1 | Monitoring | Metrics show **when**, logs (KQL in Log Analytics) show **why**. Activity log via a subscription diagnostic setting (delete it separately). |
| 2 | Databases | SQL/PostgreSQL = relational; Cosmos DB = NoSQL. **Provisioned RU/s bills every hour**: 400 RU/s $29/month, 10,000 RU/s $664/month. |
| 3 | Networking II | Peering: both directions, **not transitive**, **no overlapping ranges** (`VnetAddressSpacesOverlap`). Load Balancer = L4; Application Gateway = L7 + WAF. CIDR `/16` = 65,536 addresses. |
| 4 | Security | Zero Trust (verify explicitly, least privilege, assume breach). MFA confirmed: Microsoft account two-step on, security defaults enabled. |
| 5 | Governance II + tools | Management groups inherit Policy/RBAC down. RBAC = who, Policy = what, Lock = this one. **Arc** = manage outside servers; **Service Health** = Microsoft's outages; Advisor = recommendations. |
| 6 | Cost + SLAs | Reservation (fixed, cheapest) vs savings plan (flexible) vs Spot. Composite SLA = multiply (99.95% x 99.99% = 99.94%). Budget `budget-monthly-study` $20/month created. |
| 7 | Review | 12-question quiz: 5 right, 5 half right, 2 wrong. |

## DocuMind dev estimate (per month)
| Service | Role | Monthly |
|---|---|---|
| Blob Storage (LRS, 10 GB) | Keeps uploaded files | $1.25 |
| Functions (100k runs) | Processing on upload / on question | $0.00 (free grant) |
| Key Vault (10k ops) | Secrets | $0.03 |
| Azure OpenAI, GPT-4o mini (1M in / 0.2M out) | Writes answers | $0.27 (GPT-4o: $8.00) |
| **Foundry IQ = Azure AI Search, Basic** | Finds relevant chunks (vectors live here) | **$73.73** (Free tier $0) |
| **Total** | | **$75.28** (98% is Search) |

Rule: services billed **per hour while they exist** (Search Basic, Cosmos RU/s, servers, VMs) dominate; per-use services (Functions, tokens, Key Vault ops) stay small. In labs: Search Free tier, or create Basic and delete the same day.

## Points to review before Week 4
1. Lifecycle counts from the **last modification**.
2. Managed identity **plus** a role assignment (Key Vault Secrets User).
3. Soft delete restores; purge protection blocks early permanent deletion and cannot be turned off.
4. **Arc** = outside servers; **Service Health** = Microsoft's problems.
5. RBAC scope + **groups** (Contributor on the resource group, assigned to an Entra group).

## Before Week 4
- [x] MFA confirmed on
- [x] Monthly budget ($20) with 50% / 80% / forecasted 100% alerts
- [ ] Request model quota in Foundry (Week 4 Day 1)
- Open: delete or keep Entra **Test User** (`Testother`).
