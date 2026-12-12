# Sapphire IQ | Global Population & Geographic Insights Using SQL

Completed solution for the 24 tasks in the supplied assignment PDF (pages 4–9).

## Run in MySQL Workbench (MySQL Server 8.0 or later)

1. Extract this ZIP and connect to your local MySQL server in Workbench.
2. If you already have a `world` schema with data you need, back it up first. The supplied `world.sql` **drops and recreates** the entire `world` database, including existing audit history.
3. Open `world.sql` using File > Open SQL Script. Execute the entire script using the lightning-bolt button (Ctrl+Shift+Enter on Windows). Do this only once for a fresh setup.
4. Open `Sapphire_IQ_SQL_Solution.sql`. Execute the full script, or select a task and execute it individually. Execute Objective 5 and 6 definitions as complete blocks including their DELIMITER directives.
5. View results in the result grids. For stored procedures, edit and execute the example CALL statements to select another continent or country.
6. The audit demonstration changes Mumbai (city ID 1024) from 10,500,000 to 10,501,000 and commits the change. This is synthetic test data, not a real population update. Re-running the solution does not repeat this change unless the original value has been restored. The audit table is retained on reruns.

Required privileges: SELECT, CREATE, UPDATE, INSERT, CREATE ROUTINE, ALTER ROUTINE, EXECUTE, TRIGGER and appropriate privileges to import the database. The source import also requires database DROP/CREATE privileges. Workbench's default maximum result row display may truncate large grids; CSV files contain complete validation results.

## Files

- `world.sql`: unchanged source database dump.
- `Sapphire_IQ_SQL_Solution.sql`: all 24 tasks, numbered and commented.
- `Sapphire_IQ_Project_Report.pdf`: results and business insights organized by objective.
- `results/`: 22 complete CSV exports for result-producing tasks. Tasks 6.1 and 6.2 are definitions rather than result sets.
- `validation_summary.json`: counts and up to 10 sample rows per result-producing task.

## Assumptions and validation

- Task 1.2: “first 10” means alphabetical country name, with country code as a tie-breaker.
- Task 2.3: language data is recorded at country level, not city level. Joining produces country-city-language combinations and does not prove a language is spoken in a particular city.
- Country counts include all territories and zero-population records in the source.
- Task 4.2 uses ROW_NUMBER, breaking population ties by country code, with a maximum of five records per continent.
- Task 4.3 returns NULL for zero-population continents, where the share is undefined.
- Task 5.3 includes countries with zero recorded official languages. Task 5.1 and 5.4 use Asia in the example; Task 5.2 uses India.
- All source INSERT records were loaded into SQLite 3.46 for local validation. All 16 analytical queries and the four procedure query bodies were executed; equivalent audit logic was tested for a real change, an unchanged update, and a repeated demonstration. No MySQL server was available in this environment, so the MySQL procedure and trigger definitions themselves still need to be executed in Workbench. MySQL collation, numeric formatting, and timestamps may differ from the supplied SQLite validation exports.
- CSVs represent a fresh import; the audit CSV timestamp is from the local validation run. Queries for objectives 1–5 run before the synthetic change.
- These are historical sample database figures, not current demographic statistics.
