# DOMEXA | Multinational Analytics
## Fase 1: Arquitectura y Modelado de Datos
**Proyecto:** Análisis empresarial y financiero de DOMEXA.
**Periodos de análisis:** P01 a P12.
**Herramientas:** Markdown, Draw.io y PostgreSQL.
- - -
### Introducción
Este proyecto tiene como finalidad transformar resultados operativos y financieros de DOMEXA en una estructura de datos organizada para su posterior análisis mediante herramientas de **Business Intelligence.**

Para ello se diseñó un modelo dimensional con características de constelación de hechos, que permite relacionar información de ventas, producción, promociones y finanzas. 

## 1. Preguntas de Negocio y KPIs
El diseño de la base de datos permitirá responder cuatro preguntas estratégicas.
1. ¿Qué factores explican la evolución de la rentabilidad de DOMEXA?
2. ¿Cómo influyeron las decisiones de mantenimiento sobre los costos de producción?
3. ¿Qué resultados generaron las inversiones promocionales y los quiebres de stock?
4. ¿Cuál fue la contribución financiera y operativa de cada filial?
---
| KPI | Descripción | Objetivo |
| --- | --- | --- |
| ROE | Rentabilidad del patrimonio | Evaluar rentabilidad |
| Margen neto | Utilidad sobre ingresos | Medir rentabilidad comercial |
| Rotación de activos | Ventas sobre activos | Evaluar eficiencia |
| ROI promocional | Retorno de la inversión | Evaluar promociones |
| Demanda no atendida | Unidades no vendidas | Detectar quiebres de stock |
| Margen neto por filial | Rentabilidad de cada país | Comparar filiales |
---
## 1.2 Fórmulas de los Indicadores
**ROE (Return on Equity)**
$$
ROE = \frac{Utilidad\ Neta}{Patrimonio} \times 100
$$
**Margen neto**
$$
Margen\ Neto = \frac{Utilidad\ Neta}{Ingresos} \times 100
$$
**Rotación de Activos**
$$
Rotación\ de\ Activos = \frac{Ingresos}{Activos}
$$
**Análisis DuPont**
$$
ROE=
\frac{Utilidad\ Neta}{Ingresos}
\times
\frac{Ingresos}{Activos}
\times
\frac{Activos}{Patrimonio}
\times 100
$$

## 2. Estructura del Modelo Dimensional

El modelo de datos de DOMEXA utiliza una arquitectura dimensional con características de constelación de hechos (Fact Constellation).

Esta estructura organiza la información mediante tablas de dimensiones y tablas de hechos, permitiendo relacionar los resultados de ventas, producción, promociones y finanzas.

Las dimensiones proporcionan el contexto de los datos, mientras que las tablas de hechos almacenan las métricas utilizadas para realizar análisis empresariales.
### 2.1 Tablas de Dimensión
Las tablas de dimensión contienen información descriptiva que permite contextualizar los resultados empresariales.
- `dim_filial`: países y entidades de DOMEXA.
- `dim_pos`: puntos de venta de cada filial.
- `dim_producto`: catálogo de productos.
- `dim_periodo`: periodos de simulación P01 a P12.
### 2.2 Tablas de Hechos
Las tablas de hechos contienen información numérica utilizada para calcular indicadores.
- `fact_ventas_b2c`: ventas detalladas por producto, filial y periodo.
- `fact_ventas_b2c_resumen`: resultados de ventas disponibles a diferentes niveles de agregación.
- `fact_produccion`: resultados de producción y mantenimiento.
- `fact_promociones`: inversiones promocionales.
- `fact_financiera_periodo`: resultados financieros por entidad y periodo.
- `fact_financiera_consolidado`: resultados financieros consolidados del grupo.
### 2.3 Diagrama del Modelo
El modelo dimensional de DOMEXA fue diseñado mediante draw.io, utilizando una estructura con características de constelación de hechos.

El diagrama contiene:
- 4 tablas de dimensiones.
- 6 tablas de hechos.
- 10 tablas en total.
- 13 relaciones entre tablas mediante claves foráneas.

Las dimensiones permiten identificar los periodos, filiales, productos y puntos de ventas.
Las tablas de hechos almacenan información sobre ventas B2C, producción, promociones y resultados financieros.

