# =============================================================
# 03 - Panorama anual 2001-2025 (DEIS)
# -------------------------------------------------------------
# Pregunta: ¿cuánto cambió la hospitalización en Chile en 25 años?
# Cuatro indicadores por año, en un solo gráfico:
#   1. Egresos hospitalarios totales.
#   2. Estada promedio (días; solo estadas de 0 a 365 días).
#   3. % de egresos que terminan en fallecimiento (letalidad hospitalaria),
#      sobre los egresos con condición de egreso conocida.
#   4. % de egresos en establecimientos fuera del SNSS (privados y otros).
# Resultado: resultados/graficos/03_panorama_anual.png
#            resultados/tablas/03_resumen_anual.csv
# =============================================================

source(here::here("config.R"))
source(here::here("R", "funciones.R"))
library(patchwork)

anual <- leer_intermedio("deis_anual.csv")

resumen <- anual %>%
  group_by(anio) %>%
  # OJO: el total se llama "total" y se renombra al final. Si se llamara
  # "egresos", summarise() reemplazaría la columna y las líneas siguientes
  # ya no podrían filtrarla.
  summarise(total            = sum(egresos),
            estada_promedio  = sum(dias) / sum(egresos_con_dias),
            pct_fallecidos   = 100 * sum(egresos[fallecido %in% TRUE]) /
                                     sum(egresos[!is.na(fallecido)]),         # solo con condición conocida
            pct_fuera_snss   = 100 * sum(egresos[sector %in% "Fuera del SNSS"]) /
                                     sum(egresos[!is.na(sector)]),
            pct_60_y_mas     = 100 * sum(egresos[edad %in% c("60-69", "70-79", "80-89", "90+")]) /
                                     sum(egresos[!is.na(edad)]),
            pct_sin_edad     = 100 * sum(egresos[is.na(edad)]) / sum(egresos),
            .groups = "drop") %>%
  rename(egresos = total)
print(resumen, n = 30)
guardar_csv(resumen %>% mutate(across(-anio, ~ round(.x, 2))),
            file.path(rutas$tablas, "03_resumen_anual.csv"))

# Una función para no repetir el mismo gráfico cuatro veces
panel <- function(variable, titulo, formato, color = COLOR_PRINCIPAL) {
  d <- resumen %>% mutate(valor = .data[[variable]])
  extremos <- d %>% filter(anio %in% c(min(anio), ANIO_BASE, 2020, max(anio)))
  ggplot(d, aes(anio, valor)) +
    annotate("rect", xmin = 2019.5, xmax = 2021.5, ymin = -Inf, ymax = Inf,
             fill = COLOR_PANDEMIA, alpha = 0.6) +
    geom_line(color = color, linewidth = 1) +
    geom_point(color = color, size = 1.8) +
    geom_point(data = extremos, color = color, size = 3) +
    geom_text(data = extremos, aes(label = formato(valor)), vjust = -1, size = 3.3) +
    scale_y_continuous(labels = formato, expand = expansion(mult = c(0.05, 0.2))) +
    scale_x_continuous(breaks = seq(2001, 2025, 4)) +
    labs(title = titulo, x = NULL, y = NULL) +
    tema_visual(11) +
    theme(plot.title = element_text(size = 12))
}

g <- (panel("egresos", "Egresos hospitalarios por año", function(x) miles(x / 1e6, 2) |> paste("M")) |
      panel("estada_promedio", "Estada promedio (días)", function(x) miles(x, 1))) /
     (panel("pct_fallecidos", "% de egresos por fallecimiento", function(x) paste0(miles(x, 1), " %"), COLOR_SUBE) |
      panel("pct_fuera_snss", "% de egresos fuera del SNSS", function(x) paste0(miles(x, 1), " %"), "#7b4fa0")) +
  plot_annotation(
    title = "25 años de hospitalizaciones en Chile",
    subtitle = paste("Franja: pandemia COVID-19 (2020-2021). SNSS: Sistema Nacional de Servicios de Salud (red pública).\n",
                     "2002 tiene 13 % de registros anonimizados y un registro de fallecidos incompleto: sus valores no son comparables."),
    caption = FUENTE_DEIS, theme = tema_visual())
guardar_grafico(g, "03_panorama_anual.png", ancho = 12, alto = 8)
