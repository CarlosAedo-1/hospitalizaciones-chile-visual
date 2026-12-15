# =============================================================
# 01 - Egresos DEIS: limpiar, revisar calidad y agregar
# -------------------------------------------------------------
# Qué hace (un año a la vez, para no llenar la memoria):
#   1. Lee las columnas útiles del parquet del año.
#   2. Limpia sexo, edad, comuna, sector y previsión (cada año viene
#      un poco distinto: ver funciones.R).
#   3. Asigna el capítulo CIE-10 del diagnóstico principal.
#   4. Cuenta los problemas de calidad del año.
#   5. Agrega los ~40 millones de egresos en tablas livianas:
#        - deis_anual.csv:  año x sexo x edad x capítulo x sector x previsión x fallecido
#        - deis_comuna.csv: año x comuna x edad (para los mapas)
# Cada año se guarda apenas termina (carpeta deis_por_anio/). Si el
# script se corta, al correrlo de nuevo sigue desde el año que faltaba.
# Para rehacer todo, cambia REHACER a TRUE.
# Tarda varios minutos.
# Resultado: datos/intermedios/deis_anual.csv y deis_comuna.csv
#            resultados/tablas/01_calidad_deis.csv
# =============================================================

source(here::here("config.R"))
source(here::here("R", "funciones.R"))
library(arrow)

REHACER <- FALSE

capitulos <- leer_insumo("capitulos_cie10.csv")
columnas  <- c("sexo", "grupo_edad", "comuna_residencia", "pertenencia_establecimiento_salud",
               "glosa_prevision", "diag1", "dias_estada", "condicion_egreso")
carpeta_anios <- file.path(rutas$intermedios, "deis_por_anio")
dir.create(carpeta_anios, showWarnings = FALSE)

procesar_anio <- function(anio) {
  ruta <- file.path(rutas$deis_parquet, paste0("egresos_", anio, ".parquet"))

  # transmute() deja solo las columnas limpias: así se usa menos memoria
  d <- read_parquet(ruta, col_select = columnas) %>%
    transmute(anio      = anio,
              sexo      = limpiar_sexo(sexo),
              edad      = limpiar_edad(grupo_edad),
              comuna    = limpiar_comuna(comuna_residencia),
              comuna_sin_cero = nchar(str_remove_all(comuna_residencia, "\\D")) == 4,
              sector    = limpiar_sector(pertenencia_establecimiento_salud),
              prevision = limpiar_prevision(glosa_prevision),
              capitulo  = asignar_capitulo(diag1, capitulos),
              fallecido = case_when(condicion_egreso == "2" ~ TRUE,      # 2 = fallecido
                                    condicion_egreso == "1" ~ FALSE,     # 1 = vivo
                                    TRUE ~ NA),                          # "*" = registro anonimizado
              estada_sin_dato  = is.na(dias_estada),
              estada_mayor_365 = !is.na(dias_estada) & dias_estada > 365,
              dias      = if_else(dias_estada >= 0 & dias_estada <= 365, dias_estada, NA_integer_))

  # ---- Calidad: cuántos registros traen cada problema
  calidad <- d %>%
    group_by(anio) %>%                  # una sola fila por año
    summarise(egresos          = n(),
              sin_sexo         = sum(is.na(sexo)),
              sin_edad         = sum(is.na(edad)),
              sin_comuna       = sum(is.na(comuna)),
              comuna_sin_cero  = sum(comuna_sin_cero, na.rm = TRUE),
              sin_sector       = sum(is.na(sector)),
              sin_capitulo     = sum(is.na(capitulo)),
              estada_sin_dato  = sum(estada_sin_dato),
              estada_mayor_365 = sum(estada_mayor_365), .groups = "drop")

  # ---- Tablas agregadas
  # dias = suma de días de estada (solo estadas de 0 a 365 días), para calcular promedios
  anual <- d %>%
    group_by(anio, sexo, edad, capitulo, sector, prevision, fallecido) %>%
    summarise(egresos = n(), egresos_con_dias = sum(!is.na(dias)),
              dias = sum(dias, na.rm = TRUE), .groups = "drop")

  comuna <- d %>% filter(!is.na(comuna)) %>% count(anio, comuna, edad, name = "egresos")

  list(calidad = calidad, anual = anual, comuna = comuna)
}

# ---- Procesa cada año que falte y lo guarda de inmediato -----------
for (a in ANIOS_DEIS) {
  archivo <- file.path(carpeta_anios, paste0("anual_", a, ".csv"))
  if (file.exists(archivo) && !REHACER) {
    message("DEIS ", a, ": ya estaba listo")
    next
  }
  message("DEIS ", a, " ...")
  r <- procesar_anio(a)
  write_delim(r$calidad, file.path(carpeta_anios, paste0("calidad_", a, ".csv")), delim = ";", na = "")
  write_delim(r$comuna,  file.path(carpeta_anios, paste0("comuna_", a, ".csv")),  delim = ";", na = "")
  write_delim(r$anual,   archivo, delim = ";", na = "")     # se guarda al final: marca el año como listo
  rm(r)
  gc(verbose = FALSE)        # libera memoria entre años
}

# ---- Junta todos los años -------------------------------------------
juntar <- function(prefijo, ...) {
  map_dfr(ANIOS_DEIS, function(a) leer_csv(file.path(carpeta_anios, paste0(prefijo, "_", a, ".csv")), ...))
}
anual   <- juntar("anual", col_types = cols(edad = "c", sexo = "c", sector = "c", capitulo = "c"))
comuna  <- juntar("comuna", col_types = cols(comuna = "c", edad = "c"))
calidad <- juntar("calidad")

guardar_csv(anual,  file.path(rutas$intermedios, "deis_anual.csv"))
guardar_csv(comuna, file.path(rutas$intermedios, "deis_comuna.csv"))

# Tabla de calidad en porcentaje (más fácil de leer)
calidad_pct <- calidad %>%
  mutate(across(sin_sexo:estada_mayor_365, ~ round(100 * .x / egresos, 2), .names = "pct_{.col}"))
print(calidad_pct %>% select(anio, egresos, starts_with("pct_")), n = 30, width = Inf)
guardar_csv(calidad_pct, file.path(rutas$tablas, "01_calidad_deis.csv"))

message("Total de egresos: ", miles(sum(calidad$egresos)))