Se incorporó `fact_ventas_b2c_resumen` para almacenar información comercial disponible a diferentes niveles de agregación, sin inventar datos por producto.

#### Diagrama entidad-relación (ERD)
[Ver diagrama completo de DOMEXA](ERD_DOMEXA.drawio)

El diagrama representa las claves primarias (PK), claves foráneas (FK) y relaciones entre las tablas de la base de datos.

### 2.4 Validación de la granularidad de ventas B2C
Durante la revisión de las fuentes de DOMEXA se identificó que los reportes no presentan un nivel de detalle homogéneo para los 12 periodos.

En algunos periodos existen registros por producto y filial, mientras que en otros solamente se encuentran resultados agregados por línea de negocio, filial o grupo empresarial.

#### Problema identificado
La tabla `fact_ventas_b2c` fue diseñada inicialmente con una granularidad de:
**Periodo + Filial + Producto.**
Sin embargo, esta estructura no permite representar todos los resultados oficiales disponibles.

#### Solución implementada
Se conservó `fact_ventas_b2c` para los registros detallados por producto y filial.

Posteriormente, se diseñó e implementó una tabla complementaria llamada `fact_ventas_b2c_resumen` para almacenar los resultados disponibles a niveles agregados.

Esta nueva tabla permite almacenar información en cuatro niveles de agregación:

- `CONSOLIDADO`: resultados del grupo completo.
- `FILIAL`: resultados de una filial.
- `FILIAL_LINEA`: resultados de una línea de negocio dentro de una filial.
- `PRODUCTO_GLOBAL`: resultados de un producto a nivel del grupo empresarial.

Se incorporaron restricciones `CHECK` para validar los niveles permitidos y las combinaciones de campos.

Esta decisión busca:
- Conservar datos originales.
- Evitar la creación de registros ficticios.
- Identificar el nivel de agregación de cada cifra.
- Fscilitar la prevención de duplicados y del doble conteo.
- Facilitar la trazabilidad de los datos.

**Estado:** Tabla complementaria implementada en PostgreSQL. Pendiente de controles adicionales para evitar duplicados y verificar los datos originales.

### 2.5 Validación de las dimensiones

#### 2.5.1 Dimensión `dim_filial`

Las dimensiones `dim_filial` fue contrastada con los reportes de DOMEXA y el manual de Globalsym.

Se identificaron cuatro entidades:
- Alemania (`DE`): producción y comercialización.
- Australia (`AU`): comercialización B2C.
- España (`ES`): comercialización B2C.
- Mónaco (`MC`): casa matriz y gestión financiera.

Los identificadores `DE`, `AU`, `ES` y `MC` son convenciones definidas para el modelo de datos.

El campo `moneda_local` se interpretará como la moneda utilizada en operaciones bancarias locales dentro del simulador, no necesariamente como la moneda nacional del país.

Según la revisión documental realizada mediante NotebookLM, estas operaciones utilizan EUR, mientras que determinadas transacciones internacionales utilizan USD.

No se identificó la necesidad de modificar los tipos de datos de la tabla.

**Estado:** Validación preliminar completada. Pendiente de comprobación con los documentos originales antes de cargar registros. 
#### 2.5.2 Dimensión `dim_periodo`

La dimensión `dim_periodo` fue contrastada con el Manual de Globalsym y los reportes históricos de DOMEXA correspondientes a P01–P12.

Se confirmó que la simulación contiene 12 períodos de ejecución, ordenados secuencialmente.

Cada período representa conceptualmente un trimestre, pero no corresponde a fechas reales del calendario gregoriano.

#### Validación de estaciones

Los reportes identifican explícitamente las siguientes combinaciones estacionales:

| Período | Europa | Australia |
|---|---|---|
| P03 | Otoño | Primavera |
| P04 | Invierno | Verano |
| P05 | Primavera | Otoño |
| P06 | Verano | Invierno |
| P10 | Verano | Invierno |

Para P11 y P12 se encontraron referencias a las estaciones de Australia en `DOMEXA.pdf`, cuya correspondencia con las fuentes oficiales deberá comprobarse directamente.

Las estaciones de los demás períodos pueden inferirse mediante el ciclo trimestral, pero no todas cuentan con confirmación documental directa.

#### Decisión de diseño

Se conservarán los cuatro campos originales:

- `periodo_id`
- `numero_periodo`
- `estacion_europa`
- `estacion_australia`

