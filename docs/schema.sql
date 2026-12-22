-- Esquema lógico v1. Se trasladará a archivos .drift sin cambiar la semántica.
-- Convenciones:
--   id            UUIDv7 en texto, generado en el dispositivo
--   *_m           distancia en metros (entero)      *_ml  volumen en mililitros (entero)
--   *_minor       dinero en centésimas de la moneda (entero; COP se muestra sin decimales)
--   *_on          fecha civil local 'YYYY-MM-DD'     *_at  instante UTC en ms
--   deleted_at    borrado lógico (tombstone) para poder sincronizar y deshacer
--   hlc           reloj lógico híbrido: versión del registro para resolver conflictos

PRAGMA foreign_keys = ON;

-- ───────────── Moto, ficha técnica y odómetro ─────────────

CREATE TABLE vehicles (
  id TEXT PRIMARY KEY,
  nickname TEXT NOT NULL CHECK (length(trim(nickname)) > 0),
  make TEXT NOT NULL,
  model TEXT NOT NULL,
  model_year INTEGER CHECK (model_year BETWEEN 1900 AND 2100),
  displacement_cc INTEGER CHECK (displacement_cc > 0),
  engine_type TEXT,                                   -- '4T monocilíndrico', '2T'...
  fuel_system TEXT CHECK (fuel_system IN ('carburetor','injection','electric','other')),
  final_drive TEXT CHECK (final_drive IN ('chain','belt','shaft','cvt','other')),
  license_plate TEXT,                                 -- SENSIBLE
  vin TEXT,                                           -- SENSIBLE
  acquired_on TEXT CHECK (acquired_on IS date(acquired_on)),
  purchase_price_minor INTEGER CHECK (purchase_price_minor >= 0),
  currency TEXT NOT NULL DEFAULT 'COP' CHECK (length(currency) = 3),
  status TEXT NOT NULL DEFAULT 'active' CHECK (status IN ('active','archived','sold')),
  sold_on TEXT CHECK (sold_on IS date(sold_on)),
  sold_price_minor INTEGER CHECK (sold_price_minor >= 0),
  created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL, deleted_at INTEGER,
  hlc TEXT NOT NULL, device_id TEXT NOT NULL
) STRICT;

-- Cada dato técnico se versiona por separado: cambiar la llanta no crea otra "moto".
CREATE TABLE vehicle_specs (
  id TEXT PRIMARY KEY,
  vehicle_id TEXT NOT NULL REFERENCES vehicles(id),
  spec_key TEXT NOT NULL,                             -- 'fuel.tank_capacity_ml', 'tire.rear.size', 'custom.xxx'
  value_num REAL,
  value_text TEXT,
  unit TEXT,
  source_kind TEXT NOT NULL CHECK (source_kind IN ('manual','plate','measured','user','imported')),
  source_ref TEXT,                                    -- página del manual, enlace...
  valid_from TEXT NOT NULL CHECK (valid_from IS date(valid_from)),
  valid_to TEXT CHECK (valid_to IS date(valid_to)),
  created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL, deleted_at INTEGER,
  hlc TEXT NOT NULL, device_id TEXT NOT NULL,
  CHECK (value_num IS NOT NULL OR value_text IS NOT NULL),
  CHECK (valid_to IS NULL OR valid_to >= valid_from)
) STRICT;
CREATE UNIQUE INDEX ux_specs_current ON vehicle_specs(vehicle_id, spec_key)
  WHERE valid_to IS NULL AND deleted_at IS NULL;

