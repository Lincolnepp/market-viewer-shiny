# Research: fuentes publicas para una app R/Shiny de portafolio multi-bolsa

Fecha de investigacion: 2026-03-17

## Objetivo

Comparar fuentes publicas o con plan gratuito, accesibles desde R, para tres necesidades distintas:

1. precios historicos de acciones,
2. metadatos de ticker y bolsa,
3. estado abierta/cerrada por horario y festivos.

El foco es un MVP en R/Shiny con una capa de datos que pueda cambiarse despues sin reescribir la UI.

## Resumen ejecutivo

No encontre una sola fuente gratuita que resuelva bien las tres capas a nivel global con buena estabilidad y una integracion simple en R.

La conclusion practica para un MVP es:

- `Precios historicos`: Yahoo Finance via `quantmod` o `tidyquant`, por simplicidad y cobertura amplia sin API key.
- `Metadatos ticker/bolsa`: Twelve Data como proveedor principal de referencia, usando API key en variable de entorno.
- `Abierta/cerrada`: calculo local con zona horaria + calendario bursatil usando `RQuantLib` y/o `bizdays`, no una API remota.

Ese enfoque hibrido minimiza dependencia de un proveedor para la logica critica de mercado abierto/cerrado y deja margen para cambiar la fuente de precios mas adelante.

## Criterios de comparacion

- Cobertura geografica y de bolsas.
- Facilidad de integracion desde R.
- Limite del plan gratuito.
- Necesidad de API key.
- Estabilidad operativa.
- Ajuste a un MVP Shiny.

## 1. Precios historicos de acciones

### Opcion A: Yahoo Finance via `quantmod` / `tidyquant`

#### Que ofrece

- Series historicas OHLCV.
- Muy facil de consumir desde R.
- Sin API key.

#### Integracion en R

- `quantmod::getSymbols(..., src = "yahoo")`
- `tidyquant::tq_get(..., get = "stock.prices")`

#### Cobertura

- Amplia cobertura practica de acciones y ETFs internacionales, dependiendo del ticker que Yahoo expone.
- Buena para MVPs y prototipos.

#### Limites

- No hay un contrato formal de plan gratuito estilo API publica oficial.
- La fuente es funcional, pero no es una API oficial y establecida para desarrolladores.

#### Estabilidad

- Es la opcion mas simple en R, pero tambien la mas fragil institucionalmente.
- Senal concreta de fragilidad: en el `NEWS` de `quantmod` del 2025-04-06 se documento un ajuste porque Yahoo empezo a fallar con lotes de 100 o mas simbolos.

#### Pros

- Cero credenciales.
- Muy rapida para arrancar.
- Excelente soporte en el ecosistema R.

#### Contras

- Riesgo de cambios no anunciados del lado de Yahoo.
- Metadatos de bolsa menos consistentes que en APIs de referencia.
- No es buena base para logica critica o SLAs.

#### Veredicto

Muy buena para el MVP si priorizas velocidad de implementacion sobre robustez contractual.

### Opcion B: Alpha Vantage

#### Que ofrece

- Series diarias globales.
- Busqueda de simbolos.
- Endpoint de estado de mercado.

#### Integracion en R

- REST simple con `httr2` o `jsonlite`.
- Tambien hay wrappers en R.

#### Cobertura

- La documentacion oficial indica acciones globales y 100,000+ simbolos soportados.
- Ejemplos oficiales incluyen EE. UU., Londres, Toronto, Xetra, BSE, Shanghai y Shenzhen.

#### Limites

- Requiere API key.
- El sitio de premium indica que el limite estandar gratuito es `25 API requests per day`.
- Para historicos diarios, `outputsize=full` es premium; gratis solo expone `compact` con los ultimos 100 puntos.

#### Estabilidad

- La documentacion oficial es clara.
- Mejor gobernanza que Yahoo.

#### Pros

- Cobertura global real.
- Un solo proveedor resuelve precios, busqueda y market status.

#### Contras

- El limite gratuito es demasiado bajo para una app interactiva.
- Historicos completos diarios no son gratis.
- `LISTING_STATUS` es solo para acciones y ETFs de EE. UU.

#### Veredicto

Buena opcion tecnica, mala opcion para un MVP gratuito con varios simbolos y navegacion interactiva.

### Opcion C: Twelve Data

#### Que ofrece

- `time_series`
- `symbol_search`
- `stocks`
- `exchanges`
- `market_state`

#### Integracion en R

- Muy directa por REST con `httr2`, `jsonlite` y `dplyr`.
- Respuestas bastante limpias.

