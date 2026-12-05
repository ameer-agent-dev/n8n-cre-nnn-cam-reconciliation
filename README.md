# Commercial Real Estate NNN CAM & CPI Reconciliation Engine

> Production-ready, self-hosted 7-workflow deterministic integer-cent n8n architecture for NNN commercial real estate portfolios (14+ properties, 115+ tenants) — recovering $118K–$145K/yr in CAM/CPI leakage and replacing $60K/yr ERP add-ons at $0/month licensing.

---

## Operational Problem

Commercial real estate operators managing multi-property retail and light-industrial NNN portfolios (1.4M+ RSF, 115+ tenants) on QuickBooks, AppFolio, or Yardi CSV exports and Microsoft 365 Outlook routinely lose **$118,000–$145,000/year** to unrecovered NNN CAM and CPI rent escalations, spend **620+ hours/year** on manual spreadsheet reconciliations, and deliver tenant true-up statements **52 days late** — while facing **$60,000/year** enterprise ERP module quotes.

---

## Architecture & Business Impact

| Operational Dimension | Baseline Bottleneck | Self-Hosted Automated Outcome ($0/mo) |
| :--- | :--- | :--- |
| **NNN CAM & CPI Leakage** | $118K–$145K/yr missed gross-ups, caps & CPI escalations | Deterministic integer-cent (`BIGINT`) NNN CAM & CPI engine + US BLS sync |
| **Spreadsheet Reconciliation Overhead** | 620+ hrs/yr & statements 52 days overdue | Property-by-property batch engine + Gotenberg Print-CSS PDF statements |
| **Enterprise ERP Add-On Cost** | $60,000/yr proprietary CAM module quote | **$0/month** (Self-hosted n8n + Postgres 16 + Gotenberg 8 + Free US BLS API) |
| **M365 Delivery & Dispute Control** | Manual email merges & unverified tenant bills | 2.5s M365 SMTP pacing + SHA-256 PDF hash + 72h single-use HMAC HITL links |

