/// Esquema 2 tal como lo creaba drift, sacado de `drift_schemas/`. Permite
/// restaurar un respaldo de la versión 2: se carga aquí y luego se migra.
///
/// No se edita. Una prueba lo compara con el volcado oficial.
const esquemaV2 = [
  r'''
CREATE TABLE "vehicles" ("id" TEXT PRIMARY KEY, "nickname" TEXT NOT NULL CHECK (length(trim(nickname)) > 0), "make" TEXT NOT NULL, "model" TEXT NOT NULL, "model_year" INTEGER CHECK (model_year BETWEEN 1900 AND 2100), "displacement_cc" INTEGER CHECK (displacement_cc > 0), "engine_type" TEXT, "fuel_system" TEXT CHECK (fuel_system IN ('carburetor', 'injection', 'electric', 'other')), "final_drive" TEXT CHECK (final_drive IN ('chain', 'belt', 'shaft', 'cvt', 'other')), "license_plate" TEXT, "vin" TEXT, "acquired_on" TEXT CHECK (acquired_on IS date(acquired_on)), "purchase_price_minor" INTEGER CHECK (purchase_price_minor >= 0), "currency" TEXT NOT NULL DEFAULT 'COP' CHECK (length(currency) = 3), "status" TEXT NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'archived', 'sold')), "sold_on" TEXT CHECK (sold_on IS date(sold_on)), "sold_price_minor" INTEGER CHECK (sold_price_minor >= 0), "created_at" INTEGER NOT NULL, "updated_at" INTEGER NOT NULL, "deleted_at" INTEGER, "hlc" TEXT NOT NULL, "device_id" TEXT NOT NULL) STRICT''',
  r'''
CREATE TABLE "odometer_segments" ("id" TEXT PRIMARY KEY, "vehicle_id" TEXT NOT NULL REFERENCES vehicles(id), "seq" INTEGER NOT NULL CHECK (seq >= 1), "reason" TEXT NOT NULL CHECK (reason IN ('initial', 'cluster_replaced', 'rollover', 'reset', 'correction')), "started_on" TEXT NOT NULL CHECK (started_on IS date(started_on)), "start_reading_m" INTEGER NOT NULL CHECK (start_reading_m >= 0), "end_reading_m" INTEGER, "opening_total_m" INTEGER, "gap_m" INTEGER NOT NULL DEFAULT 0 CHECK (gap_m >= 0), "gap_status" TEXT NOT NULL DEFAULT 'none' CHECK (gap_status IN ('none', 'estimated', 'unknown')), "note" TEXT, "created_at" INTEGER NOT NULL, "updated_at" INTEGER NOT NULL, "deleted_at" INTEGER, "hlc" TEXT NOT NULL, "device_id" TEXT NOT NULL, CHECK (end_reading_m IS NULL OR end_reading_m >= start_reading_m), CHECK ((seq = 1) = (opening_total_m IS NOT NULL)), CHECK (gap_status <> 'unknown' OR gap_m = 0)) STRICT''',
  r'''
CREATE TABLE "places" ("id" TEXT PRIMARY KEY, "kind" TEXT NOT NULL CHECK (kind IN ('fuel_station', 'workshop', 'store', 'other')), "name" TEXT NOT NULL, "city" TEXT, "address" TEXT, "created_at" INTEGER NOT NULL, "updated_at" INTEGER NOT NULL, "deleted_at" INTEGER, "hlc" TEXT NOT NULL, "device_id" TEXT NOT NULL) STRICT''',
  r'''
CREATE TABLE "entries" ("id" TEXT PRIMARY KEY, "vehicle_id" TEXT NOT NULL REFERENCES vehicles(id), "kind" TEXT NOT NULL CHECK (kind IN ('fuel', 'maintenance', 'additive', 'wash', 'expense', 'incident', 'reading')), "occurred_on" TEXT NOT NULL CHECK (occurred_on IS date(occurred_on)), "occurred_min" INTEGER CHECK (occurred_min BETWEEN 0 AND 1439), "day_seq" INTEGER NOT NULL DEFAULT 0, "segment_id" TEXT REFERENCES odometer_segments(id), "odometer_m" INTEGER CHECK (odometer_m >= 0), "place_id" TEXT REFERENCES places(id), "title" TEXT, "note" TEXT, "note_is_private" INTEGER NOT NULL DEFAULT 1 CHECK (note_is_private IN (0, 1)), "created_at" INTEGER NOT NULL, "updated_at" INTEGER NOT NULL, "deleted_at" INTEGER, "hlc" TEXT NOT NULL, "device_id" TEXT NOT NULL, "review_json" TEXT CHECK (json_valid(review_json)), CHECK ((odometer_m IS NULL) = (segment_id IS NULL)), CHECK (kind <> 'reading' OR odometer_m IS NOT NULL)) STRICT''',
  r'''
CREATE TABLE "attachments" ("id" TEXT PRIMARY KEY, "entry_id" TEXT NOT NULL REFERENCES entries(id), "sha256" TEXT NOT NULL CHECK (length(sha256) = 64), "mime" TEXT NOT NULL, "bytes" INTEGER NOT NULL CHECK (bytes > 0), "kind" TEXT NOT NULL CHECK (kind IN ('photo', 'receipt', 'document')), "is_sensitive" INTEGER NOT NULL DEFAULT 1 CHECK (is_sensitive IN (0, 1)), "created_at" INTEGER NOT NULL, "updated_at" INTEGER NOT NULL, "deleted_at" INTEGER, "hlc" TEXT NOT NULL, "device_id" TEXT NOT NULL) STRICT''',
  r'''
CREATE TABLE "change_log" ("seq" INTEGER PRIMARY KEY AUTOINCREMENT, "table_name" TEXT NOT NULL, "row_id" TEXT NOT NULL, "op" TEXT NOT NULL CHECK (op IN ('insert', 'update', 'delete', 'restore', 'merge')), "before_json" TEXT, "after_json" TEXT, "reason" TEXT, "hlc" TEXT NOT NULL, "device_id" TEXT NOT NULL, "synced_at" INTEGER) STRICT''',
  r'''
CREATE TABLE "sync_conflicts" ("id" TEXT PRIMARY KEY, "table_name" TEXT NOT NULL, "row_id" TEXT NOT NULL, "local_json" TEXT NOT NULL, "remote_json" TEXT NOT NULL, "status" TEXT NOT NULL DEFAULT 'open' CHECK (status IN ('open', 'kept_local', 'kept_remote', 'merged')), "created_at" INTEGER NOT NULL) STRICT''',
  r'''
CREATE TABLE "app_settings" ("key" TEXT PRIMARY KEY, "value_json" TEXT NOT NULL CHECK (json_valid(value_json))) STRICT''',
  r'''
CREATE TABLE "reference_values" ("id" TEXT PRIMARY KEY, "make" TEXT, "model" TEXT, "year_from" INTEGER, "year_to" INTEGER, "metric" TEXT NOT NULL, "low" REAL NOT NULL, "high" REAL NOT NULL, "source_ref" TEXT NOT NULL CHECK (length(trim(source_ref)) > 0), "created_at" INTEGER NOT NULL, "updated_at" INTEGER NOT NULL, "deleted_at" INTEGER, "hlc" TEXT NOT NULL, "device_id" TEXT NOT NULL, CHECK (high >= low)) STRICT''',
  r'''
CREATE TABLE "anomalies" ("id" TEXT PRIMARY KEY, "vehicle_id" TEXT NOT NULL REFERENCES vehicles(id), "rule_code" TEXT NOT NULL, "rule_version" INTEGER NOT NULL, "fingerprint" TEXT NOT NULL, "level" TEXT NOT NULL CHECK (level IN ('info', 'warning', 'priority')), "computed_json" TEXT NOT NULL CHECK (json_valid(computed_json)), "status" TEXT NOT NULL DEFAULT 'new' CHECK (status IN ('new', 'confirmed', 'dismissed', 'resolved', 'obsolete')), "dismiss_reason" TEXT, "created_at" INTEGER NOT NULL, "updated_at" INTEGER NOT NULL, "deleted_at" INTEGER, "hlc" TEXT NOT NULL, "device_id" TEXT NOT NULL) STRICT''',
  r'''
CREATE TABLE "anomaly_evidence" ("anomaly_id" TEXT NOT NULL REFERENCES anomalies(id) ON DELETE CASCADE, "entry_id" TEXT NOT NULL REFERENCES entries(id), "role" TEXT NOT NULL CHECK (role IN ('observed', 'baseline')), PRIMARY KEY (anomaly_id, entry_id)) WITHOUT ROWID, STRICT''',
  r'''
CREATE TABLE "market_comparables" ("id" TEXT PRIMARY KEY, "vehicle_id" TEXT NOT NULL REFERENCES vehicles(id), "seen_on" TEXT NOT NULL CHECK (seen_on IS date(seen_on)), "price_minor" INTEGER NOT NULL CHECK (price_minor > 0), "model_year" INTEGER, "odometer_m" INTEGER, "source_ref" TEXT NOT NULL, "created_at" INTEGER NOT NULL, "updated_at" INTEGER NOT NULL, "deleted_at" INTEGER, "hlc" TEXT NOT NULL, "device_id" TEXT NOT NULL) STRICT''',
  r'''
CREATE TABLE "procedures" ("id" TEXT PRIMARY KEY, "code" TEXT NOT NULL, "name" TEXT NOT NULL, "action" TEXT NOT NULL CHECK ("action" IN ('inspect', 'clean', 'adjust', 'lubricate', 'replace')), "applies_when" TEXT, "is_safety" INTEGER NOT NULL DEFAULT 0 CHECK (is_safety IN (0, 1)), "is_builtin" INTEGER NOT NULL DEFAULT 0 CHECK (is_builtin IN (0, 1)), "created_at" INTEGER NOT NULL, "updated_at" INTEGER NOT NULL, "deleted_at" INTEGER, "hlc" TEXT NOT NULL, "device_id" TEXT NOT NULL) STRICT''',
  r'''
CREATE TABLE "maintenance_tasks" ("id" TEXT PRIMARY KEY, "entry_id" TEXT NOT NULL REFERENCES entries(id), "procedure_id" TEXT NOT NULL REFERENCES procedures(id), "finding" TEXT, "created_at" INTEGER NOT NULL, "updated_at" INTEGER NOT NULL, "deleted_at" INTEGER, "hlc" TEXT NOT NULL, "device_id" TEXT NOT NULL) STRICT''',
  r'''
CREATE TABLE "expense_categories" ("code" TEXT PRIMARY KEY, "name" TEXT NOT NULL, "cost_group" TEXT NOT NULL CHECK (cost_group IN ('fuel', 'maintenance', 'operation', 'ownership')), "is_builtin" INTEGER NOT NULL DEFAULT 0 CHECK (is_builtin IN (0, 1))) STRICT''',
  r'''
CREATE TABLE "cost_lines" ("id" TEXT PRIMARY KEY, "entry_id" TEXT NOT NULL REFERENCES entries(id), "category_code" TEXT NOT NULL REFERENCES expense_categories(code), "description" TEXT, "amount_minor" INTEGER NOT NULL, "is_refund" INTEGER NOT NULL DEFAULT 0 CHECK (is_refund IN (0, 1)), "recurrence" TEXT NOT NULL DEFAULT 'recurring' CHECK (recurrence IN ('recurring', 'extraordinary')), "accrual_from" TEXT CHECK (accrual_from IS date(accrual_from)), "accrual_to" TEXT CHECK (accrual_to IS date(accrual_to)), "accrual_distance_m" INTEGER CHECK (accrual_distance_m > 0), "created_at" INTEGER NOT NULL, "updated_at" INTEGER NOT NULL, "deleted_at" INTEGER, "hlc" TEXT NOT NULL, "device_id" TEXT NOT NULL, CHECK ((is_refund = 0 AND amount_minor >= 0) OR (is_refund = 1 AND amount_minor < 0)), CHECK ((accrual_from IS NULL) = (accrual_to IS NULL)), CHECK (accrual_from IS NULL OR accrual_to > accrual_from), CHECK (accrual_from IS NULL OR accrual_distance_m IS NULL)) STRICT''',
  r'''
CREATE TABLE "part_usages" ("id" TEXT PRIMARY KEY, "entry_id" TEXT NOT NULL REFERENCES entries(id), "part_key" TEXT NOT NULL, "position" TEXT, "name" TEXT NOT NULL, "brand" TEXT, "reference" TEXT, "quantity" REAL NOT NULL DEFAULT 1 CHECK (quantity > 0), "unit" TEXT NOT NULL DEFAULT 'unit', "cost_line_id" TEXT REFERENCES cost_lines(id), "created_at" INTEGER NOT NULL, "updated_at" INTEGER NOT NULL, "deleted_at" INTEGER, "hlc" TEXT NOT NULL, "device_id" TEXT NOT NULL) STRICT''',
  r'''
CREATE TABLE "maintenance_plans" ("id" TEXT PRIMARY KEY, "vehicle_id" TEXT NOT NULL REFERENCES vehicles(id), "procedure_id" TEXT NOT NULL REFERENCES procedures(id), "interval_m" INTEGER CHECK (interval_m > 0), "interval_time_n" INTEGER CHECK (interval_time_n > 0), "interval_time_unit" TEXT CHECK (interval_time_unit IN ('day', 'week', 'month', 'year')), "combine" TEXT NOT NULL DEFAULT 'first' CHECK (combine IN ('first', 'last')), "lead_m" INTEGER NOT NULL DEFAULT 200000 CHECK (lead_m >= 0), "lead_days" INTEGER NOT NULL DEFAULT 15 CHECK (lead_days >= 0), "baseline_on" TEXT CHECK (baseline_on IS date(baseline_on)), "baseline_total_m" INTEGER CHECK (baseline_total_m >= 0), "source_kind" TEXT NOT NULL CHECK (source_kind IN ('manual', 'user', 'generic')), "source_ref" TEXT, "is_active" INTEGER NOT NULL DEFAULT 1 CHECK (is_active IN (0, 1)), "created_at" INTEGER NOT NULL, "updated_at" INTEGER NOT NULL, "deleted_at" INTEGER, "hlc" TEXT NOT NULL, "device_id" TEXT NOT NULL, CHECK (interval_m IS NOT NULL OR interval_time_n IS NOT NULL), CHECK ((interval_time_n IS NULL) = (interval_time_unit IS NULL)), CHECK (source_kind = 'user' OR source_ref IS NOT NULL)) STRICT''',
  r'''
CREATE TABLE "fuel_fills" ("entry_id" TEXT PRIMARY KEY REFERENCES entries(id) ON DELETE CASCADE, "fill_kind" TEXT NOT NULL CHECK (fill_kind IN ('full', 'partial')), "volume_ml" INTEGER NOT NULL CHECK (volume_ml > 0), "unit_price_minor" INTEGER CHECK (unit_price_minor > 0), "entered_unit" TEXT NOT NULL CHECK (entered_unit IN ('gal_us', 'l')), "derived_field" TEXT CHECK (derived_field IN ('volume', 'unit_price', 'total')), "missed_before" INTEGER NOT NULL DEFAULT 0 CHECK (missed_before IN (0, 1)), "level_after_pct" INTEGER CHECK (level_after_pct BETWEEN 0 AND 100), "fuel_grade" TEXT) STRICT''',
  r'''
CREATE TABLE "maintenance_details" ("entry_id" TEXT PRIMARY KEY REFERENCES entries(id) ON DELETE CASCADE, "kind" TEXT NOT NULL CHECK (kind IN ('preventive', 'corrective', 'general_check')), "mechanic" TEXT, "description" TEXT) STRICT''',
  r'''
CREATE TABLE "additive_details" ("entry_id" TEXT PRIMARY KEY REFERENCES entries(id) ON DELETE CASCADE, "product" TEXT NOT NULL, "applied_to" TEXT NOT NULL CHECK (applied_to IN ('fuel', 'oil', 'coolant', 'other')), "quantity_ml" INTEGER CHECK (quantity_ml > 0)) STRICT''',
  r'''
CREATE TABLE "wash_details" ("entry_id" TEXT PRIMARY KEY REFERENCES entries(id) ON DELETE CASCADE, "wash_type" TEXT NOT NULL) STRICT''',
  r'''
CREATE TABLE "incident_details" ("entry_id" TEXT PRIMARY KEY REFERENCES entries(id) ON DELETE CASCADE, "symptom" TEXT NOT NULL, "component_key" TEXT, "severity" TEXT NOT NULL CHECK (severity IN ('minor', 'moderate', 'stops_bike')), "resolved_by_entry_id" TEXT REFERENCES entries(id)) STRICT''',
  r'''
CREATE TABLE "vehicle_specs" ("id" TEXT PRIMARY KEY, "vehicle_id" TEXT NOT NULL REFERENCES vehicles(id), "spec_key" TEXT NOT NULL, "value_num" REAL, "value_text" TEXT, "unit" TEXT, "source_kind" TEXT NOT NULL CHECK (source_kind IN ('manual', 'plate', 'measured', 'user', 'imported')), "source_ref" TEXT, "valid_from" TEXT NOT NULL CHECK (valid_from IS date(valid_from)), "valid_to" TEXT CHECK (valid_to IS date(valid_to)), "created_at" INTEGER NOT NULL, "updated_at" INTEGER NOT NULL, "deleted_at" INTEGER, "hlc" TEXT NOT NULL, "device_id" TEXT NOT NULL, CHECK (value_num IS NOT NULL OR value_text IS NOT NULL), CHECK (valid_to IS NULL OR valid_to >= valid_from)) STRICT''',
  r'''
CREATE INDEX ix_log_pending ON change_log (seq) WHERE synced_at IS NULL''',
  r'''
CREATE INDEX ix_log_row ON change_log (table_name, row_id)''',
  r'''
CREATE UNIQUE INDEX ux_anomaly_fp ON anomalies (vehicle_id, fingerprint) WHERE deleted_at IS NULL''',
  r'''
CREATE UNIQUE INDEX ux_procedure ON procedures (code, "action") WHERE deleted_at IS NULL''',
  r'''
CREATE INDEX ix_tasks_procedure ON maintenance_tasks (procedure_id, entry_id) WHERE deleted_at IS NULL''',
  r'''
CREATE INDEX ix_parts_key ON part_usages (part_key, position) WHERE deleted_at IS NULL''',
  r'''
CREATE UNIQUE INDEX ux_plan ON maintenance_plans (vehicle_id, procedure_id) WHERE deleted_at IS NULL AND is_active = 1''',
  r'''
CREATE INDEX ix_cost_entry ON cost_lines (entry_id) WHERE deleted_at IS NULL''',
  r'''
CREATE INDEX ix_entries_timeline ON entries (vehicle_id, occurred_on, day_seq, id) WHERE deleted_at IS NULL''',
  r'''
CREATE INDEX ix_entries_kind ON entries (vehicle_id, kind, occurred_on) WHERE deleted_at IS NULL''',
  r'''
CREATE UNIQUE INDEX ux_specs_current ON vehicle_specs (vehicle_id, spec_key) WHERE valid_to IS NULL AND deleted_at IS NULL''',
  r'''
CREATE UNIQUE INDEX ux_segment_seq ON odometer_segments (vehicle_id, seq) WHERE deleted_at IS NULL''',
  r'''
CREATE UNIQUE INDEX ux_segment_open ON odometer_segments (vehicle_id) WHERE end_reading_m IS NULL AND deleted_at IS NULL''',
  r'''
CREATE VIEW v_segment_base AS SELECT id AS segment_id, vehicle_id, seq, start_reading_m, SUM(COALESCE(opening_total_m, 0) + gap_m) OVER (PARTITION BY vehicle_id ORDER BY seq) + COALESCE(SUM(end_reading_m - start_reading_m) OVER (PARTITION BY vehicle_id ORDER BY seq ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING EXCLUDE NO OTHERS), 0) AS base_total_m FROM odometer_segments WHERE deleted_at IS NULL''',
  r'''
CREATE VIEW v_timeline AS SELECT e.*, b.seq AS segment_seq, b.base_total_m + (e.odometer_m - b.start_reading_m) AS total_m FROM entries AS e LEFT JOIN v_segment_base AS b ON b.segment_id = e.segment_id WHERE e.deleted_at IS NULL''',
];
