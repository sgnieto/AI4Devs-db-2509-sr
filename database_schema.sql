-- ============================================================================
-- SCRIPT DE CREACIÓN DE BASE DE DATOS - SISTEMA DE RECLUTAMIENTO
-- PostgreSQL
-- ============================================================================
-- Este script crea la estructura normalizada de base de datos basada en el
-- diagrama ERD proporcionado, incluyendo tablas, relaciones, restricciones
-- e índices optimizados.
--
-- NORMALIZACIÓN APLICADA:
-- -----------------------
-- 1NF (Primera Forma Normal): ✓
--   - Todos los valores son atómicos (no hay grupos repetitivos)
--   - Cada columna contiene un solo valor
--   - No hay arrays o estructuras anidadas
--
-- 2NF (Segunda Forma Normal): ✓
--   - Todas las tablas tienen claves primarias simples (SERIAL)
--   - No hay dependencias parciales (todos los campos dependen de la PK completa)
--
-- 3NF (Tercera Forma Normal): ✓
--   - No hay dependencias transitivas
--   - Todos los campos no clave dependen directamente de la clave primaria
--   - Las relaciones están correctamente normalizadas mediante claves foráneas
--
-- MEJORAS DE NORMALIZACIÓN IMPLEMENTADAS:
-- ----------------------------------------
-- - Normalización geográfica: Tabla 'location' para direcciones de candidatos y posiciones
-- - Catálogo de tipos de empleo: Tabla 'employment_type' para consistencia de datos
-- - Catálogo de roles: Tabla 'role' para estructura organizacional
--
-- BUENAS PRÁCTICAS APLICADAS:
-- ---------------------------
-- - Uso de SERIAL para claves primarias (auto-incrementales)
-- - Nombres de columnas en snake_case (estándar PostgreSQL)
-- - Restricciones CHECK para validación de datos en el nivel de BD
-- - Restricciones UNIQUE para garantizar integridad de datos únicos
-- - Claves foráneas con acciones ON DELETE apropiadas (CASCADE/RESTRICT)
-- - Índices en claves foráneas y campos de búsqueda frecuente
-- - Comentarios descriptivos en tablas y columnas
-- - Tipos de datos apropiados (NUMERIC para salarios, TEXT para campos largos)
-- ============================================================================

-- Eliminar tablas si existen (en orden inverso de dependencias)
DROP TABLE IF EXISTS interview CASCADE;
DROP TABLE IF EXISTS application CASCADE;
DROP TABLE IF EXISTS interview_step CASCADE;
DROP TABLE IF EXISTS position CASCADE;
DROP TABLE IF EXISTS employee CASCADE;
DROP TABLE IF EXISTS candidate CASCADE;
DROP TABLE IF EXISTS interview_type CASCADE;
DROP TABLE IF EXISTS interview_flow CASCADE;
DROP TABLE IF EXISTS company CASCADE;
DROP TABLE IF EXISTS location CASCADE;
DROP TABLE IF EXISTS employment_type CASCADE;
DROP TABLE IF EXISTS role CASCADE;

-- ============================================================================
-- CREACIÓN DE TABLAS
-- ============================================================================

-- Tabla: COMPANY
-- Descripción: Almacena información de las empresas
CREATE TABLE company (
    id SERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL
);

COMMENT ON TABLE company IS 'Tabla que almacena información de las empresas';
COMMENT ON COLUMN company.id IS 'Identificador único de la empresa';
COMMENT ON COLUMN company.name IS 'Nombre de la empresa';

-- Tabla: INTERVIEW_TYPE
-- Descripción: Catálogo de tipos de entrevista
CREATE TABLE interview_type (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT
);

COMMENT ON TABLE interview_type IS 'Catálogo de tipos de entrevista disponibles';
COMMENT ON COLUMN interview_type.id IS 'Identificador único del tipo de entrevista';
COMMENT ON COLUMN interview_type.name IS 'Nombre del tipo de entrevista (ej: Técnica, HR, Cultural)';
COMMENT ON COLUMN interview_type.description IS 'Descripción detallada del tipo de entrevista';

