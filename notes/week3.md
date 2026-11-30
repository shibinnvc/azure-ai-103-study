# Week 3 - Monitoring, databases, networking II, security, governance, management, cost

Last fundamentals week. Format stays the same: short lesson, a check question, a practical, notes.
Cost flag in brackets. Delete every lab group afterwards (Key Vault also needs a purge).

## Daily plan
- [x] Day 1: Monitoring: Azure Monitor, Log Analytics, Application Insights, KQL. Practical: create a workspace in Bicep, query the activity log with KQL. [tiny cost; delete after]
- [x] Day 2: Databases (concepts): SQL Database, Cosmos DB, PostgreSQL/MySQL; when to use which. Practical: price each in the Pricing Calculator. [free]
- [x] Day 3: Networking II: peering, VPN/ExpressRoute, Load Balancer vs Application Gateway, DNS. Practical: peer two VNets in Bicep. [free; delete after]
- [x] Day 4: Security: Zero Trust, Defender for Cloud, Conditional Access, MFA. Practical: check MFA status, view Defender for Cloud's free secure score. [free]
- [x] Day 5: Governance II + management tools: management groups, landing zones, Purview; Cloud Shell, PowerShell, Arc, Advisor, Service Health. Practical: open Advisor and Service Health, use Cloud Shell. [free]
- [ ] Day 6: Cost deep-dive: Cost Management, reservations, savings plans, SLAs and composite SLA. Practical: cost analysis view, raise budget to about $17-20, estimate DocuMind in the calculator. [free]
- [ ] Day 7: Review: fresh quiz (including the Week 2 questions on SAS, lifecycle, Contributor, managed identity, purge protection, Blob + Key Vault + Functions), combined Bicep deployment, delete. [tiny cost]

## Before Week 4 (paid AI services start)
- [ ] Raise the monthly budget to about $17-20 (Day 6)
- [x] Confirm MFA is on for the account (Day 4): Microsoft account two-step ON, security defaults Enabled
- [ ] Request model quota in Foundry (Week 4, Day 1)

## Learned
### Day 1 - Monitoring
- **Azure Monitor** = umbrella service collecting metrics + logs. **Metrics** = numbers over time (fast, cheap, ~93 days): show THAT something happened and WHEN. **Logs** = detailed events in a **Log Analytics workspace**: show WHY. **Application Insights** = monitoring inside app code; workspace-based, so its data lives in the workspace. **KQL** = query language (table, then filters joined with `|`). **Alerts** notify on rules.
- **Typical flow:** spot the spike in a metric to find the time, then open logs for that time window to find the cause.
- **Cost:** pay per GB ingested (first 5 GB/month per billing account free); retention 30 days is the free default. Lab used a 1 GB/day workspace cap as a safety net.
- **Activity log:** subscription-level events (who did what to which resource). A **diagnostic setting** sends it to the workspace (table `AzureActivity`). Only events AFTER the setting exists are collected (no back-fill); ingestion delay a few minutes.
- **One action = several rows:** a single operation logs Start, Accept and Success rows, so `count()` over-counts. Filter `ActivityStatusValue == "Success"` (or count distinct CorrelationId) to count real operations.
- **Queries run:** list recent events (caller = my own account email), count by `OperationNameValue` (top: `DEPLOYMENTS/WRITE`), failures (none = empty result, which is a valid answer).
- **Gotchas:** `Microsoft.OperationalInsights` and `Microsoft.Insights` providers had to be registered once (free). The diagnostic setting is SUBSCRIPTION-level: deleting the resource group does not remove it; delete it first (`az monitor diagnostic-settings subscription delete --name ds-learning-activity-to-law --yes`). Deleted workspaces are soft-deleted for 14 days and keep their name; use `az monitor log-analytics workspace delete --force true` BEFORE deleting the group to avoid a lingering reserved name.
- **Lab:** `infra/lab8-monitoring.bicep` + `infra/modules/monitoring.bicep`. Deployed, queried, then removed the setting, deleted the group (0 groups/0 resources). A soft-deleted `log-learning` workspace remains until about 14 days from deletion (not billed).