-- Un tramo por tablero físico (o por vuelta del contador).
CREATE TABLE odometer_segments (
  id TEXT PRIMARY KEY,
  vehicle_id TEXT NOT NULL REFERENCES vehicles(id),
  seq INTEGER NOT NULL CHECK (seq >= 1),
  reason TEXT NOT NULL CHECK (reason IN ('initial','cluster_replaced','rollover','reset','correction')),
  started_on TEXT NOT NULL CHECK (started_on IS date(started_on)),
  start_reading_m INTEGER NOT NULL CHECK (start_reading_m >= 0),
  end_reading_m INTEGER,                              -- última lectura del tablero retirado
  opening_total_m INTEGER,                            -- solo seq = 1: distancia real al empezar
  gap_m INTEGER NOT NULL DEFAULT 0 CHECK (gap_m >= 0),-- distancia rodada sin tablero ANTES de este tramo
  gap_status TEXT NOT NULL DEFAULT 'none' CHECK (gap_status IN ('none','estimated','unknown')),
  note TEXT,
  created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL, deleted_at INTEGER,
  hlc TEXT NOT NULL, device_id TEXT NOT NULL,
  CHECK (end_reading_m IS NULL OR end_reading_m >= start_reading_m),
  CHECK ((seq = 1) = (opening_total_m IS NOT NULL)),
  CHECK (gap_status <> 'unknown' OR gap_m = 0)
) STRICT;
CREATE UNIQUE INDEX ux_segment_seq ON odometer_segments(vehicle_id, seq) WHERE deleted_at IS NULL;
CREATE UNIQUE INDEX ux_segment_open ON odometer_segments(vehicle_id)
  WHERE end_reading_m IS NULL AND deleted_at IS NULL;

-- ───────────── Bitácora: un registro base y sus detalles 1:1 ─────────────

CREATE TABLE places (
  id TEXT PRIMARY KEY,
  kind TEXT NOT NULL CHECK (kind IN ('fuel_station','workshop','store','other')),
  name TEXT NOT NULL,
  city TEXT,
  address TEXT,                                       -- SENSIBLE
  created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL, deleted_at INTEGER,
  hlc TEXT NOT NULL, device_id TEXT NOT NULL
) STRICT;

CREATE TABLE entries (
  id TEXT PRIMARY KEY,
  vehicle_id TEXT NOT NULL REFERENCES vehicles(id),
  kind TEXT NOT NULL CHECK (kind IN ('fuel','maintenance','additive','wash','expense','incident','reading')),
  occurred_on TEXT NOT NULL CHECK (occurred_on IS date(occurred_on)),
  occurred_min INTEGER CHECK (occurred_min BETWEEN 0 AND 1439),   -- hora opcional, minutos del día
  day_seq INTEGER NOT NULL DEFAULT 0,                 -- orden explícito dentro del mismo día
  segment_id TEXT REFERENCES odometer_segments(id),
  odometer_m INTEGER CHECK (odometer_m >= 0),         -- lectura cruda del tablero
  place_id TEXT REFERENCES places(id),
  title TEXT,
  note TEXT,
  note_is_private INTEGER NOT NULL DEFAULT 1 CHECK (note_is_private IN (0,1)),
  created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL, deleted_at INTEGER,
  hlc TEXT NOT NULL, device_id TEXT NOT NULL,
  review_json TEXT CHECK (json_valid(review_json)),   -- códigos confirmados sin corregir; NULL = nada por revisar
  CHECK ((odometer_m IS NULL) = (segment_id IS NULL)),
  CHECK (kind <> 'reading' OR odometer_m IS NOT NULL)
) STRICT;
CREATE INDEX ix_entries_timeline ON entries(vehicle_id, occurred_on, day_seq, id) WHERE deleted_at IS NULL;
CREATE INDEX ix_entries_kind ON entries(vehicle_id, kind, occurred_on) WHERE deleted_at IS NULL;

CREATE TABLE fuel_fills (
  entry_id TEXT PRIMARY KEY REFERENCES entries(id) ON DELETE CASCADE,
  fill_kind TEXT NOT NULL CHECK (fill_kind IN ('full','partial')),
  volume_ml INTEGER NOT NULL CHECK (volume_ml > 0),
  unit_price_minor INTEGER CHECK (unit_price_minor > 0),
  entered_unit TEXT NOT NULL CHECK (entered_unit IN ('gal_us','l')),
  derived_field TEXT CHECK (derived_field IN ('volume','unit_price','total')), -- cuál calculó la app
  missed_before INTEGER NOT NULL DEFAULT 0 CHECK (missed_before IN (0,1)),     -- olvidó registrar una anterior
  level_after_pct INTEGER CHECK (level_after_pct BETWEEN 0 AND 100),
  fuel_grade TEXT                                     -- 'corriente', 'extra'...
) STRICT;

