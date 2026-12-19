CREATE TABLE IF NOT EXISTS mercado_azuredatabricks.silver.informe_diario (
    tp_fundo_classe string,
    cnpj_fundo_classe string,
    id_subclasse string,
    dt_comptc date,
    vl_total decimal(18,2),
    vl_quota decimal(27,12),
    vl_patrim_liq decimal(18,2),
    captc_dia decimal(18,2),
    resg_dia decimal(18,2),
    nr_cotst BigInt,
    _bronze_ingested_at timestamp
)