### Day 2 - Databases
- **Relational** (Azure SQL Database, PostgreSQL, MySQL): tables linked by keys, SQL joins, transactions. Use for reports and billing (patients + appointments + invoices). **NoSQL** (Cosmos DB): JSON items, very fast reads, global replication. Use for chat history, agent memory, global apps.
- **RU = Request Unit**: Cosmos DB's cost of a request. About 1 RU = read one 1 KB item; a write is about 5 RU; queries cost more. **RU/s** is the "fuel tank" you reserve per second. Over the limit gives HTTP 429 (retry).
- **Cosmos bill formula:** RU/s / 100 x hours x $0.009 (Central India), plus storage. Linear in RU/s. Provisioned throughput bills every hour (730 h/month) whether used or not. Real minimum for manual throughput is 400 RU/s (the calculator accepts 200 as a what-if only).
- **Calculator results (Central India):**
  | Option | Monthly |
  |---|---|
  | SQL Database serverless, 10 GB, 1 h of use (I picked Hyperscale, 2 vCores max by mistake; General Purpose was intended) | about $3.26 (compute $0.42 + storage $2.84) |
  | Cosmos DB 400 RU/s, 10 GB | $29.42 (throughput $26.57 + storage $2.85) |
  | PostgreSQL flexible B1ms, 32 GB | about $20 |
  | Cosmos DB 10,000 RU/s | $664 (matched the 25 x 400 RU/s prediction; my earlier "$580" guess was too low) |
- **Lessons:** SQL serverless pays only for seconds running, but storage is a fixed floor (about $2.84 for 10 GB). Cosmos provisioned is the surprise-bill service: choose the minimum, or use autoscale, serverless or the free tier (1000 RU/s + 25 GB). PostgreSQL/MySQL bill hourly while the server runs.
- **AI-103 link:** chat history/agent memory in Cosmos, pgvector in PostgreSQL, Azure AI Search for RAG.
- **Quiz:** Q1 SQL (correct), Q2 Cosmos (correct), Q3 unknown (explained: provisioned RU/s billed hourly).
- No resources were created.

### Day 3 - Networking II
- **VNet peering:** links two VNets so resources talk over private IPs on Microsoft's backbone. Cheap (pay for data crossing). Works across regions and subscriptions. Needs **one link per direction** (both must exist for state Connected). **Not transitive** (A-B and B-C does not give A-C). **Address spaces must not overlap**: real error seen, `VnetAddressSpacesOverlap`.
- **CIDR:** `10.0.0.0/16` = first 16 bits fixed, range 10.0.0.0-10.0.255.255 (65,536 addresses). Bigger number after the slash = smaller range (/24 = 256). Azure reserves 5 addresses per subnet. Plan non-overlapping ranges (prod 10.0, test 10.1) BEFORE building.
- **VPN vs ExpressRoute:** VPN = encrypted tunnel over the public internet (cheaper, hours to set up). ExpressRoute = private dedicated line from a provider (steady, up to 100 Gbps, costly, weeks).
- **Load Balancer (Layer 4)** splits TCP/UDP by IP and port, any protocol. **Application Gateway (Layer 7)** reads HTTP URLs/headers, does SSL termination, cookie affinity and the WAF. Also: Front Door (global web), Traffic Manager (DNS routing).
- **DNS:** Azure DNS hosts public domains; Private DNS zones give names inside VNets.
- **SQL injection:** attacker types SQL into a form (`' OR '1'='1`) and string-built queries run it. Real fix = parameterized queries; WAF is a second layer; least-privilege DB account.
- **Real example:** prod and test in separate VNets (not peered, so test cannot reach real data). Hub-and-spoke is where peering is used (shared hub with VPN/firewall, spokes peered).
- **Quiz:** Q1 wrong (peering needs non-overlapping ranges; both VNets were 10.0.0.0/16), Q2 Application Gateway (correct).
- **Lab:** `infra/lab9-peering.bicep` + `infra/modules/peering.bicep`. Deployed, both links Connected/FullyInSync, overlap test failed as expected, group deleted. `NetworkWatcherRG` (auto-created, free) reappeared and was deleted again.