-- Tabla: INTERVIEW_FLOW
-- Descripción: Flujos de entrevista que pueden ser asignados a posiciones
CREATE TABLE interview_flow (
    id SERIAL PRIMARY KEY,
    description TEXT NOT NULL
);

COMMENT ON TABLE interview_flow IS 'Flujos de entrevista que definen los pasos del proceso de selección';
COMMENT ON COLUMN interview_flow.id IS 'Identificador único del flujo de entrevista';
COMMENT ON COLUMN interview_flow.description IS 'Descripción del flujo de entrevista';

-- Tabla: LOCATION
-- Descripción: Ubicaciones geográficas normalizadas para candidatos y posiciones
CREATE TABLE location (
    id SERIAL PRIMARY KEY,
    country VARCHAR(100) NOT NULL,
    state_province VARCHAR(100),
    city VARCHAR(100),
    postal_code VARCHAR(20),
    address_line1 VARCHAR(255),
    address_line2 VARCHAR(255)
);

COMMENT ON TABLE location IS 'Tabla de ubicaciones geográficas normalizadas';
COMMENT ON COLUMN location.id IS 'Identificador único de la ubicación';
COMMENT ON COLUMN location.country IS 'País';
COMMENT ON COLUMN location.state_province IS 'Provincia, Estado o Región';
COMMENT ON COLUMN location.city IS 'Ciudad';
COMMENT ON COLUMN location.postal_code IS 'Código postal';
COMMENT ON COLUMN location.address_line1 IS 'Dirección línea 1 (calle y número)';
COMMENT ON COLUMN location.address_line2 IS 'Dirección línea 2 (piso, puerta, etc.)';

-- Tabla: EMPLOYMENT_TYPE
-- Descripción: Catálogo de tipos de empleo
CREATE TABLE employment_type (
    id SERIAL PRIMARY KEY,
    code VARCHAR(20) NOT NULL UNIQUE,
    name VARCHAR(100) NOT NULL,
    description TEXT
);

COMMENT ON TABLE employment_type IS 'Catálogo de tipos de empleo disponibles';
COMMENT ON COLUMN employment_type.id IS 'Identificador único del tipo de empleo';
COMMENT ON COLUMN employment_type.code IS 'Código único del tipo de empleo (ej: FULL_TIME, PART_TIME)';
COMMENT ON COLUMN employment_type.name IS 'Nombre legible del tipo de empleo (ej: Full Time, Part Time)';
COMMENT ON COLUMN employment_type.description IS 'Descripción del tipo de empleo';

-- Tabla: ROLE
-- Descripción: Catálogo de roles organizacionales
CREATE TABLE role (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT,
    department VARCHAR(100),
    level VARCHAR(50)
);

COMMENT ON TABLE role IS 'Catálogo de roles organizacionales';
COMMENT ON COLUMN role.id IS 'Identificador único del rol';
COMMENT ON COLUMN role.name IS 'Nombre del rol';
COMMENT ON COLUMN role.description IS 'Descripción del rol';
COMMENT ON COLUMN role.department IS 'Departamento al que pertenece el rol';
COMMENT ON COLUMN role.level IS 'Nivel jerárquico del rol (ej: junior, senior, lead, manager)';

-- Tabla: EMPLOYEE
-- Descripción: Empleados de las empresas
CREATE TABLE employee (
    id SERIAL PRIMARY KEY,
    company_id INTEGER NOT NULL,
    name VARCHAR(255) NOT NULL,
    email VARCHAR(255) NOT NULL,
    role_id INTEGER NOT NULL,
    is_active BOOLEAN DEFAULT TRUE,
    CONSTRAINT fk_employee_company FOREIGN KEY (company_id) 
        REFERENCES company(id) ON DELETE CASCADE,
    CONSTRAINT fk_employee_role FOREIGN KEY (role_id) 
        REFERENCES role(id) ON DELETE RESTRICT,
    CONSTRAINT uk_employee_email UNIQUE (email)
);

