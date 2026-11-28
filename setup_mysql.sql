-- ============================================================
-- US Baby Names — carga no MySQL
-- Banco: baby_names
--
-- O marcador @DATA_DIR@ é substituído pelo load.sh pelo caminho
-- que o cliente MySQL (snap) consegue ler.
--
-- Fonte: US Baby Names (SSA)
-- names.csv:   2.212.361 linhas | State, Gender, Year, Name, Births
-- regions.csv: 49 linhas        | State, Region
-- ============================================================

-- Habilita a leitura de arquivo local no servidor.
-- (O cliente também precisa ser chamado com --local-infile=1.)
SET GLOBAL local_infile = 1;

CREATE DATABASE IF NOT EXISTS baby_names
  CHARACTER SET utf8mb4;

USE baby_names;

DROP TABLE IF EXISTS names;
DROP TABLE IF EXISTS regions;

-- ------------------------------------------------------------
-- Tabelas (criadas sem índice para a carga ser mais rápida)
-- ------------------------------------------------------------
CREATE TABLE regions (
  state  CHAR(2)     NOT NULL,
  region VARCHAR(20) NOT NULL
);

CREATE TABLE names (
  state  CHAR(2)     NOT NULL,
  gender CHAR(1)     NOT NULL,
  year   SMALLINT    NOT NULL,
  name   VARCHAR(64) NOT NULL,
  births INT         NOT NULL
);

-- ------------------------------------------------------------
-- Carga
-- ------------------------------------------------------------
LOAD DATA LOCAL INFILE '@DATA_DIR@/regions.csv'
INTO TABLE regions
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(state, region);

LOAD DATA LOCAL INFILE '@DATA_DIR@/names.csv'
INTO TABLE names
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(state, gender, year, name, births);

-- ------------------------------------------------------------
-- Índices (depois da carga)
-- ------------------------------------------------------------
ALTER TABLE regions ADD PRIMARY KEY (state);
ALTER TABLE names   ADD PRIMARY KEY (state, gender, year, name);

CREATE INDEX idx_names_name ON names (name);
CREATE INDEX idx_names_year ON names (year);

-- ------------------------------------------------------------
-- Conferência
-- ------------------------------------------------------------
SELECT 'regions' AS tabela, COUNT(*) AS linhas FROM regions
UNION ALL
SELECT 'names', COUNT(*) FROM names;
