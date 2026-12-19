CREATE OR REPLACE TEMPORARY VIEW tmp_registro_subclasse_bronze AS
WITH typed AS (
    SELECT
        TRY_CAST(TRIM(ID_Registro_Classe) AS BIGINT)              AS id_registro_classe,
        NULLIF(TRIM(ID_Subclasse), '')                            AS id_subclasse,
        TRY_CAST(TRIM(Codigo_CVM) AS INT)                         AS codigo_cvm,
        NULLIF(TRIM(Denominacao_Social), '')                      AS denominacao_social,
        TRY_CAST(TRIM(Data_Constituicao) AS DATE)                 AS data_constituicao,
        TRY_CAST(TRIM(Data_Inicio) AS DATE)                       AS data_inicio,
        NULLIF(TRIM(Situacao), '')                                AS situacao,
        TRY_CAST(TRIM(Data_Inicio_Situacao) AS DATE)              AS data_inicio_situacao,
        NULLIF(TRIM(Forma_Condominio), '')                        AS forma_condominio,
        NULLIF(TRIM(Publico_Alvo), '')                            AS publico_alvo,
        NULLIF(TRIM(Exclusivo), '')                               AS exclusivo,
        NULLIF(TRIM(Exclusivo_INR), '')                           AS exclusivo_inr,
        NULLIF(TRIM(Exclusivo_Previdencia_Complementar), '')      AS exclusivo_previdencia_complementar,
        NULLIF(TRIM(Previdenciario), '')                          AS previdenciario,
        _bronze_ingested_at
    FROM mercado_azuredatabricks.bronze.registro_subclasse
    WHERE _bronze_ingested_at > COALESCE(
        (SELECT MAX(t2._bronze_ingested_at) FROM mercado_azuredatabricks.silver.registro_subclasse t2),
        TIMESTAMP '1900-01-01'
    )
)
SELECT
    *
FROM typed
WHERE id_registro_classe IS NOT NULL
  AND id_subclasse IS NOT NULL
QUALIFY ROW_NUMBER() OVER (
    PARTITION BY id_registro_classe, id_subclasse
    ORDER BY _bronze_ingested_at DESC
) = 1;