Se permitirá utilizar `NULL` en los campos estacionales cuando no exista evidencia suficiente.
No se incorporarán fechas calendario ficticias.

**Estado:** Validación preliminar completada.
Pendiente de actualizar las restricciones SQL y comprobar las fuentes originales.
#### 2.5.3 Dimensión `dim_producto`

La dimensión `dim_producto` fue contrastada con el Manual de Globalsym y los reportes oficiales de DOMEXA correspondientes a P01–P12.

Se identificó un catálogo de 18 productos, distribuidos en dos líneas de negocio:

- Climatización: 9 productos.
- Electrodomésticos: 9 productos.

#### Evolución del catálogo

El simulador incorporó progresivamente nuevos productos durante su desarrollo:

- P01: catálogo inicial de 10 productos.
- P06: incorporación de 4 productos adicionales.
- P10–P11: incorporación de los últimos 4 productos.

La disponibilidad de un producto en el simulador no implica necesariamente que DOMEXA lo haya comercializado durante ese período.

#### Validación de campos

Se conservaron los cuatro campos originales:

- `producto_id`
- `nombre_producto`
- `linea_negocio`
- `tamano_producto`

Los reportes utilizan códigos numéricos para identificar los productos, además de nombres comerciales en los documentos de marketing.

Se propone utilizar los códigos oficiales como identificadores dentro de PostgreSQL, sujetos a verificación con las fuentes originales.

El campo `tamano_producto` permitirá valores NULL cuando la clasificación no esté confirmada.

#### Decisión de diseño

No se identificó la necesidad inmediata de modificar la estructura SQL de `dim_producto`.

Se evaluó agregar `codigo_sistema` y
`periodo_introduccion`, pero estas columnas quedaron pendientes de justificación y validación adicional.

**Estado:** Validación preliminar completada.
No se requieren modificaciones SQL por ahora.
#### 2.5.4 Dimensión `dim_pos`

La dimensión `dim_pos` fue contrastada con el Manual de Globalsym y los reportes financieros y comerciales de DOMEXA correspondientes a P01–P12.

Se confirmó que los puntos de venta (POS) poseen identificadores individuales y capacidades comerciales específicas según su filial.

#### Características de los puntos de venta

Cada POS cuenta con:

- Un identificador único (`pos_id`).
- Una filial asociada (`filial_id`).
- Capacidad individual de climatización.
- Capacidad individual de electrodomésticos.
- Período de adquisición.
- Período de inicio de operación.

#### Diferencia entre adquisición y operación

Durante la validación se identificó que un POS adquirido no necesariamente comienza a operar durante el mismo período.

Los establecimientos adquiridos a la administración generalmente comienzan a operar en el período siguiente, mientras que existen excepciones asociadas al mecanismo de adquisición o habilitación.

Por esta razón, se decidió almacenar ambos períodos por separado.

#### Capacidades comerciales

Según la revisión de los reportes, las capacidades individuales de los POS son:

| Filial | Climatización | Electrodomésticos |
|---|---:|---:|
| Alemania | 14.000 u. | 18.000 u. |
| Australia | 10.000 u. | 15.000 u. |
| España | 8.000 u. | 10.000 u. |

Para P12, la revisión identificó 17 POS operativos, con una capacidad comercial conjunta de 369.000 unidades por período.

#### Modificación del modelo

Se reemplazó la columna original:

`periodo_apertura`

Por dos campos:

- `periodo_adquisicion_id`
- `periodo_inicio_operacion_id`

Los cambios se implementaron en:

- `schema_domexa.sql`
- `ERD_DOMEXA.drawio`
- PostgreSQL, mediante `ALTER TABLE`.

Se verificó la existencia de las seis columnas de `dim_pos` en PostgreSQL.

Los dos campos de período todavía no cuentan con restricciones `FOREIGN KEY` hacia `dim_periodo`.

**Estado:** Validación preliminar completada.
Estructura actualizada y comprobada en PostgreSQL.
Pendiente de contrastar los registros individuales con los documentos originales antes de cargarlos.

## 2.6 Validación de las tablas de hechos

Esta etapa tiene como objetivo comprobar que la estructura de las tablas de hechos corresponde a la información disponible en los reportes históricos de DOMEXA.

