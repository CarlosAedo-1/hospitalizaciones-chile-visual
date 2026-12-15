# =============================================================
# funciones.R - Funciones que usan varios scripts
# -------------------------------------------------------------
# Se cargan con source(here::here("R", "funciones.R")).
# Cada función tiene una explicación corta de qué hace.
# =============================================================

suppressPackageStartupMessages({
  library(dplyr)
  library(readr)
  library(stringr)
  library(purrr)
  library(tidyr)
  library(ggplot2)
})

# ---- Lectura y escritura de CSV con ";" ----------------------
# Todo el proyecto usa ";" como separador (se abre bien en Excel en español).
leer_csv <- function(ruta, ...) {
  read_delim(ruta, delim = ";", show_col_types = FALSE,
             locale = locale(encoding = "UTF-8"), ...)
}
guardar_csv <- function(datos, ruta) {
  write_delim(datos, ruta, delim = ";", na = "")
  message("  guardado: ", basename(ruta))
  invisible(datos)
}
# Atajos para las carpetas del proyecto
leer_intermedio <- function(nombre, ...) leer_csv(file.path(rutas$intermedios, nombre), ...)
leer_tabla      <- function(nombre, ...) leer_csv(file.path(rutas$tablas, nombre), ...)
leer_insumo     <- function(nombre) leer_csv(file.path(rutas$insumos, nombre), col_types = cols(.default = "c"))

# ---- Limpieza de variables DEIS --------------------------------
# Sexo: según el año viene como "HOMBRE"/"MUJER" o como "1"/"2" (2012 y 2021).
limpiar_sexo <- function(x) {
  x <- toupper(str_trim(x))
  case_when(x %in% c("HOMBRE", "1") ~ "Hombre",
            x %in% c("MUJER", "2")  ~ "Mujer",
            TRUE ~ NA_character_)
}

# Edad: el DEIS trae tramos ("menor de un año", "1 a 9", "10 a 19", ... "90 y más").
# Se llevan a décadas: "0-9", "10-19", ..., "80-89", "90+".
# Se mira solo el primer número, así no importa si la "ñ" o la "á" vienen mal escritas.
limpiar_edad <- function(x) {
  x <- str_squish(tolower(x))
  primer <- suppressWarnings(as.integer(str_extract(x, "^\\d+")))
  case_when(str_detect(x, "^menor") ~ "0-9",
            primer >= 90            ~ "90+",
            !is.na(primer)          ~ paste0(10 * (primer %/% 10), "-", 10 * (primer %/% 10) + 9),
            TRUE ~ NA_character_)
}
ORDEN_EDAD <- c("0-9", "10-19", "20-29", "30-39", "40-49", "50-59", "60-69", "70-79", "80-89", "90+")

# Comuna de residencia: código de 5 dígitos ("13101").
# En 2012 algunos vienen sin el cero inicial ("9101" -> "09101").
# Los códigos que no son comunas (88888, 99999, "*") quedan como NA.
limpiar_comuna <- function(x) {
  x <- str_remove_all(x, "\\D")
  x <- if_else(nchar(x) == 4, paste0("0", x), x)
  region <- suppressWarnings(as.integer(substr(x, 1, 2)))
  if_else(nchar(x) == 5 & !is.na(region) & region >= 1 & region <= 16, x, NA_character_)
}

# Sector del establecimiento: SNSS (público) o fuera del SNSS (privados, FF.AA., mutuales, etc.)
limpiar_sector <- function(x) {
  case_when(str_detect(x, "^Pertenec") ~ "Público (SNSS)",
            str_detect(x, "^No Pertenec") ~ "Fuera del SNSS",
            TRUE ~ NA_character_)
}

# Previsión: FONASA, ISAPRE, otra (FF.AA., ninguna, etc.) o sin dato
limpiar_prevision <- function(x) {
  x <- toupper(str_trim(x))
  case_when(str_detect(x, "FONASA") ~ "FONASA",
            str_detect(x, "ISAPRE") ~ "ISAPRE",
            is.na(x) | x %in% c("*", "", "DESCONOCIDO") ~ "Sin dato",
            TRUE ~ "Otra")
}

# ---- Capítulos de la CIE-10 -------------------------------------
# Asigna el capítulo usando las 3 primeras letras del código ("J189" -> "J18")
# y la tabla insumos/capitulos_cie10.csv (rangos "desde"-"hasta").
# Para ir rápido, se calcula una vez por código distinto y luego se une.
asignar_capitulo <- function(codigos, capitulos) {
  unicos <- unique(codigos)
  tres <- substr(toupper(unicos), 1, 3)
  cap <- rep(NA_character_, length(unicos))
  for (i in seq_len(nrow(capitulos))) {
    dentro <- !is.na(tres) & nchar(tres) == 3 & tres >= capitulos$desde[i] & tres <= capitulos$hasta[i]
    cap[dentro & is.na(cap)] <- capitulos$nombre_corto[i]
  }
  cap[match(codigos, unicos)]
}

# ---- Fechas GRD ------------------------------------------------
# Lee fechas en formato aaaa-mm-dd o dd-mm-aaaa (2023 y 2025 usan el segundo).
leer_fecha <- function(x) {
  x <- substr(str_trim(x), 1, 10)
  fecha <- as.Date(rep(NA_character_, length(x)))
  iso <- grepl("^\\d{4}-\\d{2}-\\d{2}$", x)
  dmy <- grepl("^\\d{2}-\\d{2}-\\d{4}$", x)
  fecha[iso] <- as.Date(x[iso], format = "%Y-%m-%d")
  fecha[dmy] <- as.Date(x[dmy], format = "%d-%m-%Y")
  fecha
}

# Días de la semana en español, sin depender del idioma del computador
DIAS_SEMANA <- c("Lunes", "Martes", "Miércoles", "Jueves", "Viernes", "Sábado", "Domingo")
dia_semana  <- function(fecha) factor(DIAS_SEMANA[as.integer(format(fecha, "%u"))], levels = DIAS_SEMANA)
MESES <- c("Ene", "Feb", "Mar", "Abr", "May", "Jun", "Jul", "Ago", "Sep", "Oct", "Nov", "Dic")

# ---- Estilo de los gráficos ------------------------------------
FUENTE_DEIS <- "Fuente: egresos hospitalarios DEIS-MINSAL. Elaboración: Carlos Aedo."
FUENTE_GRD  <- "Fuente: bases GRD FONASA (hospitales públicos). Elaboración: Carlos Aedo."

tema_visual <- function(base = 12) {
  theme_minimal(base_size = base) +
    theme(plot.title = element_text(face = "bold", size = base + 4),
          plot.subtitle = element_text(color = "grey30", margin = margin(b = 10)),
          plot.caption = element_text(color = "grey45", size = base - 3, hjust = 0),
          plot.title.position = "plot",
          plot.caption.position = "plot",
          panel.grid.minor = element_blank(),
          legend.position = "top",
          strip.text = element_text(face = "bold"))
}

guardar_grafico <- function(grafico, nombre, ancho = 10, alto = 6) {
  ggsave(file.path(rutas$graficos, nombre), grafico,
         width = ancho, height = alto, dpi = 150, bg = "white", limitsize = FALSE)
  message("  gráfico: ", nombre)
}

# Formato de números en español: 12345.6 -> "12.346"
miles <- function(x, dec = 0) formatC(x, format = "f", digits = dec, big.mark = ".", decimal.mark = ",")
pct   <- function(x, dec = 1) paste0(miles(100 * x, dec), " %")