#### Cobertura

- Fuerte cobertura internacional de simbolos y bolsas.
- La documentacion de exchanges muestra MIC, pais y zona horaria.

#### Limites

- Requiere API key.
- Varios endpoints de referencia cuestan 1 credito por request.
- Algunas piezas importantes para calendario detallado, como `exchange_schedule`, estan en planes altos.

#### Estabilidad

- Documentacion oficial amplia y bien organizada.
- Mejor experiencia de integracion que una fuente no oficial.

#### Pros

- Muy buena para descubrimiento de simbolos y metadatos de bolsas.
- `market_state` es util como referencia externa.
- Modelo de datos mas consistente que Yahoo.

#### Contras

- No es ideal confiar en endpoints pagos para la logica principal del MVP si quieres mantener costo cero.
- Para horarios detallados por bolsa, la pieza fuerte esta en un plan superior.

#### Veredicto

Muy buena como capa de referencia y metadatos. Mejor que Yahoo para catalogos, pero menos conveniente que Yahoo para historicos gratis.

### Opcion D: Tiingo

#### Que ofrece

- Precios y metadatos accesibles desde R con `riingo`.

#### Integracion en R

- Buena integracion mediante `riingo`.

#### Cobertura

- Util, pero en esta investigacion no encontre una documentacion oficial tan clara como Twelve Data o Alpha Vantage para justificarla como opcion principal del MVP multi-bolsa.

#### Limites

- Requiere token.

#### Veredicto

La dejaria como proveedor secundario o futuro, no como base del MVP.

### Comparativa rapida: precios historicos

| Fuente | Cobertura | R facil | API key | Gratis util | Estabilidad | Nota MVP |
|---|---|---:|---:|---:|---:|---|
| Yahoo via `quantmod`/`tidyquant` | Alta practica | Muy alta | No | Alta | Media-baja | Mejor arranque |
| Alpha Vantage | Alta | Media | Si | Baja | Alta | Limites muy restrictivos |
| Twelve Data | Alta | Media | Si | Media | Alta | Mejor para catalogo que para historicos gratis |
| Tiingo | Media-alta | Media-alta | Si | Media | Media-alta | Secundaria |

## 2. Metadatos de ticker y bolsa

### Opcion A: Twelve Data

#### Que ofrece

- `symbol_search` para autocompletar.
- `stocks` para listado de simbolos.
- `exchanges` para catalogo de bolsas.

#### Cobertura

- Fuerte para uso multi-bolsa.
- Devuelve exchange name, MIC, pais y timezone en `exchanges`.

#### Ventajas

- Es la opcion mas completa de esta investigacion para alimentar selectores, buscadores y normalizacion de ticker/exchange.
- Buena base para construir una tabla maestra de bolsas.

#### Riesgos

- Depende de API key.
- Algunos datos de referencia mas profundos quedan detras de planes superiores.

#### Veredicto

Mejor opcion principal para metadatos del MVP.

### Opcion B: Alpha Vantage

#### Que ofrece

- `SYMBOL_SEARCH`
- `LISTING_STATUS`

#### Cobertura

- `SYMBOL_SEARCH` si ayuda para simbolos globales.
- `LISTING_STATUS` solo cubre acciones y ETFs de EE. UU.

#### Ventajas

- Integracion simple.

#### Riesgos

- Limite gratuito de 25 requests por dia.
- Cobertura desigual segun endpoint.

#### Veredicto

Util como respaldo o complemento, no como catalogo principal del MVP.

### Opcion C: OpenFIGI

#### Que ofrece

- Mapeo de identificadores a FIGI.
- Busqueda y filtrado de instrumentos.
- Campos utiles como `ticker`, `name`, `exchCode`, `securityType`, `micCode` en varios flujos.

#### Integracion en R

- Hay paquete `ROpenFIGI`.
- Tambien puede consumirse por REST.

#### Cobertura

- Buena para normalizacion y resolucion de identificadores.
- Mejor para identidad del instrumento que para catalogos de precios o horarios.

#### Limites

- Es gratis y publico.
- Sin API key: limites mas bajos; con API key: mejor rate limit.

#### Ventajas

- Muy util si quieres una capa neutral de identificacion de instrumentos.
- Ayuda a desacoplar ticker visible de identificadores internos.

#### Riesgos

- No es una solucion completa de catalogo bursatil para UI final.
- No resuelve precios ni calendario.

#### Veredicto

Excelente complemento de normalizacion, pero no reemplaza un proveedor de mercado para el MVP.