CREATE TABLE maintenance_details (
  entry_id TEXT PRIMARY KEY REFERENCES entries(id) ON DELETE CASCADE,
  kind TEXT NOT NULL CHECK (kind IN ('preventive','corrective','general_check')),
  mechanic TEXT,                                      -- SENSIBLE
  description TEXT
) STRICT;

CREATE TABLE additive_details (
  entry_id TEXT PRIMARY KEY REFERENCES entries(id) ON DELETE CASCADE,
  product TEXT NOT NULL,
  applied_to TEXT NOT NULL CHECK (applied_to IN ('fuel','oil','coolant','other')),
  quantity_ml INTEGER CHECK (quantity_ml > 0)
) STRICT;

CREATE TABLE wash_details (
  entry_id TEXT PRIMARY KEY REFERENCES entries(id) ON DELETE CASCADE,
  wash_type TEXT NOT NULL
) STRICT;

CREATE TABLE incident_details (
  entry_id TEXT PRIMARY KEY REFERENCES entries(id) ON DELETE CASCADE,
  symptom TEXT NOT NULL,
  component_key TEXT,
  severity TEXT NOT NULL CHECK (severity IN ('minor','moderate','stops_bike')),
  resolved_by_entry_id TEXT REFERENCES entries(id)    -- NULL = pendiente (se declara en el informe)
) STRICT;

-- ───────────── Dinero: única fuente de verdad ─────────────

CREATE TABLE expense_categories (
  code TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  cost_group TEXT NOT NULL CHECK (cost_group IN ('fuel','maintenance','operation','ownership')),
  is_builtin INTEGER NOT NULL DEFAULT 0 CHECK (is_builtin IN (0,1))
) STRICT;

CREATE TABLE cost_lines (
  id TEXT PRIMARY KEY,
  entry_id TEXT NOT NULL REFERENCES entries(id),
  category_code TEXT NOT NULL REFERENCES expense_categories(code),
  description TEXT,
  amount_minor INTEGER NOT NULL,
  is_refund INTEGER NOT NULL DEFAULT 0 CHECK (is_refund IN (0,1)),
  recurrence TEXT NOT NULL DEFAULT 'recurring' CHECK (recurrence IN ('recurring','extraordinary')),
  accrual_from TEXT CHECK (accrual_from IS date(accrual_from)),   -- prorrateo por tiempo: [from, to)
  accrual_to TEXT CHECK (accrual_to IS date(accrual_to)),
  accrual_distance_m INTEGER CHECK (accrual_distance_m > 0),      -- prorrateo por distancia
  created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL, deleted_at INTEGER,
  hlc TEXT NOT NULL, device_id TEXT NOT NULL,
  CHECK ((is_refund = 0 AND amount_minor >= 0) OR (is_refund = 1 AND amount_minor < 0)),
  CHECK ((accrual_from IS NULL) = (accrual_to IS NULL)),
  CHECK (accrual_from IS NULL OR accrual_to > accrual_from),
  CHECK (accrual_from IS NULL OR accrual_distance_m IS NULL)
) STRICT;
CREATE INDEX ix_cost_entry ON cost_lines(entry_id) WHERE deleted_at IS NULL;

-- ───────────── Mantenimiento ─────────────

