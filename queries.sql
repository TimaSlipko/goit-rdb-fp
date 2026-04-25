-- 1

CREATE SCHEMA `pandemic` ;
USE `pandemic`;

CREATE TABLE infectious_cases (
  Entity               VARCHAR(100),
  Code                 CHAR(10),
  Year                 YEAR,
  Number_yaws          INT,
  polio_cases          INT,
  cases_guinea_worm    INT,
  Number_rabies        DOUBLE,
  Number_malaria       DOUBLE,
  Number_hiv           DOUBLE,
  Number_tuberculosis  DOUBLE,
  Number_smallpox      INT,
  Number_cholera_cases INT
);

-- used LOAD DATA INFILE since wizard was failing with slow speed and some column types
SET GLOBAL local_infile=1;
-- mysql -u root -p pandemic -e "LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/infectious_cases.csv' INTO TABLE infectious_cases FIELDS TERMINATED BY ',' ENCLOSED BY '\"' LINES TERMINATED BY '\n' IGNORE 1 ROWS (Entity, Code, Year, @yaws, @polio, @guinea, @rabies, @malaria, @hiv, @tb, @smallpox, @cholera) SET Number_yaws=NULLIF(@yaws,''), polio_cases=NULLIF(@polio,''), cases_guinea_worm=NULLIF(@guinea,''), Number_rabies=NULLIF(@rabies,''), Number_malaria=NULLIF(@malaria,''), Number_hiv=NULLIF(@hiv,''), Number_tuberculosis=NULLIF(@tb,''), Number_smallpox=NULLIF(@smallpox,''), Number_cholera_cases=NULLIF(@cholera,'');"



-- 2

CREATE TABLE entities (
  id     INT AUTO_INCREMENT PRIMARY KEY,
  Code   VARCHAR(10)  NOT NULL,
  Entity VARCHAR(100) NOT NULL
);

-- 2.1
INSERT INTO entities (Code, Entity)
SELECT DISTINCT Code, Entity FROM infectious_cases;

CREATE TABLE infectious_cases_norm (
  id                   INT AUTO_INCREMENT PRIMARY KEY,
  entity_id            INT,
  Year                 YEAR,
  Number_yaws          INT,
  polio_cases          INT,
  cases_guinea_worm    INT,
  Number_rabies        DOUBLE,
  Number_malaria       DOUBLE,
  Number_hiv           DOUBLE,
  Number_tuberculosis  DOUBLE,
  Number_smallpox      INT,
  Number_cholera_cases INT,
  FOREIGN KEY (entity_id) REFERENCES entities(id)
);

-- 2.2
INSERT INTO infectious_cases_norm
  (entity_id, Year, Number_yaws, polio_cases, cases_guinea_worm,
   Number_rabies, Number_malaria, Number_hiv, Number_tuberculosis,
   Number_smallpox, Number_cholera_cases)
SELECT
  e.id, ic.Year, ic.Number_yaws, ic.polio_cases, ic.cases_guinea_worm,
  ic.Number_rabies, ic.Number_malaria, ic.Number_hiv, ic.Number_tuberculosis,
  ic.Number_smallpox, ic.Number_cholera_cases
FROM infectious_cases ic
JOIN entities e ON ic.Code = e.Code AND ic.Entity = e.Entity;

-- 2.3
SELECT COUNT(*) FROM infectious_cases;



-- 3

SELECT
  e.Entity,
  e.Code,
  AVG(n.Number_rabies) AS avg_rabies,
  MIN(n.Number_rabies) AS min_rabies,
  MAX(n.Number_rabies) AS max_rabies,
  SUM(n.Number_rabies) AS sum_rabies
FROM infectious_cases_norm n
JOIN entities e ON n.entity_id = e.id
WHERE n.Number_rabies IS NOT NULL
GROUP BY e.Entity, e.Code
ORDER BY avg_rabies DESC
LIMIT 10;



-- 4

ALTER TABLE infectious_cases_norm
  ADD COLUMN year_start DATE,
  ADD COLUMN `current_date` DATE,
  ADD COLUMN year_diff INT;

UPDATE infectious_cases_norm
SET
  year_start = MAKEDATE(Year, 1),
  `current_date` = CURDATE(),
  year_diff = TIMESTAMPDIFF(YEAR, MAKEDATE(Year, 1), CURDATE())
WHERE id != 0; -- for safe update mode

SELECT id, Year, year_start, `current_date`, year_diff
FROM infectious_cases_norm;



-- 5

DROP FUNCTION IF EXISTS fn_count_years;

DELIMITER //
CREATE FUNCTION fn_count_years(year_v YEAR)
RETURNS INT
DETERMINISTIC
BEGIN
  RETURN TIMESTAMPDIFF(YEAR, MAKEDATE(year_v, 1), CURDATE());
END //
DELIMITER ;

SELECT
  Year,
  fn_count_years(Year) AS years_since
FROM infectious_cases_norm;