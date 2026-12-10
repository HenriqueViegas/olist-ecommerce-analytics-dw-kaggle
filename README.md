# 📊 Olist E-Commerce Analytics — Data Warehouse & Power BI

Projeto de análise de um e-commerce brasileiro com o propósito de construir os modelos **conceitual, lógico e físico** tanto para bancos de dados relacionais (OLTP) quanto para Data Warehouse (OLAP). Inclui o tratamento da base e a transformação dos dados por meio de processos de **ETL**, culminando em uma análise completa com indicadores e insights estratégicos no **Power BI** como ferramenta de *Business Intelligence*.

> 📥 **Fonte dos dados:** As bases originais utilizadas neste projeto estão disponíveis no Kaggle ([Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/code/leandroal/an-lise-do-e-commerce-no-brasil-olist-dataset/input?select=olist_orders_dataset.csv)).

---

## 🎯 1. Objetivo de Negócio

A criação e avaliação dos indicadores tem por objetivo analisar 5 dimensões estratégicas do e-commerce: **Desempenho nas Vendas**, **Logística e Operações**, **Experiência do Cliente**, **Retenção de Clientes** e **Performance dos Vendedores**. Por meio dessas dimensões, diversos KPIs foram estruturados para suportar a tomada de decisão orientada a dados.

O projeto busca responder às seguintes perguntas principais de negócio:

### 1.1. Desempenho de Vendas e Financeiro
- **Qual é o Faturamento Total** da operação?
- **Qual é o Ticket Médio** por pedido e por cliente?
- **Qual é a média de itens por pedido?**
- **Quais são os meios de pagamento mais utilizados** pelos clientes e qual deles representa o maior volume financeiro?
- **Qual é o parcelamento médio** escolhido pelos clientes nas compras?

### 1.2. Logística, Prazos e Operação
- **Qual é o tempo médio de entrega** e como esse indicador varia por estado de destino?
- **Qual é o percentual de pedidos entregues com atraso** em relação à data estimada de entrega?
- **Qual é o tempo médio de aprovação do pagamento** após a realização do pedido?

### 1.3. Comportamento e Retenção de Clientes
- **Qual é a taxa de recompra** da base de clientes?
- **Quais são os estados e cidades com maior concentração de clientes** e maior volume de compras?
- **Como a satisfação do cliente se comporta** quando cruzada com o tempo de entrega e com categorias específicas de produtos? Os atrasos impactam diretamente nas notas baixas?

### 1.4. Performance de Vendedores e Produtos
- **Quem são os Top 10 vendedores** que mais faturam e que mais entregam pedidos dentro do prazo?
- **Quais são as categorias de produtos mais vendidas** em termos de faturamento e de quantidade de itens?
- **Quais produtos possuem o maior percentual de frete proporcional** em relação ao preço de venda?

---

## 🛠️ 2. Stack Tecnológica
- **Banco de Dados & Modelagem:** PostgreSQL / SQL (DDL, DML, ETL)
- **Modelagem de Dados:** Conceitual, Lógica e Física (OLTP e OLAP / Star Schema)
- **Visualização & BI:** Power BI (DAX, Power Query, Storytelling de Dados)
- **Documentação & Diagramas:** draw.io, Markdown

---

## 🗂️ 3. Estrutura do Repositório

```text
olist-ecommerce-analytics-dw-kaggle/
├── assets/                       # Capturas de tela das páginas do dashboard
├── bases_origem/                 # Arquivos CSV originais (Kaggle Olist)
├── diagrama_de_relacionamento/   # Diagramas ER (OLTP e OLAP)
├── docs/
│   ├── modelo_transacional_OLTP/ # Modelos conceitual, lógico e físico (origem)
│   └── modelo_dimensional_OLAP/  # Modelos conceitual, lógico, físico e ETL.sql (DW)
│       └── ETL.sql               # Pipeline de transformação e carga para o DW
├── metricas/
│   ├── Indicadores.pbix          # Arquivo do Power BI
│   └── medidas_dax.md            # Dicionário técnico e fórmulas DAX
├── .gitignore                    # Regras de exclusão de arquivos locais/CSV
└── README.md                     # Documentação geral do projeto
```

## 🏗️ 4. Arquitetura e Modelagem de Dados

### 4.1. Modelo Transacional (OLTP)
Simulação de um banco de dados relacional de um e-commerce considerando relacionamentos e constraints entre as tabelas para evitar conflitos ou registros órfãos.

