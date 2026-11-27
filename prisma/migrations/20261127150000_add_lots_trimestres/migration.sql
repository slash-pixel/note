BEGIN;

-- 1. Création de la table des lots
CREATE TABLE IF NOT EXISTS "LotTrimestre" (
    "id_lot" UUID NOT NULL,
    "numero_lot" INTEGER NOT NULL,
    "id_annee" UUID NOT NULL,

    CONSTRAINT "LotTrimestre_pkey"
        PRIMARY KEY ("id_lot")
);

-- 2. Ajout du rattachement au lot
ALTER TABLE "Trimestre"
ADD COLUMN IF NOT EXISTS "id_lot" UUID;

-- 3. Index et unicité des lots
CREATE UNIQUE INDEX IF NOT EXISTS
"LotTrimestre_id_annee_numero_lot_key"
ON "LotTrimestre"("id_annee", "numero_lot");

CREATE INDEX IF NOT EXISTS
"Trimestre_id_lot_idx"
ON "Trimestre"("id_lot");

-- 4. Relation entre lot et année scolaire
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conname = 'LotTrimestre_id_annee_fkey'
    ) THEN
        ALTER TABLE "LotTrimestre"
        ADD CONSTRAINT "LotTrimestre_id_annee_fkey"
        FOREIGN KEY ("id_annee")
        REFERENCES "AnneeScolaire"("id_annee")
        ON DELETE RESTRICT
        ON UPDATE CASCADE;
    END IF;
END $$;

-- 5. Relation entre trimestre et lot
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conname = 'Trimestre_id_lot_fkey'
    ) THEN
        ALTER TABLE "Trimestre"
        ADD CONSTRAINT "Trimestre_id_lot_fkey"
        FOREIGN KEY ("id_lot")
        REFERENCES "LotTrimestre"("id_lot")
        ON DELETE RESTRICT
        ON UPDATE CASCADE;
    END IF;
END $$;

-- 6. Création des trois lots pour chaque année scolaire
INSERT INTO "LotTrimestre" (
    "id_lot",
    "numero_lot",
    "id_annee"
)
SELECT
    gen_random_uuid(),
    n.numero_lot,
    a."id_annee"
FROM "AnneeScolaire" a
CROSS JOIN generate_series(1, 3) AS n(numero_lot)
ON CONFLICT ("id_annee", "numero_lot")
DO NOTHING;

-- 7. Création des six trimestres manquants ou absents
INSERT INTO "Trimestre" (
    "id_trimestre",
    "numero_trimestre",
    "id_annee",
    "id_lot"
)
SELECT
    gen_random_uuid(),
    n.numero_trimestre,
    a."id_annee",
    l."id_lot"
FROM "AnneeScolaire" a
CROSS JOIN generate_series(1, 6) AS n(numero_trimestre)
JOIN "LotTrimestre" l
    ON l."id_annee" = a."id_annee"
    AND l."numero_lot" =
        CEIL(n.numero_trimestre / 2.0)::INTEGER
ON CONFLICT ("id_annee", "numero_trimestre")
DO NOTHING;

-- 8. Rattachement des trimestres existants à leurs lots
UPDATE "Trimestre" t
SET "id_lot" = l."id_lot"
FROM "LotTrimestre" l
WHERE l."id_annee" = t."id_annee"
AND l."numero_lot" =
    CEIL(t."numero_trimestre" / 2.0)::INTEGER
AND t."numero_trimestre" BETWEEN 1 AND 6;

-- 9. Création des deux séquences de chaque trimestre
INSERT INTO "Sequence" (
    "id_sequence",
    "numero_sequence",
    "id_trimestre"
)
SELECT
    gen_random_uuid(),
    ((t."numero_trimestre" - 1) * 2) + s.numero,
    t."id_trimestre"
FROM "Trimestre" t
CROSS JOIN (
    VALUES (1), (2)
) AS s(numero)
WHERE t."numero_trimestre" BETWEEN 1 AND 6
ON CONFLICT ("id_trimestre", "numero_sequence")
DO NOTHING;

COMMIT;