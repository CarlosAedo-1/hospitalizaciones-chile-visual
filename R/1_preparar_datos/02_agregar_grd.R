# =============================================================
# 02 - Bases GRD: fechas, estada y agregados para los gráficos
# -------------------------------------------------------------
# Qué hace (un año a la vez):
#   1. Lee fechas, tipo de ingreso, severidad, actividad y diagnóstico.
#   2. Lee la fecha de ingreso en sus dos formatos (2023 y 2025 usan
#      dd-mm-aaaa) y calcula los días de estada (alta - ingreso).
#   3. Revisa la calidad del año (tabla 02).
#   4. Agrega:
#        - grd_diario.csv:  ingresos por día, tipo de ingreso, actividad y grupo de diagnóstico
#        - grd_estada.csv:  hospitalizados por año, severidad y días de estada
#        - 02_resumen_grd.csv: egresos, hospitales y % de cirugía mayor ambulatoria por año
# OJO: cada base anual trae los EGRESOS (altas) del año. Un paciente que
# ingresó en diciembre de 2025 y salió en 2026 todavía no aparece: los
# últimos días de 2025 tienen menos ingresos de los reales.
# Resultado: datos/intermedios/grd_diario.csv y grd_estada.csv
#            resultados/tablas/02_calidad_grd.csv y 02_resumen_grd.csv
# =============================================================

source(here::here("config.R"))
source(here::here("R", "funciones.R"))
library(arrow)

columnas <- c("fecha_ingreso", "fecha_alta", "tipo_ingreso", "ir_29301_severidad",
              "actividad", "diagnostico1", "cod_hospital")

procesar_grd <- function(anio) {
  message("GRD ", anio, " ...")
  ruta <- file.path(rutas$grd_parquet, paste0("grd_", anio, ".parquet"))
  d <- read_parquet(ruta, col_select = columnas)

  d <- d %>%
    mutate(ingreso   = leer_fecha(fecha_ingreso),
           alta      = as.Date(fecha_alta),
           estada    = as.integer(alta - ingreso),
           tipo      = case_when(tipo_ingreso == "URGENCIA"   ~ "Urgencia",
                                 tipo_ingreso == "PROGRAMADA" ~ "Programada",
                                 tipo_ingreso == "OBSTETRICA" ~ "Obstétrica",
                                 TRUE ~ "Otro / sin dato"),
           severidad = if_else(ir_29301_severidad %in% c("0", "1", "2", "3"),
                               paste("Severidad", ir_29301_severidad), NA_character_),
           grupo_dx  = case_when(str_detect(diagnostico1, "^U07") ~ "COVID-19",
                                 str_detect(diagnostico1, "^J")   ~ "Respiratorio",
                                 TRUE ~ "Otros diagnósticos"))

  calidad <- d %>%
    summarise(anio = anio,
              egresos            = n(),
              sin_fecha_ingreso  = sum(is.na(ingreso)),
              estada_negativa    = sum(estada < 0, na.rm = TRUE),
              estada_mayor_365   = sum(estada > 365, na.rm = TRUE),
              sin_severidad      = sum(is.na(severidad)),
              tipo_sin_dato      = sum(tipo == "Otro / sin dato"))

  resumen <- d %>%
    summarise(anio = anio,
              egresos        = n(),
              hospitales     = n_distinct(cod_hospital),
              cma            = sum(actividad == "CMA"),
              hospitalizados = sum(actividad == "Hospitalizado"),
              estada_mediana = median(estada[actividad == "Hospitalizado" & estada >= 0], na.rm = TRUE),
              estada_promedio = mean(estada[actividad == "Hospitalizado" & estada >= 0 & estada <= 365], na.rm = TRUE))

  diario <- d %>%
    filter(!is.na(ingreso), ingreso >= FECHA_INICIO_GRD, ingreso <= FECHA_FIN_GRD) %>%
    count(fecha = ingreso, tipo, actividad, grupo_dx, name = "ingresos")

  # Estada de los hospitalizados (la cirugía mayor ambulatoria dura 0 días)
  # Se cuentan hasta 60 días; las estadas más largas quedan en "60".
  estada <- d %>%
    filter(actividad == "Hospitalizado", !is.na(severidad), estada >= 0, estada <= 365) %>%
    mutate(dias = pmin(estada, 60L)) %>%
    count(anio = anio, severidad, dias, name = "egresos")

  list(calidad = calidad, resumen = resumen, diario = diario, estada = estada)
}

resultados <- map(ANIOS_GRD, function(a) {
  r <- procesar_grd(a)
  gc(verbose = FALSE)
  r
})

# Un mismo día de ingreso puede aparecer en dos bases (ingresó en diciembre
# y salió en enero): se suman.
diario <- map_dfr(resultados, "diario") %>%
  group_by(fecha, tipo, actividad, grupo_dx) %>%
  summarise(ingresos = sum(ingresos), .groups = "drop")

guardar_csv(diario, file.path(rutas$intermedios, "grd_diario.csv"))
guardar_csv(map_dfr(resultados, "estada"), file.path(rutas$intermedios, "grd_estada.csv"))

resumen <- map_dfr(resultados, "resumen") %>% mutate(pct_cma = round(100 * cma / egresos, 1))
print(resumen)
guardar_csv(resumen, file.path(rutas$tablas, "02_resumen_grd.csv"))

calidad <- map_dfr(resultados, "calidad") %>%
  mutate(across(sin_fecha_ingreso:tipo_sin_dato, ~ round(100 * .x / egresos, 2), .names = "pct_{.col}"))
print(as_tibble(calidad), width = Inf)
guardar_csv(calidad, file.path(rutas$tablas, "02_calidad_grd.csv"))
