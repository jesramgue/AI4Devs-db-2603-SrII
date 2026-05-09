# Title
## Index

## PROMPT 1 - Preparing the environment following the README.md
Follow the First steps and prepare the environment

> NOTE FOR AI4DEVS: Connecting with the user and password in Docker has changed somewhat, but by inspecting Docker, you can locate the credentials.
![Credentials from Docker](image.png)

> After that, the connection with pgAdmin was successful:
![pgAdmin Connection - Query example](image-1.png)


## PROMPT 1 - RESPONSE
~~~text
I’m checking the repo’s run/install surface first so I can prepare the environment with the minimum necessary steps and catch any missing prerequisites early.

The environment is prepared.

I installed backend and frontend dependencies, built both apps, started Postgres with Docker, created and applied the initial Prisma migration, and started both servers. I also verified the live endpoints: backend responds at `http://localhost:3010/` and the frontend dev server responds at `http://localhost:3000/`.

One local adjustment was necessary: port `5432` was already occupied by another running Docker Postgres container on your machine, so I changed this repo’s database port to `5433` in the root .env. Prisma was then initialized successfully against `localhost:5433`, and the initial migration was generated under the backend Prisma migrations folder.

Current state:
- Backend running on `3010`
- Frontend running on `3000`
- Project Postgres running on `5433`

Repo changes from setup:
- .env updated to use `DB_PORT=5433`
- package-lock.json updated by `npm install`
- Initial Prisma migration created
- There was already an unrelated untracked prompts path in the workspace

If you want, next steps are:
1. I can stop the running frontend/backend terminals and leave only the database up.
2. I can test the candidate creation flow against the API and UI.
3. I can clean up the setup warnings, especially the frontend CRA/Babel warning and the unused import lint warning.
~~~

## PROMPT 2 - Create a Mermaid erDiagram from the current code
> NOTE FOR AI4DEVS: I would like to review the current ER Model first to understand the starting point, which will help me later assess any changes proposed by the AI.

You are a senior Database Architect specialized in PostgreSQL, Prisma, and data modeling documentation.

Goal:
Generate an accurate Mermaid `erDiagram` for this project, using the codebase as the primary source of truth and the live database as secondary verification.

Context:
- Tech stack: PostgreSQL + Prisma
- DB host: localhost
- DB port: 5433
- DB user: LTIdbUser
- DB password: D1ymf8wyQEGthFR1E9xhCq
- DB name: LTIdb

Requirements:
1. Source of truth priority:
   - First: `backend/prisma/schema.prisma`
   - Then: Prisma migrations in `backend/prisma/migrations/**`
   - Finally: inspect live PostgreSQL metadata if needed to resolve ambiguities.
2. Output only one final Mermaid `erDiagram` code block, ready to paste into Markdown.
3. Include all entities/tables and relationship cardinalities.
4. Include primary keys, foreign keys, unique constraints, and main scalar fields (type + nullability when inferable).
5. Reflect naming exactly as implemented (table/model names and relation names where relevant).
6. If Prisma model names differ from SQL table names, preserve DB table names in the diagram and add a concise note after the diagram.
7. Do not invent entities or relationships. If something is uncertain, add an "Assumptions" section with short bullets.
8. Validate Mermaid syntax correctness before finalizing.

Process you must follow:
- Step A: Parse Prisma schema models, `@id`, `@@id`, `@unique`, `@@unique`, `@relation`, `@map`, `@@map`.
- Step B: Cross-check with migrations SQL (`CREATE TABLE`, `ALTER TABLE`, `FOREIGN KEY`, indexes, constraints).
- Step C: (Optional) verify against PostgreSQL system catalogs if discrepancies exist.
- Step D: Produce final Mermaid diagram with clear cardinalities:
  - `||--||` one-to-one
  - `||--o{` one-to-many
  - `}o--o{` many-to-many (explicit join table if present)

Output format:
1. `## ER Diagram`
2. Mermaid code block only (` ```mermaid ... ``` `)
3. `## Assumptions` (only if needed)
4. `## Validation Notes` (brief: what source(s) were used and if any conflicts were found)

Quality bar:
- The diagram must be complete enough for onboarding a backend engineer.
- Favor correctness over verbosity.
- No explanatory prose outside the required sections.

## PROMPT 2 - RESPONSE
~~~
## ER Diagram

```mermaid
erDiagram
    Candidate {
        int id PK
        varchar(100) firstName
        varchar(100) lastName
        varchar(255) email UK
        varchar(15) phone "nullable"
        varchar(100) address "nullable"
    }

    Education {
        int id PK
        varchar(100) institution
        varchar(250) title
        timestamp startDate
        timestamp endDate "nullable"
        int candidateId FK
    }

    WorkExperience {
        int id PK
        varchar(100) company
        varchar(100) position
        varchar(200) description "nullable"
        timestamp startDate
        timestamp endDate "nullable"
        int candidateId FK
    }

    Resume {
        int id PK
        varchar(500) filePath
        varchar(50) fileType
        timestamp uploadDate
        int candidateId FK
    }

    Candidate ||--o{ Education : "has"
    Candidate ||--o{ WorkExperience : "has"
    Candidate ||--o{ Resume : "has"
```

## Validation Notes

- **Step A — Prisma schema** (`backend/prisma/schema.prisma`): four models — `Candidate`, `Education`, `WorkExperience`, `Resume`. No `@map` / `@@map` directives found, so Prisma model names equal PostgreSQL table names verbatim.
- **Step B — Migration SQL** (`20260509095300_init/migration.sql`): schema and migration are fully in sync — same columns, types, and lengths. `UNIQUE INDEX "Candidate_email_key"` confirms the `@unique` on `email`. All three FK constraints use `ON DELETE RESTRICT ON UPDATE CASCADE`.
- **Step C — Live DB**: not required; schema and migration were consistent with no ambiguities.
- No conflicts found between any sources.
~~~

## PROMPT 3 - Review and Optimization of Existing Structures and Plan Migration
> NOTE FOR AI4DEVS: Rather than using the model proposed in the exercise, I would like to normalize and enhance it as outlined in the lesson content.
You are a principal Database Architect with deep expertise in PostgreSQL, Prisma, relational normalization, and production schema tuning.

Objective:
Audit and optimize the ER model below using evidence from the real database, then produce an actionable redesign plan with SQL-ready recommendations.

Database context:
- Engine: PostgreSQL
- ORM context: Prisma-compatible conventions
- Host: localhost
- Port: 5433
- User: LTIdbUser
- Password: D1ymf8wyQEGthFR1E9xhCq
- Database: LTIdb

