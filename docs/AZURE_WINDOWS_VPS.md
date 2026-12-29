# Azure Windows VPS deployment profile

Status: proposed deployment profile for VORTEX; not a guarantee of zero-cost hosting or low-latency execution.

## 1. Azure Free Account economics

Microsoft currently advertises a new-customer Azure Free Account with:
- USD 200 credit for the first 30 days (subject to account offer terms).
- 12 months of capped free services, including 750 hours/month for eligible burstable VM sizes listed on the offer page.
- Always-free services with separate limits.

The currently advertised VM families include B1s, B2pts v2 (Arm), and B2ats v2 (AMD x64). Confirm the exact SKU, operating-system image, region, and remaining quota in the Azure Portal at deployment time. Free-account eligibility is restricted; do not assume an existing Microsoft/Azure customer qualifies. The offer and signup verification requirements can change by country and account.

Official references:
- https://azure.microsoft.com/en-us/pricing/purchase-options/azure-account
- https://learn.microsoft.com/en-us/azure/cost-management-billing/manage/create-free-services
- https://azure.microsoft.com/en-us/pricing/details/virtual-machines/windows/

## 2. Candidate VM

Preferred first candidate for a single MT5 demo terminal:
- Standard_B2ats_v2 (AMD x64, commonly 2 vCPU / 4 GiB RAM).
- Windows Server x64 image with Desktop Experience if the terminal requires an interactive desktop.
- 64 GiB P6 Premium SSD only if the portal explicitly marks the selected disk as covered by the current free offer.

Do not select the ARM B2pts v2 for the initial MT5 deployment. x64 Windows applications may run through compatibility emulation, but that adds uncertainty and is not the preferred baseline for a latency-sensitive trading terminal.

B2ats_v2 is a burstable VM. Its advertised vCPU count is not a promise of sustained full CPU throughput: CPU-credit/baseline behavior must be measured under the intended load. B1s is a lower-resource fallback for lightweight monitoring, not the preferred MT5 research/execution host.

## 3. Region selection is a measurement problem

UK South and East US are candidates to benchmark, not universal recommendations. The correct region is the one with the best measured network path to the actual broker trade server, with stable latency and packet loss. Broker server location may differ by account type and broker entity.

Before choosing a production region:
1. Open a demo account with the target broker.
2. Identify the exact MT5 trade server shown in the terminal.
3. Deploy temporary test instances in candidate regions only if their cost is understood.
4. Measure TCP route/latency and, more importantly, MT5 quote-to-order and order-to-confirmation latency over repeated samples.
5. Compare median, p95, p99, jitter, packet loss, and trade-server response times at relevant market hours.
6. Select based on measured execution quality, not city-name proximity alone.

Do not assume that London or New York is automatically closest to Exness, IFC Markets, or any other broker. Re-test if the broker migrates a server or changes the account group.

## 4. Cost traps and zero-cost guardrails

The VM compute allowance does not automatically make every attached resource free. Check the Azure Free Services blade and the live Cost Management meter for each resource.

Potential separate meters:
- Managed OS/data disks and provisioned disk tier/size.
- Disk transactions/operations and snapshots.
- Public IPv4 address SKU and allocation state.
- Outbound bandwidth/egress.
- Backup, monitoring, boot diagnostics, Log Analytics, Bastion, load balancers, and other optional services.

The free-services documentation recommends creating eligible resources from the Azure Free Services page so eligible options are selected. Verify every line item before creation. Do not rely on third-party tutorials for current SKU coverage or IP pricing.

A VM stopped from inside Windows may remain allocated and continue incurring compute charges. To stop compute billing, use Azure control-plane Stop and verify the state is **Stopped (deallocated)**. Storage and some attached-resource charges can continue while deallocated.

The free-account spending limit is not a universal guarantee that every configuration is free. Do not upgrade to Pay-As-You-Go merely to bypass a quota warning unless the user explicitly accepts the billing risk. Set budgets and alerts, inspect Cost Analysis, and remove unused resources.

## 5. Deployment checklist

- [ ] Confirm account eligibility and offer expiry date.
- [ ] Create from Azure Free Services page.
- [ ] Confirm exact VM SKU is shown as free for the subscription.
- [ ] Confirm region and quota availability.
- [ ] Use x64 Windows Server image; prefer Desktop Experience for MT5 GUI compatibility.
- [ ] Confirm OS disk size/tier is explicitly covered; do not infer from capacity alone.
- [ ] Avoid static Standard public IP unless required and cost-checked.
- [ ] Restrict RDP inbound access to a known source IP; do not expose RDP to the entire internet.
- [ ] Disable optional paid services not needed.
- [ ] Configure budget alerts and review actual cost after deployment.
- [ ] Record VM size, region, image, disk SKU, IP SKU, offer end date, and cost meter screenshots/exports.

