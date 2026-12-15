# Fuentes de datos

Los datos no se suben al repositorio por su tamaño. Son datos abiertos y cualquiera puede descargarlos.

Este proyecto **no procesa los archivos originales**: parte de los archivos parquet que genera el proyecto hermano [ges-demanda-chile](https://github.com/CarlosAedo-1/ges-demanda-chile) (pasos `02_deis_a_parquet.R` y `03_grd_a_parquet.R`). Para reproducirlo desde cero:

1. Descarga los datos originales (abajo).
2. Corre los pasos 02 y 03 de `ges-demanda-chile`.
3. Apunta `config_local.R` de este proyecto a esos parquet.

## 1. Egresos hospitalarios DEIS-MINSAL (2001-2025)

- **Dónde:** <https://deis.minsal.cl/#datosabiertos> → egresos hospitalarios.
- **Qué traen:** un registro por egreso de todos los establecimientos del país (públicos y privados): sexo, grupo de edad, comuna de residencia, previsión, pertenencia al SNSS, diagnóstico principal (CIE-10), días de estada y condición de egreso.
- **Volumen:** 40,5 millones de egresos en 25 años.
- **Columnas usadas aquí:** `sexo`, `grupo_edad`, `comuna_residencia`, `pertenencia_establecimiento_salud`, `glosa_prevision`, `diag1`, `dias_estada`, `condicion_egreso`.

## 2. Bases GRD FONASA (2019-2025)

- **Dónde:** tablero público de FONASA <https://public.tableau.com/views/PropuestaTableroGRD/PropuestaTableroGRD>.
- **Qué traen:** un registro por egreso de los hospitales públicos que codifican en GRD (65 hospitales en 2019, 76 en 2025), con fechas exactas de ingreso y alta, tipo de ingreso, diagnósticos, procedimientos, GRD y severidad.
- **Volumen:** 6,9 millones de egresos.
- **Columnas usadas aquí:** `fecha_ingreso`, `fecha_alta`, `tipo_ingreso`, `ir_29301_severidad`, `actividad`, `diagnostico1`, `cod_hospital`.

## 3. Población: Censo 2017 (INE)

- **Dónde:** se usa la tabla `censo_2017_comunas` del paquete de R [chilemapas](https://CRAN.R-project.org/package=chilemapas) (Mauricio Vargas), que contiene la población del Censo 2017 por comuna, edad y sexo, con los códigos territoriales vigentes (incluida la región de Ñuble). Total nacional: 17.574.003 personas.
- **Para qué:** denominador de las tasas comunales y regionales de 2017, y población estándar para el ajuste por edad.
- **Mapas:** `mapa_comunas` del mismo paquete (fuente INE y SUBDERE).
- **Censo oficial:** <https://www.ine.gob.cl/estadisticas/sociales/censos-de-poblacion-y-vivienda>

**Extensión posible:** con las estimaciones y proyecciones de población del INE se podrían calcular tasas para todos los años. El INE publicó en 2026 la serie base 2024 a nivel regional; la serie comunal disponible es la base 2017 (2002-2035): <https://www.ine.gob.cl/estadisticas/sociales/demografia-y-vitales/proyecciones-de-poblacion>.

## 4. Clasificación CIE-10

Los capítulos (`insumos/capitulos_cie10.csv`) siguen la CIE-10 de la OMS: <https://icd.who.int/browse10/2019/en>. El capítulo XXII (U00-U99) incluye los códigos de COVID-19 (U07.1 y U07.2).

## Condiciones de uso

Los datos abiertos pueden usarse, reutilizarse y redistribuirse, citando la fuente. Este proyecto cita a DEIS-MINSAL, FONASA e INE en cada gráfico e informe.
