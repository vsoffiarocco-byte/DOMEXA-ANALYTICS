-- PROYECTO DOMEXA
-- FASE 1: Arquitectura y Modelado de Datos
-- Creación de tablas de dimensiones

-- =========================================
-- TABLAS DE DIMENSIONES 
-- =========================================
-- Tabla 1: Filiales

CREATE TABLE dim_filial (
    filial_id VARCHAR(10) PRIMARY KEY,
    nombre_pais VARCHAR(50) NOT NULL,
    rol_operativo VARCHAR(50) NOT NULL,
    moneda_local VARCHAR(3) NOT NULL
);

-- Tabla 2: Periodos de simulación

CREATE TABLE dim_periodo (
    periodo_id VARCHAR(5) PRIMARY KEY,
    numero_periodo INT NOT NULL,
    estacion_europa VARCHAR(20),
    estacion_australia VARCHAR(20),
);

-- Tabla 3: Catálogo de productos

CREATE TABLE dim_producto (
    producto_id VARCHAR(20) PRIMARY KEY,
    nombre_producto VARCHAR(50) NOT NULL,
    linea_negocio VARCHAR(30) NOT NULL,
    tamano_producto VARCHAR(20)
);

-- Tabla 4: Puntos de venta

CREATE TABLE dim_pos (
    pos_id VARCHAR(20) PRIMARY KEY,
    filial_id VARCHAR(10) NOT NULL,
    capacidad_clima_u INT NOT NULL,
    capacidad_electro_u INT NOT NULL,
    periodo_adquisicion_id VARCHAR(5) NOT NULL,
    periodo_inicio_operacion_id VARCHAR(5) NOT NULL,

    FOREIGN KEY (filial_id)
        REFERENCES dim_filial(filial_id)
);
-- =========================================
-- TABLAS DE HECHOS 
-- =========================================

-- Tabla 5: Ventas B2C

CREATE TABLE fact_ventas_b2c (
    registro_ventas_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    periodo_id VARCHAR(5) NOT NULL,
    filial_id VARCHAR(10) NOT NULL,
    producto_id VARCHAR(20) NOT NULL,
    unidades_vendidas INT NOT NULL,
    precio_unitario_eur DECIMAL(10,2) NOT NULL,
    ingreso_total_eur DECIMAL(14,2),
    demanda_no_atendida_u INT,

    FOREIGN KEY (periodo_id) 
        REFERENCES dim_periodo(periodo_id),

    FOREIGN KEY (filial_id)
        REFERENCES dim_filial(filial_id),

    FOREIGN KEY (producto_id)
        REFERENCES dim_producto(producto_id),

    CONSTRAINT uq_ventas_b2c_periodo_filial_producto
        UNIQUE (periodo_id, filial_id, producto_id),
        
    CONSTRAINT chk_precio_unitario_b2c
        CHECK (precio_unitario_eur >= 0)
);

-- Tabla 6: Producción y mantenimiento

CREATE TABLE fact_produccion (
    produccion_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    periodo_id VARCHAR(5) NOT NULL,
    planta_linea VARCHAR(30) NOT NULL,
    nivel_mantenimiento INT,
    unidades_ordenadas INT, 
    unidades_producidas INT,
    ums_falladas INT,
    unidades_no_producidas INT,
    costo_reparacion_eur DECIMAL(12,2)

    FOREIGN KEY (periodo_id) 
        REFERENCES dim_periodo(periodo_id)

);

-- Tabla 7: Promociones y demanda inducida

CREATE TABLE fact_promociones (
    promocion_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    periodo_id VARCHAR(5) NOT NULL,
    filial_id VARCHAR(10) NOT NULL,
    inversion_promocional_eur DECIMAL(12,2),
    demanda_inducida_u INT,
    ventas_concretadas_u INT,
    quiebre_stock_u INT,

    FOREIGN KEY (periodo_id) 
        REFERENCES dim_periodo(periodo_id),

    FOREIGN KEY (filial_id)
        REFERENCES dim_filial(filial_id)
);

-- Tabla 8: Resultados financieros por entidad y periodo

