-- Commercial Real Estate NNN CAM & CPI Reconciliation Schema (Integer-Cent Accounting)
CREATE SCHEMA IF NOT EXISTS cre_cam;

CREATE TABLE IF NOT EXISTS cre_cam.properties (
    property_id           TEXT PRIMARY KEY,
    property_name         TEXT NOT NULL,
    total_rsf             INT NOT NULL,
    occupied_rsf          INT NOT NULL,
    anchor_excluded_rsf   INT NOT NULL DEFAULT 0,
    gross_up_threshold    NUMERIC(4,2) NOT NULL DEFAULT 0.95
);

CREATE TABLE IF NOT EXISTS cre_cam.leases (
    lease_id              TEXT PRIMARY KEY,
    property_id           TEXT NOT NULL REFERENCES cre_cam.properties(property_id),
    tenant_name           TEXT NOT NULL,
    tenant_email          TEXT NOT NULL,
    leased_rsf            INT NOT NULL,
    lease_start_date      DATE NOT NULL,
    lease_end_date        DATE NOT NULL,
    anniversary_month     INT NOT NULL CHECK (anniversary_month BETWEEN 1 AND 12),
    cam_cap_type          TEXT NOT NULL CHECK (cam_cap_type IN ('NONE', 'CUMULATIVE', 'NON_CUMULATIVE')),
    cam_cap_pct           NUMERIC(5,4) NOT NULL DEFAULT 0.0500,
    prior_year_cam_cents  BIGINT NOT NULL DEFAULT 0,
    escrow_paid_cents     BIGINT NOT NULL DEFAULT 0,
    cpi_series_id         TEXT NOT NULL DEFAULT 'CUUR0200SA0',
    cpi_floor_pct         NUMERIC(5,4) NOT NULL DEFAULT 0.0200,
    cpi_cap_pct           NUMERIC(5,4) NOT NULL DEFAULT 0.0500,
    human_verified        BOOLEAN NOT NULL DEFAULT FALSE,
    verified_by           TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS cre_cam.gl_account_mapping (
    gl_code               TEXT PRIMARY KEY,
    account_name          TEXT NOT NULL,
    cam_bucket            TEXT NOT NULL CHECK (cam_bucket IN ('controllable', 'non_controllable', 'variable_grossup', 'excluded'))
);

CREATE TABLE IF NOT EXISTS cre_cam.gl_intake_batches (
    batch_id              TEXT PRIMARY KEY,
    status                TEXT NOT NULL CHECK (status IN ('IMPORTED', 'INTAKE_HALTED_UNMAPPED_GL')),
    unmapped_codes        TEXT[] NOT NULL DEFAULT '{}',
    created_at            TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS cre_cam.gl_expenses (
    expense_id            TEXT PRIMARY KEY,
    property_id           TEXT NOT NULL REFERENCES cre_cam.properties(property_id),
    fiscal_year           INT NOT NULL,
    gl_code               TEXT NOT NULL REFERENCES cre_cam.gl_account_mapping(gl_code),
    cam_bucket            TEXT NOT NULL,
    vendor_name           TEXT NOT NULL,
    work_order_ref        TEXT,
    amount_cents          BIGINT NOT NULL,
    expense_date          DATE NOT NULL
);

CREATE TABLE IF NOT EXISTS cre_cam.bls_cpi_cache (
    series_id             TEXT NOT NULL,
    year                  INT NOT NULL,
    period                TEXT NOT NULL,
    value                 NUMERIC(10,3) NOT NULL,
    fetched_at            TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    PRIMARY KEY (series_id, year, period)
);

CREATE TABLE IF NOT EXISTS cre_cam.reconciliation_lines (
    line_id               TEXT PRIMARY KEY,
    property_id           TEXT NOT NULL REFERENCES cre_cam.properties(property_id),
    lease_id              TEXT NOT NULL REFERENCES cre_cam.leases(lease_id),
    fiscal_year           INT NOT NULL,
    pro_rata_share        NUMERIC(8,6) NOT NULL,
    cam_due_cents         BIGINT NOT NULL,
    escrow_paid_cents     BIGINT NOT NULL,
    true_up_cents         BIGINT NOT NULL,
    variance_pct          NUMERIC(6,2) NOT NULL,
    cap_breach            BOOLEAN NOT NULL DEFAULT FALSE,
    anomaly_flag          BOOLEAN NOT NULL DEFAULT FALSE,
    status                TEXT NOT NULL CHECK (status IN ('AUTO_APPROVED', 'PENDING_REVIEW', 'APPROVED', 'ON_HOLD_DISPUTE', 'DELIVERED')),
    verified_calc_json    JSONB NOT NULL,
    hitl_nonce            TEXT,
    nonce_expires_at      TIMESTAMPTZ,
    nonce_used            BOOLEAN NOT NULL DEFAULT FALSE,
    pdf_sha256            TEXT,
    delivered_at          TIMESTAMPTZ,
    updated_at            TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS cre_cam.workflow_dead_letter (
    dlq_id                BIGSERIAL PRIMARY KEY,
    workflow_name         TEXT NOT NULL,
    execution_id          TEXT,
    failed_node           TEXT,
    error_message         TEXT NOT NULL,
    created_at            TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
