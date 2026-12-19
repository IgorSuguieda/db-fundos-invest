CREATE TABLE IF NOT EXISTS mercado_azuredatabricks.silver.registro_subclasse (
    id_registro_classe                 BIGINT,
    id_subclasse                       STRING,
    codigo_cvm                         INT,
    denominacao_social                 STRING,
    data_constituicao                  DATE,
    data_inicio                        DATE,
    situacao                           STRING,
    data_inicio_situacao               DATE,
    forma_condominio                   STRING,
    publico_alvo                       STRING,
    exclusivo                          STRING,
    exclusivo_inr                      STRING,
    exclusivo_previdencia_complementar STRING,
    previdenciario                     STRING,
    _bronze_ingested_at                TIMESTAMP
);