ER model under review:
```mermaid
erDiagram
     COMPANY {
         int id PK
         string name
     }
     EMPLOYEE {
         int id PK
         int company_id FK
         string name
         string email
         string role
         boolean is_active
     }
     POSITION {
         int id PK
         int company_id FK
         int interview_flow_id FK
         string title
         text description
         string status
         boolean is_visible
         string location
         text job_description
         text requirements
         text responsibilities
         numeric salary_min
         numeric salary_max
         string employment_type
         text benefits
         text company_description
         date application_deadline
         string contact_info
     }
     INTERVIEW_FLOW {
         int id PK
         string description
     }
     INTERVIEW_STEP {
         int id PK
         int interview_flow_id FK
         int interview_type_id FK
         string name
         int order_index
     }
     INTERVIEW_TYPE {
         int id PK
         string name
         text description
     }
     CANDIDATE {
         int id PK
         string firstName
         string lastName
         string email
         string phone
         string address
     }
     APPLICATION {
         int id PK
         int position_id FK
         int candidate_id FK
         date application_date
         string status
         text notes
     }
     INTERVIEW {
         int id PK
         int application_id FK
         int interview_step_id FK
         int employee_id FK
         date interview_date
         string result
         int score
         text notes
     }

     COMPANY ||--o{ EMPLOYEE : employs
     COMPANY ||--o{ POSITION : offers
     POSITION ||--|| INTERVIEW_FLOW : assigns
     INTERVIEW_FLOW ||--o{ INTERVIEW_STEP : contains
     INTERVIEW_STEP ||--|| INTERVIEW_TYPE : uses
     POSITION ||--o{ APPLICATION : receives
     CANDIDATE ||--o{ APPLICATION : submits
     APPLICATION ||--o{ INTERVIEW : has
     INTERVIEW ||--|| INTERVIEW_STEP : consists_of
     EMPLOYEE ||--o{ INTERVIEW : conducts
```

Mandatory analysis scope:
1. Redundancy detection with evidence
- Identify redundant entities, columns, and duplicated business concepts.
- Validate each redundancy claim using real data profiling queries.
- Include row counts, distinct counts, null ratios, duplication ratios, and overlap checks.
- Do not speculate. Every finding must cite query evidence.

2. Normalization review up to 3NF
- Assess 1NF, 2NF, and 3NF compliance table by table.
- For each violation, explain:
  - Functional dependency involved
  - Why it violates the target normal form
  - Minimal schema change to fix it
- Provide a normalized target design that preserves current business intent.

3. Index strategy from workload evidence
- Use pg_stat_statements to identify high-cost and high-frequency queries.
- Recommend indexes for joins, filters, sorting, and selective predicates.
- For each index recommendation include:
  - Target table and columns
  - Index type (btree, partial, composite, etc.)
  - Why this index helps the observed workload
  - Expected tradeoff (write overhead, storage)
- Avoid duplicate or low-value indexes.

4. Relationship and FK integrity checks
- Identify missing foreign keys and undefined relationships.
- Detect cardinality mismatches between model intent and likely data usage.
- Suggest FK constraints, uniqueness constraints, and check constraints needed for integrity.
- Highlight risky nullable FKs and cascade policies to review.

Execution rules:
- Use this source priority:
  1. Live PostgreSQL metadata and data
  2. Existing Prisma schema and migrations if available
  3. ER diagram assumptions only when data is unavailable
- If a required extension is unavailable (for example pg_stat_statements), state exactly what is missing and provide fallback SQL analysis.
- Never invent table/column names not present in the provided model unless clearly marked as proposed design.

Required SQL introspection checklist:
- Schema metadata: information_schema and pg_catalog for tables, columns, keys, constraints, indexes
- Data profiling: counts, distinctness, null density, duplicate groups, outlier checks
- Workload: pg_stat_statements (calls, total_exec_time, mean_exec_time, rows, query text)
- Index usage: pg_stat_user_indexes and pg_statio_user_indexes

Output format:
1. Executive Summary
- Top 5 risks/opportunities ranked by impact

2. Findings with Evidence
- One item per finding
- Severity: Critical, High, Medium, Low
- Evidence: include SQL used and summarized result values
- Impact: data quality, performance, maintainability

3. 3NF Normalization Plan
- Current issue
- Target structure
- Migration path with minimal disruption

4. Index Recommendations
- Prioritized list with CREATE INDEX statements
- Mark quick wins vs longer-term changes

5. Missing Relationships and Constraints
- Proposed FK and constraint DDL
- Notes on cascade/update behavior

6. Proposed Optimized ER Diagram
- Provide a revised Mermaid erDiagram reflecting approved improvements

7. Safe Migration Plan
- Ordered DDL steps
- Backfill/update scripts if needed
- Rollback considerations

## PROMPT 3 - RESPONSE

## 1. Executive Summary
1. Critical: The reviewed ER model is not implemented in the live database (only Candidate-domain tables exist), so redundancy and 3NF claims for COMPANY/POSITION/APPLICATION/etc cannot be validated with real data yet.
2. High: Workload-based tuning is blocked because pg_stat_statements is not installed.
3. Medium: Current dataset is too small (1 candidate, 0 child rows) for statistically meaningful redundancy and selectivity analysis.
4. Medium: Existing child-table foreign keys lack supporting FK indexes, which can degrade join/delete/update performance as data grows.
5. Medium: The target ER model uses free-text status/type fields and mixed descriptive columns (for example POSITION.description + POSITION.job_description), creating likely 3NF and consistency risks in production.

## 2. Findings with Evidence

### Finding 1
- Severity: Critical
- Finding: Target ER entities are missing from live schema.
- Evidence SQL:
~~~sql
SELECT table_schema, table_name
FROM information_schema.tables
WHERE table_schema='public' AND table_type='BASE TABLE'
ORDER BY table_name;
~~~
- Result summary:
  - Present tables: Candidate, Education, Resume, WorkExperience, _prisma_migrations
- Evidence SQL:
~~~sql
WITH expected(name) AS (
  VALUES ('company'),('employee'),('position'),
         ('interview_flow'),('interview_step'),('interview_type'),
         ('candidate'),('application'),('interview')
)
SELECT e.name AS expected_entity,
       CASE WHEN t.table_name IS NULL THEN 'missing' ELSE 'present' END AS status,
       t.table_name AS matched_table
FROM expected e
LEFT JOIN information_schema.tables t
  ON t.table_schema='public' AND lower(t.table_name)=e.name
ORDER BY e.name;
~~~
- Result summary:
  - Present: candidate -> Candidate
  - Missing: company, employee, position, interview_flow, interview_step, interview_type, application, interview
- Impact:
  - Data quality: cannot validate redundancy/normal forms on most model entities.
  - Maintainability: ER documentation and physical schema are currently misaligned.

### Finding 2
- Severity: High
- Finding: Workload introspection unavailable.
- Evidence SQL:
~~~sql
SELECT extname, extversion
FROM pg_extension
WHERE extname='pg_stat_statements';

SELECT EXISTS (
  SELECT 1 FROM pg_class WHERE relname='pg_stat_statements'
) AS has_view;
~~~
- Result summary:
  - Extension rows: 0
  - has_view: false
- Impact:
  - Performance: no evidence-based ranking of high-cost/high-frequency queries yet.

### Finding 3
- Severity: Medium
- Finding: Data profile is currently too sparse for robust redundancy checks.
- Evidence SQL:
~~~sql
SELECT relname AS table_name, n_live_tup::bigint AS estimated_rows
FROM pg_stat_user_tables
ORDER BY relname;
~~~
- Result summary:
  - Candidate: 1
  - Education: 0
  - WorkExperience: 0
  - Resume: 0