### Comparativa rapida: metadatos

| Fuente | Tipo de metadata | Cobertura | API key | Limites | Estabilidad | Nota MVP |
|---|---|---|---:|---|---:|---|
| Twelve Data | Simbolos, bolsas, MIC, timezone | Alta | Si | Por creditos | Alta | Mejor principal |
| Alpha Vantage | Busqueda y listings | Media | Si | 25 req/dia | Alta | Complementaria |
| OpenFIGI | Identidad y mapeo | Alta | No opcional / Si mejora limites | Rate limits moderados | Alta | Muy buena para normalizar |
| Yahoo | Metadata informal | Media | No | No formal | Media-baja | No la usaria como fuente maestra |

## 3. Estado abierta/cerrada por horario y festivos

Aqui conviene separar dos problemas:

1. horario regular por bolsa y zona horaria,
2. festivos y excepciones del calendario bursatil.

La mejor decision para una app seria es no depender unicamente de un endpoint remoto para esto.

### Opcion A: logica local con `RQuantLib` + configuracion de sesiones

#### Que ofrece

- `RQuantLib` tiene calendarios de negocio y funciones como `isBusinessDay()` y `getHolidayList()`.
- Soporta multiples calendarios de mercado via QuantLib.

#### Como encaja

- Guardas una tabla local por bolsa con:
  - `exchange_code`
  - `mic`
  - `timezone`
  - `open_time_local`
  - `close_time_local`
  - `calendar_id`
- Luego calculas:
  - fecha/hora actual en la zona local de la bolsa,
  - si es dia habil segun el calendario,
  - si la hora cae dentro de la sesion regular.

#### Ventajas

- No depende de disponibilidad de una API.
- La logica de negocio queda dentro de tu app.
- Es la opcion mas controlable para mostrar `Abierta`/`Cerrada`.

#### Riesgos

- Hay que mantener una tabla propia de sesiones por bolsa.
- QuantLib y timeDate no cubren todas las bolsas del mundo de forma perfecta.

#### Veredicto

Es la mejor base para la logica del MVP.

### Opcion B: `bizdays` sobre calendarios de `RQuantLib` o `timeDate`

#### Que ofrece

- Permite construir y usar calendarios de dias habiles.
- Puede cargar calendarios desde `RQuantLib` y `timeDate`.

#### Ventajas

- Muy comodo para cachear y consultar calendarios en R.
- Bueno para una capa intermedia reusable.

#### Riesgos

- Hereda las limitaciones de cobertura de sus calendarios fuente.

#### Veredicto

Muy recomendable como capa utilitaria encima de `RQuantLib`.

### Opcion C: `timeDate`

#### Que ofrece

- Funciones como `holidayNYSE()`, `holidayTSX()`, `holidayLONDON()`, `holidayZURICH()`.

#### Ventajas

- Muy simple.
- Sirve para unas cuantas plazas importantes.

#### Riesgos

- La propia documentacion avisa que la informacion de festivos de muchos paises es incompleta.
- Cobertura insuficiente para una app multi-bolsa ambiciosa.

#### Veredicto

Util como soporte para mercados concretos, no como solucion general.

### Opcion D: endpoint remoto de market status

#### Twelve Data

- `market_state` devuelve el estado de las bolsas disponibles.
- Bueno como referencia o verificacion externa.

#### Alpha Vantage

- `MARKET_STATUS` devuelve open/close de venues globales importantes.

#### Problema comun

- Son utiles para consultar estado actual.
- No son la mejor base para derivar reglas internas de calendario, backtesting de estado o funcionamiento offline.

#### Veredicto

Usalos como validacion externa o fallback, no como motor principal.

### Comparativa rapida: abierta/cerrada

| Fuente | Cobertura | API key | Gratis | Control local | Festivos | Nota MVP |
|---|---|---:|---:|---:|---:|---|
| `RQuantLib` + tabla de sesiones | Media-alta | No | Si | Muy alta | Alta | Mejor base |
| `bizdays` + calendarios | Media-alta | No | Si | Alta | Alta | Mejor capa utilitaria |
| `timeDate` | Baja-media | No | Si | Alta | Media-baja | Soporte puntual |
| Twelve Data `market_state` | Alta | Si | Si con creditos | Baja | Media | Fallback externo |
| Alpha Vantage `MARKET_STATUS` | Media-alta | Si | Si pero muy limitado | Baja | Media | Fallback externo |

## Recomendacion de arquitectura

## Principio

