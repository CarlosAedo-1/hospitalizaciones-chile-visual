# 25 años de hospitalizaciones en Chile
Carlos Aedo
2026-12-14

- [Resumen](#resumen)
- [Preguntas de investigación](#preguntas-de-investigación)
- [Datos y proceso](#datos-y-proceso)
- [Capítulo 1. Chile en 25 años
  (DEIS)](#capítulo-1-chile-en-25-años-deis)
  - [1.1 Panorama anual](#11-panorama-anual)
  - [1.2 ¿Quiénes se hospitalizan?](#12-quiénes-se-hospitalizan)
  - [1.3 ¿De qué se hospitaliza Chile?](#13-de-qué-se-hospitaliza-chile)
  - [1.4 La huella de la pandemia](#14-la-huella-de-la-pandemia)
  - [1.5 ¿Dónde se hospitaliza más la
    gente?](#15-dónde-se-hospitaliza-más-la-gente)
- [Capítulo 2. El ritmo del hospital público
  (GRD)](#capítulo-2-el-ritmo-del-hospital-público-grd)
  - [2.1 El calendario de ingresos](#21-el-calendario-de-ingresos)
  - [2.2 La semana hospitalaria](#22-la-semana-hospitalaria)
  - [2.3 El invierno hospitalario](#23-el-invierno-hospitalario)
  - [2.4 Estada, severidad y cirugía
    ambulatoria](#24-estada-severidad-y-cirugía-ambulatoria)
- [Conclusiones](#conclusiones)
  - [Limitaciones](#limitaciones)
  - [Próximos pasos](#próximos-pasos)
  - [Fuentes](#fuentes)

## Resumen

**Pregunta:** ¿cómo cambiaron las hospitalizaciones en Chile entre 2001
y 2025, y cómo es el ritmo diario de los hospitales públicos?

Hallazgos principales:

- **Más pacientes mayores.** Los egresos de personas de 60 años o más
  pasaron de **20,4 %** (2001) a **35,7 %** (2025) del total. El volumen
  total cambió poco (+8,9 % en 25 años), pero los pacientes son otros.
- **Cambian las causas.** Embarazo y parto bajó de 20,5 % a 12,8 % de
  los egresos. Ganaron peso circulatorio, osteomuscular y digestivo:
  enfermedades asociadas al envejecimiento y a las enfermedades
  crónicas.
- **La pandemia fue el mayor quiebre del período.** En 2020 los egresos
  cayeron **20,2 %** respecto de 2019. En 2025 se alcanzó el máximo de
  la serie (1.705.514 egresos).
- **Grandes diferencias territoriales.** Aun ajustando por edad, la
  región con la tasa más alta (Magallanes) tiene 1,8 veces la tasa de la
  más baja (Coquimbo).
- **El hospital público tiene un pulso semanal y estacional muy
  marcado.** Los domingos ingresan 39 % de las cirugías programadas de
  un día promedio. En invierno, las enfermedades respiratorias llegan a
  19 % de las hospitalizaciones (junio de 2023).
- **La cirugía mayor ambulatoria creció** de 12,8 % a 20,9 % de los
  egresos GRD entre 2019 y 2025.

> [!NOTE]
>
> Es un análisis **descriptivo**: muestra cómo cambiaron las
> hospitalizaciones, no prueba por qué. Las limitaciones están al final.

## Preguntas de investigación

**Pregunta general:** ¿cómo cambiaron las hospitalizaciones en Chile
entre 2001 y 2025, y cómo es el ritmo diario de los hospitales públicos?

| Capítulo | Pregunta específica | Gráfico |
|----|----|----|
| 1\. Chile en 25 años | ¿Cuánto cambiaron el volumen, la estada, la letalidad y el peso del sector privado? | Panorama anual |
|  | ¿Envejecieron los pacientes hospitalizados? | Pirámide 2001 vs 2025 (y animada) |
|  | ¿Qué causas ganaron y perdieron peso? | Gráfico de pendiente |
|  | ¿Qué causas cayeron con la pandemia y cuáles se recuperaron? | Mapa de calor 2019 = 100 |
|  | ¿Dónde se hospitaliza más la gente, descontando la edad? | Mapas y regiones |
| 2\. El ritmo del hospital | ¿Cómo se ven los ingresos día a día? | Calendario 2019-2025 |
|  | ¿Qué día ingresan los pacientes según el tipo de ingreso? | Semana hospitalaria |
|  | ¿Cuándo llega el invierno respiratorio y cómo lo cambió la pandemia? | Estacionalidad |
|  | ¿Cuánto se quedan los pacientes según su severidad? ¿Cuánto creció la cirugía ambulatoria? | Ridgelines y barras |

## Datos y proceso

| Fuente | Qué es | Años | Registros |
|----|----|----|----|
| DEIS-MINSAL | Egresos hospitalarios de todos los establecimientos del país | 2001-2025 | 40.523.571 |
| FONASA, bases GRD | Egresos de hospitales públicos que codifican en GRD, con fechas exactas y severidad | 2019-2025 | 6.944.613 |
| INE, Censo 2017 | Población por comuna, edad y sexo (vía paquete `chilemapas`) | 2017 | 17.574.003 personas |

``` mermaid
flowchart LR
    A[Parquet DEIS] --> B[01 limpiar y agregar]
    C[Parquet GRD] --> D[02 fechas y agregar]
    B --> E[03-06 gráficos Chile]
    D --> F[07-10 gráficos hospital]
    G[Censo 2017] --> E
    E --> H[Informe]
    F --> H
```

**Pasos:**

1.  **Limpieza y agregación (pasos 01 y 02).** Los ~48 millones de
    registros se leen un año a la vez. Se corrigen diferencias de
    formato entre años (sexo como `1`/`2`, códigos de comuna sin cero
    inicial, letras con tildes dañadas, dos formatos de fecha) y se
    resumen en tablas livianas.
2.  **Control de calidad.** Se cuenta, por año, cuántos registros vienen
    sin sexo, edad, comuna o estada (tablas `01_calidad_deis.csv` y
    `02_calidad_grd.csv`).
3.  **Indicadores y gráficos (pasos 03 a 10).** Porcentajes, índices
    (2019 = 100) y tasas ajustadas por edad (método directo, población
    estándar Chile 2017).
4.  **Informe.** Este documento se genera con Quarto. Las cifras del
    texto se leen directo de las tablas de resultados.

Detalle en [docs/metodologia.md](../docs/metodologia.md).

### Calidad de los datos

Una parte de los egresos DEIS viene **anonimizada** (sin sexo, edad ni
previsión). Estos registros cuentan en los totales y en las causas, pero
no en la pirámide.

<div id="tbl-calidad">

Tabla 1: Años con más registros sin edad (DEIS).

<div class="cell-output-display">

|  Año | Egresos   | % sin edad | % sin comuna | % sin estada |
|-----:|:----------|:-----------|:-------------|:-------------|
| 2002 | 1.599.076 | 13,4       | 0,1          | 13,4         |
| 2023 | 1.612.267 | 8,0        | 8,8          | 0,0          |
| 2024 | 1.667.349 | 7,5        | 8,6          | 0,0          |
| 2025 | 1.705.514 | 7,0        | 8,0          | 0,0          |
| 2001 | 1.566.188 | 3,7        | 1,2          | 0,0          |
| 2008 | 1.608.540 | 3,0        | 0,2          | 0,0          |

</div>

</div>

# Capítulo 1. Chile en 25 años (DEIS)

## 1.1 Panorama anual

<div id="fig-panorama">

![](../resultados/graficos/03_panorama_anual.png)

Figura 1: Egresos, estada promedio, letalidad hospitalaria y peso del
sector fuera del SNSS, 2001-2025.

</div>

- Los egresos se mantuvieron cerca de 1,6 millones al año hasta 2019. En
  2020 cayeron 20,2 % y se recuperaron por completo en 2024-2025.
- La estada promedio subió de 5,4 días (2003) a 5,7 (2025), con un salto
  en la pandemia (6,1 días en 2021).
- La letalidad hospitalaria subió a 3,3 % en 2021 (2,2 % en 2019) y
  luego bajó a 2,4 %.
- El peso de los establecimientos fuera del SNSS (clínicas privadas,
  FF.AA., mutuales) creció de 25,3 % a 38,6 %, con un máximo de 41,6 %
  en 2022.

## 1.2 ¿Quiénes se hospitalizan?

<div id="fig-piramide">

![](../resultados/graficos/04_piramide_2001_2025.png)

Figura 2: Egresos por edad y sexo: 2025 (barras) contra 2001 (contorno).

</div>

<div id="fig-piramide-animada">

![](../resultados/graficos/04_piramide_animada.gif)

Figura 3: Pirámide de egresos, año a año (2001-2025).

</div>

<div id="fig-mayores">

![](../resultados/graficos/04_mayores_60.png)

Figura 4: % de egresos de personas de 60 años o más.

</div>

La pirámide de los egresos se “infla” arriba y se “adelgaza” en las
mujeres jóvenes. El cambio es coherente con dos tendencias conocidas del
país: **el envejecimiento de la población y la caída de la natalidad**.
Este análisis no las mide directamente.

## 1.3 ¿De qué se hospitaliza Chile?

<div id="fig-causas">

![](../resultados/graficos/05_pendiente_causas.png)

Figura 5: Participación de cada capítulo de la CIE-10, 2001-2003 contra
2023-2025.

</div>

<div id="tbl-causas">

Tabla 2: Capítulos que más cambiaron su participación.

<div class="cell-output-display">

| Capítulo             | 2001-2003 | 2023-2025 | Cambio (puntos) | Cambio en egresos |
|:---------------------|:----------|:----------|:----------------|:------------------|
| Circulatorio         | 6,3 %     | 9,1 %     | +2,7            | +50 %             |
| Osteomuscular        | 3,0 %     | 5,5 %     | +2,6            | +94 %             |
| Digestivo            | 11,7 %    | 14,1 %    | +2,3            | +26 %             |
| Embarazo y parto     | 20,5 %    | 12,8 %    | -7,7            | -35 %             |
| Factores y contactos | 4,5 %     | 2,9 %     | -1,6            | -32 %             |
| Infecciosas          | 3,4 %     | 2,1 %     | -1,3            | -35 %             |

</div>

</div>

- **Embarazo y parto** es el capítulo que más peso perdió: de 325.046 a
  211.541 egresos al año (-35 %).
- Ganan peso causas asociadas a la edad y a las enfermedades crónicas:
  circulatorio, osteomuscular y digestivo.

## 1.4 La huella de la pandemia

<div id="fig-pandemia">

![](../resultados/graficos/05_pandemia_por_causa.png)

Figura 6: Egresos por capítulo CIE-10, índice 2019 = 100.

</div>

- En 2020, las causas que más cayeron fueron respiratorio (50),
  oído (51) y osteomuscular (64).
- En 2025, el capítulo que sigue más bajo que en 2019 es embarazo y
  parto (73), y el que más creció es endocrinas y metabólicas (161). Un
  alza tan rápida puede reflejar más enfermedad, pero también cambios en
  la forma de codificar o en la oferta de tratamientos; este análisis no
  permite distinguirlo.

## 1.5 ¿Dónde se hospitaliza más la gente?

<div id="fig-regiones">

![](../resultados/graficos/06_regiones_cruda_vs_ajustada.png)

Figura 7: Tasa de egresos por región de residencia, cruda y ajustada por
edad, 2017.

</div>

<div id="fig-mapa">

![](../resultados/graficos/06_mapa_comunas.png)

Figura 8: Tasa de egresos ajustada por edad por comuna de residencia,
2017.

</div>

<div id="fig-santiago">

![](../resultados/graficos/06_mapa_gran_santiago.png)

Figura 9: Gran Santiago: tasa de egresos ajustada por edad, 2017.

</div>

- Las tasas más altas (ajustadas por edad) están en Magallanes (127 por
  1.000) y Aysén (122 por 1.000). Las más bajas, en Coquimbo (71) y
  O’Higgins (82).
- Entre comunas (sin contar las de menos de 5.000 habitantes ni las con
  muchos datos sin edad), la tasa va de 61 (percentil 10) a 122 por
  1.000 (percentil 90).
- Una tasa alta puede reflejar más enfermedad, pero también mejor acceso
  a hospitales o distinta forma de registrar. Este análisis no permite
  separar esas explicaciones.

# Capítulo 2. El ritmo del hospital público (GRD)

## 2.1 El calendario de ingresos

<div id="fig-calendario">

![](../resultados/graficos/07_calendario_ingresos.png)

Figura 10: Ingresos diarios a hospitales públicos GRD, 2019-2025.

</div>

<div id="fig-serie">

![](../resultados/graficos/07_serie_diaria.png)

Figura 11: Ingresos diarios y promedio móvil de 7 días.

</div>

El calendario muestra tres patrones a simple vista: **la semana** (fines
de semana claros), **los feriados** (Fiestas Patrias, Semana Santa, fin
de año) y **el hueco de la pandemia** desde marzo de 2020.

<div id="tbl-pandemia-tipo">

Tabla 3: Ingresos GRD según tipo, 2020 y 2021 comparados con 2019.

<div class="cell-output-display">

| Tipo       | 2019    | 2020    | Cambio 2020 | Cambio 2021 |
|:-----------|:--------|:--------|:------------|:------------|
| Obstétrica | 181.435 | 150.168 | -17,2 %     | -23,7 %     |
| Programada | 421.745 | 198.971 | -52,8 %     | -47,6 %     |
| Urgencia   | 548.047 | 431.617 | -21,2 %     | -16,4 %     |

</div>

</div>

La pandemia golpeó sobre todo a la actividad **programada** (-52,8 % en
2020): se postergaron cirugías y hospitalizaciones electivas, mientras
las urgencias y los partos cayeron mucho menos.

## 2.2 La semana hospitalaria

<div id="fig-semana">

![](../resultados/graficos/08_semana_hospitalaria.png)

Figura 12: Ingresos promedio por día de la semana y tipo de ingreso
(2019 y 2022-2025).

</div>

- Los ingresos **programados** se concentran de lunes a jueves. El
  domingo bajan a 39 % de su promedio.
- Las **urgencias** son más estables (77 % el domingo). El lunes tienen
  algo menos de ingresos que de martes a viernes.

## 2.3 El invierno hospitalario

<div id="fig-respiratorio">

![](../resultados/graficos/09_estacionalidad_respiratoria.png)

Figura 13: % de hospitalizaciones con diagnóstico respiratorio por mes,
y COVID-19.

</div>

- En 2019, el peak respiratorio fue en julio (15 % de las
  hospitalizaciones).
- En 2020 y 2021 el invierno respiratorio **no llegó** (máximo 4 % entre
  mayo y agosto de 2020). Su lugar lo ocupó COVID-19, que llegó a 19 %
  de las hospitalizaciones en junio de 2020.
- El peak más alto de todo el período fue en junio de 2023 (19 %): un
  invierno adelantado y concentrado.

## 2.4 Estada, severidad y cirugía ambulatoria

<div id="fig-estada">

![](../resultados/graficos/10_estada_por_severidad.png)

Figura 14: Distribución de los días de estada por severidad GRD
(hospitalizados).

</div>

<div id="fig-cma">

![](../resultados/graficos/10_cirugia_ambulatoria.png)

Figura 15: % de egresos GRD que son cirugía mayor ambulatoria.

</div>

- La mediana de estada es de 2 días con severidad 1, 4 con severidad 2 y
  7 con severidad 3. Con severidad 3, el 28 % se queda más de 14 días.
- La cirugía mayor ambulatoria pasó de 12,8 % a 20,9 % de los egresos
  GRD. Cada vez más cirugías se resuelven sin pernoctar.

# Conclusiones

1.  **Chile no se hospitaliza mucho más que hace 25 años, pero se
    hospitaliza distinto.** El volumen anual es parecido (1.566.188 en
    2001 y 1.705.514 en 2025). Los pacientes son mayores (35,7 % tiene
    60 años o más), hay menos partos y más enfermedades crónicas
    (circulatorias, digestivas, osteomusculares, endocrinas y tumores).
2.  **La edad de los pacientes es el cambio más constante de la serie.**
    El % de egresos de 60 años o más subió casi todos los años. Si la
    tendencia sigue, es esperable una demanda con pacientes más
    complejos, una hipótesis que este proyecto no prueba.
3.  **La pandemia fue un quiebre, no una tendencia.** Los egresos
    cayeron 20,2 % en 2020 y ya superaron el nivel de 2019. Algunas
    causas aún no vuelven a su nivel previo.
4.  **El territorio importa.** Con la misma estructura de edad, el sur
    austral se hospitaliza bastante más que el norte. Para entender por
    qué hace falta cruzar con oferta de camas, distancia a hospitales y
    prácticas de registro.
5.  **El hospital público funciona con un ritmo predecible.** La semana
    (cirugías de lunes a jueves) y el invierno (peak respiratorio entre
    mayo y agosto) se repiten año a año. Eso sirve para planificar camas
    y personal.
6.  **La complejidad y la cirugía ambulatoria crecen a la vez.** A mayor
    severidad, mayor y más variable la estada. Al mismo tiempo, una
    parte creciente de las cirugías ya no requiere hospitalización.

## Limitaciones

- **Egresos, no personas.** Un mismo paciente puede tener varios egresos
  en un año.
- **Registros anonimizados.** Entre 2 % y 13 % de los egresos DEIS
  (según el año) no traen sexo ni edad. En 2017, en Arica y Parinacota
  más de la mitad no trae edad. Para las tasas ajustadas se supuso que
  esos egresos tienen la misma distribución por edad que el resto del
  territorio.
- **Letalidad 2001-2002.** En esos años el registro de fallecidos es más
  bajo que en 2003 en adelante (0,7 % en 2002), por lo que no son
  comparables.
- **Cobertura GRD.** Las bases GRD cubren solo hospitales públicos que
  codifican en GRD (65 en 2019, 76 en 2025). Los conteos absolutos suben
  en parte por mayor cobertura. Por eso se usan porcentajes e índices.
- **Fin de 2025 incompleto en GRD.** Los pacientes que ingresaron a
  fines de 2025 y salieron en 2026 aún no aparecen.
- **Tasas de un solo año.** Las tasas por comuna son de 2017 (Censo).
  Para otros años harían falta las proyecciones de población del INE.
- **Descriptivo.** No se prueban causas de los cambios.

## Próximos pasos

- Tasas por comuna para todos los años, con las proyecciones de
  población del INE.
- Cruzar las tasas territoriales con oferta de camas y distancia a
  hospitales.
- Proyectar la demanda de camas por envejecimiento (2026-2035).

## Fuentes

- DEIS-MINSAL, datos abiertos de egresos hospitalarios:
  <https://deis.minsal.cl/#datosabiertos>
- FONASA, bases GRD (tablero público):
  <https://public.tableau.com/views/PropuestaTableroGRD/PropuestaTableroGRD>
- INE, Censo 2017, a través del paquete `chilemapas` (Mauricio Vargas):
  <https://CRAN.R-project.org/package=chilemapas>
- OMS, CIE-10: <https://icd.who.int/browse10/2019/en>