- Evidence SQL:
~~~sql
SELECT COUNT(*) AS candidate_rows,
       COUNT(DISTINCT email) AS distinct_email,
       COUNT(*) - COUNT(DISTINCT email) AS duplicate_email_rows,
       ROUND(100.0 * SUM(CASE WHEN phone IS NULL THEN 1 ELSE 0 END) / NULLIF(COUNT(*),0),2) AS phone_null_pct,
       ROUND(100.0 * SUM(CASE WHEN address IS NULL THEN 1 ELSE 0 END) / NULLIF(COUNT(*),0),2) AS address_null_pct
FROM "Candidate";
~~~
- Result summary:
  - candidate_rows=1, duplicate_email_rows=0, phone/address null ratio 0.00%
- Impact:
  - Data quality: duplication/null-pattern findings are not yet representative.

### Finding 4
- Severity: Medium
- Finding: Existing FK columns are not indexed.
- Evidence SQL:
~~~sql
SELECT schemaname, tablename, indexname, indexdef
FROM pg_indexes
WHERE schemaname='public'
ORDER BY tablename, indexname;
~~~
- Result summary:
  - Only PK indexes plus Candidate_email_key exist.
  - No index on Education(candidateId), WorkExperience(candidateId), Resume(candidateId).
- Evidence SQL:
~~~sql
SELECT conrelid::regclass AS table_name, conname AS fk_name, a.attname AS fk_column,
       confrelid::regclass AS ref_table
FROM pg_constraint c
JOIN pg_attribute a
  ON a.attrelid = c.conrelid AND a.attnum = c.conkey[1]
WHERE c.contype='f' AND c.connamespace='public'::regnamespace
ORDER BY table_name, fk_name;
~~~
- Result summary:
  - FK columns confirmed: Education.candidateId, WorkExperience.candidateId, Resume.candidateId
- Impact:
  - Performance: FK joins and parent-key updates/deletes will scale poorly without FK indexes.

### Finding 5
- Severity: Medium
- Finding: Existing FK policies are RESTRICT on delete; this is safe but can block operational deletes.
- Evidence SQL:
~~~sql
SELECT conrelid::regclass AS table_name, conname AS fk_name,
       CASE confdeltype WHEN 'r' THEN 'RESTRICT' WHEN 'c' THEN 'CASCADE'
                        WHEN 'n' THEN 'SET NULL' WHEN 'a' THEN 'NO ACTION'
                        WHEN 'd' THEN 'SET DEFAULT' END AS on_delete,
       CASE confupdtype WHEN 'r' THEN 'RESTRICT' WHEN 'c' THEN 'CASCADE'
                        WHEN 'n' THEN 'SET NULL' WHEN 'a' THEN 'NO ACTION'
                        WHEN 'd' THEN 'SET DEFAULT' END AS on_update
FROM pg_constraint
WHERE contype='f' AND connamespace='public'::regnamespace
ORDER BY conrelid::regclass::text, conname;
~~~
- Result summary:
  - All 3 FKs: ON DELETE RESTRICT, ON UPDATE CASCADE
- Impact:
  - Maintainability: deletion workflows must explicitly clean children first, or soft-delete strategy should be standardized.

---

## 3. 3NF Normalization Plan

### Current issue
- The target ER model (COMPANY, EMPLOYEE, POSITION, etc.) is not physically present, so 3NF validation cannot be executed empirically on those tables.
- In the proposed model, likely 3NF risk points are:
  - Repeated business vocabularies as free-text: role, status, employment_type, result.
  - Potential conceptual overlap: POSITION.description vs POSITION.job_description.
  - Company attributes inside POSITION (company_description) that depend on company, not position.

### Target structure (proposed design)
- Keep core entities: COMPANY, EMPLOYEE, POSITION, INTERVIEW_FLOW, INTERVIEW_STEP, INTERVIEW_TYPE, CANDIDATE, APPLICATION, INTERVIEW.
- Normalize business vocabularies into lookup tables:
  - EMPLOYEE_ROLE, POSITION_STATUS, EMPLOYMENT_TYPE, APPLICATION_STATUS, INTERVIEW_RESULT.
- Move company_description from POSITION to COMPANY.
- Keep one canonical long-description field for POSITION (for example job_description) and remove duplicate semantic field.
- Enforce unique and FD-driven constraints:
  - EMPLOYEE.email unique
  - CANDIDATE.email unique
  - INTERVIEW_STEP unique (interview_flow_id, order_index)
  - Optional uniqueness for APPLICATION(candidate_id, position_id) if business rule allows only one active application.

### Minimal-disruption migration path
1. Create new normalized tables and lookup tables.
2. Add new FK columns to existing target tables (if already created in future).
3. Backfill lookup IDs from existing text fields.
4. Add FK constraints and check constraints.
5. Switch application reads/writes.
6. Deprecate old text columns after validation window.

---

## 4. Index Recommendations

### Quick wins (current live schema)
1. FK index on Education
~~~sql
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_education_candidate_id
ON "Education" ("candidateId");
~~~
- Why: speeds joins and parent-key maintenance checks.
- Tradeoff: extra write I/O and index storage.

2. FK index on WorkExperience
~~~sql
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_workexperience_candidate_id
ON "WorkExperience" ("candidateId");
~~~
- Why: same as above.
- Tradeoff: extra write/storage overhead.

3. FK index on Resume
~~~sql
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_resume_candidate_id
ON "Resume" ("candidateId");
~~~
- Why: same as above.
- Tradeoff: extra write/storage overhead.

### Longer-term (for the proposed ER model once implemented)
4. Join-path indexes
~~~sql
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_employee_company_id ON employee(company_id);
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_position_company_id ON position(company_id);
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_position_interview_flow_id ON position(interview_flow_id);
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_application_position_id ON application(position_id);
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_application_candidate_id ON application(candidate_id);
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_interview_application_id ON interview(application_id);
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_interview_step_id ON interview(interview_step_id);
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_interview_employee_id ON interview(employee_id);
~~~

5. Uniqueness and sequencing
~~~sql
CREATE UNIQUE INDEX CONCURRENTLY IF NOT EXISTS uq_employee_email ON employee(email);
CREATE UNIQUE INDEX CONCURRENTLY IF NOT EXISTS uq_candidate_email ON candidate(email);
CREATE UNIQUE INDEX CONCURRENTLY IF NOT EXISTS uq_interview_step_flow_order
ON interview_step(interview_flow_id, order_index);
~~~

### Workload prerequisite
- Install and enable workload stats:
~~~sql
CREATE EXTENSION IF NOT EXISTS pg_stat_statements;
~~~
- Then re-rank index priority by calls, total_exec_time, mean_exec_time.

---

## 5. Missing Relationships and Constraints

### In live schema today
- Relationships among Candidate/Education/WorkExperience/Resume are defined.
- Missing optimization constraints:
  - FK-supporting indexes on candidateId columns (see above).

