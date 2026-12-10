# 📐 Dicionário de Medidas DAX — Olist E-Commerce Analytics

Documentação técnica das medidas criadas na tabela dedicada **`Medidas DAX`** do Power BI, organizadas por domínio de negócio para suportar os KPIs e visuais do relatório.

---

## 👥 1. Clientes

**Medidas desta seção:** [`qtd_pedidos_cliente`](#qtd_pedidos_cliente) · [`clientes_recorrentes`](#clientes_recorrentes) · [`taxa_recompra`](#taxa_recompra) · [`faturamento_recorrentes`](#faturamento_recorrentes) · [`percentual_clientes_por_estado`](#percentual_clientes_por_estado) · [`nota_media_avaliacao`](#nota_media_avaliacao) · [`percentual_notas_altas`](#percentual_notas_altas) · [`percentual_notas_baixas`](#percentual_notas_baixas) · [`total_clientes_unicos`](#total_clientes_unicos)

---

### `qtd_pedidos_cliente`
- **Objetivo:** Calcular a quantidade de pedidos distintos no contexto atual de filtro (por cliente, estado, perfil etc.).
- **Regra / Lógica:** Conta os valores distintos de `order_id` na tabela `fato_order_items`.

```dax
qtd_pedidos_cliente = 
DISTINCTCOUNT('estudos_kaggle_ecommerce_dw fato_order_items'[order_id])
```
---
### `clientes_recorrentes`
- **Objetivo:** Identificar quantos clientes únicos realizaram mais de uma compra.
- **Regra / Lógica:** Filtra os valores distintos de `customer_unique_id` onde a contagem distinta de `order_id` (`CALCULATE(DISTINCTCOUNT(...))`) é maior que `1` e conta as linhas resultantes.

```dax
clientes_recorrentes = 
COUNTROWS(
    FILTER(
        VALUES('estudos_kaggle_ecommerce_dw fato_order_items'[customer_unique_id]),
        CALCULATE(DISTINCTCOUNT('estudos_kaggle_ecommerce_dw fato_order_items'[order_id])) > 1
    )
)
```
---
### `taxa_recompra`
- **Objetivo:** Medir o percentual da base de clientes que retornou para fazer novas compras.
- **Regra / Lógica:** Divide `[clientes_recorrentes]` por `[total_clientes_unicos]`, retornando `0` em caso de divisão por zero.

```dax
taxa_recompra = 
DIVIDE(
    [clientes_recorrentes],
    [total_clientes_unicos],
    0
)
```
---
### `faturamento_recorrentes`
- **Objetivo:** Calcular o faturamento total gerado exclusivamente pelos clientes recorrentes.
- **Regra / Lógica:** Avalia `[soma_faturamento]` filtrando os `customer_unique_id` distintos cuja medida `[qtd_pedidos_cliente]` seja maior que `1`.

```dax
faturamento_recorrentes = 
CALCULATE(
    [soma_faturamento],
    FILTER(
        VALUES('estudos_kaggle_ecommerce_dw fato_order_items'[customer_unique_id]),
        [qtd_pedidos_cliente] > 1
    )
)
```
---
### `percentual_clientes_por_estado`
- **Objetivo:** Calcular a participação percentual de cada estado (UF) no total de clientes únicos.
- **Regra / Lógica:** Divide `[total_clientes_unicos]` do contexto atual pelo total geral removendo filtros de `'estudos_kaggle_ecommerce_dw dim_customers'` com `ALL(...)`.

```dax
percentual_clientes_por_estado = 
    DIVIDE(
        [total_clientes_unicos],
        CALCULATE(
            [total_clientes_unicos],
            ALL('estudos_kaggle_ecommerce_dw dim_customers')
        ),
        0
    )
```
---
### `nota_media_avaliacao`
- **Objetivo:** Calcular a média das notas de avaliação (`review_score`) atribuídas pelos clientes.
- **Regra / Lógica:** Calcula `AVERAGE('estudos_kaggle_ecommerce_dw dim_orders'[review_score])` ativando filtro bidirecional (`CROSSFILTER(..., BOTH)`) entre `fato_order_items[order_id]` e `dim_orders[order_id]` para responder a filtros originados na tabela fato ou dimensões ligadas a ela.

```dax
nota_media_avaliacao = 
CALCULATE(
    AVERAGE('estudos_kaggle_ecommerce_dw dim_orders'[review_score]),
    CROSSFILTER(
        'estudos_kaggle_ecommerce_dw fato_order_items'[order_id],
        'estudos_kaggle_ecommerce_dw dim_orders'[order_id],
        BOTH
    )
)
```
---
### `percentual_notas_altas`
- **Objetivo:** Medir a proporção de pedidos avaliados com notas altas (`4` ou `5`) sobre o total de pedidos avaliados.
- **Regra / Lógica:** Calcula pedidos distintos com `review_score >= 4` (`_notas_altas`) e divide pelo total de pedidos distintos com `review_score` não vazio (`_total_avaliados`), aplicando filtro bidirecional em `order_id`.

```dax
percentual_notas_altas = 
VAR _notas_altas = 
    CALCULATE(
        DISTINCTCOUNT('estudos_kaggle_ecommerce_dw dim_orders'[order_id]),
        'estudos_kaggle_ecommerce_dw dim_orders'[review_score] >= 4,
        CROSSFILTER(
            'estudos_kaggle_ecommerce_dw fato_order_items'[order_id],
            'estudos_kaggle_ecommerce_dw dim_orders'[order_id],
            BOTH
        )
    )
VAR _total_avaliados = 
    CALCULATE(
        DISTINCTCOUNT('estudos_kaggle_ecommerce_dw dim_orders'[order_id]),
        NOT(ISBLANK('estudos_kaggle_ecommerce_dw dim_orders'[review_score])),
        CROSSFILTER(
            'estudos_kaggle_ecommerce_dw fato_order_items'[order_id],
            'estudos_kaggle_ecommerce_dw dim_orders'[order_id],
            BOTH
        )
    )
RETURN
DIVIDE(_notas_altas, _total_avaliados, 0)
```
---
### `percentual_notas_baixas`
- **Objetivo:** Medir a proporção de pedidos avaliados com notas baixas (`1` ou `2`) sobre o total de pedidos avaliados.
- **Regra / Lógica:** Calcula pedidos distintos com `review_score <= 2` (`_notas_baixas`) e divide pelo total de pedidos distintos com `review_score` não vazio (`_total_avaliados`), aplicando filtro bidirecional em `order_id`.

```dax
percentual_notas_baixas = 
VAR _notas_baixas = 
    CALCULATE(
        DISTINCTCOUNT('estudos_kaggle_ecommerce_dw dim_orders'[order_id]),
        'estudos_kaggle_ecommerce_dw dim_orders'[review_score] <= 2,
        CROSSFILTER(
            'estudos_kaggle_ecommerce_dw fato_order_items'[order_id],
            'estudos_kaggle_ecommerce_dw dim_orders'[order_id],
            BOTH
        )
    )
VAR _total_avaliados = 
    CALCULATE(
        DISTINCTCOUNT('estudos_kaggle_ecommerce_dw dim_orders'[order_id]),
        NOT(ISBLANK('estudos_kaggle_ecommerce_dw dim_orders'[review_score])),
        CROSSFILTER(
            'estudos_kaggle_ecommerce_dw fato_order_items'[order_id],
            'estudos_kaggle_ecommerce_dw dim_orders'[order_id],
            BOTH
        )
    )
RETURN
DIVIDE(_notas_baixas, _total_avaliados, 0)
```
---
### `total_clientes_unicos`
- **Objetivo:** Contabilizar o total de clientes únicos na base de pedidos.
- **Regra / Lógica:** Realiza a contagem distinta de `customer_unique_id` na tabela `fato_order_items` (chave de identidade única do cliente, evitando distorções de `customer_id` por pedido).
```dax
total_clientes_unicos = 
DISTINCTCOUNT('estudos_kaggle_ecommerce_dw fato_order_items'[customer_unique_id])
```

---

## 🚚 2. Logística

**Medidas desta seção:** [`frete_medio`](#frete_medio) · [`percentual_pedidos_atrasados`](#percentual_pedidos_atrasados) · [`tempo_medio_aprovacao_horas`](#tempo_medio_aprovacao_horas) · [`tempo_medio_entrega`](#tempo_medio_entrega) · [`tempo_medio_entrega_dinamico`](#tempo_medio_entrega_dinamico) · [`tempo_medio_postagem_horas`](#tempo_medio_postagem_horas)

---

### `frete_medio`
- **Objetivo:** Calcular o valor médio de frete por pedido distinto no contexto atual.
- **Regra / Lógica:** Soma `freight_value` na tabela `fato_order_items` (`_frete_total`), calcula a contagem distinta de `order_id` com filtro bidirecional em `order_id` (`_qtd_pedidos`) e divide os dois valores (retornando `0` em divisão por zero).

```dax
frete_medio = 
VAR _frete_total = SUM('estudos_kaggle_ecommerce_dw fato_order_items'[freight_value])
VAR _qtd_pedidos = 
    CALCULATE(
        DISTINCTCOUNT('estudos_kaggle_ecommerce_dw fato_order_items'[order_id]),
        CROSSFILTER(
            'estudos_kaggle_ecommerce_dw fato_order_items'[order_id],
            'estudos_kaggle_ecommerce_dw dim_orders'[order_id],
            BOTH
        )
    )
RETURN
DIVIDE(_frete_total, _qtd_pedidos, 0)
```

---

### `percentual_pedidos_atrasados`
- **Objetivo:** Medir a proporção de pedidos entregues após a data estimada em relação ao total de pedidos entregues.
- **Regra / Lógica:** Conta pedidos na `dim_orders` em que `order_delivered_customer_date > order_estimated_delivery_date` e divide pela contagem de pedidos com `order_delivered_customer_date` não vazia, ativando filtro bidirecional (`BOTH`) em `order_id`.

```dax
percentual_pedidos_atrasados = 
CALCULATE(
    DIVIDE(
        COUNTROWS(
            FILTER(
                'estudos_kaggle_ecommerce_dw dim_orders',
                'estudos_kaggle_ecommerce_dw dim_orders'[order_delivered_customer_date] > 'estudos_kaggle_ecommerce_dw dim_orders'[order_estimated_delivery_date]
            )
        ),
        COUNTROWS(
            FILTER(
                'estudos_kaggle_ecommerce_dw dim_orders',
                NOT(ISBLANK('estudos_kaggle_ecommerce_dw dim_orders'[order_delivered_customer_date]))
            )
        ),
        0
    ),
    CROSSFILTER(
        'estudos_kaggle_ecommerce_dw fato_order_items'[order_id],
        'estudos_kaggle_ecommerce_dw dim_orders'[order_id],
        BOTH
    )
)
```

---

### `tempo_medio_aprovacao_horas`
- **Objetivo:** Calcular o tempo médio (em horas) entre a realização do pedido e a aprovação do pagamento.
- **Regra / Lógica:** Aplica `AVERAGEX` sobre `'estudos_kaggle_ecommerce_dw dim_orders'` calculando `DATEDIFF(order_purchase_timestamp, order_approved_at, HOUR)` apenas para registros com `order_approved_at` preenchido.

```dax
tempo_medio_aprovacao_horas = 
CALCULATE(
    AVERAGEX(
        'estudos_kaggle_ecommerce_dw dim_orders',
        DATEDIFF(
            'estudos_kaggle_ecommerce_dw dim_orders'[order_purchase_timestamp],
            'estudos_kaggle_ecommerce_dw dim_orders'[order_approved_at],
            HOUR
        )
    ),
    NOT(ISBLANK('estudos_kaggle_ecommerce_dw dim_orders'[order_approved_at]))
)
```

---

### `tempo_medio_entrega`
- **Objetivo:** Calcular o prazo médio de entrega (em dias) para pedidos entregues ao cliente.
- **Regra / Lógica:** Calcula a média de `INT('estudos_kaggle_ecommerce_dw dim_orders'[dias_entrega])` via `AVERAGEX` filtrando pedidos com `order_delivered_customer_date` não vazio e aplicando `CROSSFILTER(..., BOTH)` em `order_id`.

```dax
tempo_medio_entrega = 
CALCULATE(
    AVERAGEX(
        'estudos_kaggle_ecommerce_dw dim_orders',
        INT('estudos_kaggle_ecommerce_dw dim_orders'[dias_entrega])
    ),
    NOT(ISBLANK('estudos_kaggle_ecommerce_dw dim_orders'[order_delivered_customer_date])),
    CROSSFILTER(
        'estudos_kaggle_ecommerce_dw fato_order_items'[order_id],
        'estudos_kaggle_ecommerce_dw dim_orders'[order_id],
        BOTH
    )
)
```

---

### `tempo_medio_entrega_dinamico`
- **Objetivo:** Calcular o prazo médio de entrega (em dias) de forma responsiva aos filtros propagados a partir da `dim_orders` para a tabela fato.
- **Regra / Lógica:** Semelhante a `tempo_medio_entrega`, utiliza `AVERAGEX` sobre `INT('estudos_kaggle_ecommerce_dw dim_orders'[dias_entrega])` com `order_delivered_customer_date` não vazio e `CROSSFILTER(..., Both)` em `order_id`.

```dax
tempo_medio_entrega_dinamico = 
CALCULATE(
    AVERAGEX(
        'estudos_kaggle_ecommerce_dw dim_orders',
        INT('estudos_kaggle_ecommerce_dw dim_orders'[dias_entrega])
    ),
    NOT(ISBLANK('estudos_kaggle_ecommerce_dw dim_orders'[order_delivered_customer_date])),
    CROSSFILTER(
        'estudos_kaggle_ecommerce_dw dim_orders'[order_id], 
        'estudos_kaggle_ecommerce_dw fato_order_items'[order_id], 
        Both
    )
)
```

---

### `tempo_medio_postagem_horas`
- **Objetivo:** Calcular o tempo médio (em horas) entre a aprovação do pagamento e a postagem/coleta pela transportadora.
- **Regra / Lógica:** Filtra linhas da `dim_orders` onde `order_approved_at` e `order_delivered_carrier_date` estão preenchidos, calcula `DATEDIFF(..., HOUR)` com `AVERAGEX` e aplica filtro bidirecional em `order_id`.

```dax
tempo_medio_postagem_horas = 
CALCULATE(
    AVERAGEX(
        FILTER(
            'estudos_kaggle_ecommerce_dw dim_orders',
            NOT(ISBLANK('estudos_kaggle_ecommerce_dw dim_orders'[order_approved_at])) &&
            NOT(ISBLANK('estudos_kaggle_ecommerce_dw dim_orders'[order_delivered_carrier_date]))
        ),
        DATEDIFF(
            'estudos_kaggle_ecommerce_dw dim_orders'[order_approved_at],
            'estudos_kaggle_ecommerce_dw dim_orders'[order_delivered_carrier_date],
            HOUR
        )
    ),
    CROSSFILTER(
        'estudos_kaggle_ecommerce_dw fato_order_items'[order_id],
        'estudos_kaggle_ecommerce_dw dim_orders'[order_id],
        BOTH
    )
)
```

---

## 💰 3. Vendas

**Medidas desta seção:** [`media_itens_pedido`](#media_itens_pedido) · [`parcelamento_medio_pgto_escolhido`](#parcelamento_medio_pgto_escolhido) · [`qdt_pagamentos`](#qdt_pagamentos) · [`soma_faturamento`](#soma_faturamento) · [`ticket_medio_cliente`](#ticket_medio_cliente) · [`ticket_medio_pedido`](#ticket_medio_pedido)

---

### `media_itens_pedido`
- **Objetivo:** Calcular a quantidade média de itens por pedido (basket size).
- **Regra / Lógica:** Conta os registros de `order_item_id` na tabela `fato_order_items` (`_qtd_itens`), divide pela contagem distinta de `order_id` (`_qtd_pedidos`) e retorna `0` em caso de divisão por zero.

```dax
media_itens_pedido = 
VAR _qtd_itens = COUNT('estudos_kaggle_ecommerce_dw fato_order_items'[order_item_id])
VAR _qtd_pedidos = DISTINCTCOUNT('estudos_kaggle_ecommerce_dw fato_order_items'[order_id])
RETURN
DIVIDE(_qtd_itens, _qtd_pedidos, 0)
```

---

### `parcelamento_medio_pgto_escolhido`
- **Objetivo:** Calcular a quantidade média de parcelas selecionadas pelos clientes nos pagamentos.
- **Regra / Lógica:** Aplica `AVERAGE` sobre a coluna `payment_installments` da tabela `fato_order_payments`.

```dax
parcelamento_medio_pgto_escolhido = AVERAGE('estudos_kaggle_ecommerce_dw fato_order_payments'[payment_installments])
```

---

### `qdt_pagamentos`
- **Objetivo:** Contabilizar a quantidade de ocorrências de pagamento no contexto atual.
- **Regra / Lógica:** Conta `order_id` em `fato_order_payments` aplicando `CROSSFILTER(..., BOTH)` entre `fato_order_items[order_id]` e `dim_orders[order_id]` para propagar filtros entre as tabelas relacionadas.

```dax
qdt_pagamentos = 
CALCULATE(
    COUNT('estudos_kaggle_ecommerce_dw fato_order_payments'[order_id]),
    CROSSFILTER(
        'estudos_kaggle_ecommerce_dw fato_order_items'[order_id],
        'estudos_kaggle_ecommerce_dw dim_orders'[order_id],
        BOTH
    )
)
```

---

### `soma_faturamento`
- **Objetivo:** Calcular o faturamento bruto total dos itens vendidos.
- **Regra / Lógica:** Soma o campo `price` na tabela `fato_order_items`.

```dax
soma_faturamento = SUM('estudos_kaggle_ecommerce_dw fato_order_items'[price])
```

---

### `ticket_medio_cliente`
- **Objetivo:** Calcular o valor médio gasto por cliente único.
- **Regra / Lógica:** Conta os valores distintos de `customer_unique_id` em `dim_customers` no contexto da tabela `fato_order_items` (`_qtd_clientes`) e divide `[soma_faturamento]` por `_qtd_clientes` (retornando `0` em divisão por zero).

```dax
ticket_medio_cliente = 
VAR _qtd_clientes = 
    CALCULATE(
        DISTINCTCOUNT('estudos_kaggle_ecommerce_dw dim_customers'[customer_unique_id]),
        'estudos_kaggle_ecommerce_dw fato_order_items'
    )
RETURN
DIVIDE([soma_faturamento], _qtd_clientes, 0)
```

---

### `ticket_medio_pedido`
- **Objetivo:** Calcular o valor médio gerado por pedido distinto.
- **Regra / Lógica:** Divide `[soma_faturamento]` pela contagem distinta de `order_id` na tabela `fato_order_items`.

```dax
ticket_medio_pedido = DIVIDE([soma_faturamento], DISTINCTCOUNT('estudos_kaggle_ecommerce_dw fato_order_items'[order_id]))
```

---

## 🏪 4. Vendedor

**Medidas desta seção:** [`faturamento_por_vendedor_dentro_do_prazo`](#faturamento_por_vendedor_dentro_do_prazo) · [`percentual_frete_sobre_preco`](#percentual_frete_sobre_preco) · [`qtd_produto_vendido`](#qtd_produto_vendido) · [`soma_frete`](#soma_frete) · [`taxa_entregas_no_prazo`](#taxa_entregas_no_prazo)

---

### `faturamento_por_vendedor_dentro_do_prazo`
- **Objetivo:** Calcular o faturamento correspondente aos pedidos entregues no prazo ou antes da data estimada.
- **Regra / Lógica:** Avalia `[soma_faturamento]` filtrando registros em `dim_orders` com `order_delivered_customer_date` preenchido e menor ou igual a `order_estimated_delivery_date`.

```dax
faturamento_por_vendedor_dentro_do_prazo = 
    CALCULATE(
        [soma_faturamento],
        'estudos_kaggle_ecommerce_dw dim_orders'[order_delivered_customer_date] <= 'estudos_kaggle_ecommerce_dw dim_orders'[order_estimated_delivery_date],
        NOT(ISBLANK('estudos_kaggle_ecommerce_dw dim_orders'[order_delivered_customer_date]))
    )
```

---

### `percentual_frete_sobre_preco`
- **Objetivo:** Medir o peso proporcional do frete em relação ao valor de venda dos itens.
- **Regra / Lógica:** Divide `[soma_frete]` pela soma de `price` em `fato_order_items`, retornando `0` em caso de divisão por zero.

```dax
percentual_frete_sobre_preco = 
DIVIDE(
    [soma_frete],
    SUM('estudos_kaggle_ecommerce_dw fato_order_items'[price]),
    0
)
```

---

### `qtd_produto_vendido`
- **Objetivo:** Contabilizar a quantidade total de unidades/itens vendidos no contexto atual.
- **Regra / Lógica:** Conta os registros de `order_item_id` na tabela `fato_order_items`.

```dax
qtd_produto_vendido = COUNT('estudos_kaggle_ecommerce_dw fato_order_items'[order_item_id])
```

---

### `soma_frete`
- **Objetivo:** Calcular o valor total acumulado de frete nos itens vendidos.
- **Regra / Lógica:** Soma a coluna `freight_value` na tabela `fato_order_items`.

```dax
soma_frete = 
SUM('estudos_kaggle_ecommerce_dw fato_order_items'[freight_value])
```

---

### `taxa_entregas_no_prazo`
- **Objetivo:** Medir o percentual de pedidos entregues dentro ou antes do prazo estimado sobre o total de pedidos entregues.
- **Regra / Lógica:** Calcula pedidos distintos (`order_id`) entregues com `order_delivered_customer_date <= order_estimated_delivery_date` (`_pedidos_no_prazo`) e divide pela contagem distinta de `order_id` com data de entrega preenchida (`_total_pedidos_entregues`), retornando `0` em caso de divisão por zero.

```dax
taxa_entregas_no_prazo = 
VAR _pedidos_no_prazo = 
    CALCULATE(
        DISTINCTCOUNT('estudos_kaggle_ecommerce_dw fato_order_items'[order_id]),
        NOT(ISBLANK('estudos_kaggle_ecommerce_dw dim_orders'[order_delivered_customer_date])),
        'estudos_kaggle_ecommerce_dw dim_orders'[order_delivered_customer_date] <= 'estudos_kaggle_ecommerce_dw dim_orders'[order_estimated_delivery_date]
    )
VAR _total_pedidos_entregues = 
    CALCULATE(
        DISTINCTCOUNT('estudos_kaggle_ecommerce_dw fato_order_items'[order_id]),
        NOT(ISBLANK('estudos_kaggle_ecommerce_dw dim_orders'[order_delivered_customer_date]))
    )
RETURN
DIVIDE(_pedidos_no_prazo, _total_pedidos_entregues, 0)
```

---