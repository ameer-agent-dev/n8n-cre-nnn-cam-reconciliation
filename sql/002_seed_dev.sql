-- Local Development Seed Data (Midwest Retail & Light-Industrial NNN Properties)
INSERT INTO cre_cam.gl_account_mapping (gl_code, account_name, cam_bucket) VALUES
('6100', 'Property Insurance', 'non_controllable'),
('6110', 'Real Estate Taxes', 'non_controllable'),
('6200', 'Landscaping & Snow Removal', 'controllable'),
('6210', 'Parking Lot Sweeping & Lighting', 'controllable'),
('6300', 'Common Area Water & Trash', 'variable_grossup'),
('6900', 'Roof Capital Replacement (Non-CAM)', 'excluded')
ON CONFLICT (gl_code) DO NOTHING;

INSERT INTO cre_cam.properties (property_id, property_name, total_rsf, occupied_rsf, anchor_excluded_rsf, gross_up_threshold) VALUES
('PROP-OH-01', 'Polaris Retail Crossing', 142000, 122120, 42000, 0.95),
('PROP-OH-02', 'Westbelt Industrial Logistics Park', 210000, 199500, 0, 0.95)
ON CONFLICT (property_id) DO NOTHING;

INSERT INTO cre_cam.leases
(lease_id, property_id, tenant_name, tenant_email, leased_rsf, lease_start_date, lease_end_date, anniversary_month, cam_cap_type, cam_cap_pct, prior_year_cam_cents, escrow_paid_cents, cpi_series_id, cpi_floor_pct, cpi_cap_pct, human_verified, verified_by)
VALUES
('LS-101', 'PROP-OH-01', 'Buckeye Fitness & Wellness LLC', 'ap@buckeyefitness.local', 15000, '2023-01-01', '2028-12-31', 1, 'CUMULATIVE', 0.0500, 6200000, 5800000, 'CUUR0200SA0', 0.0200, 0.0500, TRUE, 'Asset Mgmt Auditor'),
('LS-102', 'PROP-OH-01', 'Scioto Dental Partners', 'billing@sciotodental.local', 4500, '2026-04-01', '2031-03-31', 4, 'NON_CUMULATIVE', 0.0400, 1850000, 1300000, 'CUUR0200SA0', 0.0250, 0.0450, TRUE, 'Asset Mgmt Auditor'),
('LS-201', 'PROP-OH-02', 'MidOhio Cold Distribution Inc.', 'ap@midohiocold.local', 65000, '2022-07-01', '2027-06-30', 7, 'NONE', 0.0000, 14200000, 14000000, 'CUUR0200SA0', 0.0200, 0.0500, TRUE, 'Asset Mgmt Auditor')
ON CONFLICT (lease_id) DO NOTHING;

INSERT INTO cre_cam.bls_cpi_cache (series_id, year, period, value) VALUES
('CUUR0200SA0', 2025, 'M12', 284.120),
('CUUR0200SA0', 2026, 'M06', 293.496)
ON CONFLICT DO NOTHING;

INSERT INTO cre_cam.gl_expenses (expense_id, property_id, fiscal_year, gl_code, cam_bucket, vendor_name, work_order_ref, amount_cents, expense_date) VALUES
('EXP-001', 'PROP-OH-01', 2026, '6100', 'non_controllable', 'Great Lakes Commercial Ins.', 'WO-901', 14800000, '2026-01-15'),
('EXP-002', 'PROP-OH-01', 2026, '6200', 'controllable', 'Midwest Snow & Turf LLC', 'WO-902', 9400000, '2026-02-10'),
('EXP-003', 'PROP-OH-01', 2026, '6300', 'variable_grossup', 'Columbus Municipal Utilities', 'WO-903', 6800000, '2026-03-05'),
('EXP-004', 'PROP-OH-01', 2026, '6900', 'excluded', 'Apex Commercial Roofing', 'WO-904', 22000000, '2026-04-20')
ON CONFLICT (expense_id) DO NOTHING;