CREATE TABLE procedures (
  id TEXT PRIMARY KEY,
  code TEXT NOT NULL,                                 -- 'engine_oil', 'air_filter'...
  name TEXT NOT NULL,
  "action" TEXT NOT NULL CHECK ("action" IN ('inspect','clean','adjust','lubricate','replace')),
  applies_when TEXT,                                  -- p. ej. final_drive=chain
  is_safety INTEGER NOT NULL DEFAULT 0 CHECK (is_safety IN (0,1)), -- frenos, llantas, dirección, cadena
  is_builtin INTEGER NOT NULL DEFAULT 0 CHECK (is_builtin IN (0,1)),
  created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL, deleted_at INTEGER,
  hlc TEXT NOT NULL, device_id TEXT NOT NULL
) STRICT;
CREATE UNIQUE INDEX ux_procedure ON procedures(code, "action") WHERE deleted_at IS NULL;

CREATE TABLE maintenance_tasks (
  id TEXT PRIMARY KEY,
  entry_id TEXT NOT NULL REFERENCES entries(id),
  procedure_id TEXT NOT NULL REFERENCES procedures(id),
  finding TEXT,
  created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL, deleted_at INTEGER,
  hlc TEXT NOT NULL, device_id TEXT NOT NULL
) STRICT;
CREATE INDEX ix_tasks_procedure ON maintenance_tasks(procedure_id, entry_id) WHERE deleted_at IS NULL;

CREATE TABLE part_usages (
  id TEXT PRIMARY KEY,
  entry_id TEXT NOT NULL REFERENCES entries(id),
  part_key TEXT NOT NULL,                             -- clave normalizada para detectar reincidencia
  position TEXT,                                      -- 'front', 'rear', 'left'...
  name TEXT NOT NULL,
  brand TEXT,
  reference TEXT,
  quantity REAL NOT NULL DEFAULT 1 CHECK (quantity > 0),
  unit TEXT NOT NULL DEFAULT 'unit',                  -- 'unit', 'ml', 'g'
  cost_line_id TEXT REFERENCES cost_lines(id),        -- el dinero vive en cost_lines, no aquí
  created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL, deleted_at INTEGER,
  hlc TEXT NOT NULL, device_id TEXT NOT NULL
) STRICT;
CREATE INDEX ix_parts_key ON part_usages(part_key, position) WHERE deleted_at IS NULL;

CREATE TABLE maintenance_plans (
  id TEXT PRIMARY KEY,
  vehicle_id TEXT NOT NULL REFERENCES vehicles(id),
  procedure_id TEXT NOT NULL REFERENCES procedures(id),
  interval_m INTEGER CHECK (interval_m > 0),
  interval_time_n INTEGER CHECK (interval_time_n > 0),
  interval_time_unit TEXT CHECK (interval_time_unit IN ('day','week','month','year')),
  combine TEXT NOT NULL DEFAULT 'first' CHECK (combine IN ('first','last')),
  lead_m INTEGER NOT NULL DEFAULT 200000 CHECK (lead_m >= 0),
  lead_days INTEGER NOT NULL DEFAULT 15 CHECK (lead_days >= 0),
  baseline_on TEXT CHECK (baseline_on IS date(baseline_on)),      -- si se hizo antes de usar la app
  baseline_total_m INTEGER CHECK (baseline_total_m >= 0),
  source_kind TEXT NOT NULL CHECK (source_kind IN ('manual','user','generic')),
  source_ref TEXT,
  is_active INTEGER NOT NULL DEFAULT 1 CHECK (is_active IN (0,1)),
  created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL, deleted_at INTEGER,
  hlc TEXT NOT NULL, device_id TEXT NOT NULL,
  CHECK (interval_m IS NOT NULL OR interval_time_n IS NOT NULL),
  CHECK ((interval_time_n IS NULL) = (interval_time_unit IS NULL)),
  CHECK (source_kind = 'user' OR source_ref IS NOT NULL)
) STRICT;
CREATE UNIQUE INDEX ux_plan ON maintenance_plans(vehicle_id, procedure_id) WHERE deleted_at IS NULL AND is_active = 1;

-- ───────────── Análisis ─────────────

