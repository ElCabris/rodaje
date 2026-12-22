/// Paso de la versión 2 a la 3: documentos y multas por moto, y adjuntos que
/// pueden ser de un documento.
///
/// Es SQL fijo y no el de las tablas actuales: un paso publicado debe hacer lo
/// mismo aunque el esquema siga cambiando. Corre sin claves foráneas activas
/// y dentro de la transacción de la migración.
const pasoA3 = [
  r'''
CREATE TABLE vehicle_documents (
  id TEXT PRIMARY KEY,
  vehicle_id TEXT NOT NULL REFERENCES vehicles(id),
  doc_type TEXT NOT NULL CHECK (doc_type GLOB '[a-z]*' AND doc_type NOT GLOB '*[^a-z0-9_]*' AND length(doc_type) <= 32),
  custom_name TEXT,
  valid_from TEXT CHECK (valid_from IS date(valid_from)),
  expires_on TEXT CHECK (expires_on IS date(expires_on)),
  reference TEXT,
  issuer TEXT,
  note TEXT,
  cost_line_id TEXT REFERENCES cost_lines(id),
  created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL, deleted_at INTEGER,
  hlc TEXT NOT NULL, device_id TEXT NOT NULL,
  CHECK (valid_from IS NOT NULL OR expires_on IS NOT NULL),
  CHECK (valid_from IS NULL OR expires_on IS NULL OR expires_on >= valid_from),
  CHECK (doc_type <> 'custom' OR coalesce(length(trim(custom_name)), 0) > 0)
) STRICT''',
  'CREATE INDEX ix_documents_vehicle ON vehicle_documents(vehicle_id, doc_type) '
      'WHERE deleted_at IS NULL',
  r'''
CREATE TABLE vehicle_fines (
  id TEXT PRIMARY KEY,
  vehicle_id TEXT NOT NULL REFERENCES vehicles(id),
  issued_on TEXT NOT NULL CHECK (issued_on IS date(issued_on)),
  infraction TEXT,
  reference TEXT,
  amount_minor INTEGER CHECK (amount_minor >= 0),
  status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending','paid','disputed','voided')),
  paid_on TEXT CHECK (paid_on IS date(paid_on)),
  cost_line_id TEXT REFERENCES cost_lines(id),
  note TEXT,
  created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL, deleted_at INTEGER,
  hlc TEXT NOT NULL, device_id TEXT NOT NULL,
  CHECK ((status = 'paid') = (paid_on IS NOT NULL)),
  CHECK (status = 'paid' OR cost_line_id IS NULL),
  CHECK (paid_on IS NULL OR paid_on >= issued_on)
) STRICT''',
  'CREATE INDEX ix_fines_vehicle ON vehicle_fines(vehicle_id, status) '
      'WHERE deleted_at IS NULL',
  // SQLite no deja quitar un NOT NULL: se rehace la tabla. Nadie la referencia.
  r'''
CREATE TABLE attachments_v3 (
  id TEXT PRIMARY KEY,
  entry_id TEXT REFERENCES entries(id),
  sha256 TEXT NOT NULL CHECK (length(sha256) = 64),
  mime TEXT NOT NULL,
  bytes INTEGER NOT NULL CHECK (bytes > 0),
  kind TEXT NOT NULL CHECK (kind IN ('photo','receipt','document')),
  is_sensitive INTEGER NOT NULL DEFAULT 1 CHECK (is_sensitive IN (0,1)),
  created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL, deleted_at INTEGER,
  hlc TEXT NOT NULL, device_id TEXT NOT NULL,
  document_id TEXT REFERENCES vehicle_documents(id),
  CHECK ((entry_id IS NULL) <> (document_id IS NULL))
) STRICT''',
  'INSERT INTO attachments_v3 (id, entry_id, sha256, mime, bytes, kind, '
      'is_sensitive, created_at, updated_at, deleted_at, hlc, device_id) '
      'SELECT id, entry_id, sha256, mime, bytes, kind, is_sensitive, '
      'created_at, updated_at, deleted_at, hlc, device_id FROM attachments',
  'DROP TABLE attachments',
  'ALTER TABLE attachments_v3 RENAME TO attachments',
];
