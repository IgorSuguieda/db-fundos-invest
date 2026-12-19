MERGE INTO mercado_azuredatabricks.silver.registro_subclasse AS target
USING tmp_registro_subclasse_bronze AS src
ON target.id_registro_classe = src.id_registro_classe
   AND target.id_subclasse = src.id_subclasse
WHEN MATCHED THEN
  UPDATE SET
    id_registro_classe                 = src.id_registro_classe,
    id_subclasse                       = src.id_subclasse,
    codigo_cvm                         = src.codigo_cvm,
    denominacao_social                 = src.denominacao_social,
    data_constituicao                  = src.data_constituicao,
    data_inicio                        = src.data_inicio,
    situacao                           = src.situacao,
    data_inicio_situacao               = src.data_inicio_situacao,
    forma_condominio                   = src.forma_condominio,
    publico_alvo                       = src.publico_alvo,
    exclusivo                          = src.exclusivo,
    exclusivo_inr                      = src.exclusivo_inr,
    exclusivo_previdencia_complementar = src.exclusivo_previdencia_complementar,
    previdenciario                     = src.previdenciario,
    _bronze_ingested_at                = src._bronze_ingested_at
WHEN NOT MATCHED THEN
  INSERT (
    id_registro_classe,
    id_subclasse,
    codigo_cvm,
    denominacao_social,
    data_constituicao,
    data_inicio,
    situacao,
    data_inicio_situacao,
    forma_condominio,
    publico_alvo,
    exclusivo,
    exclusivo_inr,
    exclusivo_previdencia_complementar,
    previdenciario,
    _bronze_ingested_at
  )
  VALUES (
    src.id_registro_classe,
    src.id_subclasse,
    src.codigo_cvm,
    src.denominacao_social,
    src.data_constituicao,
    src.data_inicio,
    src.situacao,
    src.data_inicio_situacao,
    src.forma_condominio,
    src.publico_alvo,
    src.exclusivo,
    src.exclusivo_inr,
    src.exclusivo_previdencia_complementar,
    src.previdenciario,
    src._bronze_ingested_at
  );