### In proposed ER model (not yet implemented in DB)
Add FK constraints:
~~~sql
ALTER TABLE employee
  ADD CONSTRAINT fk_employee_company
  FOREIGN KEY (company_id) REFERENCES company(id) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE position
  ADD CONSTRAINT fk_position_company
  FOREIGN KEY (company_id) REFERENCES company(id) ON DELETE RESTRICT ON UPDATE CASCADE,
  ADD CONSTRAINT fk_position_interview_flow
  FOREIGN KEY (interview_flow_id) REFERENCES interview_flow(id) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE interview_step
  ADD CONSTRAINT fk_step_flow
  FOREIGN KEY (interview_flow_id) REFERENCES interview_flow(id) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT fk_step_type
  FOREIGN KEY (interview_type_id) REFERENCES interview_type(id) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE application
  ADD CONSTRAINT fk_application_position
  FOREIGN KEY (position_id) REFERENCES position(id) ON DELETE RESTRICT ON UPDATE CASCADE,
  ADD CONSTRAINT fk_application_candidate
  FOREIGN KEY (candidate_id) REFERENCES candidate(id) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE interview
  ADD CONSTRAINT fk_interview_application
  FOREIGN KEY (application_id) REFERENCES application(id) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT fk_interview_step
  FOREIGN KEY (interview_step_id) REFERENCES interview_step(id) ON DELETE RESTRICT ON UPDATE CASCADE,
  ADD CONSTRAINT fk_interview_employee
  FOREIGN KEY (employee_id) REFERENCES employee(id) ON DELETE RESTRICT ON UPDATE CASCADE;
~~~

Add integrity checks:
~~~sql
ALTER TABLE position
  ADD CONSTRAINT chk_salary_range CHECK (salary_min IS NULL OR salary_max IS NULL OR salary_min <= salary_max);

ALTER TABLE interview
  ADD CONSTRAINT chk_interview_score CHECK (score IS NULL OR score BETWEEN 0 AND 100);
~~~

---

## 6. Proposed Optimized ER Diagram
```mermaid
erDiagram
    COMPANY {
        int id PK
        string name UK
        text company_description
    }

    EMPLOYEE {
        int id PK
        int company_id FK
        int role_id FK
        string name
        string email UK
        boolean is_active
    }

    EMPLOYEE_ROLE {
        int id PK
        string code UK
        string description
    }

    POSITION {
        int id PK
        int company_id FK
        int interview_flow_id FK
        int status_id FK
        int employment_type_id FK
        string title
        text job_description
        boolean is_visible
        string location
        numeric salary_min
        numeric salary_max
        date application_deadline
        string contact_info
    }

    POSITION_STATUS {
        int id PK
        string code UK
        string description
    }

    EMPLOYMENT_TYPE {
        int id PK
        string code UK
        string description
    }

    INTERVIEW_FLOW {
        int id PK
        string description
    }

    INTERVIEW_STEP {
        int id PK
        int interview_flow_id FK
        int interview_type_id FK
        string name
        int order_index
    }

    INTERVIEW_TYPE {
        int id PK
        string name UK
        text description
    }

    CANDIDATE {
        int id PK
        string firstName
        string lastName
        string email UK
        string phone
        string address
    }

    APPLICATION {
        int id PK
        int position_id FK
        int candidate_id FK
        int status_id FK
        date application_date
        text notes
    }

    APPLICATION_STATUS {
        int id PK
        string code UK
        string description
    }

    INTERVIEW {
        int id PK
        int application_id FK
        int interview_step_id FK
        int employee_id FK
        int result_id FK
        date interview_date
        int score
        text notes
    }

    INTERVIEW_RESULT {
        int id PK
        string code UK
        string description
    }

    COMPANY ||--o{ EMPLOYEE : employs
    EMPLOYEE_ROLE ||--o{ EMPLOYEE : classifies
    COMPANY ||--o{ POSITION : offers
    POSITION_STATUS ||--o{ POSITION : classifies
    EMPLOYMENT_TYPE ||--o{ POSITION : classifies
    INTERVIEW_FLOW ||--o{ POSITION : reused_by
    INTERVIEW_FLOW ||--o{ INTERVIEW_STEP : contains
    INTERVIEW_TYPE ||--o{ INTERVIEW_STEP : uses
    POSITION ||--o{ APPLICATION : receives
    CANDIDATE ||--o{ APPLICATION : submits
    APPLICATION_STATUS ||--o{ APPLICATION : classifies
    APPLICATION ||--o{ INTERVIEW : has
    INTERVIEW_STEP ||--o{ INTERVIEW : consists_of
    EMPLOYEE ||--o{ INTERVIEW : conducts
    INTERVIEW_RESULT ||--o{ INTERVIEW : classifies
```

---

## 7. Safe Migration Plan

1. Pre-migration
- Take logical backup.
- Capture baseline metrics (table sizes, query latency).

2. Introduce additive changes
- Create lookup tables.
- Add nullable FK columns to target business tables.
- Add non-blocking indexes concurrently.

3. Backfill
- Populate lookup tables from distinct text values.
- Update FK columns from lookup mappings.
- Validate unmatched or dirty values into audit table.

4. Enforce constraints
- Add FK/check/unique constraints as NOT VALID where possible.
- Validate constraints online.
- Switch app logic to write normalized columns.

5. Cleanup
- Drop deprecated text columns only after read path migration and reconciliation.

6. Rollback
- Keep old columns until post-cutover validation completes.
- If rollback required: disable new write path, revert to old columns, keep additive structures for retry.

If you want, I can run a second pass that generates a single executable migration script (ordered for minimal lock time) tailored to PostgreSQL 18 and Prisma migration workflows.

## PROMPT 4 - Generate Prima.schema update and SQL migration
> NOTE FOR AI4DEVS: The new proposed model is impressive, offering greater granularity for position types, employment status, interview type, employee role, and application status. While this approach may reduce data consumption, it could require more joins.

You are a senior PostgreSQL + Prisma migration engineer.

Goal:
Apply the approved database redesign to the project by updating schema.prisma and generating a SQL migration in migrations so the database update is fully reproducible.

Context:

The redesign decisions were already approved.
Implement only those approved changes.
Keep backward compatibility where possible and avoid destructive operations unless explicitly required.
What you must do:

Update the Prisma data model in schema.prisma to reflect the approved final structure.
Create a new migration folder under migrations containing a migration.sql that applies the same changes at the SQL level.
Ensure Prisma schema and SQL migration are consistent (tables, columns, types, nullability, PK/FK, unique constraints, indexes, defaults, on delete/on update actions).
If data movement/backfill is needed, include safe SQL statements in migration.sql.
If any change is risky (drop/rename/type cast), include a safe strategy (add-copy-swap pattern, transactional steps when possible).

Output format:
Section 1: Summary of applied schema changes
Section 2: Final content for schema.prisma
Section 3: New migration file path and full migration.sql content
Section 4: Verification checklist with exact commands to validate
Section 5: Rollback notes and risk flags
Hard requirements:

Do not leave placeholder text.
Do not skip SQL details.
Do not produce pseudocode.
Keep naming aligned with current project conventions.
Make the migration deterministic and idempotency-safe where practical.
If any requirement is ambiguous, state assumptions explicitly before final output.

Verification expectations:
Prisma validates successfully.
Migration applies cleanly on a fresh database.
Migration also works on an existing database with current data (or clearly documents required preconditions).

## PROMPT 4 - RESPONSE
## Section 1: Summary of applied schema changes

Assumptions:
- The approved redesign is the normalized hiring-domain structure agreed in the prior review (Company, Employee, Position, InterviewFlow, InterviewStep, InterviewType, Application, Interview plus lookup tables).
- Existing Candidate-domain tables must remain intact for backward compatibility.
- Migration precondition for fresh environments: the existing init migration has already been applied before this redesign migration.

Applied changes:
- Kept existing models: Candidate, Education, WorkExperience, Resume.
- Extended Candidate with applications relation.
- Added FK indexes to existing child tables:
  - Education(candidateId)
  - WorkExperience(candidateId)
  - Resume(candidateId)
- Added new normalized models:
  - Company
  - EmployeeRole
  - Employee
  - PositionStatus
  - EmploymentType
  - InterviewFlow
  - InterviewType
  - InterviewStep
  - Position
  - ApplicationStatus
  - Application
  - InterviewResult
  - Interview
- Added required PK/FK/unique/index definitions and referential actions:
  - Mostly ON DELETE RESTRICT / ON UPDATE CASCADE
  - InterviewStep -> InterviewFlow uses ON DELETE CASCADE
  - Interview -> Application uses ON DELETE CASCADE
- Added data integrity checks at SQL level:
  - Position salary range check
  - Interview score range check
- Added idempotent seed data for lookup tables using INSERT ... ON CONFLICT DO NOTHING.
- No destructive operations (no drop/rename/type-rewrite of existing objects).

## Section 2: Final content for schema.prisma

```prisma
// This is your Prisma schema file,
// learn more about it in the docs: https://pris.ly/d/prisma-schema

// Looking for ways to speed up your queries, or scale easily with your serverless or edge functions?
// Try Prisma Accelerate: https://pris.ly/cli/accelerate-init

generator client {
  provider      = "prisma-client-js"
  binaryTargets = ["native", "debian-openssl-3.0.x"]
}

datasource db {
  provider = "postgresql"
  url      = env("DATABASE_URL")
}

model Candidate {
  id                Int               @id @default(autoincrement())
  firstName         String            @db.VarChar(100)
  lastName          String            @db.VarChar(100)
  email             String            @unique @db.VarChar(255)
  phone             String?           @db.VarChar(15)
  address           String?           @db.VarChar(100)
  educations        Education[]
  workExperiences   WorkExperience[]
  resumes           Resume[]
  applications      Application[]
}

model Education {
  id            Int       @id @default(autoincrement())
  institution   String    @db.VarChar(100)
  title         String    @db.VarChar(250)
  startDate     DateTime
  endDate       DateTime?
  candidateId   Int
  candidate     Candidate @relation(fields: [candidateId], references: [id], onDelete: Restrict, onUpdate: Cascade)

  @@index([candidateId])
}

model WorkExperience {
  id          Int       @id @default(autoincrement())
  company     String    @db.VarChar(100)
  position    String    @db.VarChar(100)
  description String?   @db.VarChar(200)
  startDate   DateTime
  endDate     DateTime?
  candidateId Int
  candidate   Candidate @relation(fields: [candidateId], references: [id], onDelete: Restrict, onUpdate: Cascade)

  @@index([candidateId])
}

model Resume {
  id          Int       @id @default(autoincrement())
  filePath    String    @db.VarChar(500)
  fileType    String    @db.VarChar(50)
  uploadDate  DateTime
  candidateId Int
  candidate   Candidate @relation(fields: [candidateId], references: [id], onDelete: Restrict, onUpdate: Cascade)

  @@index([candidateId])
}

model Company {
  id                 Int        @id @default(autoincrement())
  name               String     @unique @db.VarChar(150)
  companyDescription String?    @db.Text
  employees          Employee[]
  positions          Position[]
}

model EmployeeRole {
  id          Int        @id @default(autoincrement())
  code        String     @unique @db.VarChar(50)
  description String?    @db.VarChar(255)
  employees   Employee[]
}

model Employee {
  id         Int          @id @default(autoincrement())
  companyId  Int
  roleId     Int
  name       String       @db.VarChar(150)
  email      String       @unique @db.VarChar(255)
  isActive   Boolean      @default(true)
  company    Company      @relation(fields: [companyId], references: [id], onDelete: Restrict, onUpdate: Cascade)
  role       EmployeeRole @relation(fields: [roleId], references: [id], onDelete: Restrict, onUpdate: Cascade)
  interviews Interview[]

  @@index([companyId])
  @@index([roleId])
}

model PositionStatus {
  id          Int        @id @default(autoincrement())
  code        String     @unique @db.VarChar(50)
  description String?    @db.VarChar(255)
  positions   Position[]
}

model EmploymentType {
  id          Int        @id @default(autoincrement())
  code        String     @unique @db.VarChar(50)
  description String?    @db.VarChar(255)
  positions   Position[]
}

model InterviewFlow {
  id          Int             @id @default(autoincrement())
  description String          @db.VarChar(255)
  positions   Position[]
  steps       InterviewStep[]
}

model InterviewType {
  id          Int             @id @default(autoincrement())
  name        String          @unique @db.VarChar(100)
  description String?         @db.Text
  steps       InterviewStep[]
}

model InterviewStep {
  id              Int           @id @default(autoincrement())
  interviewFlowId Int
  interviewTypeId Int
  name            String        @db.VarChar(100)
  orderIndex      Int
  interviewFlow   InterviewFlow @relation(fields: [interviewFlowId], references: [id], onDelete: Cascade, onUpdate: Cascade)
  interviewType   InterviewType @relation(fields: [interviewTypeId], references: [id], onDelete: Restrict, onUpdate: Cascade)
  interviews      Interview[]

  @@unique([interviewFlowId, orderIndex])
  @@index([interviewFlowId])
  @@index([interviewTypeId])
}

model Position {
  id                  Int            @id @default(autoincrement())
  companyId           Int
  interviewFlowId     Int
  statusId            Int
  employmentTypeId    Int
  title               String         @db.VarChar(150)
  jobDescription      String?        @db.Text
  isVisible           Boolean        @default(true)
  location            String?        @db.VarChar(150)
  salaryMin           Decimal?       @db.Decimal(12, 2)
  salaryMax           Decimal?       @db.Decimal(12, 2)
  applicationDeadline DateTime?      @db.Date
  contactInfo         String?        @db.VarChar(255)
  company             Company        @relation(fields: [companyId], references: [id], onDelete: Restrict, onUpdate: Cascade)
  interviewFlow       InterviewFlow  @relation(fields: [interviewFlowId], references: [id], onDelete: Restrict, onUpdate: Cascade)
  status              PositionStatus @relation(fields: [statusId], references: [id], onDelete: Restrict, onUpdate: Cascade)
  employmentType      EmploymentType @relation(fields: [employmentTypeId], references: [id], onDelete: Restrict, onUpdate: Cascade)
  applications        Application[]

  @@index([companyId])
  @@index([interviewFlowId])
  @@index([statusId])
  @@index([employmentTypeId])
}

model ApplicationStatus {
  id           Int           @id @default(autoincrement())
  code         String        @unique @db.VarChar(50)
  description  String?       @db.VarChar(255)
  applications Application[]
}

model Application {
  id              Int               @id @default(autoincrement())
  positionId      Int
  candidateId     Int
  statusId        Int
  applicationDate DateTime          @db.Date
  notes           String?           @db.Text
  position        Position          @relation(fields: [positionId], references: [id], onDelete: Restrict, onUpdate: Cascade)
  candidate       Candidate         @relation(fields: [candidateId], references: [id], onDelete: Restrict, onUpdate: Cascade)
  status          ApplicationStatus @relation(fields: [statusId], references: [id], onDelete: Restrict, onUpdate: Cascade)
  interviews      Interview[]

  @@index([positionId])
  @@index([candidateId])
  @@index([statusId])
}

model InterviewResult {
  id          Int         @id @default(autoincrement())
  code        String      @unique @db.VarChar(50)
  description String?     @db.VarChar(255)
  interviews  Interview[]
}

model Interview {
  id              Int             @id @default(autoincrement())
  applicationId   Int
  interviewStepId Int
  employeeId      Int
  resultId        Int
  interviewDate   DateTime        @db.Date
  score           Int?
  notes           String?         @db.Text
  application     Application     @relation(fields: [applicationId], references: [id], onDelete: Cascade, onUpdate: Cascade)
  interviewStep   InterviewStep   @relation(fields: [interviewStepId], references: [id], onDelete: Restrict, onUpdate: Cascade)
  employee        Employee        @relation(fields: [employeeId], references: [id], onDelete: Restrict, onUpdate: Cascade)
  result          InterviewResult @relation(fields: [resultId], references: [id], onDelete: Restrict, onUpdate: Cascade)

  @@index([applicationId])
  @@index([interviewStepId])
  @@index([employeeId])
  @@index([resultId])
}
```