Se utilizarán los resultados ejecutados de la simulación Globalsym (P01–P12), diferenciándolos de las proyecciones y escenarios utilizados durante la planificación estratégica.

### 2.6.1 Tabla `fact_ventas_b2c`

**Objetivo:** Registrar las ventas realizadas a consumidores finales (B2C), desglosadas por período, filial y producto.

**Granularidad:** Cada registro representa una combinación única de:

- `periodo_id`
- `filial_id`
- `producto_id`

#### Validación de los campos

| Campo | Descripción |
|---|---|
| `registro_ventas_id` | Identificador único de cada registro de ventas. |
| `periodo_id` | Período de la simulación al que corresponden las ventas. |
| `filial_id` | Filial donde se realizaron las ventas B2C. |
| `producto_id` | Identificador del producto comercializado. |
| `unidades_vendidas` | Cantidad de unidades efectivamente vendidas. |
| `precio_unitario_eur` | Precio unitario de venta B2C, expresado en euros. |
| `ingreso_total_eur` | Ingreso monetario de las ventas del producto, expresado en euros. |
| `demanda_no_atendida_u` | Unidades de demanda que no pudieron ser atendidas. |

#### Disponibilidad histórica

Según la revisión de documentos efectuada mediante NotebookLM:

| Período | Disponibilidad |
|---|---|
| P01 | Sin operaciones B2C. |
| P02 | Datos detallados de seis productos de Alemania. |
| P03–P08 | Información principalmente agregada por filial, línea o grupo; sin desglose completo por producto y filial. |
| P09 | Datos detallados de 29 combinaciones producto-filial. |
| P10 | Datos detallados de 28 combinaciones producto-filial. |
| P11 | Datos detallados de 42 combinaciones producto-filial. |
| P12 | Datos detallados de 42 combinaciones producto-filial. |

Los períodos sin información detallada no se completarán mediante estimaciones ni distribuciones artificiales.

La información agregada se evaluará para su almacenamiento en `fact_ventas_b2c_resumen`.

#### Validación de precios e ingresos

Los informes de marketing ejecutados identifican los precios B2C por producto y filial.

Se incorporó el campo `precio_unitario_eur` para almacenar estos valores originales.

La relación utilizada para calcular los ingresos B2C es:

`ingreso_total_eur = unidades_vendidas * precio_unitario_eur`

NotebookLM reportó coincidencias entre ingresos calculados e ingresos oficiales para Alemania en P02 y P10:

- P02: 708.835 €.
- P10: 2.189.967 €.

Estas comprobaciones respaldan el cálculo, pero durante la carga de datos se deberán contrastar también los totales de las demás filiales y períodos.

El campo `ingreso_total_eur` se mantiene como columna numérica opcional y no como columna generada automáticamente. Los valores derivados deberán identificarse y validarse durante el proceso ETL.

#### Demanda no atendida

Los documentos presentan la demanda insatisfecha de distintas formas según el período.

Cuando existen datos suficientes, puede calcularse mediante:

`demanda_no_atendida_u = demanda_inducida_total - unidades_vendidas`

Cuando no sea posible determinar el valor con información respaldada, se almacenará `NULL`.

No se utilizará el valor cero para representar información desconocida.

#### Restricciones de integridad

Se incorporaron las siguientes reglas:

- Claves foráneas hacia `dim_periodo`, `dim_filial` y `dim_producto`.
- Restricción `UNIQUE` para `(periodo_id, filial_id, producto_id)`, evitando duplicados en la granularidad definida.
- Restricción `NOT NULL` para `precio_unitario_eur`.
- Restricción `CHECK (precio_unitario_eur >= 0)`, impidiendo precios negativos.
- Se permite `NULL` en `ingreso_total_eur` y `demanda_no_atendida_u`.

#### Modificaciones implementadas

Se realizaron los siguientes cambios:

1. `ingreso_total_eur` pasó a permitir valores `NULL`.
2. Se incorporó `precio_unitario_eur DECIMAL(10,2) NOT NULL`.
3. Se agregó la restricción `chk_precio_unitario_b2c`.
4. Se agregó la restricción `uq_ventas_b2c_periodo_filial_producto`.

Los cambios se realizaron en:

- `sql/schema_domexa.sql`
- `docs/ERD_DOMEXA.drawio`
- PostgreSQL mediante instrucciones `ALTER TABLE`.