-- Sin fuente no hay referencia: source_ref es obligatorio.
CREATE TABLE reference_values (
  id TEXT PRIMARY KEY,
  make TEXT, model TEXT, year_from INTEGER, year_to INTEGER,
  metric TEXT NOT NULL,                               -- 'fuel.l_per_100km'
  low REAL NOT NULL, high REAL NOT NULL,
  source_ref TEXT NOT NULL CHECK (length(trim(source_ref)) > 0),
  created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL, deleted_at INTEGER,
  hlc TEXT NOT NULL, device_id TEXT NOT NULL,
  CHECK (high >= low)
) STRICT;

CREATE TABLE anomalies (
  id TEXT PRIMARY KEY,
  vehicle_id TEXT NOT NULL REFERENCES vehicles(id),
  rule_code TEXT NOT NULL,
  rule_version INTEGER NOT NULL,
  fingerprint TEXT NOT NULL,                          -- regla + registros: evita repetir la misma alerta
  level TEXT NOT NULL CHECK (level IN ('info','warning','priority')),
  computed_json TEXT NOT NULL CHECK (json_valid(computed_json)),  -- valores, umbrales y n usados
  status TEXT NOT NULL DEFAULT 'new' CHECK (status IN ('new','confirmed','dismissed','resolved','obsolete')),
  dismiss_reason TEXT,                                -- 'traffic','terrain','weather','load','wrong_record'...
  created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL, deleted_at INTEGER,
  hlc TEXT NOT NULL, device_id TEXT NOT NULL
) STRICT;
CREATE UNIQUE INDEX ux_anomaly_fp ON anomalies(vehicle_id, fingerprint) WHERE deleted_at IS NULL;

CREATE TABLE anomaly_evidence (
  anomaly_id TEXT NOT NULL REFERENCES anomalies(id) ON DELETE CASCADE,
  entry_id TEXT NOT NULL REFERENCES entries(id),
  role TEXT NOT NULL CHECK (role IN ('observed','baseline')),
  PRIMARY KEY (anomaly_id, entry_id)
) STRICT, WITHOUT ROWID;

CREATE TABLE market_comparables (
  id TEXT PRIMARY KEY,
  vehicle_id TEXT NOT NULL REFERENCES vehicles(id),
  seen_on TEXT NOT NULL CHECK (seen_on IS date(seen_on)),
  price_minor INTEGER NOT NULL CHECK (price_minor > 0),
  model_year INTEGER, odometer_m INTEGER,
  source_ref TEXT NOT NULL,
  created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL, deleted_at INTEGER,
  hlc TEXT NOT NULL, device_id TEXT NOT NULL
) STRICT;

-- ───────────── Documentos y multas de cada moto ─────────────

-- Documentos periódicos. El tipo es un código del perfil regional ('soat' y
-- 'rtm' en Colombia) o 'custom': la base no conoce ningún país.
CREATE TABLE vehicle_documents (
  id TEXT PRIMARY KEY,
  vehicle_id TEXT NOT NULL REFERENCES vehicles(id),
  doc_type TEXT NOT NULL CHECK (doc_type GLOB '[a-z]*' AND doc_type NOT GLOB '*[^a-z0-9_]*' AND length(doc_type) <= 32),
  custom_name TEXT,                                   -- solo en 'custom'
  valid_from TEXT CHECK (valid_from IS date(valid_from)),   -- desde que cubre; la expedición si no dice otra
  expires_on TEXT CHECK (expires_on IS date(expires_on)),   -- último día que cubre, incluido
  reference TEXT,                                     -- SENSIBLE: número de póliza o de certificado
  issuer TEXT,                                        -- aseguradora, CDA...
  note TEXT,                                          -- SENSIBLE
  cost_line_id TEXT REFERENCES cost_lines(id),        -- el dinero vive en cost_lines, no aquí
  created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL, deleted_at INTEGER,
  hlc TEXT NOT NULL, device_id TEXT NOT NULL,
  CHECK (valid_from IS NOT NULL OR expires_on IS NOT NULL),
  CHECK (valid_from IS NULL OR expires_on IS NULL OR expires_on >= valid_from),
  CHECK (doc_type <> 'custom' OR coalesce(length(trim(custom_name)), 0) > 0)
) STRICT;
CREATE INDEX ix_documents_vehicle ON vehicle_documents(vehicle_id, doc_type) WHERE deleted_at IS NULL;