## 6. Windows operating profile

Keep the OS minimal, but do not trade security for a marginal and unproven performance gain.

Recommended:
- Use Windows Server x64 with the minimum GUI components compatible with MT5.
- Configure Windows Update active hours and a planned maintenance/reboot window; do not permanently suppress security updates.
- Use High Performance power plan only if available and if benchmarking shows a benefit.
- Disable nonessential startup applications, indexing for high-churn MT5 log folders, visual effects, and unused services only after measuring.
- Keep Microsoft Defender enabled. If scanning causes measured I/O contention, consider narrowly scoped exclusions for the specific MT5 data/log directories; never disable real-time protection wholesale.
- Keep RDP disconnected when not administering the machine; do not sign out if MT5 must remain running. RDP graphics overhead is not the principal source of trading latency.
- Configure automatic MT5 restart/recovery and Windows startup behavior, with a watchdog that detects terminal disconnection and stale quotes.
- Keep system clock synchronized. Record UTC timestamps and broker-server timestamps separately.

## 7. MT5 terminal tuning

Initial low-resource profile:
- Max bars in chart: 5,000 as a starting cap; raise only when strategy requirements demand it.
- Disable news feed, sound events, and unused Market Watch symbols if they are not consumed by the strategy.
- Keep chart count low. Prefer one execution chart and a controlled multi-symbol data loop rather than rendering many charts.
- Avoid expensive work in OnTick. Cache indicator handles in OnInit; update only when new data arrives; avoid repeated array allocation and unbounded history scans.
- Write structured, bounded logs. Rotate/archive logs by size and age; never delete active files while MT5 is writing to them.
- Do not clear tick databases/caches that are needed for reproducibility.
- Use synchronous order submission initially so every retcode and fill is reconciled. Evaluate OrderSendAsync only after profiling demonstrates a real bottleneck and the state machine safely handles delayed/rejected/partial fills. Async submission does not make the network or broker execute faster.

## 8. Security and operational integrity

- Use a unique strong Windows password and MFA on the Microsoft account.
- Restrict RDP source IPs and use Network Security Groups with least privilege.
- Do not store broker passwords in source control or plain-text config.
- Do not put account credentials, API keys, or personal identity data in logs.
- Keep the machine patched and use a separate non-admin Windows account for MT5 where practical.
- Provide a manual kill switch and fail closed on terminal disconnect, stale tick, abnormal spread, clock drift, or state mismatch.

## 9. Account offer, verification, and expiry

The public Azure Free Account page currently advertises USD 200 credit for up to 30 days and specified free-service quotas for 12 months. Microsoft states that the free account is for eligible new customers and signup may use phone/payment-card verification; a temporary USD 1 authorization may appear and be reversed. Check the current offer terms for the user's country and account. Do not create duplicate accounts to attempt to obtain another offer.

The USD 200 credit is time-limited and is not a permanent VM budget. Microsoft says that if the user does not move to Pay-As-You-Go after the trial period/credit expiry, the account and services are disabled; moving to Pay-As-You-Go allows usage beyond free quotas to be billed. Therefore, do not upgrade merely to keep VORTEX running. Require explicit cost approval before any upgrade.

Credit and service exclusions/eligibility can vary by offer terms. Third-party Marketplace purchases are excluded from the trial credit. Do not assume Spot VMs or specialized licensing benefits qualify.

Azure for Students is a separate offer for eligible students and has its own eligibility checks, credit, and service terms. It is not a reason to assume the user qualifies; check the official page and institution requirements:
https://azure.microsoft.com/en-us/free/students/

## 10. Bandwidth and disk quota interpretation

Microsoft's free-services page currently lists 15 GB outbound bandwidth for 12 months and 100 GB outbound bandwidth always-free. These are separate published quotas; confirm which applies to the subscription, region, destination, and traffic type in Cost Management. The MT5 terminal's market-data traffic is likely modest relative to these figures, but Windows updates, downloads, remote desktop, and backups also consume egress.

Do not hard-code the claim that every account receives two free P6 disks or a universal 2-million-managed-disk-I/O allowance. Disk offers and transaction treatment are service-specific and can change. Select a 64-GiB P6 only when the current portal's free-service meter explicitly covers that exact disk configuration. Managed-disk billing depends on provisioned disk tier/size, snapshots, transactions, and outbound transfers. The disk being 64 GiB does not by itself prove it is free.

References:
- https://azure.microsoft.com/en-us/pricing/free-services/
- https://learn.microsoft.com/en-us/azure/virtual-machines/windows/disks-types
- https://azure.microsoft.com/en-us/pricing/purchase-options/azure-account