COMMENT ON TABLE employee IS 'Empleados de las empresas que pueden realizar entrevistas';
COMMENT ON COLUMN employee.id IS 'Identificador único del empleado';
COMMENT ON COLUMN employee.company_id IS 'Referencia a la empresa a la que pertenece';
COMMENT ON COLUMN employee.name IS 'Nombre completo del empleado';
COMMENT ON COLUMN employee.email IS 'Correo electrónico del empleado (único)';
COMMENT ON COLUMN employee.role_id IS 'Referencia al rol del empleado';
COMMENT ON COLUMN employee.is_active IS 'Indica si el empleado está activo';

-- Tabla: CANDIDATE
-- Descripción: Candidatos que aplican a posiciones
CREATE TABLE candidate (
    id SERIAL PRIMARY KEY,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    email VARCHAR(255) NOT NULL,
    phone VARCHAR(20),
    location_id INTEGER,
    CONSTRAINT fk_candidate_location FOREIGN KEY (location_id) 
        REFERENCES location(id) ON DELETE SET NULL,
    CONSTRAINT uk_candidate_email UNIQUE (email)
);

COMMENT ON TABLE candidate IS 'Candidatos que aplican a las posiciones disponibles';
COMMENT ON COLUMN candidate.id IS 'Identificador único del candidato';
COMMENT ON COLUMN candidate.first_name IS 'Nombre del candidato';
COMMENT ON COLUMN candidate.last_name IS 'Apellido del candidato';
COMMENT ON COLUMN candidate.email IS 'Correo electrónico del candidato (único)';
COMMENT ON COLUMN candidate.phone IS 'Número de teléfono del candidato';
COMMENT ON COLUMN candidate.location_id IS 'Referencia a la ubicación geográfica del candidato';

-- Tabla: INTERVIEW_STEP
-- Descripción: Pasos que componen un flujo de entrevista
CREATE TABLE interview_step (
    id SERIAL PRIMARY KEY,
    interview_flow_id INTEGER NOT NULL,
    interview_type_id INTEGER NOT NULL,
    name VARCHAR(255) NOT NULL,
    order_index INTEGER NOT NULL,
    CONSTRAINT fk_interview_step_flow FOREIGN KEY (interview_flow_id) 
        REFERENCES interview_flow(id) ON DELETE CASCADE,
    CONSTRAINT fk_interview_step_type FOREIGN KEY (interview_type_id) 
        REFERENCES interview_type(id) ON DELETE RESTRICT,
    CONSTRAINT uk_interview_step_flow_order UNIQUE (interview_flow_id, order_index)
);

COMMENT ON TABLE interview_step IS 'Pasos individuales que componen un flujo de entrevista';
COMMENT ON COLUMN interview_step.id IS 'Identificador único del paso de entrevista';
COMMENT ON COLUMN interview_step.interview_flow_id IS 'Referencia al flujo de entrevista al que pertenece';
COMMENT ON COLUMN interview_step.interview_type_id IS 'Referencia al tipo de entrevista';
COMMENT ON COLUMN interview_step.name IS 'Nombre del paso de entrevista';
COMMENT ON COLUMN interview_step.order_index IS 'Orden del paso dentro del flujo (debe ser único por flujo)';

