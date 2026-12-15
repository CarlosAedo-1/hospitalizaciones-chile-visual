# =============================================================
# config_local_ejemplo.R
# -------------------------------------------------------------
# Úsalo si los parquet NO están en datos/procesados/ de este proyecto.
#   1. Copia este archivo y llámalo "config_local.R".
#   2. Cambia las rutas por las de tu computador.
# config_local.R no se sube a GitHub, así tus rutas personales
# quedan solo en tu equipo.
# En Windows usa "/" (no "\") en las rutas.
# =============================================================

# Opción A: los parquet están en el proyecto ges-demanda-chile,
# en la misma carpeta "madre" que este proyecto (here("..") sube un nivel)
rutas$deis_parquet <- here::here("..", "ges-demanda-chile", "datos", "procesados", "deis")
rutas$grd_parquet  <- here::here("..", "ges-demanda-chile", "datos", "procesados", "grd")

# Opción B: rutas completas
# rutas$deis_parquet <- "C:/Users/tu_usuario/Documents/datos/deis_parquet"
# rutas$grd_parquet  <- "C:/Users/tu_usuario/Documents/datos/grd_parquet"