O banco possui as seguintes tabelas:
- `customers` → Clientes
- `geolocation` → Geolocalização
- `order_items` → Itens do Pedido
- `order_payments` → Pagamento do Pedido
- `order_reviews` → Avaliações do Pedido
- `orders` → Pedidos
- `products` → Produtos
- `sellers` → Vendedores

**Diagrama de Relacionamento OLTP:**

![Diagrama OLTP](diagrama_de_relacionamento/e-commerce-kaggle-OLTP.svg)

### 4.2. Modelo Dimensional (OLAP — Star Schema)
Criação de um Data Warehouse para criação de indicadores estratégicos de vendas e as atividades que se relacionam
  - **Tabelas Fato:** `fato_order_items` e `fato_order_payments`.
  - **Tabelas Dimensão:** `dim_customers`, `dim_orders`, `dim_products`, `dim_sellers`, `dim_data` e `dim_geolocation`.

**Diagrama de Relacionamento OLAP:**

![Diagrama OLAP](diagrama_de_relacionamento/e-commerce-kaggle-OLAP.svg)

---

## 🔄 5. Pipeline ETL e Regras de Negócio
O processo de Extração, Transformação e Carga consolidado no arquivo `ETL.sql` foi desenvolvido em **PostgreSQL** para migrar e modelar os dados da camada transacional `estudos_kaggle_ecommerce` para o Data Warehouse `estudos_kaggle_ecommerce_dw`.
- Principais etapas executadas no `ETL.sql`:
  - Criação das chaves surrogadas para evitar que as chaves naturais sejam utilizadas.
  - Tratamento de datas nulas e pedidos não entregues.
  - Criação da tabela de data com as conversões respectivas (complete_date -> date, year/month/day -> int)

  - **Idempotência e Integridade na Carga:** Uso de `SELECT DISTINCT` combinado com `ON CONFLICT DO NOTHING` nas dimensões para evitar registros duplicados em reexecuções do script, além de chaves surrogadas (`SERIAL`) nas tabelas fato e na dimensão de geolocalização.
  - **Unificação e Deduplicação de Avaliações (`dim_orders`):** Junção entre as tabelas `orders` e `order_reviews` utilizando função de janela (`ROW_NUMBER() OVER (PARTITION BY order_id ORDER BY review_creation_date DESC)`) para garantir unicidade por pedido e manter apenas a avaliação mais recente em casos de múltiplas respostas.
  - **Padronização Geográfica (`dim_geolocation`):** Tratamento de strings nas coordenadas de latitude e longitude, substituindo vírgulas por pontos e convertendo os valores para precisão decimal (`NUMERIC(12,10)`).
  - **Criação da Dimensão Calendário (`dim_data`):** Geração automatizada de série temporal contínua (`generate_series` de `2016-01-01` a `2020-12-31`) com extração de atributos de ano, mês e dia (`INT`) para suportar análises cronológicas.
  - **Chave de Cliente na Tabela Fato (`fato_order_items`):** A tabela `order_items` da origem não possui identificador direto do cliente. O ETL realiza o *join* com `orders` e `customers` para associar cada item ao `customer_unique_id`, conectando diretamente a tabela fato à `dim_customers` e viabilizando análises de retenção.

---

## 📈 6. Visão Geral do Dashboard (Power BI)

> 📐 **Dicionário de Métricas:** Todas as fórmulas DAX e regras de cálculo utilizadas nos KPIs e visuais abaixo estão documentadas em [`metricas/medidas_dax.md`](metricas/medidas_dax.md).

### 6.1. Desempenho de Vendas
- **5 KPIs executivos** para resumir a visão global das vendas:
  - **Faturamento:** valor total de faturamento bruto.
  - **Ticket Médio por Pedido:** valor médio gerado por pedido.
  - **Ticket Médio por Cliente:** valor médio gasto por cliente único.
  - **Média de Itens por Pedido:** quantidade média de itens que compõem cada pedido.
  - **Tempo Médio de Parcelamento:** quantidade média de parcelas escolhida pelos clientes nas compras.
- **Evolução Temporal do Faturamento:** permite acompanhar o crescimento da receita ao longo do tempo e identificar sazonalidades.
- **Meios de Pagamento Mais Utilizados:** exibe as formas de pagamento preferidas pelos clientes e sua representatividade no faturamento.
- **Faturamento por Estado:** destaca os estados com maior concentração de volume financeiro de vendas.
- **Faturamento por Categoria de Produto:** identifica as categorias que mais convertem em receita para a operação.

