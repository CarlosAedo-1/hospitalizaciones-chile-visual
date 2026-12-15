# 25 años de hospitalizaciones en Chile: una historia visual

Proyecto de análisis y visualización de datos en R con los **egresos hospitalarios de Chile 2001-2025 (DEIS-MINSAL, 40,5 millones de registros)** y las **bases GRD de FONASA 2019-2025 (6,9 millones)**. Cuenta con gráficos cómo cambió la hospitalización en el país y cómo es el ritmo diario de los hospitales públicos.

![Calendario de ingresos hospitalarios 2019-2025](resultados/graficos/07_calendario_ingresos.png)

## Pregunta de investigación

**¿Cómo cambiaron las hospitalizaciones en Chile entre 2001 y 2025, y cómo es el ritmo diario de los hospitales públicos?**

1. ¿Cuánto cambiaron el volumen, la estada, la letalidad hospitalaria y el peso del sector fuera del SNSS?
2. ¿Envejecieron los pacientes hospitalizados?
3. ¿Qué causas de hospitalización ganaron y perdieron peso?
4. ¿Qué causas cayeron con la pandemia y cuáles se recuperaron?
5. ¿Dónde se hospitaliza más la gente, una vez descontada la edad?
6. ¿Cómo varían los ingresos según el día, la semana y la estación?
7. ¿Cuánto se quedan los pacientes según su severidad? ¿Cuánto creció la cirugía ambulatoria?

## Principales hallazgos

| Hallazgo | Cifra |
|---|---|
| Los pacientes envejecen: % de egresos de 60 años o más | **20,4 %** (2001) → **35,7 %** (2025) |
| El volumen anual cambia poco en 25 años | 1,57 M (2001) → 1,71 M (2025), **+8,9 %** |
| Embarazo y parto pierde peso entre las causas | **20,5 %** → **12,8 %** de los egresos (−35 % en número) |
| Ganan peso las causas crónicas | Circulatorio 6,3 % → 9,1 %; osteomuscular 3,0 % → 5,5 %; endocrinas 1,9 % → 4,2 % |
| Caída de egresos en 2020 (pandemia) | **−20,2 %**; las hospitalizaciones programadas, **−52,8 %** |
| Peso de los establecimientos fuera del SNSS | 25,3 % → 38,6 % |
| Diferencia territorial (tasa ajustada por edad, 2017) | Magallanes **127** vs Coquimbo **71** egresos por 1.000 hab. (1,8 veces) |
| La semana hospitalaria | El domingo ingresa **39 %** de las cirugías programadas de un día promedio |
| Invierno respiratorio | Peak de **19 %** de las hospitalizaciones (junio de 2023); casi ausente en 2020-2021 |
| Estada según severidad GRD (mediana) | 2 días (severidad 1), 4 (severidad 2), 7 (severidad 3) |
| Cirugía mayor ambulatoria (GRD) | **12,8 %** (2019) → **20,9 %** (2025) de los egresos |

**Conclusión:** Chile no se hospitaliza mucho más que hace 25 años, pero se hospitaliza distinto: pacientes mayores, menos partos, más enfermedades crónicas y más actividad fuera de la red pública. Los hospitales públicos tienen un ritmo semanal y estacional muy predecible, útil para planificar camas y personal.

Detalle completo, con todos los gráficos, en [informe/informe.md](informe/informe.md).

## Galería

| | |
|---|---|
| ![Panorama](resultados/graficos/03_panorama_anual.png) | ![Pirámide](resultados/graficos/04_piramide_animada.gif) |
| **Panorama anual 2001-2025** | **Pirámide de egresos animada** |
| ![Causas](resultados/graficos/05_pendiente_causas.png) | ![Pandemia](resultados/graficos/05_pandemia_por_causa.png) |
| **Causas que ganan y pierden peso** | **Huella de la pandemia por causa** |
| ![Mapa](resultados/graficos/06_mapa_comunas.png) | ![Semana](resultados/graficos/08_semana_hospitalaria.png) |
| **Tasa ajustada por edad por comuna** | **La semana hospitalaria** |
| ![Respiratorio](resultados/graficos/09_estacionalidad_respiratoria.png) | ![Estada](resultados/graficos/10_estada_por_severidad.png) |
| **Invierno respiratorio y COVID-19** | **Estada según severidad GRD** |

## Datos

