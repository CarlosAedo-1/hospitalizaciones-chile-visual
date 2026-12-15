# =============================================================
# config.R - Rutas y parámetros del proyecto
# -------------------------------------------------------------
# Todos los scripts empiezan con source(here::here("config.R")).
# here::here() encuentra la carpeta del proyecto (donde está el
# archivo .Rproj), así que el código funciona en cualquier computador.
#
# Este proyecto NO prepara los datos desde cero: usa los parquet
# que deja el proyecto "ges-demanda-chile" (pasos 02 y 03).
# ¿Los tienes en otra carpeta? NO edites este archivo:
# copia "config_local_ejemplo.R" como "config_local.R" y cambia ahí
# las rutas. config_local.R no se sube a GitHub (.gitignore).
# =============================================================

library(here)

rutas <- list(
  # Datos de entrada (pesados: no se suben a GitHub)
  deis_parquet = here("datos", "procesados", "deis"),  # egresos_AAAA.parquet (2001-2025)
  grd_parquet  = here("datos", "procesados", "grd"),   # grd_AAAA.parquet (2019-2025)

  # Tablas agregadas que crean los pasos 01 y 02 (livianas, pero no se suben)
  intermedios  = here("datos", "intermedios"),

  # Insumos livianos (sí se suben)
  insumos      = here("insumos"),

  # Productos finales (sí se suben: gráficos y tablas)
  graficos     = here("resultados", "graficos"),
  tablas       = here("resultados", "tablas")
)

# Si existe config_local.R, sus rutas reemplazan a las de arriba
if (file.exists(here("config_local.R"))) source(here("config_local.R"))

# Crea las carpetas de salida si no existen
for (r in rutas[c("intermedios", "graficos", "tablas")]) {
  dir.create(r, recursive = TRUE, showWarnings = FALSE)
}

# ---- Parámetros ------------------------------------------------
ANIOS_DEIS     <- 2001:2025
ANIOS_GRD      <- 2019:2025
ANIOS_PANDEMIA <- c(2020, 2021)
ANIOS_INICIO   <- 2001:2003   # promedio "al inicio" (gráfico de pendiente)
ANIOS_FINAL    <- 2023:2025   # promedio "al final"
ANIO_BASE      <- 2019        # año base del índice (último año antes de la pandemia)
ANIO_MAPA      <- 2017        # año de los mapas: coincide con el Censo 2017
FECHA_INICIO_GRD <- as.Date("2019-01-01")
FECHA_FIN_GRD    <- as.Date("2025-12-31")

# ---- Colores comunes -------------------------------------------
COLOR_PRINCIPAL <- "#1f5f8b"
COLOR_SUBE      <- "#d94a38"
COLOR_BAJA      <- "#257de0"
COLOR_NEUTRO    <- "#8a8a8a"
COLOR_PANDEMIA  <- "#f3d9b1"
COLORES_SEXO    <- c("Mujer" = "#c0507a", "Hombre" = "#2f7fb5")
COLORES_INGRESO <- c("Urgencia" = "#d94a38", "Programada" = "#1f5f8b", "Obstétrica" = "#7b4fa0")