CREATE TABLE fact_financiera_periodo (
    registro_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    periodo_id VARCHAR(5) NOT NULL,
    filial_id VARCHAR(10) NOT NULL,
    ingresos_eerr_eur DECIMAL(14,2),
    costo_ventas_eur DECIMAL(14,2),
    gastos_admin_eur DECIMAL(14,2),
    gastos_comerciales_eur DECIMAL(14,2),
    ebit_eur DECIMAL(14,2),
    utilidad_neta_eur DECIMAL(14,2),
    activos_totales_eur DECIMAL(14,2),
    pasivos_totales_eur DECIMAL(14,2),
    patrimonio_contable_eur DECIMAL(14,2),
    caja_final_eur DECIMAL(14,2),
    credito_emergencia_eur DECIMAL(14,2),

    FOREIGN KEY (periodo_id) 
        REFERENCES dim_periodo(periodo_id),

    FOREIGN KEY (filial_id)
        REFERENCES dim_filial(filial_id),
    
    UNIQUE (periodo_id, filial_id)
);

-- Tabla 9: Estados financieros consolidados

CREATE TABLE fact_financiera_consolidada (
    consolidado_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    periodo_id VARCHAR(5) NOT NULL,
    ingresos_eerr_eur DECIMAL(14,2),
    costo_ventas_eur DECIMAL(14,2),
    gastos_admin_eur DECIMAL(14,2),
    gastos_comerciales_eur DECIMAL(14,2),
    ebit_eur DECIMAL(14,2),
    utilidad_neta_eur DECIMAL(14,2),
    activos_totales_eur DECIMAL(14,2),
    pasivos_totales_eur DECIMAL(14,2),
    patrimonio_contable_eur DECIMAL(14,2),
    caja_final_eur DECIMAL(14,2),
    credito_emergencia_eur DECIMAL(14,2),

    FOREIGN KEY (periodo_id) 
        REFERENCES dim_periodo(periodo_id),

    UNIQUE (periodo_id)
);

-- Tabla 10: Ventas B2C Agregadas

CREATE TABLE fact_ventas_b2c_resumen (
    resumen_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    periodo_id VARCHAR(5) NOT NULL,
    filial_id VARCHAR(10),
    producto_id VARCHAR(20),
    linea_negocio VARCHAR(30),
    nivel_agregacion VARCHAR(30) NOT NULL,
    unidades_vendidas INT,
    ingreso_total_eur DECIMAL(14,2),
    demanda_no_atendida_u INT,
    documento_fuente VARCHAR(150),

    FOREIGN KEY (periodo_id) REFERENCES dim_periodo(periodo_id),
    FOREIGN KEY (filial_id) REFERENCES dim_filial(filial_id),
    FOREIGN KEY (producto_id) REFERENCES dim_producto(producto_id),

    CONSTRAINT chk_nivel_agregacion CHECK (
        nivel_agregacion IN (
            'CONSOLIDADO',
            'FILIAL',
            'FILIAL_LINEA',
            'PRODUCTO_GLOBAL'
        )
    ),
    CONSTRAINT chk_combinacion_agregacion CHECK (
        (
            nivel_agregacion = 'CONSOLIDADO'
            AND filial_id IS NULL
            AND producto_id IS NULL
            AND linea_negocio IS NULL
        )
        OR
        (
            nivel_agregacion = 'FILIAL'
            AND filial_id IS NOT NULL
            AND producto_id IS NULL
            AND linea_negocio IS NULL
        )
        OR
        (
            nivel_agregacion = 'FILIAL_LINEA'
            AND filial_id IS NOT NULL
            AND producto_id IS NULL
            AND linea_negocio IS NOT NULL
        )
        OR
        (
            nivel_agregacion = 'PRODUCTO_GLOBAL'
            AND filial_id IS NULL
            AND producto_id IS NOT NULL
            AND linea_negocio IS NULL
        )
    )
);

-- Evitar duplicados en ventas consolidado por periodo y nivel de agregación

    CREATE UNIQUE INDEX uq_ventas_resumen_consolidado
    ON fact_ventas_b2c_resumen (periodo_id)
    WHERE nivel_agregacion = 'CONSOLIDADO';

-- Evitar duplicados de ventas por filial
   
    CREATE UNIQUE INDEX uq_ventas_resumen_filial
    ON fact_ventas_b2c_resumen (periodo_id, filial_id)
    WHERE nivel_agregacion = 'FILIAL';

-- Evitar duplicados por filial y línea de negocio

    CREATE UNIQUE INDEX uq_ventas_resumen_filial_linea
    ON fact_ventas_b2c_resumen (
        periodo_id,
        filial_id,
        linea_negocio
    )
    WHERE nivel_agregacion = 'FILIAL_LINEA';

-- Evitar duplicados por producto a nivel global

    CREATE UNIQUE INDEX uq_ventas_resumen_producto_global
    ON fact_ventas_b2c_resumen (
        periodo_id,
        producto_id
    )
    WHERE nivel_agregacion = 'PRODUCTO_GLOBAL';
    