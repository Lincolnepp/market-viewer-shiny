![R](https://img.shields.io/badge/R-4.3%2B-276DC3?logo=r&logoColor=white)
![Shiny](https://img.shields.io/badge/Shiny-Dashboard-1F77B4?logo=rstudio&logoColor=white)
![Arquitectura](https://img.shields.io/badge/Arquitectura-box%20%7C%20R6-0F172A)
![Estado](https://img.shields.io/badge/Estado-Listo%20para%20portafolio-1F8A70)
![Proveedor](https://img.shields.io/badge/Datos-Yahoo%20Finance-6B7280)

# Market Viewer Shiny

Dashboard financiero en `R/Shiny` para explorar acciones globales, comparar desempeno historico y monitorear si cada bolsa esta abierta o cerrada.

## Resumen

`Market Viewer Shiny` esta pensado como una pieza de portafolio tecnico: una aplicacion modular, visualmente cuidada y orientada a producto real. Permite buscar acciones por nombre o ticker, seguir varias bolsas al mismo tiempo y presentar un panel principal con una jerarquia visual fuerte, lista para screenshots en GitHub.

## Lo mas importante

- Biblioteca curada con `105` tickers.
- Cobertura visible en `NASDAQ`, `NYSE`, `BVC`, `TSE`, `LSE`, `TSX`, `XETRA` y `B3`.
- Busqueda remota por nombre o ticker via Yahoo Finance.
- Chart principal interactivo con `plotly`.
- Estado de mercado por bolsa con logica local desacoplada.
- Arquitectura mantenible con `box` y `R6`.

## Enfoque de producto

Esta version prioriza:

- una UI sobria, moderna y premium;
- una experiencia de dashboard financiero lista para portafolio;
- separacion clara entre UI, server, servicios, estado y utilidades;
- capacidad de cambiar el proveedor de datos despues sin rehacer toda la app.

## Funcionalidades

### Exploracion de activos

- busqueda por nombre de empresa;
- busqueda por ticker;
- seleccion multiple de acciones;
- seleccion rapida por bolsa.

### Visualizacion

- panel principal de serie historica como elemento protagonista;
- comparacion normalizada cuando se seleccionan varios activos;
- metricas resumen por ticker;
- estado de mercado con badges de `Abierta` y `Cerrada`;
- ultima actualizacion visible en pantalla.

### Experiencia

- refresco automatico de precios en segundo plano;
- refresco rapido del estado de mercado;
- manejo de errores sin romper la app;
- interfaz completamente en espanol.

## Mercados cubiertos

### USA

- `NASDAQ`
- `NYSE`

### Latinoamerica

- `BVC` Colombia
- `B3` Brasil

### Europa

- `LSE` Reino Unido
- `XETRA` Alemania

### Asia

- `TSE` Japon

### Norteamerica

- `TSX` Canada

## Ejemplos de tickers incluidos

### USA

- `AAPL`
- `MSFT`
- `NVDA`
- `ADBE`
- `AVGO`
- `BAC`
- `V`
- `PG`

### Colombia

- `ECOPETROL.CL`
- `PFAVAL.CL`
- `GEB.CL`
- `NUTRESA.CL`
- `BOGOTA.CL`
- `MINEROS.CL`
- `PROMIGAS.CL`
- `CNEC.CL`

### Japon

- `7203.T`
- `6758.T`
- `9983.T`
- `8058.T`
- `6501.T`

### Reino Unido

- `VOD.L`
- `SHEL.L`
- `BATS.L`
- `BARC.L`
- `REL.L`

### Canada

- `SHOP.TO`
- `RY.TO`
- `TRP.TO`
- `BAM.TO`

### Alemania

- `SAP.DE`
- `ADS.DE`
- `VOW3.DE`
- `MUV2.DE`

### Brasil

- `PETR4.SA`
- `VALE3.SA`
- `B3SA3.SA`
- `EGIE3.SA`
- `KLBN11.SA`

## Sufijos utiles

- `.CL`: Colombia
- `.T`: Japon
- `.L`: Reino Unido
- `.TO`: Canada
- `.DE`: Alemania
- `.SA`: Brasil

## Stack tecnico

- `R`
- `Shiny`
- `bslib`
- `box`
- `R6`
- `plotly`
- `quantmod`
- `dplyr`

## Arquitectura

```text
market-viewer/
|-- app.R
|-- README.md
|-- RESEARCH.md
|-- R/
|   |-- app/
|   |   |-- ui.r
|   |   `-- server.r
|   |-- models/
|   |   `-- app_state.r
|   |-- modules/
|   |   |-- filters_module.r
|   |   |-- market_status_module.r
|   |   |-- price_chart_module.r
|   |   `-- summary_module.r
|   |-- services/
|   |   |-- exchange_status_service.r
|   |   `-- market_data_service.r
|   `-- utils/
|       |-- constants.r
|       |-- data_providers.r
|       `-- time_utils.r
`-- www/
    `-- custom.css
```

## Capa de datos

El proyecto usa Yahoo Finance como proveedor inicial de precios y busqueda. La integracion esta aislada para permitir reemplazarla por otro proveedor mas adelante.

## Dependencias

Instala estos paquetes en R:

```r
install.packages(c(
  "shiny",
  "bslib",
  "box",
  "R6",
  "quantmod",
  "dplyr",
  "tibble",
  "purrr",
  "ggplot2",
  "plotly",
  "lubridate",
  "timeDate",
  "scales",
  "zoo",
  "jsonlite",
  "curl"
))
```

## Como ejecutar localmente

1. Abre `market-viewer.Rproj` en RStudio.
2. Verifica que la sesion este en la raiz del proyecto.
3. Instala las dependencias si hace falta.
4. Ejecuta:

```r
shiny::runApp()
```

## Limitaciones conocidas

- No es streaming tick-by-tick real.
- La busqueda por nombre depende de como Yahoo indexa cada emisor.
- En algunos mercados, el ticker exacto sigue siendo la opcion mas confiable.

## Valor de portafolio

Este proyecto muestra:

- arquitectura modular limpia en Shiny;
- separacion entre presentacion, estado y servicios;
- criterio de producto en UI y experiencia;
- integracion de datos externos con manejo de errores;
- capacidad de escalar la capa de datos sin reescribir la interfaz.
