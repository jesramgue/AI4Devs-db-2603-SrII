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