Se comprobó la existencia y configuración de las ocho columnas en PostgreSQL.

**Estado:** Validación estructural completada. Pendiente de carga de registros, verificación documental de cifras individuales y conciliación de ingresos durante el proceso ETL.
---
## 3. Script SQL DDL
El siguiente código corresponde al diseño preliminar de la base de datos DOMEXA `domexa_analytics`.

Su función es crear las tablas, establecer sus tipos de datos y definir las relaciones mediante claves primarias (PK) y foráneas (FK).

El código se desarrolló en Visual Studio Code y ejecutado en PostgreSQL mediante pgAdmin 4.

### 3.1 Tablas de dimensiones

| Tabla | Descripción |
|---|---|
| `dim_filial` | Información de las entidades de DOMEXA. |
| `dim_periodo` | Períodos de simulación P01 a P12. |
| `dim_producto` | Catálogo de productos y líneas de negocio. |
| `dim_pos` | Puntos de venta y capacidad comercial. |

### 3.2 Tablas de hechos

| Tabla | Descripción |
|---|---|
| `fact_ventas_b2c` | Ventas a consumidores por período, filial y producto. |
| `fact_ventas_b2c_resumen` | Ventas a distintos niveles de agregación. |
| `fact_produccion` | Producción, mantenimiento y averías. |
| `fact_promociones` | Inversiones promocionales y demanda inducida. |
| `fact_financiera_periodo` | Resultados financieros por entidad y período. |
| `fact_financiera_consolidado` | Resultados financieros consolidados del grupo. |

### 3.3 Ejemplo de código SQL DDL

El siguiente ejemplo muestra la creación de la
dimensión de filiales:

```sql
CREATE TABLE dim_filial (
    filial_id VARCHAR(10) PRIMARY KEY,
    nombre_pais VARCHAR(50) NOT NULL,
    rol_operativo VARCHAR(50) NOT NULL,
    moneda_local VARCHAR(3) NOT NULL
);
```

La instrucción `CREATE TABLE` crea una tabla.

`PRIMARY KEY` define un identificador único.

`NOT NULL` establece que un campo es obligatorio.

Las relaciones entre tablas se implementan mediante
restricciones `FOREIGN KEY`.

### 3.4 Archivo SQL completo

El código completo de las diez tablas se encuentra en el siguiente archivo:

[Ver schema_domexa.sql](../sql/schema_domexa.sql)

Este script contiene las instrucciones SQL DDL necesarias para construir el modelo de datos de DOMEXA.

Incluye:
- Definición de 10 tablas.
- Tipos de datos de cada columna.
- Claves primarias (`PRIMARY KEY`).
- Claves foráneas (`FOREIGN KEY`).
- Restricciones de unicidad (`UNIQUE`).
- Restricciones de validación (`CHECK`).
- Generación automática de identificadores (`IDENTITY`).

El archivo permite documentar la estructura de la base de datos y reproducir su creación en un entorno PostgreSQL vacío.

### 3.5 Validación en PostgreSQL

El modelo fue implementado en la base de datos `domexa_analytics` mediante pgAdmin 4.

#### Resultados de las comprobaciones

- 10 tablas creadas correctamente.
- 13 claves foráneas (FOREIGN KEY) verificadas.
- 2 restricciones UNIQUE verificadas en las tablas financieras.
- 2 restricciones CHECK verificadas en `fact_ventas_b2c_resumen`.
- 4 índices UNIQUE parciales implementados para prevenir duplicados según el nivel de agregación.
- Consulta SELECT ejecutada correctamente sobre `fact_ventas_b2c_resumen`.

La estructura actual contempla 4 dimensiones y 6 tablas de hechos, con un total de 10 tablas y 13 relaciones mediante claves foráneas.

#### Validaciones pendientes

- Completar la correspondencia entre los campos de las tablas de hechos y los reportes oficiales.
- Validar los datos históricos antes de incorporarlos a PostgreSQL.
- Revisar la integridad y consistencia de los registros después de la carga ETL.

**Estado:** Esquema implementado y restricciones estructurales verificadas. Pendiente completar la validación documental y la carga de datos históricos.

### 3.6 Criterios de selección de fuentes

Para la base de datos histórica de DOMEXA se utilizarán exclusivamente resultados ejecutados de la simulación.