-- Tabla: POSITION
-- Descripción: Posiciones de trabajo ofrecidas por las empresas
-- NOTA: company_description se mantiene aquí ya que puede variar por posición
-- aunque técnicamente podría ser una dependencia transitiva, en la práctica
-- cada posición puede tener una descripción de empresa personalizada
CREATE TABLE position (
    id SERIAL PRIMARY KEY,
    company_id INTEGER NOT NULL,
    interview_flow_id INTEGER NOT NULL,
    title VARCHAR(255) NOT NULL,
    description TEXT,
    status VARCHAR(50) NOT NULL DEFAULT 'draft',
    is_visible BOOLEAN DEFAULT TRUE,
    location_id INTEGER,
    job_description TEXT,
    requirements TEXT,
    responsibilities TEXT,
    salary_min NUMERIC(10, 2),
    salary_max NUMERIC(10, 2),
    employment_type_id INTEGER,
    benefits TEXT,
    company_description TEXT,
    application_deadline DATE,
    contact_info VARCHAR(255),
    CONSTRAINT fk_position_company FOREIGN KEY (company_id) 
        REFERENCES company(id) ON DELETE CASCADE,
    CONSTRAINT fk_position_interview_flow FOREIGN KEY (interview_flow_id) 
        REFERENCES interview_flow(id) ON DELETE RESTRICT,
    CONSTRAINT fk_position_location FOREIGN KEY (location_id) 
        REFERENCES location(id) ON DELETE SET NULL,
    CONSTRAINT fk_position_employment_type FOREIGN KEY (employment_type_id) 
        REFERENCES employment_type(id) ON DELETE SET NULL,
    CONSTRAINT chk_position_salary CHECK (salary_min IS NULL OR salary_max IS NULL OR salary_min <= salary_max),
    CONSTRAINT chk_position_status CHECK (status IN ('draft', 'published', 'closed', 'cancelled'))
);

COMMENT ON TABLE position IS 'Posiciones de trabajo ofrecidas por las empresas';
COMMENT ON COLUMN position.id IS 'Identificador único de la posición';
COMMENT ON COLUMN position.company_id IS 'Referencia a la empresa que ofrece la posición';
COMMENT ON COLUMN position.interview_flow_id IS 'Referencia al flujo de entrevista asignado';
COMMENT ON COLUMN position.title IS 'Título de la posición';
COMMENT ON COLUMN position.description IS 'Descripción breve de la posición';
COMMENT ON COLUMN position.status IS 'Estado de la posición: draft, published, closed, cancelled';
COMMENT ON COLUMN position.is_visible IS 'Indica si la posición es visible públicamente';
COMMENT ON COLUMN position.location_id IS 'Referencia a la ubicación geográfica de la posición';
COMMENT ON COLUMN position.job_description IS 'Descripción detallada del trabajo';
COMMENT ON COLUMN position.requirements IS 'Requisitos para la posición';
COMMENT ON COLUMN position.responsibilities IS 'Responsabilidades del puesto';
COMMENT ON COLUMN position.salary_min IS 'Salario mínimo ofrecido';
COMMENT ON COLUMN position.salary_max IS 'Salario máximo ofrecido';
COMMENT ON COLUMN position.employment_type_id IS 'Referencia al tipo de empleo';
COMMENT ON COLUMN position.benefits IS 'Beneficios ofrecidos';
COMMENT ON COLUMN position.company_description IS 'Descripción de la empresa para esta posición';
COMMENT ON COLUMN position.application_deadline IS 'Fecha límite para aplicar';
COMMENT ON COLUMN position.contact_info IS 'Información de contacto para consultas';

-- Tabla: APPLICATION
-- Descripción: Aplicaciones de candidatos a posiciones
CREATE TABLE application (
    id SERIAL PRIMARY KEY,
    position_id INTEGER NOT NULL,
    candidate_id INTEGER NOT NULL,
    application_date DATE NOT NULL DEFAULT CURRENT_DATE,
    status VARCHAR(50) NOT NULL DEFAULT 'pending',
    notes TEXT,
    CONSTRAINT fk_application_position FOREIGN KEY (position_id) 
        REFERENCES position(id) ON DELETE CASCADE,
    CONSTRAINT fk_application_candidate FOREIGN KEY (candidate_id) 
        REFERENCES candidate(id) ON DELETE CASCADE,
    CONSTRAINT uk_application_candidate_position UNIQUE (candidate_id, position_id),
    CONSTRAINT chk_application_status CHECK (status IN ('pending', 'reviewing', 'shortlisted', 'rejected', 'withdrawn', 'hired'))
);

