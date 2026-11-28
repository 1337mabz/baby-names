# US Baby Names — base para estudos de SQL

Base de nomes de bebês dos Estados Unidos, carregada no MySQL para praticar
SQL. Cada linha representa **quantas crianças receberam um nome, num estado,
num gênero e num ano**.

- **Fonte original:** Social Security Administration (SSA), EUA — dados
  públicos de nomes de bebês.
- **Formato recebido:** dois arquivos CSV (`names.csv` e `regions.csv`).
- **Período:** 1980 a 2009.

## O que tem aqui

| Caminho | Descrição | Tamanho |
|---|---|---|
| `data/names.csv` | 2.212.361 linhas — `State, Gender, Year, Name, Births` | 42 MB |
| `data/regions.csv` | 50 linhas — `State, Region` | 4 KB |
| `setup_mysql.sql` | cria o banco, as tabelas, carrega e indexa | 2,3 KB |
| `load.sh` | executa a carga e confere as contagens | 1 KB |

Os CSVs em `data/` já estão normalizados: fim de linha `LF` e sem o
cabeçalho duplicado. O arquivo original tinha fim de linha misturado
(CRLF e LF), o que quebraria a carga.

## Estrutura no MySQL

```
baby_names
├── names     (state, gender, year, name, births)
│   ├── PRIMARY KEY (state, gender, year, name)
│   ├── INDEX idx_names_name (name)
│   └── INDEX idx_names_year (year)
└── regions   (state, region)
    └── PRIMARY KEY (state)
```

A chave primária composta garante uma única linha por estado + gênero + ano +
nome.

## Números da base

| Métrica | Valor |
|---|---:|
| Linhas em `names` | 2.212.361 |
| Nomes distintos | 22.240 |
| Estados | 51 (50 + DC) |
| Anos | 1980 a 2009 |
| Total de nascimentos | 98.730.863 |
| Nascimentos femininos | 45.856.778 |
| Nascimentos masculinos | 52.874.085 |

Nomes mais comuns no período (somando todos os estados):

| Nome | Nascimentos |
|---|---:|
| Michael | 1.382.856 |
| Christopher | 1.122.213 |
| Matthew | 1.034.494 |

## Qualidade dos dados

- **Michigan (`MI`) não tem região.** O `regions.csv` veio com 50 estados
  (49 estados + DC), mas o `names.csv` tem 51. Um cruzamento entre as tabelas
  vai perder os nascimentos de Michigan ou deixá-los sem região.
- **Fim de linha misturado no original.** Duas linhas do `names.csv` terminavam
  com `LF` e o resto com `CRLF`. A cópia em `data/` foi padronizada.
- **Nomes com 15 caracteres** no máximo; a coluna é `VARCHAR(64)`.

## Como carregar no MySQL

Pré-requisitos:

- MySQL rodando em `127.0.0.1:3306`;
- um usuário com permissão para criar banco e usar `LOAD DATA LOCAL INFILE`;
- credenciais em `~/.my.cnf`.

O cliente MySQL no Ubuntu é um **snap** e não consegue ler arquivos fora do
próprio sandbox. Por isso o `load.sh` copia os CSVs para
`~/snap/mysql/current/import/` antes da carga — esse passo é automático.

```bash
./load.sh
```

Saída esperada:

```
regions  50
names    2212361
```

Para conferir depois:

```bash
mysql -e "SELECT COUNT(*) FROM baby_names.names;"
```

O script **recria as tabelas do zero** (`DROP TABLE`). Não rode de novo se
já tiver inserido dados próprios.

## Status

Base carregada em novembro de 2026. Usada para prática de SQL (SELECT, WHERE,
COUNT, GROUP BY, ORDER BY).