Los documentos de proyecciones, escenarios optimistas, pesimistas y modelos de valoración no se incorporarán a las tablas de resultados históricos.

#### 3.6.1 Fuentes identificadas para P12

- `informemarketing.pdf`: información comercial B2C, unidades vendidas, demanda inducida, demanda insatisfecha y precios.
- `resultadosp12.pdf`: estados financieros individuales y consolidados, además de información sobre cuentas por cobrar.

Durante la revisión documental se identificaron las siguientes consideraciones:

- Los 34.332.292 € corresponden a los ingresos totales del estado de resultados, no exclusivamente a ventas B2C.
- Los 7.353.473 € de Australia corresponden a cuentas por cobrar generadas en P12 y pendientes de cobro en P13. El desglose documental identifica ventas minoristas B2C.
- Los 7.001.923 € corresponden al saldo de cuentas por cobrar de P11, no de P12.
- La demanda no atendida puede calcularse mediante la diferencia entre demanda inducida total y ventas, siempre que ambos indicadores correspondan al mismo período y nivel de detalle.
- El informe de marketing no presenta directamente una columna de ingresos por producto. Por ello, cualquier cálculo basado en unidades vendidas y precio deberá contar con una validación previa del significado del precio utilizado.

**Criterio:** Las cuentas por cobrar no se deben confundir con los ingresos por ventas. Asimismo, los ingresos totales del estado de resultados no deben utilizarse como ingresos B2C sin comprobar su alcance.

**Estado:** Fuentes identificadas y principales criterios de interpretación documentados.

### 3.7 Auditoría documental de ventas B2C

La revisión documental permitió resolver discrepancias entre los reportes comerciales y financieros, identificando diferencias entre resultados históricos, proyecciones y saldos contables.

Los datos se clasifican según su período, alcance, moneda y nivel de agregación, evitando incorporar cifras estimadas o conceptos financieros como si fueran ingresos por ventas.

#### 3.7.1 Validación de ingresos B2C en P07 y P08

Los ingresos por filial y línea de negocio se identificaron en la Nota 10 de `resultados P11.pdf`, páginas 11, 20 y 29.

**Período P07**

| Filial | Climatización (€) | Electrodomésticos (€) | Total filial (€) |
|---|---:|---:|---:|
| Alemania | 1.122.560 | 517.818 | 1.640.378 |
| Australia | 1.860.361 | 1.108.215 | 2.968.576 |
| España | 1.551.989 | 733.687 | 2.285.676 |
| **Consolidado** | | | **6.894.630** |

El consolidado coincide con `KPI MKT p7.pdf`, página 1.

P07 también cuenta con información de unidades vendidas y demanda no atendida:

- Consolidado: 88.996 unidades vendidas y 26.738 unidades de demanda no atendida.
- Alemania: 19.247 unidades vendidas y 3.515 no atendidas.
- Australia: 37.910 unidades vendidas y 6.089 no atendidas.
- España: 31.839 unidades vendidas y 17.134 no atendidas.

No se dispone de unidades vendidas desglosadas por línea de negocio.

**Período P08**

| Filial | Climatización (€) | Electrodomésticos (€) | Total filial (€) |
|---|---:|---:|---:|
| Alemania | 1.228.968 | 660.477 | 1.889.445 |
| Australia | 2.171.685 | 1.238.550 | 3.410.235 |
| España | 1.914.553 | 1.156.918 | 3.071.471 |
| **Consolidado** | | | **8.371.151** |

El consolidado coincide con `KPI p8.pdf`, página 2, y `Indicadores marketing P09.docx`, página 1.

P08 cuenta con 122.308 unidades vendidas y 26.699 unidades de demanda no atendida a nivel consolidado. No se dispone de unidades vendidas ni demanda no atendida desglosadas por filial o línea.

#### 3.7.2 Resolución de la discrepancia de ingresos P08

Durante la auditoría aparecieron dos cifras:

- **8.371.151 €:** ingresos B2C históricos, respaldados por los estados financieros y los indicadores comerciales.
- **8.251.398 €:** cifra identificada en documentos de planificación y proyección comercial de P10, como `P10 REALISTA.pdf` y `P10 MARKETING REALISTA.pdf`.

La diferencia de 119.753 € corresponde a la comparación entre una estimación comercial previa y el resultado histórico definitivo.

