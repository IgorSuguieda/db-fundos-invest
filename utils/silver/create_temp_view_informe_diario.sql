CREATE OR REPLACE TEMPORARY VIEW temp_informe_diario AS
    SELECT
        ROW_NUMBER ()
            OVER (
                PARTITION BY 
                    CNPJ_FUNDO_CLASSE,
                    DT_COMPTC,
                    TP_FUNDO_CLASSE,
                    ID_SUBCLASSE
            ORDER BY _bronze_ingested_at DESC
            )
        AS rnk,
        TRIM(TP_FUNDO_CLASSE)                     AS tp_fundo_classe,
        TRIM(CNPJ_FUNDO_CLASSE)                   AS cnpj_fundo_classe,
        NULLIF(TRIM(ID_SUBCLASSE), '')            AS id_subclasse,
        TRY_CAST(DT_COMPTC AS DATE)               AS dt_comptc,
        TRY_CAST(VL_TOTAL AS DECIMAL(18, 2))      AS vl_total,
        TRY_CAST(VL_QUOTA AS DECIMAL(27, 12))     AS vl_quota,
        TRY_CAST(VL_PATRIM_LIQ AS DECIMAL(18, 2)) AS vl_patrim_liq,
        TRY_CAST(CAPTC_DIA AS DECIMAL(18, 2))     AS captc_dia,
        TRY_CAST(RESG_DIA AS DECIMAL(18, 2))      AS resg_dia,
        TRY_CAST(NR_COTST AS BIGINT)              AS nr_cotst,
        _bronze_ingested_at
    FROM mercado_azuredatabricks.bronze.informe_diario
    WHERE _bronze_ingested_at > COALESCE(
        (SELECT MAX(t2._bronze_ingested_at) FROM mercado_azuredatabricks.silver.informe_diario t2),
        TIMESTAMP '1900-01-01'
    )
    QUALIFY rnk = 1