![Desempenho de Vendas](assets/desempenho_vendas.png)

### 6.2. Logística e Operações
- **5 KPIs executivos** para resumir a visão operacional da entrega:
  - **Tempo Médio de Entrega (Dias):** tempo médio total que o produto leva da compra até chegar ao cliente.
  - **% Pedidos Entregues em Atraso:** percentual de pedidos entregues após o prazo estimado.
  - **Tempo Médio de Aprovação (Horas):** tempo médio decorrido desde a realização do pedido até a aprovação do pagamento.
  - **Tempo Médio de Postagem (Horas):** tempo médio decorrido desde o pedido até a postagem no ponto de coleta/transportadora.
  - **Frete Médio:** valor médio cobrado pelo frete por pedido/item.
- **Tempo Médio de Entrega por Estado:** permite acompanhar quais estados possuem prazos maiores de entrega em dias.
- **% de Pedidos em Atraso por Estado:** exibe a taxa de atrasos por UF, destacando as regiões com menor eficiência logística.
- **Evolução Mensal: Prazo de Entrega x % de Atraso:** compara ao longo do tempo o prazo médio de entrega com o percentual de atrasos no mesmo mês.
- **Frete Médio por Estado:** identifica quais estados apresentam os custos de frete mais elevados.
- **Frete Médio por Categoria de Produto:** identifica as categorias com frete mais caro, permitindo relacionar esse custo às características físicas (como peso e dimensões) dos produtos.

![Logística e Operações](assets/logistica-operacoes.png)

### 6.3. Retenção de Clientes
- **3 KPIs executivos** para resumir o comportamento de recompra e fidelização da base:
  - **Taxa de Recompra:** percentual de clientes únicos que realizaram mais de 1 pedido.
  - **Quantidade de Clientes Recorrentes:** volume absoluto de clientes que compraram mais de 1 vez.
  - **Faturamento Recorrente:** receita gerada pelos clientes que voltaram a comprar (volume financeiro da base recorrente).
- **Soma do Faturamento por Tipo de Recorrência:** compara o volume financeiro gerado por clientes de compra única frente aos clientes recorrentes.
- **Total de Clientes Únicos por Perfil de Recorrência:** exibe a distribuição de clientes por faixa de frequência, de 1 pedido (compra única) até 4 ou mais pedidos.
- **Ticket Médio por Tipo de Recorrência:** compara o gasto médio entre clientes de compra única e clientes recorrentes.
- **Top 10 Clientes que Compraram Mais de 1 Vez:** identifica os IDs dos clientes recorrentes com maior volume financeiro acumulado e sua quantidade de pedidos.
- **Percentual de Clientes por Estado:** permite verificar em quais estados está localizada a maior concentração da base de clientes.
- **Distribuição de Pedidos por Estado:** apresenta de forma visual e geográfica (mapa de bolhas) o volume de pedidos por UF.

![Retenção de Clientes](assets/retencao-clientes.png)

### 6.4. Experiência do Cliente
- **3 KPIs executivos** para resumir a percepção e a satisfação pós-compra do cliente:
  - **Nota Média de Avaliação:** média das notas de avaliação atribuídas pelos clientes (escala de 1 a 5).
  - **% Notas Baixas (1 ou 2):** percentual de avaliações baixas, indicando insatisfação na experiência de compra/entrega.
  - **% Notas Altas (4 ou 5):** percentual de avaliações altas, indicando satisfação geral dos clientes.
- **Nota Média x Tempo de Entrega por Categoria:** cruza as categorias de produtos com nota média, % de notas baixas (até 2) e tempo de entrega para avaliar se prazos maiores se associam a piores avaliações.
- **Nota Média por Status de Entrega:** compara a nota média entre pedidos entregues no prazo, entregues com atraso e não entregues.
- **Volume de Pedidos e Prazo Médio por Nota:** relaciona o volume de pedidos e o prazo médio de entrega por nota atribuída, evidenciando o impacto do prazo na avaliação e onde se concentra o maior volume de entregas.

![Experiência do Cliente](assets/experiencia-cliente.png)