| Fuente | Qué contiene | Años | Dónde obtenerla |
|---|---|---|---|
| DEIS-MINSAL | Egresos hospitalarios de todos los establecimientos del país | 2001-2025 | [Datos abiertos DEIS](https://deis.minsal.cl/#datosabiertos) |
| FONASA | Bases GRD: egresos de hospitales públicos con fechas, severidad y diagnósticos | 2019-2025 | [Tablero GRD](https://public.tableau.com/views/PropuestaTableroGRD/PropuestaTableroGRD) |
| INE | Población del Censo 2017 por comuna, edad y sexo (paquete `chilemapas`) | 2017 | [chilemapas en CRAN](https://CRAN.R-project.org/package=chilemapas) |

Los datos **no** se incluyen en el repositorio. Este proyecto usa los archivos parquet que genera mi proyecto [ges-demanda-chile](https://github.com/CarlosAedo-1/ges-demanda-chile). Ver [docs/fuentes_de_datos.md](docs/fuentes_de_datos.md).

## Proceso

```mermaid
flowchart LR
    A[Parquet DEIS<br>40,5 M egresos] --> B[01 limpiar,<br>calidad y agregar]
    C[Parquet GRD<br>6,9 M egresos] --> D[02 fechas, estada<br>y agregar]
    E[Censo 2017] --> F
    B --> F[03-06 Chile en 25 años]
    D --> G[07-10 Ritmo del hospital]
    F --> H[Informe Quarto<br>HTML + MD]
    G --> H
```

| Paso | Qué se hace | Técnica |
|---|---|---|
| 01-02 | Limpieza de 48 millones de registros, un año a la vez; control de calidad por año | `arrow`, `dplyr`, reglas de limpieza documentadas |
| 03 | Indicadores anuales (volumen, estada, letalidad, sector) | Series de tiempo, gráficos pequeños múltiples (`patchwork`) |
| 04 | Estructura por edad y sexo | Pirámide fija y animada (`gganimate`) |
| 05 | Cambio en las causas (capítulos CIE-10) | Gráfico de pendiente, mapa de calor con índice 2019 = 100 |
| 06 | Tasas por comuna y región | Ajuste directo por edad, mapas (`sf`, `chilemapas`) |
| 07-10 | Ritmo diario, semanal y estacional; estada por severidad | Calendario de calor, *ridgelines* (`ggridges`) |

La limpieza encontró varios problemas de formato entre años: sexo codificado como `1`/`2` en 2012 y 2021, comunas sin el cero inicial, tildes dañadas, dos formatos de fecha y registros anonimizados. Todo está documentado en [docs/metodologia.md](docs/metodologia.md).

## Estructura del proyecto

```
hospitalizaciones-chile-visual/
├── README.md                          ← este archivo
├── LICENSE                            ← licencia del código (MIT)
├── hospitalizaciones-chile-visual.Rproj
├── config.R                           ← rutas, años y colores (un solo lugar)
├── config_local_ejemplo.R             ← plantilla si tus datos están en otra carpeta
├── instalar_paquetes.R                ← instala los paquetes necesarios
├── ejecutar_todo.R                    ← corre todo en orden y genera el informe
├── R/
│   ├── funciones.R                    ← limpieza, capítulos CIE-10, tema de gráficos
│   ├── 1_preparar_datos/              ← 01 DEIS · 02 GRD
│   ├── 2_pais_25_anios/               ← 03 panorama · 04 pirámide · 05 causas · 06 mapas
│   └── 3_ritmo_hospital/              ← 07 calendario · 08 semana · 09 respiratorio · 10 estada
├── insumos/                           ← capítulos CIE-10 y regiones
├── informe/                           ← informe.qmd → informe.html e informe.md
├── resultados/
│   ├── graficos/                      ← todos los gráficos (PNG y GIF)
│   └── tablas/                        ← todas las tablas de resultados (CSV)
├── docs/                              ← metodología y fuentes de datos
└── datos/                             ← tablas intermedias (NO se suben a GitHub)
```

## Cómo reproducirlo

1. **Descarga el proyecto** (botón verde *Code* → *Download ZIP*, o `git clone`).
2. **Abre** `hospitalizaciones-chile-visual.Rproj` en Positron o RStudio.
3. **Instala los paquetes**: corre `instalar_paquetes.R` (una vez).
4. **Datos**: genera los parquet con [ges-demanda-chile](https://github.com/CarlosAedo-1/ges-demanda-chile) (pasos 02 y 03). Si los dos proyectos están en la misma carpeta madre, copia `config_local_ejemplo.R` como `config_local.R` y listo.
5. **Corre** `ejecutar_todo.R`, o los scripts en orden (01 → 10).
6. **Revisa** `informe/informe.html` y la carpeta `resultados/`.

Requisitos: R 4.3 o superior y Quarto (viene con Positron). Los pasos 01 y 02 tardan varios minutos; se recomiendan 16 GB de RAM.

## Limitaciones

- Análisis **descriptivo**: muestra cambios y patrones, no prueba sus causas.
- Cuenta **egresos**, no personas.
- Entre 2 % y 13 % de los egresos DEIS, según el año, vienen anonimizados (sin edad ni sexo).
- Las bases GRD cubren solo hospitales públicos que codifican en GRD (65 → 76 hospitales).
- Las tasas territoriales son de 2017 (año del Censo).

## Autor

Carlos Aedo · [LinkedIn](https://www.linkedin.com/in/carlos-aedo-escarate-3a9930186) · [GitHub](https://github.com/CarlosAedo-1)

Código bajo licencia MIT. Los datos pertenecen a DEIS-MINSAL, FONASA e INE y se usan según sus condiciones de datos abiertos.
