# Metodología y procesos

Este documento describe **qué se hizo con los datos, paso a paso, y por qué**. El código de cada paso está en `R/`.

## Flujo del proyecto

```mermaid
flowchart LR
    A[Parquet DEIS<br>2001-2025<br>40,5 M egresos] --> B[01 limpiar,<br>revisar calidad<br>y agregar]
    C[Parquet GRD<br>2019-2025<br>6,9 M egresos] --> D[02 fechas, estada<br>y agregar]
    E[Censo 2017<br>chilemapas] --> H
    B --> F[03 panorama anual]
    B --> G[04 pirámide]
    B --> I[05 causas]
    B --> H[06 mapas]
    D --> J[07 calendario]
    D --> K[08 semana]
    D --> L[09 respiratorio]
    D --> M[10 estada y CMA]
    F & G & I & H & J & K & L & M --> N[Informe Quarto<br>HTML + MD]
```

## 1. Preparación de los datos

### Por qué agregar primero

Los datos individuales suman ~48 millones de filas. Los pasos 01 y 02 los leen **un año a la vez** (para no llenar la memoria) y dejan tablas resumidas de unos pocos MB en `datos/intermedios/`. Todos los gráficos leen esas tablas, así que se pueden rehacer en segundos.

### Limpieza DEIS (paso 01)

Cada año del DEIS trae pequeñas diferencias. Las reglas, en `R/funciones.R`:

| Variable | Problema encontrado | Regla |
|---|---|---|
| Sexo | 2012 y 2021 vienen como `1`/`2`; el resto como `HOMBRE`/`MUJER` | `1` = Hombre, `2` = Mujer; otros valores = sin dato |
| Edad | Tramos de texto; en 2024-2025 la "ñ" y la "á" vienen dañadas (`90 y mï¿½s`) | Se lee solo el primer número y se lleva a décadas (0-9 … 90+) |
| Comuna | En 2012, ~52 mil códigos sin el cero inicial (`9101`) | Se agrega el cero (`09101`); `88888`, `99999` y `*` = sin dato |
| Sector | Texto largo | "Pertenecientes al SNSS" = público; "No pertenecientes" = fuera del SNSS (clínicas privadas, FF.AA., mutuales, etc.) |
| Estada | Algunos valores extremos (hasta 17.858 días) | Para promedios se usan solo estadas de 0 a 365 días |
| Diagnóstico | Código CIE-10 sin punto | Se asigna el capítulo con las 3 primeras letras (`insumos/capitulos_cie10.csv`) |

Además, una parte de los registros viene **anonimizada**: sin sexo, edad, región ni previsión (pero con comuna y diagnóstico). Es 13,4 % en 2002 y entre 7 % y 8 % en 2023-2025. Esos egresos cuentan en los totales y en las causas, pero no en la pirámide ni en el ajuste por edad. La tabla `resultados/tablas/01_calidad_deis.csv` muestra estos porcentajes por año.

### Limpieza GRD (paso 02)

| Variable | Problema | Regla |
|---|---|---|
| Fecha de ingreso | 2023 y 2025 usan `dd-mm-aaaa`; el resto `aaaa-mm-dd` | Se leen ambos formatos |
| Estada | — | `fecha_alta - fecha_ingreso`, en días |
| Severidad | La severidad 0 corresponde casi solo a cirugía mayor ambulatoria (2024: 212.041 CMA y 10 hospitalizados) | En los hospitalizados se comparan las severidades 1, 2 y 3 |
| Cobertura | Los hospitales que informan pasan de 65 (2019) a 76 (2025) | Se prefieren indicadores relativos (porcentajes, índices) a los conteos |
| Fin del período | Cada base trae las **altas** del año: quien ingresó a fines de 2025 y salió en 2026 aún no aparece | Los últimos 14 días de 2025 se marcan como incompletos y se excluyen de los promedios |

La tabla `resultados/tablas/02_calidad_grd.csv` resume la calidad por año.

## 2. Indicadores

- **Egresos:** número de altas hospitalarias (vivos o fallecidos). Una persona puede tener varios egresos en un año.
- **Estada promedio:** días de estada / egresos (estadas de 0 a 365 días).
- **% de egresos por fallecimiento:** egresos con condición "fallecido" / total (letalidad hospitalaria).
- **% fuera del SNSS:** egresos en establecimientos no pertenecientes al Sistema Nacional de Servicios de Salud / egresos con sector conocido.
- **Participación de una causa:** egresos del capítulo CIE-10 / egresos con capítulo conocido. Para el gráfico de pendiente se promedia 2001-2003 y 2023-2025, así un año atípico no domina.
- **Índice 2019 = 100:** egresos del año / egresos de 2019 x 100. 2019 es el último año completo antes de la pandemia.

## 3. Tasas ajustadas por edad (paso 06)

Una comuna con más personas mayores tendrá más hospitalizaciones solo por su edad. Para comparar comunas de forma justa se usa el **ajuste directo por edad**:

$$\text{Tasa ajustada} = \frac{\sum_{e} \left(\frac{\text{egresos}_{c,e}}{\text{población}_{c,e}}\right) \times \text{población estándar}_e}{\sum_{e} \text{población estándar}_e} \times 1.000$$

donde *c* es la comuna, *e* el grupo de edad (décadas) y la población estándar es la de Chile en el Censo 2017. Se usa el año **2017** porque es el único con población exacta por comuna y edad (Censo).

Cuidados:

- La comuna es la de **residencia** del paciente, no la del hospital.
- Las comunas con menos de 5.000 habitantes tienen tasas inestables (pocos casos); quedan marcadas en `06_tasas_comuna.csv` (`poblacion_pequena`).
- Los egresos anonimizados (sin edad) entran en la tasa cruda, pero no en la ajustada: la ajustada queda un poco por debajo.
- En el mapa, la escala de color se corta en los percentiles 2 y 98 para que unos pocos valores extremos no aplasten el resto.

## 4. Visualización

- Todos los gráficos usan el mismo tema (`tema_visual()` en `R/funciones.R`), fuente citada y números en formato chileno (`1.234,5`).
- Paletas de color *viridis* (legibles para personas con daltonismo) para escalas continuas; rojo y azul solo para "sube" y "baja".
- La pirámide animada se hace con `gganimate` y se guarda como GIF.