## Section 3: New migration file path and full migration.sql content

Path: migration.sql

```sql
-- Additive, backward-compatible redesign migration
-- Safe to run on top of the current schema; avoids destructive changes.

-- ---------------------------------------------------------------------
-- 1) Core normalized tables
-- ---------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS "Company" (
    "id" SERIAL NOT NULL,
    "name" VARCHAR(150) NOT NULL,
    "companyDescription" TEXT,
    CONSTRAINT "Company_pkey" PRIMARY KEY ("id")
);

CREATE TABLE IF NOT EXISTS "EmployeeRole" (
    "id" SERIAL NOT NULL,
    "code" VARCHAR(50) NOT NULL,
    "description" VARCHAR(255),
    CONSTRAINT "EmployeeRole_pkey" PRIMARY KEY ("id")
);

CREATE TABLE IF NOT EXISTS "PositionStatus" (
    "id" SERIAL NOT NULL,
    "code" VARCHAR(50) NOT NULL,
    "description" VARCHAR(255),
    CONSTRAINT "PositionStatus_pkey" PRIMARY KEY ("id")
);

CREATE TABLE IF NOT EXISTS "EmploymentType" (
    "id" SERIAL NOT NULL,
    "code" VARCHAR(50) NOT NULL,
    "description" VARCHAR(255),
    CONSTRAINT "EmploymentType_pkey" PRIMARY KEY ("id")
);

CREATE TABLE IF NOT EXISTS "InterviewFlow" (
    "id" SERIAL NOT NULL,
    "description" VARCHAR(255) NOT NULL,
    CONSTRAINT "InterviewFlow_pkey" PRIMARY KEY ("id")
);

CREATE TABLE IF NOT EXISTS "InterviewType" (
    "id" SERIAL NOT NULL,
    "name" VARCHAR(100) NOT NULL,
    "description" TEXT,
    CONSTRAINT "InterviewType_pkey" PRIMARY KEY ("id")
);

CREATE TABLE IF NOT EXISTS "ApplicationStatus" (
    "id" SERIAL NOT NULL,
    "code" VARCHAR(50) NOT NULL,
    "description" VARCHAR(255),
    CONSTRAINT "ApplicationStatus_pkey" PRIMARY KEY ("id")
);

CREATE TABLE IF NOT EXISTS "InterviewResult" (
    "id" SERIAL NOT NULL,
    "code" VARCHAR(50) NOT NULL,
    "description" VARCHAR(255),
    CONSTRAINT "InterviewResult_pkey" PRIMARY KEY ("id")
);

CREATE TABLE IF NOT EXISTS "Employee" (
    "id" SERIAL NOT NULL,
    "companyId" INTEGER NOT NULL,
    "roleId" INTEGER NOT NULL,
    "name" VARCHAR(150) NOT NULL,
    "email" VARCHAR(255) NOT NULL,
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    CONSTRAINT "Employee_pkey" PRIMARY KEY ("id")
);

CREATE TABLE IF NOT EXISTS "InterviewStep" (
    "id" SERIAL NOT NULL,
    "interviewFlowId" INTEGER NOT NULL,
    "interviewTypeId" INTEGER NOT NULL,
    "name" VARCHAR(100) NOT NULL,
    "orderIndex" INTEGER NOT NULL,
    CONSTRAINT "InterviewStep_pkey" PRIMARY KEY ("id")
);

CREATE TABLE IF NOT EXISTS "Position" (
    "id" SERIAL NOT NULL,
    "companyId" INTEGER NOT NULL,
    "interviewFlowId" INTEGER NOT NULL,
    "statusId" INTEGER NOT NULL,
    "employmentTypeId" INTEGER NOT NULL,
    "title" VARCHAR(150) NOT NULL,
    "jobDescription" TEXT,
    "isVisible" BOOLEAN NOT NULL DEFAULT true,
    "location" VARCHAR(150),
    "salaryMin" DECIMAL(12,2),
    "salaryMax" DECIMAL(12,2),
    "applicationDeadline" DATE,
    "contactInfo" VARCHAR(255),
    CONSTRAINT "Position_pkey" PRIMARY KEY ("id")
);

CREATE TABLE IF NOT EXISTS "Application" (
    "id" SERIAL NOT NULL,
    "positionId" INTEGER NOT NULL,
    "candidateId" INTEGER NOT NULL,
    "statusId" INTEGER NOT NULL,
    "applicationDate" DATE NOT NULL,
    "notes" TEXT,
    CONSTRAINT "Application_pkey" PRIMARY KEY ("id")
);

CREATE TABLE IF NOT EXISTS "Interview" (
    "id" SERIAL NOT NULL,
    "applicationId" INTEGER NOT NULL,
    "interviewStepId" INTEGER NOT NULL,
    "employeeId" INTEGER NOT NULL,
    "resultId" INTEGER NOT NULL,
    "interviewDate" DATE NOT NULL,
    "score" INTEGER,
    "notes" TEXT,
    CONSTRAINT "Interview_pkey" PRIMARY KEY ("id")
);

-- ---------------------------------------------------------------------
-- 2) Unique constraints via deterministic indexes
-- ---------------------------------------------------------------------

CREATE UNIQUE INDEX IF NOT EXISTS "Company_name_key" ON "Company"("name");
CREATE UNIQUE INDEX IF NOT EXISTS "EmployeeRole_code_key" ON "EmployeeRole"("code");
CREATE UNIQUE INDEX IF NOT EXISTS "PositionStatus_code_key" ON "PositionStatus"("code");
CREATE UNIQUE INDEX IF NOT EXISTS "EmploymentType_code_key" ON "EmploymentType"("code");
CREATE UNIQUE INDEX IF NOT EXISTS "InterviewType_name_key" ON "InterviewType"("name");
CREATE UNIQUE INDEX IF NOT EXISTS "ApplicationStatus_code_key" ON "ApplicationStatus"("code");
CREATE UNIQUE INDEX IF NOT EXISTS "InterviewResult_code_key" ON "InterviewResult"("code");
CREATE UNIQUE INDEX IF NOT EXISTS "Employee_email_key" ON "Employee"("email");
CREATE UNIQUE INDEX IF NOT EXISTS "InterviewStep_interviewFlowId_orderIndex_key"
    ON "InterviewStep"("interviewFlowId", "orderIndex");

-- ---------------------------------------------------------------------
-- 3) Supporting indexes (including existing table FK indexes)
-- ---------------------------------------------------------------------

CREATE INDEX IF NOT EXISTS "Education_candidateId_idx" ON "Education"("candidateId");
CREATE INDEX IF NOT EXISTS "WorkExperience_candidateId_idx" ON "WorkExperience"("candidateId");
CREATE INDEX IF NOT EXISTS "Resume_candidateId_idx" ON "Resume"("candidateId");

CREATE INDEX IF NOT EXISTS "Employee_companyId_idx" ON "Employee"("companyId");
CREATE INDEX IF NOT EXISTS "Employee_roleId_idx" ON "Employee"("roleId");
CREATE INDEX IF NOT EXISTS "InterviewStep_interviewFlowId_idx" ON "InterviewStep"("interviewFlowId");
CREATE INDEX IF NOT EXISTS "InterviewStep_interviewTypeId_idx" ON "InterviewStep"("interviewTypeId");
CREATE INDEX IF NOT EXISTS "Position_companyId_idx" ON "Position"("companyId");
CREATE INDEX IF NOT EXISTS "Position_interviewFlowId_idx" ON "Position"("interviewFlowId");
CREATE INDEX IF NOT EXISTS "Position_statusId_idx" ON "Position"("statusId");
CREATE INDEX IF NOT EXISTS "Position_employmentTypeId_idx" ON "Position"("employmentTypeId");
CREATE INDEX IF NOT EXISTS "Application_positionId_idx" ON "Application"("positionId");
CREATE INDEX IF NOT EXISTS "Application_candidateId_idx" ON "Application"("candidateId");
CREATE INDEX IF NOT EXISTS "Application_statusId_idx" ON "Application"("statusId");
CREATE INDEX IF NOT EXISTS "Interview_applicationId_idx" ON "Interview"("applicationId");
CREATE INDEX IF NOT EXISTS "Interview_interviewStepId_idx" ON "Interview"("interviewStepId");
CREATE INDEX IF NOT EXISTS "Interview_employeeId_idx" ON "Interview"("employeeId");
CREATE INDEX IF NOT EXISTS "Interview_resultId_idx" ON "Interview"("resultId");

-- ---------------------------------------------------------------------
-- 4) Foreign keys (guarded to avoid duplicate-constraint failures)
-- ---------------------------------------------------------------------

DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'Employee_companyId_fkey') THEN
        ALTER TABLE "Employee"
            ADD CONSTRAINT "Employee_companyId_fkey"
            FOREIGN KEY ("companyId") REFERENCES "Company"("id")
            ON DELETE RESTRICT ON UPDATE CASCADE;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'Employee_roleId_fkey') THEN
        ALTER TABLE "Employee"
            ADD CONSTRAINT "Employee_roleId_fkey"
            FOREIGN KEY ("roleId") REFERENCES "EmployeeRole"("id")
            ON DELETE RESTRICT ON UPDATE CASCADE;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'InterviewStep_interviewFlowId_fkey') THEN
        ALTER TABLE "InterviewStep"
            ADD CONSTRAINT "InterviewStep_interviewFlowId_fkey"
            FOREIGN KEY ("interviewFlowId") REFERENCES "InterviewFlow"("id")
            ON DELETE CASCADE ON UPDATE CASCADE;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'InterviewStep_interviewTypeId_fkey') THEN
        ALTER TABLE "InterviewStep"
            ADD CONSTRAINT "InterviewStep_interviewTypeId_fkey"
            FOREIGN KEY ("interviewTypeId") REFERENCES "InterviewType"("id")
            ON DELETE RESTRICT ON UPDATE CASCADE;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'Position_companyId_fkey') THEN
        ALTER TABLE "Position"
            ADD CONSTRAINT "Position_companyId_fkey"
            FOREIGN KEY ("companyId") REFERENCES "Company"("id")
            ON DELETE RESTRICT ON UPDATE CASCADE;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'Position_interviewFlowId_fkey') THEN
        ALTER TABLE "Position"
            ADD CONSTRAINT "Position_interviewFlowId_fkey"
            FOREIGN KEY ("interviewFlowId") REFERENCES "InterviewFlow"("id")
            ON DELETE RESTRICT ON UPDATE CASCADE;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'Position_statusId_fkey') THEN
        ALTER TABLE "Position"
            ADD CONSTRAINT "Position_statusId_fkey"
            FOREIGN KEY ("statusId") REFERENCES "PositionStatus"("id")
            ON DELETE RESTRICT ON UPDATE CASCADE;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'Position_employmentTypeId_fkey') THEN
        ALTER TABLE "Position"
            ADD CONSTRAINT "Position_employmentTypeId_fkey"
            FOREIGN KEY ("employmentTypeId") REFERENCES "EmploymentType"("id")
            ON DELETE RESTRICT ON UPDATE CASCADE;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'Application_positionId_fkey') THEN
        ALTER TABLE "Application"
            ADD CONSTRAINT "Application_positionId_fkey"
            FOREIGN KEY ("positionId") REFERENCES "Position"("id")
            ON DELETE RESTRICT ON UPDATE CASCADE;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'Application_candidateId_fkey') THEN
        ALTER TABLE "Application"
            ADD CONSTRAINT "Application_candidateId_fkey"
            FOREIGN KEY ("candidateId") REFERENCES "Candidate"("id")
            ON DELETE RESTRICT ON UPDATE CASCADE;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'Application_statusId_fkey') THEN
        ALTER TABLE "Application"
            ADD CONSTRAINT "Application_statusId_fkey"
            FOREIGN KEY ("statusId") REFERENCES "ApplicationStatus"("id")
            ON DELETE RESTRICT ON UPDATE CASCADE;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'Interview_applicationId_fkey') THEN
        ALTER TABLE "Interview"
            ADD CONSTRAINT "Interview_applicationId_fkey"
            FOREIGN KEY ("applicationId") REFERENCES "Application"("id")
            ON DELETE CASCADE ON UPDATE CASCADE;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'Interview_interviewStepId_fkey') THEN
        ALTER TABLE "Interview"
            ADD CONSTRAINT "Interview_interviewStepId_fkey"
            FOREIGN KEY ("interviewStepId") REFERENCES "InterviewStep"("id")
            ON DELETE RESTRICT ON UPDATE CASCADE;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'Interview_employeeId_fkey') THEN
        ALTER TABLE "Interview"
            ADD CONSTRAINT "Interview_employeeId_fkey"
            FOREIGN KEY ("employeeId") REFERENCES "Employee"("id")
            ON DELETE RESTRICT ON UPDATE CASCADE;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'Interview_resultId_fkey') THEN
        ALTER TABLE "Interview"
            ADD CONSTRAINT "Interview_resultId_fkey"
            FOREIGN KEY ("resultId") REFERENCES "InterviewResult"("id")
            ON DELETE RESTRICT ON UPDATE CASCADE;
    END IF;
END $$;

-- ---------------------------------------------------------------------
-- 5) Data quality checks for key numeric ranges
-- ---------------------------------------------------------------------

DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'Position_salary_range_chk') THEN
        ALTER TABLE "Position"
            ADD CONSTRAINT "Position_salary_range_chk"
            CHECK ("salaryMin" IS NULL OR "salaryMax" IS NULL OR "salaryMin" <= "salaryMax");
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'Interview_score_chk') THEN
        ALTER TABLE "Interview"
            ADD CONSTRAINT "Interview_score_chk"
            CHECK ("score" IS NULL OR "score" BETWEEN 0 AND 100);
    END IF;
END $$;

-- ---------------------------------------------------------------------
-- 6) Seed baseline lookup values (idempotent)
-- ---------------------------------------------------------------------

INSERT INTO "PositionStatus" ("code", "description") VALUES
    ('DRAFT', 'Position is in preparation'),
    ('OPEN', 'Position is open for applications'),
    ('CLOSED', 'Position is closed')
ON CONFLICT ("code") DO NOTHING;

INSERT INTO "EmploymentType" ("code", "description") VALUES
    ('FULL_TIME', 'Full-time employment'),
    ('PART_TIME', 'Part-time employment'),
    ('CONTRACT', 'Contract employment')
ON CONFLICT ("code") DO NOTHING;

INSERT INTO "ApplicationStatus" ("code", "description") VALUES
    ('SUBMITTED', 'Application submitted'),
    ('IN_REVIEW', 'Application under review'),
    ('REJECTED', 'Application rejected'),
    ('HIRED', 'Candidate hired')
ON CONFLICT ("code") DO NOTHING;

INSERT INTO "InterviewResult" ("code", "description") VALUES
    ('PENDING', 'Interview pending evaluation'),
    ('PASS', 'Candidate passed the interview'),
    ('FAIL', 'Candidate did not pass the interview')
ON CONFLICT ("code") DO NOTHING;
```

