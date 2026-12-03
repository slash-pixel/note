-- Création de l'enum des portées de compétence
CREATE TYPE "PorteeCompetence" AS ENUM ('LOT', 'TRIMESTRE');

-- Création de la table des compétences
CREATE TABLE "Competence" (
    "id_competence" UUID NOT NULL,
    "id_affectation_cours" UUID NOT NULL,
    "portee" "PorteeCompetence" NOT NULL,
    "id_lot" UUID,
    "id_trimestre" UUID,
    "contenu_competence" TEXT NOT NULL,
    "date_creation" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "date_modification" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "Competence_pkey"
        PRIMARY KEY ("id_competence"),

    CONSTRAINT "Competence_portee_scope_check"
        CHECK (
            (
                "portee" = 'LOT'
                AND "id_lot" IS NOT NULL
                AND "id_trimestre" IS NULL
            )
            OR
            (
                "portee" = 'TRIMESTRE'
                AND "id_trimestre" IS NOT NULL
                AND "id_lot" IS NULL
            )
        )
);

-- Index
CREATE INDEX "Competence_id_affectation_cours_idx"
ON "Competence"("id_affectation_cours");

CREATE UNIQUE INDEX "Competence_id_affectation_cours_id_lot_key"
ON "Competence"("id_affectation_cours", "id_lot");

CREATE UNIQUE INDEX "Competence_id_affectation_cours_id_trimestre_key"
ON "Competence"("id_affectation_cours", "id_trimestre");

-- Clé étrangère vers AffectationCours
ALTER TABLE "Competence"
ADD CONSTRAINT "Competence_id_affectation_cours_fkey"
FOREIGN KEY ("id_affectation_cours")
REFERENCES "AffectationCours"("id_affectation_cours")
ON DELETE RESTRICT ON UPDATE CASCADE;

-- Clé étrangère vers LotTrimestre
ALTER TABLE "Competence"
ADD CONSTRAINT "Competence_id_lot_fkey"
FOREIGN KEY ("id_lot")
REFERENCES "LotTrimestre"("id_lot")
ON DELETE RESTRICT ON UPDATE CASCADE;

-- Clé étrangère vers Trimestre
ALTER TABLE "Competence"
ADD CONSTRAINT "Competence_id_trimestre_fkey"
FOREIGN KEY ("id_trimestre")
REFERENCES "Trimestre"("id_trimestre")
ON DELETE RESTRICT ON UPDATE CASCADE;
