-- ============================================================================
-- EJEMPLO: ESQUEMA PROPUESTO CON NORMALIZACIONES
-- ============================================================================
-- Este es un EJEMPLO de cómo quedaría el esquema con las normalizaciones
-- propuestas. NO modifica el esquema original.
-- 
-- Propuestas incluidas:
-- 1. Tabla location para normalización geográfica
-- 2. Catálogo employment_type
-- 3. Catálogo role
-- ============================================================================

-- ============================================================================
-- NUEVAS TABLAS PROPUESTAS
-- ============================================================================

-- Tabla: LOCATION
-- Propósito: Normalizar direcciones geográficas para candidatos y posiciones
CREATE TABLE location (
    id SERIAL PRIMARY KEY,
    country VARCHAR(100) NOT NULL,
    state_province VARCHAR(100),        -- Provincia/Estado/Región
    city VARCHAR(100),                  -- Ciudad
    postal_code VARCHAR(20),           -- Código postal
    address_line1 VARCHAR(255),         -- Dirección línea 1
    address_line2 VARCHAR(255),        -- Dirección línea 2 (opcional)
    latitude NUMERIC(10, 8),            -- Coordenada latitud (opcional, para mapas)
    longitude NUMERIC(11, 8),           -- Coordenada longitud (opcional, para mapas)
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

COMMENT ON TABLE location IS 'Tabla de ubicaciones geográficas normalizadas';
COMMENT ON COLUMN location.country IS 'País';
COMMENT ON COLUMN location.state_province IS 'Provincia, Estado o Región';
COMMENT ON COLUMN location.city IS 'Ciudad';
COMMENT ON COLUMN location.postal_code IS 'Código postal';
COMMENT ON COLUMN location.address_line1 IS 'Dirección línea 1 (calle y número)';
COMMENT ON COLUMN location.address_line2 IS 'Dirección línea 2 (piso, puerta, etc.)';
COMMENT ON COLUMN location.latitude IS 'Coordenada de latitud (para cálculos de distancia)';
COMMENT ON COLUMN location.longitude IS 'Coordenada de longitud (para cálculos de distancia)';

-- Índices para location
CREATE INDEX idx_location_country ON location(country);
CREATE INDEX idx_location_state_province ON location(state_province);
CREATE INDEX idx_location_city ON location(city);
CREATE INDEX idx_location_postal_code ON location(postal_code);
CREATE INDEX idx_location_country_state ON location(country, state_province);
CREATE INDEX idx_location_coordinates ON location(latitude, longitude) 
    WHERE latitude IS NOT NULL AND longitude IS NOT NULL;

-- Tabla: EMPLOYMENT_TYPE (Catálogo)
-- Propósito: Normalizar tipos de empleo para consistencia
CREATE TABLE employment_type (
    id SERIAL PRIMARY KEY,
    code VARCHAR(20) NOT NULL UNIQUE,  -- Código único: 'FULL_TIME', 'PART_TIME', etc.
    name VARCHAR(100) NOT NULL,         -- Nombre legible: 'Full Time', 'Part Time', etc.
    description TEXT,
    is_active BOOLEAN DEFAULT TRUE
);

COMMENT ON TABLE employment_type IS 'Catálogo de tipos de empleo';
COMMENT ON COLUMN employment_type.code IS 'Código único del tipo de empleo (para uso interno)';
COMMENT ON COLUMN employment_type.name IS 'Nombre legible del tipo de empleo';
COMMENT ON COLUMN employment_type.description IS 'Descripción del tipo de empleo';
COMMENT ON COLUMN employment_type.is_active IS 'Indica si el tipo está activo';

-- Datos iniciales sugeridos
INSERT INTO employment_type (code, name, description) VALUES
    ('FULL_TIME', 'Full Time', 'Tiempo completo'),
    ('PART_TIME', 'Part Time', 'Tiempo parcial'),
    ('CONTRACT', 'Contract', 'Contrato'),
    ('TEMPORARY', 'Temporary', 'Temporal'),
    ('INTERNSHIP', 'Internship', 'Prácticas'),
    ('FREELANCE', 'Freelance', 'Freelance');

-- Tabla: ROLE (Catálogo)
-- Propósito: Normalizar roles de empleados para análisis organizacional
CREATE TABLE role (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT,
    department VARCHAR(100),             -- Departamento (opcional)
    level VARCHAR(50),                  -- Nivel: 'junior', 'senior', 'lead', 'manager', etc.
    is_active BOOLEAN DEFAULT TRUE
);

COMMENT ON TABLE role IS 'Catálogo de roles organizacionales';
COMMENT ON COLUMN role.name IS 'Nombre del rol';
COMMENT ON COLUMN role.description IS 'Descripción del rol';
COMMENT ON COLUMN role.department IS 'Departamento al que pertenece el rol';
COMMENT ON COLUMN role.level IS 'Nivel jerárquico del rol';

-- Índices para role
CREATE INDEX idx_role_department ON role(department);
CREATE INDEX idx_role_level ON role(level);
CREATE INDEX idx_role_department_level ON role(department, level);

-- ============================================================================
-- MODIFICACIONES PROPUESTAS A TABLAS EXISTENTES
-- ============================================================================

-- Modificación a CANDIDATE
-- ANTES: address TEXT
-- DESPUÉS: location_id INTEGER FK -> location.id
-- (Mantener address como campo de respaldo durante migración)

ALTER TABLE candidate 
    ADD COLUMN location_id INTEGER,
    ADD CONSTRAINT fk_candidate_location FOREIGN KEY (location_id) 
        REFERENCES location(id) ON DELETE SET NULL;

CREATE INDEX idx_candidate_location_id ON candidate(location_id);

-- Modificación a POSITION
-- ANTES: location VARCHAR(255)
-- DESPUÉS: location_id INTEGER FK -> location.id
-- (Mantener location como campo de respaldo durante migración)

ALTER TABLE position 
    ADD COLUMN location_id INTEGER,
    ADD CONSTRAINT fk_position_location FOREIGN KEY (location_id) 
        REFERENCES location(id) ON DELETE SET NULL;

CREATE INDEX idx_position_location_id ON position(location_id);

-- Modificación a POSITION - employment_type
-- ANTES: employment_type VARCHAR(50)
-- DESPUÉS: employment_type_id INTEGER FK -> employment_type.id

ALTER TABLE position 
    ADD COLUMN employment_type_id INTEGER,
    ADD CONSTRAINT fk_position_employment_type FOREIGN KEY (employment_type_id) 
        REFERENCES employment_type(id) ON DELETE SET NULL;

CREATE INDEX idx_position_employment_type_id ON position(employment_type_id);

-- Modificación a EMPLOYEE - role
-- ANTES: role VARCHAR(100)
-- DESPUÉS: role_id INTEGER FK -> role.id

ALTER TABLE employee 
    ADD COLUMN role_id INTEGER,
    ADD CONSTRAINT fk_employee_role FOREIGN KEY (role_id) 
        REFERENCES role(id) ON DELETE SET NULL;

CREATE INDEX idx_employee_role_id ON employee(role_id);

-- ============================================================================
-- VISTAS ÚTILES CON LAS NUEVAS NORMALIZACIONES
-- ============================================================================

-- Vista: Candidatos con información geográfica completa
CREATE OR REPLACE VIEW v_candidates_with_location AS
SELECT 
    c.id,
    c.first_name,
    c.last_name,
    c.email,
    c.phone,
    l.country,
    l.state_province,
    l.city,
    l.postal_code,
    l.address_line1,
    l.address_line2,
    l.latitude,
    l.longitude
FROM candidate c
LEFT JOIN location l ON c.location_id = l.id;

COMMENT ON VIEW v_candidates_with_location IS 'Vista de candidatos con información geográfica normalizada';

-- Vista: Posiciones con información geográfica y tipo de empleo
CREATE OR REPLACE VIEW v_positions_with_details AS
SELECT 
    p.id,
    p.title,
    c.name AS company_name,
    et.name AS employment_type_name,
    l.country,
    l.state_province,
    l.city,
    l.postal_code,
    p.salary_min,
    p.salary_max,
    p.status,
    p.is_visible
FROM position p
INNER JOIN company c ON p.company_id = c.id
LEFT JOIN employment_type et ON p.employment_type_id = et.id
LEFT JOIN location l ON p.location_id = l.id;

COMMENT ON VIEW v_positions_with_details IS 'Vista de posiciones con información geográfica y tipo de empleo normalizados';

-- Vista: Matching geográfico candidato-posición
-- Requiere extensión PostGIS para cálculos de distancia exactos
-- Si no está disponible, se puede usar una aproximación con lat/long
CREATE OR REPLACE VIEW v_geographic_matching AS
SELECT 
    c.id AS candidate_id,
    c.first_name || ' ' || c.last_name AS candidate_name,
    p.id AS position_id,
    p.title AS position_title,
    c_loc.city AS candidate_city,
    c_loc.state_province AS candidate_province,
    p_loc.city AS position_city,
    p_loc.state_province AS position_province,
    CASE 
        WHEN c_loc.city = p_loc.city THEN 'Misma ciudad'
        WHEN c_loc.state_province = p_loc.state_province THEN 'Misma provincia'
        WHEN c_loc.country = p_loc.country THEN 'Mismo país'
        ELSE 'Diferente país'
    END AS geographic_match_level
FROM candidate c
JOIN location c_loc ON c.location_id = c_loc.id
JOIN application a ON a.candidate_id = c.id
JOIN position p ON a.position_id = p.id
JOIN location p_loc ON p.location_id = p_loc.id;

COMMENT ON VIEW v_geographic_matching IS 'Vista de matching geográfico entre candidatos y posiciones';

-- Vista: Estadísticas por región geográfica
CREATE OR REPLACE VIEW v_geographic_stats AS
SELECT 
    l.country,
    l.state_province,
    l.city,
    COUNT(DISTINCT c.id) AS candidates_count,
    COUNT(DISTINCT p.id) AS positions_count,
    COUNT(DISTINCT a.id) AS applications_count,
    ROUND(
        CASE 
            WHEN COUNT(DISTINCT c.id) > 0 
            THEN (COUNT(DISTINCT a.id)::NUMERIC / COUNT(DISTINCT c.id)::NUMERIC) * 100
            ELSE 0 
        END, 
        2
    ) AS application_rate
FROM location l
LEFT JOIN candidate c ON c.location_id = l.id
LEFT JOIN position p ON p.location_id = l.id
LEFT JOIN application a ON a.candidate_id = c.id
GROUP BY l.country, l.state_province, l.city
ORDER BY candidates_count DESC, positions_count DESC;

COMMENT ON VIEW v_geographic_stats IS 'Estadísticas agregadas por región geográfica';

-- ============================================================================
-- FUNCIONES ÚTILES
-- ============================================================================

-- Función: Buscar candidatos por región
CREATE OR REPLACE FUNCTION search_candidates_by_region(
    p_country VARCHAR(100) DEFAULT NULL,
    p_state_province VARCHAR(100) DEFAULT NULL,
    p_city VARCHAR(100) DEFAULT NULL
)
RETURNS TABLE (
    candidate_id INTEGER,
    candidate_name VARCHAR,
    candidate_email VARCHAR,
    location_country VARCHAR(100),
    location_state_province VARCHAR(100),
    location_city VARCHAR(100)
) AS $$
BEGIN
    RETURN QUERY
    SELECT 
        c.id,
        c.first_name || ' ' || c.last_name,
        c.email,
        l.country,
        l.state_province,
        l.city
    FROM candidate c
    JOIN location l ON c.location_id = l.id
    WHERE (p_country IS NULL OR l.country = p_country)
      AND (p_state_province IS NULL OR l.state_province = p_state_province)
      AND (p_city IS NULL OR l.city = p_city);
END;
$$ LANGUAGE plpgsql;

COMMENT ON FUNCTION search_candidates_by_region IS 'Busca candidatos filtrados por región geográfica';

-- Función: Buscar posiciones por región
CREATE OR REPLACE FUNCTION search_positions_by_region(
    p_country VARCHAR(100) DEFAULT NULL,
    p_state_province VARCHAR(100) DEFAULT NULL,
    p_city VARCHAR(100) DEFAULT NULL
)
RETURNS TABLE (
    position_id INTEGER,
    position_title VARCHAR(255),
    company_name VARCHAR(255),
    location_country VARCHAR(100),
    location_state_province VARCHAR(100),
    location_city VARCHAR(100),
    employment_type_name VARCHAR(100)
) AS $$
BEGIN
    RETURN QUERY
    SELECT 
        p.id,
        p.title,
        c.name,
        l.country,
        l.state_province,
        l.city,
        et.name
    FROM position p
    INNER JOIN company c ON p.company_id = c.id
    LEFT JOIN location l ON p.location_id = l.id
    LEFT JOIN employment_type et ON p.employment_type_id = et.id
    WHERE p.is_visible = TRUE
      AND p.status = 'published'
      AND (p_country IS NULL OR l.country = p_country)
      AND (p_state_province IS NULL OR l.state_province = p_state_province)
      AND (p_city IS NULL OR l.city = p_city);
END;
$$ LANGUAGE plpgsql;

COMMENT ON FUNCTION search_positions_by_region IS 'Busca posiciones filtradas por región geográfica';

-- ============================================================================
-- EJEMPLOS DE CONSULTAS ÚTILES
-- ============================================================================

-- Ejemplo 1: Candidatos en Madrid
-- SELECT * FROM search_candidates_by_region(p_city => 'Madrid');

-- Ejemplo 2: Posiciones en España
-- SELECT * FROM search_positions_by_region(p_country => 'España');

-- Ejemplo 3: Estadísticas por provincia
-- SELECT * FROM v_geographic_stats WHERE state_province = 'Madrid';

-- Ejemplo 4: Matching geográfico
-- SELECT * FROM v_geographic_matching WHERE geographic_match_level = 'Misma ciudad';

-- ============================================================================
-- NOTAS IMPORTANTES
-- ============================================================================
-- 
-- 1. Este es un EJEMPLO de cómo quedaría el esquema con las normalizaciones.
--    NO se debe ejecutar directamente sobre el esquema original sin:
--    - Revisar y aprobar las propuestas
--    - Crear script de migración de datos
--    - Planificar ventana de mantenimiento
--
-- 2. Los campos originales (address, location, employment_type, role) se
--    mantienen durante la migración como respaldo.
--
-- 3. Para cálculos de distancia exactos, se requiere la extensión PostGIS:
--    CREATE EXTENSION IF NOT EXISTS postgis;
--
-- 4. La geocodificación (obtener lat/long de direcciones) puede hacerse con
--    servicios externos como Google Maps API, OpenStreetMap, etc.
--
-- ============================================================================