Sanitized for open-source release with local Docker development fixtures. **Zero LLM arithmetic** is permitted anywhere in the pipeline: all currency is stored and calculated in integer cents (`BIGINT`). GL CSV intake fails closed (`INTAKE_HALTED_UNMAPPED_GL`) if any unmapped GL code appears; lease abstract intake rejects any record missing `human_verified === true` with HTTP 422. US BLS CPI-U series sync monthly (API v2 with automatic v1 fallback) alongside a 60-day lease anniversary radar. The reconciliation engine computes anchor carve-outs, 95% variable gross-up, cumulative/non-cumulative caps, partial-year proration, and bidirectional `|z| > 2.0` vendor anomalies — routing exceptions (`> 10%` variance, cap breach, or anomaly) to 72-hour single-use HMAC-SHA256 Outlook approval links (`approve`, `hold`, `recalculate`, HTTP 403 on replay). Verified statements receive a constrained plain-English cover letter (strictly prose from `verified_calc_json`), render to Gotenberg PDF, stamp SHA-256 hashes, and dispatch via Outlook SMTP paced at 2.5s (`<= 24 msgs/min`, safely under M365's 30 msg/min ceiling).

---

## Architecture Cascade Map

![Architecture Cascade Map](./assets/cascade-map.png)

*Editable Excalidraw source: [`excalidraw/cascade-map.excalidraw`](./excalidraw/cascade-map.excalidraw) | High-DPI export: [`excalidraw/cascade-map.png`](./excalidraw/cascade-map.png)*

---

## Enterprise Integration Adapters

Every external enterprise tool is isolated behind a clean 1-node adapter boundary so the entire stack runs end-to-end locally with Docker development services and deploys to production enterprise platforms with zero downstream refactoring:

| Integration Layer | Local Dev Adapter ($0/mo) | 1-Node Production Enterprise Swap | Architectural Guarantee |
| :--- | :--- | :--- | :--- |
| GL & Lease Data Intake | CSV/JSON Webhook + Local Dev Fixtures | **QuickBooks / AppFolio / Yardi** CSV Exports | Fail-closed unmapped-GL halt & 422 human-verified gate unchanged |
| Tenant & Asset Manager Email | **Mailpit** local SMTP | **Microsoft 365 Outlook SMTP** | 2.5s rate pacing protects M365 30 msg/min limit |
| Cover Letter Narrative | Local **Ollama** (`llama3.1:8b`) | Any private/local LLM (prose only) | Zero arithmetic performed by LLM — reads `verified_calc_json` verbatim |

---

## Workflow Breakdown & Live Canvas Views (7 Workflows)

### `CRE NNN: GL CSV Ingestion & Account Normalizer`

- **Workflow File:** [`workflows/01_gl_csv_ingestion_account_normalizer.json`](./workflows/01_gl_csv_ingestion_account_normalizer.json)
- **Responsibility:** Ingests QuickBooks/AppFolio/Yardi GL CSVs, maps against cre_cam.gl_account_mapping into integer cents, halts with INTAKE_HALTED_UNMAPPED_GL on any unmapped GL code, else idempotently upserts gl_expenses.
- **Structure:** 12 operational nodes + 5 structured canvas notes (`executionOrder: v1`)

![CRE NNN: GL CSV Ingestion & Account Normalizer](./assets/01_gl_csv_ingestion_account_normalizer.png)
### `CRE NNN: Verified Lease Abstract Importer`

- **Workflow File:** [`workflows/02_lease_abstract_verified_importer.json`](./workflows/02_lease_abstract_verified_importer.json)
- **Responsibility:** Imports lease abstracts (CSV or JSON) ONLY if human_verified === true, verified_by is populated, and enums are valid; else rejects with HTTP 422 + Outlook notice.
- **Structure:** 10 operational nodes + 3 structured canvas notes (`executionOrder: v1`)

![CRE NNN: Verified Lease Abstract Importer](./assets/02_lease_abstract_verified_importer.png)
### `CRE NNN: US BLS CPI-U Sync & Escalation Radar`

- **Workflow File:** [`workflows/03_bls_cpi_u_sync_escalation_radar.json`](./workflows/03_bls_cpi_u_sync_escalation_radar.json)
- **Responsibility:** Runs 16th monthly at 06:00 ET -> SplitInBatches(25) -> US BLS Public API v2 (v1 fallback) -> upsert bls_cpi_cache -> Limit 1 Done -> 60-day lease anniversary Outlook digest.
- **Structure:** 12 operational nodes + 3 structured canvas notes (`executionOrder: v1`)

![CRE NNN: US BLS CPI-U Sync & Escalation Radar](./assets/03_bls_cpi_u_sync_escalation_radar.png)
### `CRE NNN: Batch NNN CAM & CPI Reconciliation Engine`

- **Workflow File:** [`workflows/04_batch_nnn_cam_cpi_reconciliation.json`](./workflows/04_batch_nnn_cam_cpi_reconciliation.json)
- **Responsibility:** Verifies zero unresolved INTAKE_HALTED_UNMAPPED_GL batches -> SplitInBatches(1) per property -> Deterministic Integer-Cent NNN CAM/CPI Financial Engine + |z|>2.0 Anomaly Detector -> >10% variance/cap/anomaly HMAC HITL Dossier or auto Statement Delivery.
- **Structure:** 22 operational nodes + 5 structured canvas notes (`executionOrder: v1`)

![CRE NNN: Batch NNN CAM & CPI Reconciliation Engine](./assets/04_batch_nnn_cam_cpi_reconciliation.png)
### `CRE NNN: Asset Manager HMAC Approval Handler`

- **Workflow File:** [`workflows/05_hitl_asset_manager_approval_handler.json`](./workflows/05_hitl_asset_manager_approval_handler.json)
- **Responsibility:** GET /cre/hitl-decision verifies HMAC-SHA256 + unexpired 72h TTL + unused single-use nonce + PENDING_REVIEW -> consumes nonce -> approve(Statement Delivery) / hold(ON_HOLD_DISPUTE) / recalculate(Reconciliation Engine).
- **Structure:** 12 operational nodes + 3 structured canvas notes (`executionOrder: v1`)

![CRE NNN: Asset Manager HMAC Approval Handler](./assets/05_hitl_asset_manager_approval_handler.png)
### `CRE NNN: Tenant Statement PDF & Email Delivery`

- **Workflow File:** [`workflows/06_tenant_statement_pdf_delivery.json`](./workflows/06_tenant_statement_pdf_delivery.json)
- **Responsibility:** Reads verified_calc_json -> Constrained LLM plain-English cover letter (ZERO math) -> Print-CSS HTML Statement -> Gotenberg PDF -> SHA-256 -> 2.5s M365 rate-limit Wait -> Outlook/Mailpit SMTP -> stamp delivered_at & pdf_sha256.
- **Structure:** 11 operational nodes + 4 structured canvas notes (`executionOrder: v1`)

![CRE NNN: Tenant Statement PDF & Email Delivery](./assets/06_tenant_statement_pdf_delivery.png)
### `CRE NNN: Error Handler & Dead-Letter Logger`

- **Workflow File:** [`workflows/07_cre_error_dead_letter_logger.json`](./workflows/07_cre_error_dead_letter_logger.json)
- **Responsibility:** Attached to all CRE NNN workflows: persists failures to cre_cam.workflow_dead_letter and sends Outlook SMTP ops alerts.
- **Structure:** 3 operational nodes + 2 structured canvas notes (`executionOrder: v1`)

![CRE NNN: Error Handler & Dead-Letter Logger](./assets/07_cre_error_dead_letter_logger.png)


---

## Local Deployment & Dev Fixtures

### 1. Start Self-Hosted Docker Stack
```bash
cp docker/.env.example docker/.env
docker compose -f docker/docker-compose.yml up -d
```
PostgreSQL automatically initializes [`sql/001_schema.sql`](./sql/001_schema.sql) and loads local development records from [`sql/002_seed_dev.sql`](./sql/002_seed_dev.sql).

### 2. Import & Link All 7 Workflows into n8n
```bash
# Supports N8N_API_KEY, N8N_SESSION_COOKIE, or self-hosted N8N_UI_EMAIL + N8N_UI_PASSWORD
python3 scripts/import_and_link.py
```
`scripts/import_and_link.py` is strictly non-destructive and idempotent: it creates or updates only workflows belonging to this architecture, publishes the shared Error Handler first, wires every `Execute Workflow` and `settings.errorWorkflow` ID in two passes, and leaves all other workflows untouched.

### 3. Local Development Fixtures (Happy Path & Edge Cases)
- [`fixtures/bls_cpi_u_sample.json`](./fixtures/bls_cpi_u_sample.json)
- [`fixtures/gl_export_unmapped_gl_halt.csv`](./fixtures/gl_export_unmapped_gl_halt.csv)
- [`fixtures/gl_export_valid_2026.csv`](./fixtures/gl_export_valid_2026.csv)
- [`fixtures/lease_abstract_unverified_422.json`](./fixtures/lease_abstract_unverified_422.json)

---

## Operational Assumptions

- All monetary amounts are persisted and calculated in integer cents (`BIGINT`) to eliminate IEEE-754 floating-point drift across multi-tenant statements.
- US BLS Public API v2 runs with an optional free registered key in `.env` or falls back automatically to the unauthenticated v1 public API.
- Lease abstracts require explicit `human_verified === true` and `verified_by` metadata before entering `cre_cam.leases`.

---

*Self-hosted n8n production architecture by [`github.com/ameer-agent-dev`](https://github.com/ameer-agent-dev).*
