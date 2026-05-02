-- ============================================================
-- Завдання 1: створення схеми та імпорт даних
-- ============================================================

CREATE SCHEMA IF NOT EXISTS pandemic;
USE pandemic;

-- infectious_cases імпортується через Workbench Import Wizard або LOAD DATA
-- Перевірка кількості записів:
SELECT COUNT(*) FROM infectious_cases;

-- ============================================================
-- Завдання 2: нормалізація до 3НФ
-- ============================================================

CREATE TABLE IF NOT EXISTS entities (
    id          INT          NOT NULL AUTO_INCREMENT,
    entity_name VARCHAR(255) NOT NULL,
    code        VARCHAR(10),
    PRIMARY KEY (id),
    UNIQUE KEY uq_entity_code (entity_name, code)
);

CREATE TABLE IF NOT EXISTS infectious_cases_norm (
    id                   INT NOT NULL AUTO_INCREMENT,
    entity_id            INT NOT NULL,
    year                 INT,
    number_yaws          FLOAT,
    polio_cases          FLOAT,
    cases_guinea_worm    FLOAT,
    number_rabies        FLOAT,
    number_malaria       FLOAT,
    number_hiv           FLOAT,
    number_tuberculosis  FLOAT,
    number_smallpox      FLOAT,
    number_cholera_cases FLOAT,
    PRIMARY KEY (id),
    CONSTRAINT fk_norm_entity FOREIGN KEY (entity_id) REFERENCES entities (id)
);

INSERT IGNORE INTO entities (entity_name, code)
SELECT DISTINCT Entity, NULLIF(Code, '') FROM infectious_cases;

INSERT INTO infectious_cases_norm
    (entity_id, year, number_yaws, polio_cases, cases_guinea_worm,
     number_rabies, number_malaria, number_hiv, number_tuberculosis,
     number_smallpox, number_cholera_cases)
SELECT
    e.id, ic.Year,
    NULLIF(ic.Number_yaws, ''), NULLIF(ic.polio_cases, ''), NULLIF(ic.cases_guinea_worm, ''),
    NULLIF(ic.Number_rabies, ''), NULLIF(ic.Number_malaria, ''), NULLIF(ic.Number_hiv, ''),
    NULLIF(ic.Number_tuberculosis, ''), NULLIF(ic.Number_smallpox, ''), NULLIF(ic.Number_cholera_cases, '')
FROM infectious_cases ic
JOIN entities e ON ic.Entity = e.entity_name
    AND (ic.Code = e.code OR (ic.Code = '' AND e.code IS NULL));

-- ============================================================
-- Завдання 3: аналіз Number_rabies
-- ============================================================

SELECT
    e.entity_name,
    e.code,
    AVG(n.number_rabies)  AS avg_rabies,
    MIN(n.number_rabies)  AS min_rabies,
    MAX(n.number_rabies)  AS max_rabies,
    SUM(n.number_rabies)  AS sum_rabies
FROM infectious_cases_norm n
JOIN entities e ON n.entity_id = e.id
WHERE n.number_rabies IS NOT NULL
GROUP BY e.entity_name, e.code
ORDER BY avg_rabies DESC
LIMIT 10;

-- ============================================================
-- Завдання 4: різниця в роках через вбудовані функції
-- ============================================================

SELECT
    year,
    MAKEDATE(year, 1)                                 AS year_start,
    CURDATE()                                         AS today,
    TIMESTAMPDIFF(YEAR, MAKEDATE(year, 1), CURDATE()) AS year_diff
FROM infectious_cases_norm
WHERE year IS NOT NULL
LIMIT 10;

-- ============================================================
-- Завдання 5: функція years_diff
-- ============================================================

DROP FUNCTION IF EXISTS years_diff;

CREATE FUNCTION years_diff(yr INT)
RETURNS INT
DETERMINISTIC
RETURN TIMESTAMPDIFF(YEAR, MAKEDATE(yr, 1), CURDATE());

SELECT
    year,
    years_diff(year) AS years_since
FROM infectious_cases_norm
WHERE year IS NOT NULL
LIMIT 10;
