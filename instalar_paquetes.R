# =============================================================
# instalar_paquetes.R - Ejecutar UNA vez, antes que todo
# -------------------------------------------------------------
# Instala solo los paquetes que te falten.
# =============================================================

paquetes <- c(
  "here",        # rutas relativas al proyecto
  "arrow",       # leer los archivos parquet
  "dplyr", "tidyr", "readr", "stringr", "purrr",   # manejo de datos
  "ggplot2",     # gráficos
  "scales",      # formatos de ejes y escalas de color
  "patchwork",   # juntar varios gráficos en uno
  "ggrepel",     # etiquetas que no se tapan
  "ggridges",    # curvas "ridgeline" (estada por severidad)
  "gganimate",   # pirámide animada
  "gifski",      # guarda la animación como GIF
  "sf",          # mapas (datos espaciales)
  "chilemapas",  # mapas de comunas de Chile y población del Censo 2017
  "knitr",       # tablas en el informe
  "quarto",      # renderizar el informe desde R
  "renv"         # registra las versiones de los paquetes (renv.lock)
)

faltan <- setdiff(paquetes, rownames(installed.packages()))
if (length(faltan) > 0) {
  message("Instalando: ", paste(faltan, collapse = ", "))
  install.packages(faltan)
} else {
  message("Todos los paquetes ya están instalados.")
}

# Recomendado antes de publicar (una vez):
# renv::init()      # crea la carpeta renv/ y el archivo renv.lock
# renv::snapshot()  # actualiza renv.lock si instalas algo nuevo
# Quien descargue el proyecto podrá usar renv::restore() para tener
# exactamente las mismas versiones que tú.
#
# El informe (informe/informe.qmd) necesita además el programa Quarto.
# Positron ya lo trae incluido.
