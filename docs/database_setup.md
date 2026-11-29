# RetailIQ — PostgreSQL Setup

## Database

`retailiq`

## Database Role

`retailiq_user`

## Database Server

PostgreSQL.

## Raw Schema

`raw`

## Raw Ingestion

Python using psycopg 3.

## Ingestion Method

PostgreSQL COPY.

## Source

Original Olist CSV files stored locally in `data/raw/`.

## Raw Data Strategy

- Preserve original source column names.
- Store raw source fields as TEXT.
- Avoid cleaning or modifying source data during ingestion.
- Load each CSV into its corresponding PostgreSQL table.
- Use repeatable ingestion.
- Exclude original source data from Git.

## Tables

The raw schema contains the source tables corresponding to the nine CSV files.

## Ingestion Script

`scripts/07_load_raw_to_postgres.py`

## Configuration

Database configuration is stored in a local `.env` file.

The `.env` file is excluded from Git.

## Verification

Database tables, row counts, schema and basic SQL queries are verified using PostgreSQL.

## Planned Next Layers

- staging
- intermediate
- marts

