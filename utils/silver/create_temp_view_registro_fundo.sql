CREATE OR REPLACE TEMPORARY VIEW tmp_registro_fundo_bronze AS
    SELECT
        ROW_NUMBER() OVER (
        PARTITION BY id_registro_fundo
        ORDER BY _bronze_ingested_at DESC) as rnk,
        TRY_CAST(TRIM(ID_Registro_Fundo) AS BIGINT)              AS id_registro_fundo,
        NULLIF(TRIM(CNPJ_Fundo), '')                             AS cnpj_fundo,
        TRY_CAST(TRIM(Codigo_CVM) AS INT)                        AS codigo_cvm,
        NULLIF(TRIM(Tipo_Fundo), '')                             AS tipo_fundo,
        NULLIF(TRIM(Denominacao_Social), '')                     AS denominacao_social,
        TRY_CAST(TRIM(Data_Registro) AS DATE)                    AS data_registro,
        TRY_CAST(TRIM(Data_Constituicao) AS DATE)                AS data_constituicao,
        TRY_CAST(TRIM(Data_Cancelamento) AS DATE)                AS data_cancelamento,
        NULLIF(TRIM(Situacao), '')                               AS situacao,
        TRY_CAST(TRIM(Data_Inicio_Situacao) AS DATE)             AS data_inicio_situacao,
        TRY_CAST(TRIM(Data_Adaptacao_RCVM175) AS DATE)           AS data_adaptacao_rcvm175,
        TRY_CAST(TRIM(Data_Inicio_Exercicio_Social) AS DATE)     AS data_inicio_exercicio_social,
        TRY_CAST(TRIM(Data_Fim_Exercicio_Social) AS DATE)        AS data_fim_exercicio_social,
        TRY_CAST(TRIM(Patrimonio_Liquido) AS DECIMAL(24, 2))     AS patrimonio_liquido,
        TRY_CAST(TRIM(Data_Patrimonio_Liquido) AS DATE)          AS data_patrimonio_liquido,
        NULLIF(TRIM(Diretor), '')                                AS diretor,
        NULLIF(TRIM(CNPJ_Administrador), '')                     AS cnpj_administrador,
        NULLIF(TRIM(Administrador), '')                          AS administrador,
        NULLIF(TRIM(Tipo_Pessoa_Gestor), '')                     AS tipo_pessoa_gestor,
        NULLIF(TRIM(CPF_CNPJ_Gestor), '')                        AS cpf_cnpj_gestor,
        NULLIF(TRIM(Gestor), '')                                 AS gestor,
        _bronze_ingested_at
    FROM mercado_azuredatabricks.bronze.registro_fundo
    WHERE _bronze_ingested_at > COALESCE(
        (SELECT MAX(_bronze_ingested_at) FROM mercado_azuredatabricks.silver.registro_fundo),
        TIMESTAMP '1900-01-01'
    )
    QUALIFY rnk = 1;