### Day 4 - Security
- **Zero Trust** = never trust, always verify: **verify explicitly** (user, device, location, risk), **least privilege**, **assume breach**. Trusting anyone "inside the office network" breaks it.
- **Defence in depth** layers: physical, identity, perimeter, network, compute, application, data. One failing layer is backed by the next.
- **MFA** = password + second proof; stops stolen-password logins. **Conditional Access** = "if X then require Y" rules (needs Entra ID P1). **Security defaults** = free, turns on MFA for everyone, no rules to write.
- **Defender for Cloud**: free **CSPM** (secure score + recommendations; plan `FoundationalCspm` shows "Standard" but is free) and paid **Defender plans** (threat protection). All paid plans on my subscription are Free/off. Secure score has no value while the subscription is empty.
- Also: **Sentinel** (SIEM on a Log Analytics workspace), **DDoS Protection**, **Azure Firewall**.
- **My account, checked:** Azure login identity issuer is `MicrosoftAccount` (a Microsoft personal account using my Gmail address, not Google federation). Entra "Authentication methods" page is empty for this account type (normal). Microsoft account **two-step verification ON** (email code + passkey). Gmail has Google 2-Step Verification ON (protects the inbox that receives the codes). Tenant **security defaults Enabled**. "Access management for Azure resources" (elevate access) left **No**. Optional: add Microsoft Authenticator as a factor that does not depend on Gmail.
- **Gotcha:** mysignins.microsoft.com fails for this account ("does not exist in tenant 'Microsoft Services'"); use account.microsoft.com/security instead.
- **Quiz:** Q1 MFA (correct), Q2 assume breach (correct; also breaks verify explicitly).
- No resources created.

### Day 5 - Governance II + management tools
- **Hierarchy:** management groups > subscriptions > resource groups > resources. Policy/RBAC assigned at a management group is **inherited** by every subscription below (one assignment instead of 12). Up to 6 levels below the root management group. Several subscriptions = separate billing, quotas, prod/dev boundary.
- **Landing zone:** pre-built, well-designed starting setup (management groups, subscriptions, hub-and-spoke network, policies, identity, logging); templates in the **Cloud Adoption Framework (CAF)**.
- **Purview:** data governance (catalogue, sensitive-data labels, lineage). Policy governs resources; Purview governs data.
- **RBAC vs Policy vs Lock:** RBAC = **who** can act; Policy = **what** may exist (effects Deny, Audit, Append/Modify, DeployIfNotExists; definition, initiative, assignment; audit first, deny later; existing resources only marked non-compliant); Lock = protect **this** resource (CanNotDelete, ReadOnly), beats even Owner until removed, inherited downward.
- **Tools:** Portal, Azure CLI, Azure PowerShell, **Cloud Shell** (browser terminal, already signed in, "No storage account required" keeps it free/ephemeral), Bicep/ARM, **Azure Arc** (manage non-Azure servers/Kubernetes, on-prem or other clouds, from Azure).
- **Advisor** = recommendations in Cost, Security, Reliability, Operational excellence, Performance. **Service Health** = Microsoft's own outages/maintenance/advisories for my services and regions. **Monitor** = my app's behaviour.
- **Terms:** on-prem = servers in the company's own building; hybrid = on-prem + cloud connected; CapEx = buy upfront (buying a car); OpEx = pay as you go (Uber). Privacy: Privacy Statement, Product Terms, DPA, **Service Trust Portal** (audit reports/certificates).
- **Quiz:** Q1 management group (correct), Q2 Azure Monitor (wrong: Service Health), Q3 management groups (wrong: Azure Arc).
- **Practical findings:**
  - Cloud Shell opened in **"Azure subscription 1"**, a second pay-as-you-go subscription (no spending limit, 0 resources) that I didn't know about. Fix in Cloud Shell: `az account set --subscription "Study Subscription"`. The $2 budget likely covers only Study Subscription. Decide: keep or cancel it.
  - Advisor showed 5 old Reliability findings on already-deleted lab resources (scans are periodic snapshots, not live). Useful ones: enable **blob soft delete** (for DocuMind), and **Key Vault API versions before 2026-02-01 are retiring**, so `modules/keyvault.bicep` was updated from `2023-07-01` to `2026-05-15` (labs 6 and 7 still compile).
  - Service Health, Central India: no issues, maintenance or advisories.
  - No resources created (both subscriptions 0 groups/0 resources).

## Questions
-