-- Multas y comparendos, anotados por el usuario. Lo pagado vive en cost_lines
-- (categoría 'fine'); aquí queda el valor nominal y el estado.
CREATE TABLE vehicle_fines (
  id TEXT PRIMARY KEY,
  vehicle_id TEXT NOT NULL REFERENCES vehicles(id),
  issued_on TEXT NOT NULL CHECK (issued_on IS date(issued_on)),   -- fecha del comparendo
  infraction TEXT,                                    -- código o motivo
  reference TEXT,                                     -- SENSIBLE: número de comparendo u orden
  amount_minor INTEGER CHECK (amount_minor >= 0),     -- valor nominal
  status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending','paid','disputed','voided')),
  paid_on TEXT CHECK (paid_on IS date(paid_on)),
  cost_line_id TEXT REFERENCES cost_lines(id),
  note TEXT,                                          -- SENSIBLE
  created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL, deleted_at INTEGER,
  hlc TEXT NOT NULL, device_id TEXT NOT NULL,
  CHECK ((status = 'paid') = (paid_on IS NOT NULL)),
  CHECK (status = 'paid' OR cost_line_id IS NULL),
  CHECK (paid_on IS NULL OR paid_on >= issued_on)
) STRICT;
CREATE INDEX ix_fines_vehicle ON vehicle_fines(vehicle_id, status) WHERE deleted_at IS NULL;

-- ───────────── Adjuntos, auditoría y sincronización ─────────────

-- De un registro o de un documento, nunca de los dos.
CREATE TABLE attachments (
  id TEXT PRIMARY KEY,
  entry_id TEXT REFERENCES entries(id),
  sha256 TEXT NOT NULL CHECK (length(sha256) = 64),   -- el archivo se guarda con este nombre
  mime TEXT NOT NULL,
  bytes INTEGER NOT NULL CHECK (bytes > 0),
  kind TEXT NOT NULL CHECK (kind IN ('photo','receipt','document')),
  is_sensitive INTEGER NOT NULL DEFAULT 1 CHECK (is_sensitive IN (0,1)),
  created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL, deleted_at INTEGER,
  hlc TEXT NOT NULL, device_id TEXT NOT NULL,
  document_id TEXT REFERENCES vehicle_documents(id),  -- al final: la versión 3 la añadió
  CHECK ((entry_id IS NULL) <> (document_id IS NULL))
) STRICT;

-- Auditoría y cola de salida a la vez. Se escribe en la misma transacción que el cambio.
CREATE TABLE change_log (
  seq INTEGER PRIMARY KEY AUTOINCREMENT,
  table_name TEXT NOT NULL, row_id TEXT NOT NULL,
  op TEXT NOT NULL CHECK (op IN ('insert','update','delete','restore','merge')),
  before_json TEXT, after_json TEXT,
  reason TEXT,                                        -- obligatorio en correcciones retroactivas
  hlc TEXT NOT NULL, device_id TEXT NOT NULL,
  synced_at INTEGER
) STRICT;
CREATE INDEX ix_log_pending ON change_log(seq) WHERE synced_at IS NULL;
CREATE INDEX ix_log_row ON change_log(table_name, row_id);

CREATE TABLE sync_conflicts (
  id TEXT PRIMARY KEY,
  table_name TEXT NOT NULL, row_id TEXT NOT NULL,
  local_json TEXT NOT NULL, remote_json TEXT NOT NULL,
  status TEXT NOT NULL DEFAULT 'open' CHECK (status IN ('open','kept_local','kept_remote','merged')),
  created_at INTEGER NOT NULL
) STRICT;