COMMENT ON TABLE application IS 'Aplicaciones de candidatos a posiciones específicas';
COMMENT ON COLUMN application.id IS 'Identificador único de la aplicación';
COMMENT ON COLUMN application.position_id IS 'Referencia a la posición a la que se aplica';
COMMENT ON COLUMN application.candidate_id IS 'Referencia al candidato que aplica';
COMMENT ON COLUMN application.application_date IS 'Fecha en que se realizó la aplicación';
COMMENT ON COLUMN application.status IS 'Estado de la aplicación: pending, reviewing, shortlisted, rejected, withdrawn, hired';
COMMENT ON COLUMN application.notes IS 'Notas adicionales sobre la aplicación';

-- Tabla: INTERVIEW
-- Descripción: Entrevistas realizadas como parte del proceso de selección
CREATE TABLE interview (
    id SERIAL PRIMARY KEY,
    application_id INTEGER NOT NULL,
    interview_step_id INTEGER NOT NULL,
    employee_id INTEGER NOT NULL,
    interview_date TIMESTAMP NOT NULL,
    result VARCHAR(50),
    score INTEGER,
    notes TEXT,
    CONSTRAINT fk_interview_application FOREIGN KEY (application_id) 
        REFERENCES application(id) ON DELETE CASCADE,
    CONSTRAINT fk_interview_step FOREIGN KEY (interview_step_id) 
        REFERENCES interview_step(id) ON DELETE RESTRICT,
    CONSTRAINT fk_interview_employee FOREIGN KEY (employee_id) 
        REFERENCES employee(id) ON DELETE RESTRICT,
    CONSTRAINT chk_interview_score CHECK (score IS NULL OR (score >= 0 AND score <= 100)),
    CONSTRAINT chk_interview_result CHECK (result IS NULL OR result IN ('passed', 'failed', 'pending', 'cancelled'))
);

COMMENT ON TABLE interview IS 'Entrevistas realizadas durante el proceso de selección';
COMMENT ON COLUMN interview.id IS 'Identificador único de la entrevista';
COMMENT ON COLUMN interview.application_id IS 'Referencia a la aplicación asociada';
COMMENT ON COLUMN interview.interview_step_id IS 'Referencia al paso de entrevista que se está realizando';
COMMENT ON COLUMN interview.employee_id IS 'Referencia al empleado que realiza la entrevista';
COMMENT ON COLUMN interview.interview_date IS 'Fecha y hora programada de la entrevista';
COMMENT ON COLUMN interview.result IS 'Resultado de la entrevista: passed, failed, pending, cancelled';
COMMENT ON COLUMN interview.score IS 'Puntuación de la entrevista (0-100)';
COMMENT ON COLUMN interview.notes IS 'Notas y comentarios sobre la entrevista';

-- ============================================================================
-- ÍNDICES PARA OPTIMIZACIÓN
-- ============================================================================

-- Índices para búsquedas frecuentes y claves foráneas

-- COMPANY
CREATE INDEX idx_company_name ON company(name);

-- EMPLOYEE
CREATE INDEX idx_employee_company_id ON employee(company_id);
CREATE INDEX idx_employee_email ON employee(email);
CREATE INDEX idx_employee_role_id ON employee(role_id);
CREATE INDEX idx_employee_is_active ON employee(is_active);
CREATE INDEX idx_employee_company_active ON employee(company_id, is_active);

-- CANDIDATE
CREATE INDEX idx_candidate_email ON candidate(email);
CREATE INDEX idx_candidate_name ON candidate(last_name, first_name);
CREATE INDEX idx_candidate_location_id ON candidate(location_id);

-- INTERVIEW_TYPE
CREATE INDEX idx_interview_type_name ON interview_type(name);

-- INTERVIEW_FLOW
-- (No se requieren índices adicionales, solo tiene PK)

-- LOCATION
CREATE INDEX idx_location_country ON location(country);
CREATE INDEX idx_location_state_province ON location(state_province);
CREATE INDEX idx_location_city ON location(city);
CREATE INDEX idx_location_postal_code ON location(postal_code);
CREATE INDEX idx_location_country_state ON location(country, state_province);
CREATE INDEX idx_location_country_state_city ON location(country, state_province, city);

-- EMPLOYMENT_TYPE
CREATE INDEX idx_employment_type_code ON employment_type(code);
CREATE INDEX idx_employment_type_name ON employment_type(name);

