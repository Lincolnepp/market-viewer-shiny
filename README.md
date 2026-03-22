# Market Viewer MVP

App de portafolio en `R/Shiny` para explorar acciones de varias bolsas, comparar desempeno historico y ver si cada mercado esta abierto o cerrado.

## Que hace

- Busca acciones por nombre o ticker.
- Permite seleccionar varios activos al mismo tiempo.
- Muestra un panel principal con chart interactivo.
- Calcula metricas resumen por activo.
- Indica el estado de cada bolsa en tiempo real local.
- Refresca el estado de mercado en segundo plano.

## Alcance actual

- Biblioteca local curada: `105` tickers.
- Bolsas con seleccion rapida:
  - `NASDAQ`
  - `NYSE`
  - `BVC`
  - `TSE`
  - `LSE`
  - `TSX`
  - `XETRA`
  - `B3`
- Busqueda remota adicional via Yahoo Finance para ampliar resultados mas alla del catalogo local.

## Mercados cubiertos en la biblioteca local

- USA: `NASDAQ`, `NYSE`
- Colombia: `BVC`
- Japon: `TSE`
- Reino Unido: `LSE`
- Canada: `TSX`
- Alemania: `XETRA`
- Brasil: `B3`

## Ejemplos incluidos

- USA: `AAPL`, `MSFT`, `NVDA`, `GOOGL`, `V`, `BAC`, `PG`
- Colombia: `ECOPETROL.CL`, `PFAVAL.CL`, `GEB.CL`, `NUTRESA.CL`, `BOGOTA.CL`, `MINEROS.CL`, `PROMIGAS.CL`
- Japon: `7203.T`, `6758.T`, `9983.T`, `6501.T`
- Reino Unido: `VOD.L`, `SHEL.L`, `BATS.L`, `BARC.L`
- Canada: `SHOP.TO`, `RY.TO`, `CNQ.TO`, `BAM.TO`
- Alemania: `SAP.DE`, `ADS.DE`, `VOW3.DE`, `MUV2.DE`
- Brasil: `PETR4.SA`, `VALE3.SA`, `B3SA3.SA`, `KLBN11.SA`

## Sufijos utiles

- `.CL`: Colombia
- `.T`: Japon
- `.L`: Reino Unido
- `.TO`: Canada
- `.DE`: Alemania
- `.SA`: Brasil

## Arquitectura

- [app.R](C:\Users\PC\OneDrive\Documentos\market-viewer\app.R): punto de entrada.
- [R/app/ui.r](C:\Users\PC\OneDrive\Documentos\market-viewer\R\app\ui.r): layout general y tema visual.
- [R/app/server.r](C:\Users\PC\OneDrive\Documentos\market-viewer\R\app\server.r): orquestacion principal.
- [R/modules](C:\Users\PC\OneDrive\Documentos\market-viewer\R\modules): modulos de filtros, chart, resumen y estado de mercado.
- [R/services](C:\Users\PC\OneDrive\Documentos\market-viewer\R\services): servicios `R6` para datos y horarios bursatiles.
- [R/models](C:\Users\PC\OneDrive\Documentos\market-viewer\R\models): estado compartido de la aplicacion.
- [R/utils](C:\Users\PC\OneDrive\Documentos\market-viewer\R\utils): catalogos, proveedor Yahoo y utilidades de tiempo.

## Stack tecnico

- `R`
- `Shiny`
- `bslib`
- `box`
- `R6`
- `quantmod`
- `plotly`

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

## Como se comporta

- Al cambiar la seleccion de tickers, la app descarga historicos automaticamente.
- El estado de mercado se recalcula cada `2` segundos.
- Los precios se refrescan en segundo plano cada `30` segundos.
- `Ultima actualizacion` cambia cuando llega una actualizacion nueva.
- Si eliges un solo activo:
  - el panel principal muestra precio, tendencia, area, volumen y medias moviles.
- Si eliges varios activos:
  - el chart pasa a comparacion normalizada base 100.
- Si un ticker falla:
  - la app sigue viva y muestra el error sin romper el resto.

## Limitaciones conocidas

- El proveedor inicial es Yahoo Finance.
- Eso significa que el MVP no es streaming tick-by-tick real.
- La busqueda por nombre depende de como Yahoo indexa cada emisor.
- En algunos mercados, buscar por ticker exacto sigue siendo la opcion mas confiable.

## Como ejecutar en RStudio

1. Abre [market-viewer.Rproj](C:\Users\PC\OneDrive\Documentos\market-viewer\market-viewer.Rproj).
2. Verifica que la sesion este ubicada en la raiz del proyecto.
3. Instala dependencias si hace falta.
4. Ejecuta este comando:

```r
shiny::runApp()
```

## Nota de proveedor

La capa de datos esta desacoplada. Hoy usa Yahoo Finance, pero la arquitectura permite cambiar despues a otro proveedor sin reescribir la UI completa.
