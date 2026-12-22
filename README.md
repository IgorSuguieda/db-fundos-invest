# Fundos de investimento da CVM no Azure Databricks

## Objetivo

Quando o patrimônio de um fundo cresce, como se comportam as entradas e saídas de recursos e o valor da cota?

Este projeto combina os informes diários da Comissão de Valores Mobiliários (CVM) com os cadastros de fundos, classes e subclasses. O objetivo é organizar esses dados públicos para acompanhar a evolução do patrimônio líquido, do valor da cota e do número de cotistas, além de comparar captações e resgates entre fundos e períodos.

## Arquitetura medalhão (Medallion Architecture)

![Fluxo dos dados da CVM no Azure, da ingestão na Raw ao modelo estrela na Gold e às visualizações no Databricks](./DataBricksAzure-Page-3.svg)

A arquitetura medalhão separa o processamento em três camadas. A **Bronze** preserva os dados de origem e registra sua procedência, a **Silver** consolida os registros e a **Gold** organiza as métricas para análise. Antes da Bronze, a **Raw** guarda os arquivos extraídos dos pacotes da CVM.

| Camada | Processamento | Código |
| --- | --- | --- |
| Raw | Baixa os arquivos ZIP da CVM e extrai os CSVs em pastas organizadas por data de coleta. | [Informes diários](Raw/Raw_Ingestion.ipynb) e [cadastros](Raw/Raw_Fundos_Classes.ipynb) |
| Bronze | Carrega os CSVs com `COPY INTO` e registra o caminho do arquivo, a data de coleta e o horário da ingestão. | [Informes diários](Bronze-Ingestion/Bronze_informe.ipynb) e [cadastros](Bronze-Ingestion/Bronze_reg_Brute.ipynb) |
| Silver | Converte os tipos de dados, seleciona a versão mais recente de cada registro do lote e aplica inserções e atualizações com `MERGE INTO`. | [Notebook de execução](Silver/Bronze-Silver-BruteSQL.ipynb) e [scripts SQL](utils/silver/) |
| Gold | Combina os informes e os cadastros em um modelo estrela para consultas analíticas. | [Modelo estrela](Gold/Silver-Gold-StarSchema.ipynb) |

### Processamento em lotes e cargas incrementais

Cada execução processa um lote de arquivos (*batch*). A estratégia de atualização varia por camada.

1. **Coleta por período na Raw.** A carga histórica solicita os informes de 2025 e 2026. A carga recorrente revisita o mês anterior e o atual para capturar possíveis revisões da CVM. Visto que os mes atual e o anterior (M e M-1) são atualizados diariamente.
2. **Ingestão incremental por arquivo na Bronze.** O `COPY INTO` com `force=false` ignora arquivos já carregados. O campo `_source_file_path` permite rastrear a origem dos registros e `_bronze_ingested_at` indica quando entraram na Bronze.
3. **Carga incremental por tabela na Silver.** Cada tabela usa o maior `_bronze_ingested_at` já processado como marcador de progresso (*watermark*). A próxima execução seleciona apenas registros da Bronze com horário de ingestão posterior a esse valor.
4. **Reconstrução completa na Gold.** O notebook recria as dimensões e a tabela fato com `CREATE OR REPLACE TABLE` a partir do estado atual da Silver.

### Orquestração com Databricks Jobs

O Databricks Jobs coordena a execução dos notebooks da **Raw → Bronze**. Para cada fonte, a tarefa da Raw baixa e descompacta os arquivos da CVM. A tarefa correspondente da Bronze depende da conclusão dessa coleta e usa `COPY INTO` para carregar os CSVs nas tabelas Delta.

Nos informes diários, o notebook da Raw registra erros por mês e continua a execução. Por isso, mesmo quando a tarefa termina com sucesso, é preciso conferir nos logs se todas as competências esperadas foram coletadas.

A extensão das dependências para a Silver e a Gold está prevista como próxima etapa da orquestração.

## Tecnologias

| Ícone | Tecnologia | Uso no projeto |
| :---: | --- | --- |
| <img src="docs/icons/adls.png" width="48" alt=""> | **Azure Data Lake Storage Gen2** | Armazena os arquivos coletados da CVM. |
| <img src="docs/icons/databricks.png" width="68" alt=""> | **Azure Databricks** | Fornece o ambiente para executar notebooks e criar visualizações. |
| <img src="https://raw.githubusercontent.com/devicons/devicon/master/icons/python/python-original.svg" width="32" alt=""> | **Python** | Automatiza o download e a descompactação dos arquivos da CVM. |
| <img src="docs/icons/spark.png" width="60" alt=""> | **Apache Spark (PySpark e Spark SQL)** | Os notebooks usam a API do PySpark para executar as transformações e consultas SQL com `spark.sql()`. |
| <img src="docs/icons/delta-lake.png" width="48" alt=""> | **Delta Lake** | Permite inserir e atualizar registros nas tabelas da Silver com `MERGE INTO`. |

## Modelagem dimensional em estrela (Star Schema)

