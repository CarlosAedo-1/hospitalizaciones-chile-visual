# =============================================================
# ejecutar_todo.R - Corre el proyecto completo, en orden
# -------------------------------------------------------------
# Antes: corre instalar_paquetes.R (una vez) y revisa que config_local.R
# apunte a los parquet del proyecto ges-demanda-chile.
# Los pasos 01 y 02 leen ~48 millones de registros (tardan varios
# minutos). Después puedes correr cada gráfico por separado: cada
# script lee las tablas que dejaron los pasos 01 y 02.
# Al final renderiza el informe (HTML para ver y MD para GitHub).
# =============================================================

pasos <- c(
  # 1. Preparar datos
  "R/1_preparar_datos/01_agregar_deis.R",
  "R/1_preparar_datos/02_agregar_grd.R",
  # 2. Chile en 25 años (DEIS)
  "R/2_pais_25_anios/03_panorama_anual.R",
  "R/2_pais_25_anios/04_piramide.R",
  "R/2_pais_25_anios/05_causas.R",
  "R/2_pais_25_anios/06_mapas.R",
  # 3. El ritmo del hospital (GRD)
  "R/3_ritmo_hospital/07_calendario.R",
  "R/3_ritmo_hospital/08_semana.R",
  "R/3_ritmo_hospital/09_estacionalidad_respiratoria.R",
  "R/3_ritmo_hospital/10_estada_y_complejidad.R"
)

for (paso in pasos) {
  message("\n==================== ", paso)
  inicio <- Sys.time()
  source(here::here(paso), local = new.env())   # cada paso en un ambiente limpio
  message("   listo en ", round(difftime(Sys.time(), inicio, units = "mins"), 1), " minutos")
}

# Informe final (necesita Quarto, que viene con Positron)
quarto::quarto_render(here::here("informe", "informe.qmd"))
message("\nInforme listo: informe/informe.html (y informe/informe.md para GitHub)")

renv::init()