### 6.5. Performance do Vendedor
- **Tabela de Faturamento e Notas por Vendedor:** lista os vendedores com faturamento total, faturamento entregue dentro do prazo, percentual de entregas no prazo e nota média de avaliação.
- **Quantidade de Produto Vendido por Categoria de Produto:** identifica as categorias com maior giro e volume de unidades vendidas.
- **Tabela de Frete x Preço por Vendedor e Categoria:** relaciona o peso médio e o valor do frete ao preço do item por vendedor e categoria, permitindo identificar quais operações sofrem maior impacto do custo logístico proporcional.
- **% do Frete Sobre o Preço por Categoria de Produto:** destaca as categorias em que o frete representa a maior fatia proporcional sobre o valor de venda do produto.

![Performance do Vendedor](assets/performance-vendedor.png)

---

## 💡 7. Principais Conclusões e Insights
- **Desempenho de Vendas**
  - A linha de tendência indica crescimento gradativo do faturamento ao longo do período, apesar de quedas pontuais em determinados meses.
  - Cerca de 73,08% dos pedidos utilizam cartão de crédito como meio de pagamento, com parcelamento médio entre 2 e 3 vezes.
  - A categoria `beleza_saude` lidera o faturamento, respondendo por quase 10% do total de vendas sozinha.
  - São Paulo concentra o maior volume financeiro de vendas, representando cerca de 38% do faturamento.

- **Logística e Operações**
  - Roraima apresenta o maior tempo médio de entrega, exigindo uma análise mais detalhada para investigar gargalos de transportadoras, infraestrutura/condições das rotas, baixo volume de pedidos para a distância ou outros fatores externos.
  - Alagoas registra o maior percentual de entregas em atraso (cerca de 24%), sendo recomendável aprofundar a investigação sobre as causas operacionais desse desempenho.

- **Retenção e Experiência do Cliente**
  - A taxa de recompra é baixa: apenas cerca de 3% dos clientes realizam mais de 1 pedido, evidenciando espaço para estratégias de fidelização e pós-venda.
  - A diferença de ticket médio entre clientes de compra única e clientes recorrentes é pouco expressiva (cerca de R$ 14).
  - A categoria `seguros_e_servicos` apresenta a pior avaliação média pelos clientes e um prazo médio de entrega de 15 dias (3 dias acima da média global), sendo recomendado investigar as causas dessa insatisfação para melhorar a experiência.

- **Performance de Vendedores e Catálogo**
  - A categoria `cama_mesa_banho` lidera o volume de unidades vendidas, representando uma oportunidade estratégica para expansão de portfólio ou desenvolvimento de novas linhas e variedades.
  - A categoria `flores` registra um percentual elevado de frete sobre o preço (44,04%), possivelmente associado à perecibilidade, urgência e cuidados especiais no transporte, ponto que merece investigação para confirmar a causa e otimizar a logística.

---

## 🚀 8. Como Reproduzir o Projeto
1. Baixar os arquivos CSV originais diretamente no [Kaggle (Olist Dataset)](https://www.kaggle.com/code/leandroal/an-lise-do-e-commerce-no-brasil-olist-dataset/input?select=olist_orders_dataset.csv) e salvá-los na pasta `bases_origem/`.
2. Subir uma instância local do PostgreSQL via Docker:
   ```bash
   docker run --name projeto_kaggle_ecommerce -p 5445:5432 -e POSTGRES_USER=postgres -e POSTGRES_PASSWORD=postgres -e POSTGRES_DB=dbestudokaggle -d postgres:17.5
   ```
3. Executar os scripts DDL para criação das estruturas relacionais (`modelo_fisico.sql`) e dimensionais (`modelo_fisico_olap.sql`).
4. Executar o script `ETL.sql` para realizar o tratamento, transformação e carga no Data Warehouse (`estudos_kaggle_ecommerce_dw`).
5. Abrir o arquivo `metricas/Indicadores.pbix` no Power BI Desktop e atualizar a conexão com o banco de dados local.

---

## 👤 Autor
**Henrique Viegas D'Agostini**
[![LinkedIn](https://img.shields.io/badge/LinkedIn-0077B5?style=for-the-badge&logo=linkedin&logoColor=white)](https://www.linkedin.com/in/henriqueviegas/)
[![GitHub](https://img.shields.io/badge/GitHub-100000?style=for-the-badge&logo=github&logoColor=white)](https://github.com/HenriqueViegas)