Na Silver, os cadastros de fundos, classes e subclasses ficam em tabelas relacionadas, em uma estrutura semelhante à de um *Snowflake Schema*. Na Gold, o [notebook de modelagem](Gold/Silver-Gold-StarSchema.ipynb) reúne os atributos desses três cadastros em uma única dimensão. Assim, uma consulta por gestor e mês precisa ligar a tabela fato apenas às dimensões de entidade e de data.

**Granularidade.** A tabela fato `facts_informe_diario` foi projetada para armazenar uma linha por entidade e data de competência. Cada linha reúne captações, resgates, patrimônio líquido, valor da cota, valor total e número de cotistas.

**Chave substituta (*surrogate key*).** Um CNPJ de classe pode estar associado a várias subclasses. Para distingui-las, a Gold gera a chave `surr_key` com `sha2` a partir do tipo de fundo ou classe, do CNPJ e do identificador da subclasse, quando disponível.

| Dimensão | Ligação com a fato | Atributos |
| --- | --- | --- |
| `dim_data` | `dt_comptc` → `data_competencia` | Dia, mês, trimestre e ano |
| `dim_entidade_fundos` | `surr_key` → `surr_key` | CNPJ, denominação social, classificação, gestor e administrador |

**Agregação mensal.** Captações e resgates são fluxos que podem ser somados ao longo do mês. Para obter o patrimônio líquido de fechamento, usa-se o saldo do último informe disponível no mês para cada entidade.

## Perguntas respondidas pelas consultas

As perguntas seguem a ordem das células do [notebook de consultas e visualizações](Gold_Query%27s_From_Silver/Query%27s%20with%20Databricks%20Plots.ipynb).

| Célula | Pergunta | O que a consulta retorna |
| :---: | --- | --- |
| 1 | Como variou o número de cotistas entre dois informes consecutivos? | O número de cotistas em cada data, a diferença em relação ao informe anterior e a taxa de crescimento por entidade. |
| 2 | Como evoluíram o patrimônio, o valor da cota e as movimentações do CNPJ selecionado? | A série diária de patrimônio líquido, valor total, valor da cota, captações, resgates e número de cotistas por entidade. |
| 3 | Quais entidades registraram as dez maiores captações líquidas mensais e em quais meses? | Os dez maiores saldos mensais de captações menos resgates em todo o período. Uma entidade pode aparecer em mais de um mês. |
| 4 | Em quais dez meses o valor total dos resgates foi maior? | Os dez meses com os maiores valores de resgates, somando todas as entidades da base. |
| 5 | Em cada ano, qual foi o mês de maior resgate de cada entidade? | O mês, o valor resgatado e a participação desse valor no total anual da entidade. Em caso de empate, a consulta retorna todos os meses empatados. |

As duas primeiras consultas filtram o CNPJ `11.419.818/0001-60`. Para analisar outro fundo ou classe, altere o filtro `WHERE` nas duas células.

## Resultados das consultas

### Evolução diária do patrimônio líquido

A consulta da célula 2 mostra a evolução do patrimônio líquido do CNPJ `11.419.818/0001-60`. No primeiro trimestre de 2025, o patrimônio ultrapassou R$ 100 bilhões e, poucos dias depois, voltou à faixa de R$ 50 bilhões.

![Série diária do patrimônio líquido em 2025 e 2026, com o maior pico no início de 2025](./patrim_liq.png)

### Dez meses com maior volume de resgates

A consulta da célula 4 soma os resgates de todas as entidades da base e seleciona os dez maiores totais mensais. O gráfico apresenta esses meses em ordem cronológica. Dezembro de 2025 registrou o maior volume do período analisado, com aproximadamente R$ 2,06 trilhões em resgates.

![Resgates mensais entre outubro de 2025 e novembro de 2026, com destaque para dezembro de 2025](./meses_mais_resgate.png)

## Como executar no Databricks

Importe o repositório mantendo a estrutura de pastas. Prepare os schemas `raw`, `bronze`, `silver` e `gold`, os volumes da Raw e as permissões de leitura e escrita. Os scripts SQL usam o catálogo `mercado_azuredatabricks`. Se usar outro nome, ajuste também as referências no código.

1. **Raw** — Configure os parâmetros `catalog`, `schema`, `volume` e `source` nos dois notebooks. Para os informes, `full_load=true` solicita os 24 meses de 2025 e 2026. Com `false`, a coleta abrange o mês anterior e o atual. Para os cadastros, informe `date_yyyymm` no formato `AAAAMMDD`, pois o código espera a data completa.
2. **Bronze** — Informe `catalog`, `from_schema`, `target_schema`, `from_table_name` (volume de origem) e `to_table_name` (tabela de destino). Para os cadastros, execute uma vez por arquivo, ajustando também `file_pattern`. Na primeira carga, pule a última consulta de conferência desse notebook até que a tabela `silver.registro_fundo` exista.
3. **Silver** — Execute o notebook uma vez para cada valor de `source` correspondente às tabelas da Bronze — `informe_diario`, `registro_fundo`, `registro_classe` e `registro_subclasse`.
4. **Gold e análises** — Após carregar as quatro tabelas da Silver, execute o notebook do modelo estrela e, em seguida, o de consultas e visualizações.
