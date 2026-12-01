-- CreateEnum
CREATE TYPE "CallReviewStatus" AS ENUM ('PENDING', 'REVIEWED', 'REJECTED');

-- CreateTable
CREATE TABLE "PublicCall" (
    "id" TEXT NOT NULL,
    "title" TEXT NOT NULL,
    "organization" TEXT,
    "sourceUrl" TEXT NOT NULL,
    "summary" TEXT,
    "sectors" TEXT[] DEFAULT ARRAY[]::TEXT[],
    "eligibleStages" "Stage"[] DEFAULT ARRAY[]::"Stage"[],
    "eligibleRegions" TEXT[] DEFAULT ARRAY[]::TEXT[],
    "fundingMin" INTEGER,
    "fundingMax" INTEGER,
    "applicationDeadline" TIMESTAMP(3),
    "requirements" TEXT[] DEFAULT ARRAY[]::TEXT[],
    "reviewStatus" "CallReviewStatus" NOT NULL DEFAULT 'PENDING',
    "reviewedAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "PublicCall_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "CallRecommendation" (
    "id" TEXT NOT NULL,
    "startupId" TEXT NOT NULL,
    "publicCallId" TEXT NOT NULL,
    "score" INTEGER NOT NULL,
    "matchReasons" TEXT[] DEFAULT ARRAY[]::TEXT[],
    "missingInformation" TEXT[] DEFAULT ARRAY[]::TEXT[],
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "CallRecommendation_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "PublicCall_sourceUrl_key" ON "PublicCall"("sourceUrl");

-- CreateIndex
CREATE INDEX "PublicCall_reviewStatus_applicationDeadline_idx" ON "PublicCall"("reviewStatus", "applicationDeadline");

-- CreateIndex
CREATE INDEX "CallRecommendation_startupId_score_idx" ON "CallRecommendation"("startupId", "score");

-- CreateIndex
CREATE UNIQUE INDEX "CallRecommendation_startupId_publicCallId_key" ON "CallRecommendation"("startupId", "publicCallId");

-- AddForeignKey
ALTER TABLE "CallRecommendation" ADD CONSTRAINT "CallRecommendation_startupId_fkey" FOREIGN KEY ("startupId") REFERENCES "StartupProfile"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "CallRecommendation" ADD CONSTRAINT "CallRecommendation_publicCallId_fkey" FOREIGN KEY ("publicCallId") REFERENCES "PublicCall"("id") ON DELETE CASCADE ON UPDATE CASCADE;