**Decisión:** Se utilizarán 8.371.151 € como ingresos B2C históricos de P08. La cifra de 8.251.398 € queda excluida de las tablas históricas.

#### 3.7.3 Australia P12: cuentas por cobrar

En `resultadosp12.pdf`, página 32, se identificó un saldo de 7.353.473 € correspondiente a cuentas por cobrar de P12, pendientes de cobro en P13.

El desglose documental presenta 18 registros de ventas minoristas B2C.

La cifra de 7.001.923 € corresponde al saldo de P11, por lo que no debe utilizarse como saldo de P12.

**Decisión:** Los 7.353.473 € se conservarán como información financiera de cuentas por cobrar. No se registrarán como ingresos totales B2C de P12.

#### 3.7.4 Australia P03: moneda no confirmada

En los documentos `Directorio 1.pdf` y `Directorio 1 - Plan Estrategico (1).pdf` se identificó una cifra de 470.521 asociada a las ventas de Australia.

Sin embargo, existe una contradicción documental:

- La tabla de actividad económica utiliza el símbolo `$`.
- El texto de los objetivos corporativos utiliza el símbolo `€`.

No se identificó un estado financiero auditado de P03 que permita confirmar la moneda.

**Decisión:** La cifra de 470.521 no se incorporará a `ingreso_total_eur`, ya que su moneda no está confirmada.

#### 3.7.5 Criterios de incorporación a la tabla de hechos

Los resultados de P07 y P08 permiten utilizar los siguientes niveles de agregación en `fact_ventas_b2c_resumen`:

- `CONSOLIDADO`: ingresos, unidades vendidas y demanda no atendida del grupo cuando estén disponibles.
- `FILIAL`: ingresos por filial y, cuando exista evidencia, unidades vendidas y demanda no atendida.
- `FILIAL_LINEA`: ingresos por filial y línea de negocio.

Cuando la fuente no proporcione unidades o demanda no atendida para un nivel determinado, los campos correspondientes permanecerán en NULL. No se utilizará cero para representar información no disponible.

Los registros consolidados, por filial y por línea representan distintos niveles de agregación. Por lo tanto, no deben sumarse entre sí, ya que esto generaría doble conteo.

#### 3.7.6 Otras limitaciones documentales

- **P04:** las 47.710 unidades identificadas corresponden a una estimación derivada de la variación de ventas respecto de P05, no a un dato explícito confirmado. No se incorporarán como unidades históricas oficiales.
- **P04:** los ingresos totales identificados en el estado de resultados incluyen operaciones B2B e internas, por lo que no se utilizarán como ingresos exclusivamente B2C.

**Estado:** Discrepancias de P03, P08 y Australia P12 documentadas. Ingresos B2C por filial y línea de P07 y P08 identificados y conciliados. Pendiente preparar y validar la carga ETL de los registros.
---
## 4. Estado del Proyecto
### Fase 1: Arquitectura y Modelado de Datos
- [X] Definir las preguntas de negocio.
- [x] Identificar los KPI principales.
- [x] Diseñar las tablas de dimensiones y hechos.
- [x] Construir el diagrama ERD en Draw.io.
- [x] Crear la base de datos `domexa_analytics`.
- [x] Implementar las 9 tablas iniciales en PostgreSQL.
- [x] Identificar problemas de granularidad.
- [x] Diseñar la tabla `fact_ventas_b2c_resumen`.
- [x] Implementar la décima tabla en PostgreSQL.
- [x] Incorporar restricciones `CHECK`.
- [x] Establecer criterios de selección de fuentes reales.
- [x] Verificar las 13 relaciones mediante claves foráneas.
- [x] Implementar índices únicos parciales para prevenir duplicados.
- [x] Documentar la validación de ingresos B2C de P07 y P08.
- [x] Resolver las discrepancias documentales de P03, P08 y Australia P12.

### Actividades pendientes
- [ ] Validar las columnas con los reportes oficiales.
- [ ] Revisar la consistencia del modelo y su granularidad.
- [ ] Finalizar la documentación técnica de la Fase 1.

### Próxima fase
**Fase 2: Procesamiento ETL con Python**

Se desarrollará un proceso ETL (Extract, Transform, Load) para extraer, transformar y cargar los datos oficiales de DOMEXA en PostgreSQL.

El proceso deberá respetar la granularidad de los reportes originales y evitar la creación de la información ficticia.