CREATE TABLE app_settings ("key" TEXT PRIMARY KEY, value_json TEXT NOT NULL CHECK (json_valid(value_json))) STRICT;

-- ───────────── Vistas: distancia real acumulada ─────────────

CREATE VIEW v_segment_base AS
SELECT id AS segment_id, vehicle_id, seq, start_reading_m,
       SUM(COALESCE(opening_total_m, 0) + gap_m)
         OVER (PARTITION BY vehicle_id ORDER BY seq)
     + COALESCE(SUM(end_reading_m - start_reading_m)
         OVER (PARTITION BY vehicle_id ORDER BY seq ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING), 0)
       AS base_total_m
FROM odometer_segments WHERE deleted_at IS NULL;

CREATE VIEW v_timeline AS
SELECT e.*, b.seq AS segment_seq, b.base_total_m + (e.odometer_m - b.start_reading_m) AS total_m
FROM entries AS e LEFT JOIN v_segment_base AS b ON b.segment_id = e.segment_id
WHERE e.deleted_at IS NULL;

-- ───────────── Datos semilla del sistema (no son datos de uso) ─────────────

INSERT INTO expense_categories(code, name, cost_group, is_builtin) VALUES
 ('fuel','Combustible','fuel',1),
 ('lubricant','Aceite y lubricantes','maintenance',1),
 ('part','Repuestos','maintenance',1),
 ('labor','Mano de obra','maintenance',1),
 ('tire','Llantas','maintenance',1),
 ('additive','Aditivos','operation',1),
 ('wash','Lavadas','operation',1),
 ('parking','Parqueadero','operation',1),
 ('toll','Peajes','operation',1),
 ('accessory','Accesorios','ownership',1),
 ('insurance','SOAT y seguros','ownership',1),
 ('inspection','Revisión técnico-mecánica','ownership',1),
 ('tax','Impuestos','ownership',1),
 ('paperwork','Trámites y matrícula','ownership',1),
 ('fine','Multas','ownership',1),
 ('other','Otros','operation',1);

