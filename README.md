
# DOMEXA | Business Intelligence & Data Analytics

Proyecto académico de modelamiento y estructuración de datos orientado al análisis comercial, operativo y financiero de una empresa multinacional simulada.

**Estado:** En desarrollo.

## 1. Descripción del proyecto

DOMEXA es una simulación empresarial que representa una compañía multinacional con operaciones de fabricación, comercialización y gestión financiera en distintos mercados.

Este proyecto busca organizar y estructurar la información generada durante 12 periodos de simulación, mediante el diseño de una base de datos relacional que permita facilitar su posterior análisis.

El trabajo contempla la integración de información comercial, productiva, financiera y operacional para construir una base que sirva como soporte para futuras consultas, indicadores y reportes de Business Intelligence.

## 2. Objetivo

Diseñar e implementar una estructura de datos que permita centralizar, relacionar y analizar la información histórica de DOMEXA.

El propósito final es identificar los factores que influyeron en el desempeño de la empresa y apoyar la evaluación de las decisiones estratégicas tomadas durante la simulación.

## 3. Preguntas de negocio

El análisis busca responder preguntas como:

- ¿Qué factores influyeron en la rentabilidad de la empresa durante los distintos periodos?
- ¿Cómo impactaron las decisiones de mantenimiento de las fábricas en los costos de producción?
- ¿Qué resultados generaron las inversiones promocionales?
- ¿En qué medida los quiebres de stock afectaron las ventas y la demanda?
- ¿Cuál fue la contribución financiera y operativa de cada filial?
- ¿Cómo evolucionaron los principales indicadores de desempeño empresarial?

## 4. Arquitectura de datos

El proyecto utiliza un modelo **Fact Constellation (constelación de hechos)**, compuesto por múltiples tablas de hechos que comparten dimensiones.

Esta arquitectura permite integrar distintas áreas del negocio y relacionar información comercial, productiva y operacional desde perspectivas comunes.

El diseño contempla:

- Tablas de dimensiones para organizar información descriptiva.
- Tablas de hechos para almacenar eventos y métricas del negocio.
- Relaciones mediante claves primarias (PK) y claves foráneas (FK).
- Estructuración de datos para facilitar futuras consultas y análisis.

La implementación se realiza utilizando PostgreSQL.

## 5. Tecnologías y herramientas

| Tecnología | Aplicación |
|---|---|
| PostgreSQL | Implementación de la base de datos relacional |
| SQL | Creación y estructuración de tablas y relaciones |
| Visual Studio Code | Entorno de desarrollo |
| Markdown | Documentación técnica |
| Draw.io | Diseño del modelo de datos |

**Tecnologías consideradas para etapas posteriores:** Python y Power BI.

## 6. Estructura del repositorio

```text
DOMEXA-ANALYTICS/
│
├── docs/
│   └── Documentación del proyecto
│
├── sql/
│   └── Scripts de creación de la base de datos
│
└── README.md
```

## 7. Estado del proyecto

**Proyecto académico en desarrollo.**

Actualmente, el trabajo se encuentra enfocado en el diseño e implementación de la arquitectura de datos y la estructuración de la base de datos relacional.

### Próximas etapas

- Completar y validar el modelo de datos.
- Consolidar la información histórica de la simulación.
- Desarrollar consultas SQL para el análisis empresarial.
- Construir indicadores de desempeño (KPIs).
- Realizar análisis exploratorio de datos.
- Desarrollar visualizaciones y reportes en Power BI.

---

Proyecto desarrollado como parte de un portafolio académico de Data Analytics y Business Intelligence.
