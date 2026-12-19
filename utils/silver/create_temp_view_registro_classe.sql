CREATE OR REPLACE TEMPORARY VIEW tmp_registro_classe_bronze AS
WITH typed AS (
    SELECT
        TRY_CAST(TRIM(ID_Registro_Fundo) AS BIGINT)                AS id_registro_fundo,
        TRY_CAST(TRIM(ID_Registro_Classe) AS BIGINT)               AS id_registro_classe,
        NULLIF(TRIM(CNPJ_Classe), '')                              AS cnpj_classe,
        TRY_CAST(TRIM(Codigo_CVM) AS INT)                          AS codigo_cvm,
        TRY_CAST(TRIM(Data_Registro) AS DATE)                      AS data_registro,
        TRY_CAST(TRIM(Data_Constituicao) AS DATE)                  AS data_constituicao,
        TRY_CAST(TRIM(Data_Inicio) AS DATE)                        AS data_inicio,
        NULLIF(TRIM(Tipo_Classe), '')                              AS tipo_classe,
        NULLIF(TRIM(Denominacao_Social), '')                       AS denominacao_social,
        NULLIF(TRIM(Situacao), '')                                 AS situacao,
        TRY_CAST(TRIM(Data_Inicio_Situacao) AS DATE)               AS data_inicio_situacao,
        NULLIF(TRIM(Classificacao), '')                            AS classificacao,
        NULLIF(TRIM(Indicador_Desempenho), '')                     AS indicador_desempenho,
        NULLIF(TRIM(Classe_Cotas), '')                             AS classe_cotas,
        NULLIF(TRIM(Classificacao_Anbima), '')                     AS classificacao_anbima,
        NULLIF(TRIM(Tributacao_Longo_Prazo), '')                   AS tributacao_longo_prazo,
        NULLIF(TRIM(Entidade_Investimento), '')                    AS entidade_investimento,
        NULLIF(TRIM(Permitido_Aplicacao_CemPorCento_Exterior), '') AS permitido_aplicacao_cemporcento_exterior,
        NULLIF(TRIM(Classe_ESG), '')                               AS classe_esg,
        NULLIF(TRIM(Forma_Condominio), '')                         AS forma_condominio,
        NULLIF(TRIM(Exclusivo), '')                                AS exclusivo,
        NULLIF(TRIM(Publico_Alvo), '')                             AS publico_alvo,
        TRY_CAST(TRIM(Patrimonio_Liquido) AS DECIMAL(24, 2))       AS patrimonio_liquido,
        TRY_CAST(TRIM(Data_Patrimonio_Liquido) AS DATE)            AS data_patrimonio_liquido,
        NULLIF(TRIM(CNPJ_Auditor), '')                             AS cnpj_auditor,
        NULLIF(TRIM(Auditor), '')                                  AS auditor,
        NULLIF(TRIM(CNPJ_Custodiante), '')                         AS cnpj_custodiante,
        NULLIF(TRIM(Custodiante), '')                              AS custodiante,
        NULLIF(TRIM(CNPJ_Controlador), '')                         AS cnpj_controlador,
        NULLIF(TRIM(Controlador), '')                              AS controlador,
        _bronze_ingested_at,
        _source_file_path
    FROM mercado_azuredatabricks.bronze.registro_classe
    WHERE _bronze_ingested_at > COALESCE(
        (SELECT MAX(t2._bronze_ingested_at) FROM mercado_azuredatabricks.silver.registro_classe t2),
        TIMESTAMP '1900-01-01'
    )
)
SELECT
    * EXCEPT (_source_file_path)
FROM typed
WHERE id_registro_classe IS NOT NULL
QUALIFY ROW_NUMBER() OVER (
    PARTITION BY id_registro_classe
    ORDER BY _bronze_ingested_at DESC, _source_file_path DESC
) = 1;