-- Procedimientos incluidos, sin intervalos: las cifras exigen citar su fuente.
INSERT INTO procedures(id, code, name, "action", applies_when, is_safety, is_builtin, created_at, updated_at, hlc, device_id) VALUES
 ('sistema.engine_oil.inspect','engine_oil','Nivel de aceite','inspect',NULL,0,1,0,0,'000000000000000-0000-sistema','sistema'),
 ('sistema.engine_oil.replace','engine_oil','Aceite de motor','replace',NULL,0,1,0,0,'000000000000000-0000-sistema','sistema'),
 ('sistema.oil_filter.replace','oil_filter','Filtro de aceite','replace',NULL,0,1,0,0,'000000000000000-0000-sistema','sistema'),
 ('sistema.air_filter.clean','air_filter','Filtro de aire','clean',NULL,0,1,0,0,'000000000000000-0000-sistema','sistema'),
 ('sistema.air_filter.replace','air_filter','Filtro de aire','replace',NULL,0,1,0,0,'000000000000000-0000-sistema','sistema'),
 ('sistema.spark_plug.inspect','spark_plug','Bujía','inspect',NULL,0,1,0,0,'000000000000000-0000-sistema','sistema'),
 ('sistema.spark_plug.replace','spark_plug','Bujía','replace',NULL,0,1,0,0,'000000000000000-0000-sistema','sistema'),
 ('sistema.valves.adjust','valves','Holgura de válvulas','adjust',NULL,0,1,0,0,'000000000000000-0000-sistema','sistema'),
 ('sistema.fuel_filter.replace','fuel_filter','Filtro de combustible','replace',NULL,0,1,0,0,'000000000000000-0000-sistema','sistema'),
 ('sistema.carburetor.clean','carburetor','Carburador','clean','fuel_system=carburetor',0,1,0,0,'000000000000000-0000-sistema','sistema'),
 ('sistema.coolant.replace','coolant','Refrigerante','replace',NULL,0,1,0,0,'000000000000000-0000-sistema','sistema'),
 ('sistema.clutch.adjust','clutch','Embrague','adjust',NULL,0,1,0,0,'000000000000000-0000-sistema','sistema'),
 ('sistema.cables.lubricate','cables','Guayas','lubricate',NULL,0,1,0,0,'000000000000000-0000-sistema','sistema'),
 ('sistema.chain.lubricate','chain','Cadena','lubricate','final_drive=chain',1,1,0,0,'000000000000000-0000-sistema','sistema'),
 ('sistema.chain.adjust','chain','Cadena','adjust','final_drive=chain',1,1,0,0,'000000000000000-0000-sistema','sistema'),
 ('sistema.chain_kit.replace','chain_kit','Kit de arrastre','replace','final_drive=chain',1,1,0,0,'000000000000000-0000-sistema','sistema'),
 ('sistema.drive_belt.inspect','drive_belt','Correa de transmisión','inspect','final_drive=cvt',0,1,0,0,'000000000000000-0000-sistema','sistema'),
 ('sistema.drive_belt.replace','drive_belt','Correa de transmisión','replace','final_drive=cvt',0,1,0,0,'000000000000000-0000-sistema','sistema'),
 ('sistema.gear_oil.replace','gear_oil','Aceite de transmisión','replace','final_drive=cvt',0,1,0,0,'000000000000000-0000-sistema','sistema'),
 ('sistema.brake_front.inspect','brake_front','Freno delantero','inspect',NULL,1,1,0,0,'000000000000000-0000-sistema','sistema'),
 ('sistema.brake_front.replace','brake_front','Pastillas o bandas delanteras','replace',NULL,1,1,0,0,'000000000000000-0000-sistema','sistema'),
 ('sistema.brake_rear.inspect','brake_rear','Freno trasero','inspect',NULL,1,1,0,0,'000000000000000-0000-sistema','sistema'),
 ('sistema.brake_rear.replace','brake_rear','Pastillas o bandas traseras','replace',NULL,1,1,0,0,'000000000000000-0000-sistema','sistema'),
 ('sistema.brake_fluid.replace','brake_fluid','Líquido de frenos','replace',NULL,1,1,0,0,'000000000000000-0000-sistema','sistema'),
 ('sistema.tires.inspect','tires','Presión y desgaste de llantas','inspect',NULL,1,1,0,0,'000000000000000-0000-sistema','sistema'),
 ('sistema.tire_front.replace','tire_front','Llanta delantera','replace',NULL,1,1,0,0,'000000000000000-0000-sistema','sistema'),
 ('sistema.tire_rear.replace','tire_rear','Llanta trasera','replace',NULL,1,1,0,0,'000000000000000-0000-sistema','sistema'),
 ('sistema.wheel_bearings.inspect','wheel_bearings','Rodamientos de rueda','inspect',NULL,1,1,0,0,'000000000000000-0000-sistema','sistema'),
 ('sistema.steering.adjust','steering','Dirección','adjust',NULL,1,1,0,0,'000000000000000-0000-sistema','sistema'),
 ('sistema.suspension.inspect','suspension','Suspensión','inspect',NULL,1,1,0,0,'000000000000000-0000-sistema','sistema'),
 ('sistema.fork_oil.replace','fork_oil','Aceite de suspensión delantera','replace',NULL,0,1,0,0,'000000000000000-0000-sistema','sistema'),
 ('sistema.battery.inspect','battery','Batería','inspect',NULL,0,1,0,0,'000000000000000-0000-sistema','sistema'),
 ('sistema.battery.replace','battery','Batería','replace',NULL,0,1,0,0,'000000000000000-0000-sistema','sistema'),
 ('sistema.lights.inspect','lights','Luces y pito','inspect',NULL,1,1,0,0,'000000000000000-0000-sistema','sistema'),
 ('sistema.bolts.inspect','bolts','Tornillería','inspect',NULL,1,1,0,0,'000000000000000-0000-sistema','sistema');