-- ROLE
CREATE INDEX idx_role_name ON role(name);
CREATE INDEX idx_role_department ON role(department);
CREATE INDEX idx_role_level ON role(level);
CREATE INDEX idx_role_department_level ON role(department, level);

-- INTERVIEW_STEP
CREATE INDEX idx_interview_step_flow_id ON interview_step(interview_flow_id);
CREATE INDEX idx_interview_step_type_id ON interview_step(interview_type_id);
CREATE INDEX idx_interview_step_flow_order ON interview_step(interview_flow_id, order_index);

-- POSITION
CREATE INDEX idx_position_company_id ON position(company_id);
CREATE INDEX idx_position_interview_flow_id ON position(interview_flow_id);
CREATE INDEX idx_position_location_id ON position(location_id);
CREATE INDEX idx_position_employment_type_id ON position(employment_type_id);
CREATE INDEX idx_position_status ON position(status);
CREATE INDEX idx_position_is_visible ON position(is_visible);
CREATE INDEX idx_position_status_visible ON position(status, is_visible);
CREATE INDEX idx_position_application_deadline ON position(application_deadline) WHERE application_deadline IS NOT NULL;

-- APPLICATION
CREATE INDEX idx_application_position_id ON application(position_id);
CREATE INDEX idx_application_candidate_id ON application(candidate_id);
CREATE INDEX idx_application_status ON application(status);
CREATE INDEX idx_application_date ON application(application_date);
CREATE INDEX idx_application_position_status ON application(position_id, status);

-- INTERVIEW
CREATE INDEX idx_interview_application_id ON interview(application_id);
CREATE INDEX idx_interview_step_id ON interview(interview_step_id);
CREATE INDEX idx_interview_employee_id ON interview(employee_id);
CREATE INDEX idx_interview_date ON interview(interview_date);
CREATE INDEX idx_interview_result ON interview(result) WHERE result IS NOT NULL;
CREATE INDEX idx_interview_application_step ON interview(application_id, interview_step_id);


-- ============================================================================
-- VISTAS ÚTILES (OPCIONAL)
-- ============================================================================

-- Vista: Posiciones activas y visibles
CREATE OR REPLACE VIEW v_active_positions AS
SELECT 
    p.id,
    p.title,
    c.name AS company_name,
    l.country,
    l.state_province,
    l.city,
    l.postal_code,
    et.name AS employment_type_name,
    p.salary_min,
    p.salary_max,
    p.application_deadline,
    p.status
FROM position p
INNER JOIN company c ON p.company_id = c.id
LEFT JOIN location l ON p.location_id = l.id
LEFT JOIN employment_type et ON p.employment_type_id = et.id
WHERE p.is_visible = TRUE 
  AND p.status = 'published'
  AND (p.application_deadline IS NULL OR p.application_deadline >= CURRENT_DATE);

COMMENT ON VIEW v_active_positions IS 'Vista de posiciones activas, visibles y con plazo de aplicación vigente';

-- Vista: Estadísticas de aplicaciones por posición
CREATE OR REPLACE VIEW v_application_stats AS
SELECT 
    p.id AS position_id,
    p.title AS position_title,
    COUNT(a.id) AS total_applications,
    COUNT(CASE WHEN a.status = 'pending' THEN 1 END) AS pending_count,
    COUNT(CASE WHEN a.status = 'reviewing' THEN 1 END) AS reviewing_count,
    COUNT(CASE WHEN a.status = 'shortlisted' THEN 1 END) AS shortlisted_count,
    COUNT(CASE WHEN a.status = 'rejected' THEN 1 END) AS rejected_count,
    COUNT(CASE WHEN a.status = 'hired' THEN 1 END) AS hired_count
FROM position p
LEFT JOIN application a ON p.id = a.position_id
GROUP BY p.id, p.title;

COMMENT ON VIEW v_application_stats IS 'Estadísticas de aplicaciones agrupadas por posición';

-- ============================================================================
-- FIN DEL SCRIPT
-- ============================================================================

