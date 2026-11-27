# TechMarket RD Ventas

## Descripción

Proyecto de análisis de ventas desarrollado con Microsoft Power BI
Desktop. El dashboard permite explorar el comportamiento de las ventas
de TechMarket RD durante el año 2025 mediante indicadores clave y
visualizaciones interactivas.

## Objetivo

Desarrollar un dashboard interactivo en Power BI para analizar el
comportamiento de las ventas de TechMarket RD durante el año 2025,
mediante indicadores clave y visualizaciones que permitan evaluar los
ingresos, la utilidad, el margen de rentabilidad, el desempeño de los
vendedores y el comportamiento de las categorías de productos.

## Herramientas utilizadas

-   Microsoft Power BI Desktop
-   Microsoft Excel
-   Power Query
-   DAX
-   Git y GitHub

## Fuente y modelo de datos

Los datos de origen se encuentran en `TechMarket_RD_Ventas.xlsx`. El
modelo está compuesto por cinco tablas:

  Tabla          Registros Descripción general
  ------------ ----------- ----------------------------------------
  Clientes              50 Información de clientes
  Productos             30 Información de productos y categorías
  Vendedores            10 Información de vendedores y sucursales
  Ventas               750 Registros de transacciones
  Calendario           365 Fechas y atributos de calendario

Las relaciones del modelo conectan las tablas de dimensiones con la
tabla de ventas mediante sus identificadores correspondientes y la fecha
de la transacción.

## Indicadores clave (KPI)

-   **Ventas Netas**
-   **Total Facturado**
-   **Utilidad Total**
-   **Margen de Utilidad**

## Visualizaciones

El informe contiene cinco visualizaciones: 1. Evolución mensual de
ventas netas 2. Ventas netas por categoría 3. Ventas netas por vendedor
4. Unidades vendidas por categorías 5. Ventas mensuales por categoría

El dashboard incluye segmentadores interactivos que permiten filtrar y
explorar los resultados.

## Dashboard

![Dashboard de TechMarket RD Ventas](dashboard-techmarket.png)

## Archivos del proyecto

-   `Informe Ventas.pbix`: archivo del informe de Power BI.
-   `TechMarket_RD_Ventas.xlsx`: archivo Excel con los datos de origen.
-   `dashboard-techmarket.png`: captura del dashboard.

## Conclusión

Este proyecto demuestra el uso de herramientas de análisis de datos para
transformar datos tabulares en un informe visual interactivo. Permite
analizar indicadores de ventas, rentabilidad, desempeño de vendedores y
comportamiento de categorías, facilitando la interpretación de los
resultados y apoyando la toma de decisiones.
