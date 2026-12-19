MERGE INTO mercado_azuredatabricks.silver.informe_diario AS informe_diario
USING temp_informe_diario AS temp_informe_diario -- nao precisa ser o caminho todo
ON 
    informe_diario.cnpj_fundo_classe = temp_informe_diario.CNPJ_FUNDO_CLASSE 
  AND
    informe_diario.dt_comptc = temp_informe_diario.DT_COMPTC
  AND
    informe_diario.tp_fundo_classe = temp_informe_diario.TP_FUNDO_CLASSE
  AND
    informe_diario.id_subclasse <=> temp_informe_diario.ID_SUBCLASSE
WHEN MATCHED THEN
  UPDATE SET
    tp_fundo_classe = temp_informe_diario.TP_FUNDO_CLASSE,
    cnpj_fundo_classe = temp_informe_diario.CNPJ_FUNDO_CLASSE,
    id_subclasse = temp_informe_diario.ID_SUBCLASSE,
    dt_comptc = temp_informe_diario.DT_COMPTC,
    vl_total = temp_informe_diario.VL_TOTAL,
    vl_quota = temp_informe_diario.VL_QUOTA,
    vl_patrim_liq = temp_informe_diario.VL_PATRIM_LIQ,
    captc_dia = temp_informe_diario.CAPTC_DIA,
    resg_dia = temp_informe_diario.RESG_DIA,
    nr_cotst = temp_informe_diario.NR_COTST,
    _bronze_ingested_at = temp_informe_diario._bronze_ingested_at
WHEN NOT MATCHED
  THEN INSERT (
    tp_fundo_classe ,
    cnpj_fundo_classe,
    id_subclasse ,
    dt_comptc ,
    vl_total ,
    vl_quota ,
    vl_patrim_liq,
    captc_dia ,
    resg_dia ,
    nr_cotst,
    _bronze_ingested_at
  )
  VALUES (
    temp_informe_diario.TP_FUNDO_CLASSE,
    temp_informe_diario.CNPJ_FUNDO_CLASSE,
    temp_informe_diario.ID_SUBCLASSE,
    temp_informe_diario.DT_COMPTC,
    temp_informe_diario.VL_TOTAL,
    temp_informe_diario.VL_QUOTA,
    temp_informe_diario.VL_PATRIM_LIQ,
    temp_informe_diario.CAPTC_DIA,
    temp_informe_diario.RESG_DIA,
    temp_informe_diario.NR_COTST,
    temp_informe_diario._bronze_ingested_at
  )