## Section 4: Verification checklist with exact commands to validate

1. Validate Prisma schema (with env loaded):
```bash
cd /Users/jesusramirezguerrero/dev/projects/personal/AI4Devs-db-2603-SrII
set -a && source .env && set +a
cd backend
npx prisma validate --schema prisma/schema.prisma
```

2. Apply migration on existing database:
```bash
docker exec -i ai4devs-db-2603-srii-db-1 psql -U LTIdbUser -d LTIdb < /Users/jesusramirezguerrero/dev/projects/personal/AI4Devs-db-2603-SrII/backend/prisma/migrations/20260509183500_hiring_redesign/migration.sql
```

3. Re-run migration to verify idempotent-safe behavior:
```bash
docker exec -i ai4devs-db-2603-srii-db-1 psql -U LTIdbUser -d LTIdb < /Users/jesusramirezguerrero/dev/projects/personal/AI4Devs-db-2603-SrII/backend/prisma/migrations/20260509183500_hiring_redesign/migration.sql
```

4. Confirm redesigned tables exist:
```bash
docker exec ai4devs-db-2603-srii-db-1 psql -U LTIdbUser -d LTIdb -P pager=off -c "SELECT table_name FROM information_schema.tables WHERE table_schema='public' AND table_name IN ('Company','Employee','EmployeeRole','Position','PositionStatus','EmploymentType','InterviewFlow','InterviewType','InterviewStep','Application','ApplicationStatus','Interview','InterviewResult') ORDER BY table_name;"
```