Separar la app en una capa de dominio y una capa de proveedores. La UI de Shiny nunca deberia saber si los datos vienen de Yahoo, Twelve Data o un calendario local.

## Diseno propuesto

### 1. Interfaces logicas

Definir tres contratos internos:

- `PriceProvider`
- `InstrumentProvider`
- `MarketStatusProvider`

Cada uno devuelve data frames normalizados.

### 2. Implementaciones concretas

- `YahooPriceProvider`
- `AlphaVantagePriceProvider`
- `TwelveDataInstrumentProvider`
- `OpenFIGIInstrumentResolver`
- `LocalCalendarMarketStatusProvider`
- `RemoteMarketStatusFallbackProvider`

### 3. Modelos normalizados

#### `prices`

- `symbol`
- `exchange`
- `date`
- `open`
- `high`
- `low`
- `close`
- `adjusted`
- `volume`
- `currency`
- `source`

#### `instruments`

- `symbol`
- `name`
- `exchange`
- `mic`
- `country`
- `timezone`
- `type`
- `currency`
- `source`

#### `market_status`

- `exchange`
- `mic`
- `timezone`
- `is_business_day`
- `session_open`
- `session_close`
- `status`
- `as_of_utc`
- `source`

### 4. Registro local de bolsas

Crear un catalogo local versionado, por ejemplo `inst/extdata/exchanges.csv`, con:

- MIC
- nombre visible
- zona horaria IANA
- hora regular de apertura
- hora regular de cierre
- calendario asociado
- bandera de soporte MVP

Eso reduce dependencia de metadata externa para la parte critica.

### 5. Cache

Agregar cache local para:

- precios historicos consultados,
- resultados de busqueda de simbolos,
- calendario anual por bolsa.

En Shiny esto evita castigar limites gratuitos y mejora tiempo de respuesta.

### 6. Manejo de errores

- Si falla un proveedor de precios, devolver mensaje controlado y no romper la UI.
- Si falta metadata de una bolsa, marcarla como `unsupported` para el calculo de estado.
- Si el proveedor remoto de market status no responde, usar solo la logica local.

## Recomendacion concreta para el MVP

### Stack recomendado

- `Precios historicos`: Yahoo Finance via `quantmod` o `tidyquant`.
- `Metadatos ticker/bolsa`: Twelve Data.
- `Normalizacion opcional`: OpenFIGI si luego necesitas resolver ambiguedades de identificadores.
- `Abierta/cerrada`: logica local con tabla propia de bolsas + `RQuantLib` y apoyo de `bizdays`.

### Por que esta combinacion

- Minimiza costo y friccion inicial.
- Evita depender de un endpoint remoto para el estado abierto/cerrado.
- Mantiene la parte mas sensible, el calendario de mercado, bajo control de la app.
- Permite migrar precios a un proveedor con SLA despues sin rehacer la UI.

### Alcance MVP sugerido

Arrancaria con un conjunto acotado de bolsas:

- NYSE / NASDAQ
- LSE
- TSX
- XETRA
- B3

Con eso puedes validar:

- multiples zonas horarias,
- distintos calendarios bursatiles,
- tickers con exchange suffix,
- UX de portafolio multi-bolsa.

### Decision final

Para el MVP, recomiendo:

1. usar Yahoo para historicos,
2. usar Twelve Data para busqueda y metadatos de bolsa,
3. calcular `Abierta` / `Cerrada` localmente con calendarios bursatiles y zona horaria,
4. disenar desde el dia uno una interfaz de proveedores para poder reemplazar Yahoo despues.

Esa combinacion da la mejor relacion entre costo, velocidad de desarrollo y capacidad real de crecer.

## Fuentes

- Quantmod `getSymbols`: https://www.quantmod.com/documentation/getSymbols.html
- `quantmod` NEWS, cambio por errores de Yahoo el 2025-04-06: https://rdrr.io/cran/quantmod/f/NEWS.md
- `tidyquant::tq_get`: https://business-science.github.io/tidyquant/reference/tq_get.html
- Twelve Data docs: https://twelvedata.com/docs
- Alpha Vantage docs: https://www.alphavantage.co/documentation/
- Alpha Vantage pricing/free limit: https://www.alphavantage.co/premium/
- OpenFIGI API docs: https://www.openfigi.com/api/documentation
- `bizdays` manual: https://cran.r-universe.dev/bizdays/doc/manual.html
- `RQuantLib` calendars: https://search.r-project.org/CRAN/refmans/RQuantLib/html/Calendars.html
- `timeDate` manual: https://cran.r-universe.dev/timeDate/doc/manual.html