5. Confirm FK/index presence:
```bash
docker exec ai4devs-db-2603-srii-db-1 psql -U LTIdbUser -d LTIdb -P pager=off -c "SELECT conname, conrelid::regclass FROM pg_constraint WHERE contype='f' AND connamespace='public'::regnamespace ORDER BY conrelid::regclass::text, conname;"
docker exec ai4devs-db-2603-srii-db-1 psql -U LTIdbUser -d LTIdb -P pager=off -c "SELECT tablename, indexname FROM pg_indexes WHERE schemaname='public' ORDER BY tablename, indexname;"
```

6. Fresh-database reproducibility check (precondition: run init migration first, then redesign):
```bash
cd /Users/jesusramirezguerrero/dev/projects/personal/AI4Devs-db-2603-SrII
set -a && source .env && set +a
cd backend
npx prisma migrate reset --force --skip-generate
npx prisma migrate deploy --schema prisma/schema.prisma
npx prisma validate --schema prisma/schema.prisma
```

## Section 5: Rollback notes and risk flags

Rollback notes:
- This migration is additive and non-destructive. Existing Candidate/Education/WorkExperience/Resume structures are untouched.
- To roll back logically, stop writing to new tables and revert application code paths to existing structures.
- If full physical rollback is required, drop only newly introduced objects in dependency order:
  - Interview -> Application -> Position -> InterviewStep -> Employee -> lookup tables -> Company/InterviewFlow/InterviewType
- Keep seeded lookup rows isolated in new tables; no backfill into existing business tables was performed, so rollback does not require undoing transformed data.

Risk flags:
- Prisma migration state table: because migration SQL was executed manually with psql for verification, ensure your team workflow also marks/records this migration consistently when using Prisma migration commands in CI/CD.
- Locking: script uses standard CREATE INDEX (not CONCURRENTLY) to stay deterministic in transactional tooling; for very large production tables, replace with CREATE INDEX CONCURRENTLY in a separate migration window.
- Naming sensitivity: PascalCase quoted identifiers are used to stay aligned with current project conventions; any raw SQL must continue quoting these identifiers.
- Preconditions for fresh DB: redesign migration assumes the base init schema already exists.