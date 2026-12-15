# =============================================================
# 09 - Estacionalidad respiratoria (GRD)
# -------------------------------------------------------------
# Pregunta: ¿cuándo llega el "invierno hospitalario" y cómo lo cambió
# la pandemia?
# Indicador: % de los ingresos de cada mes cuyo diagnóstico principal
# es respiratorio (CIE-10 capítulo J). Se usa un porcentaje (y no el
# número) para que el aumento de hospitales informantes no lo distorsione.
# COVID-19 (U07) se muestra aparte.
# Resultado: resultados/graficos/09_estacionalidad_respiratoria.png
#            resultados/tablas/09_respiratorio_mensual.csv
# =============================================================

source(here::here("config.R"))
source(here::here("R", "funciones.R"))
library(patchwork)

mensual <- leer_intermedio("grd_diario.csv", col_types = cols(fecha = col_date())) %>%
  filter(fecha <= FECHA_FIN_GRD - 14, actividad == "Hospitalizado") %>%
  mutate(anio = as.integer(format(fecha, "%Y")), mes = as.integer(format(fecha, "%m"))) %>%
  group_by(anio, mes) %>%
  # OJO con el orden: "ingresos" se suma al final, porque summarise() reemplaza
  # la columna y las líneas siguientes ya no verían los valores por fila.
  summarise(respiratorio = sum(ingresos[grupo_dx == "Respiratorio"]),
            covid        = sum(ingresos[grupo_dx == "COVID-19"]),
            ingresos     = sum(ingresos),
            .groups = "drop") %>%
  mutate(pct_respiratorio = 100 * respiratorio / ingresos,
         pct_covid        = 100 * covid / ingresos)
guardar_csv(mensual %>% mutate(across(starts_with("pct"), ~ round(.x, 1))),
            file.path(rutas$tablas, "09_respiratorio_mensual.csv"))

# Panel 1: mapa de calor año x mes
g1 <- ggplot(mensual, aes(factor(mes), factor(anio), fill = pct_respiratorio)) +
  geom_tile(color = "white", linewidth = 0.6) +
  geom_text(aes(label = miles(pct_respiratorio, 0)), size = 3.2,
            color = if_else(mensual$pct_respiratorio > 14, "white", "grey20")) +
  scale_fill_viridis_c(option = "mako", direction = -1, name = "% respiratorio") +
  scale_x_discrete(labels = MESES) +
  scale_y_discrete(limits = rev) +
  labs(x = NULL, y = NULL, subtitle = "% de hospitalizaciones con diagnóstico respiratorio, por mes") +
  tema_visual() +
  theme(panel.grid = element_blank(), legend.position = "right")

# Panel 2: curva respiratoria de cada año
colores_anio <- c("2019" = "grey15", "2020" = COLOR_SUBE, "2021" = "#f29e4c",
                  "2022" = "#9ecae1", "2023" = "#4292c6", "2024" = "#2171b5", "2025" = "#08306b")
g2 <- ggplot(mensual, aes(mes, pct_respiratorio, color = factor(anio), group = anio)) +
  geom_line(linewidth = 1) +
  ggrepel::geom_text_repel(data = filter(mensual, mes == 12), aes(label = anio), hjust = 0,
                           nudge_x = 0.3, direction = "y", size = 3.2, segment.color = NA,
                           show.legend = FALSE, seed = 1) +
  scale_color_manual(values = colores_anio, guide = "none") +
  scale_x_continuous(breaks = 1:12, labels = MESES, expand = expansion(add = c(0.3, 1))) +
  labs(x = NULL, y = "% de las hospitalizaciones",
       subtitle = "Curva de cada año: en 2020 y 2021 el invierno respiratorio no llegó") +
  tema_visual()

# Panel 3: la ola COVID-19 (2020-2022)
covid <- mensual %>% filter(anio %in% 2020:2022) %>% mutate(fecha = as.Date(paste(anio, mes, 1, sep = "-")))
g3 <- ggplot(covid, aes(fecha, pct_covid)) +
  geom_area(fill = COLOR_SUBE, alpha = 0.25) +
  geom_line(color = COLOR_SUBE, linewidth = 1) +
  scale_x_date(date_breaks = "6 months", date_labels = "%b %Y") +
  labs(x = NULL, y = "% de las hospitalizaciones",
       subtitle = "COVID-19 (U07) ocupó ese lugar") +
  tema_visual()

g <- (g1 / (g2 | g3)) + plot_layout(heights = c(1, 1)) +
  plot_annotation(title = "El invierno hospitalario: cuándo pesan las enfermedades respiratorias",
                  caption = FUENTE_GRD, theme = tema_visual())
guardar_grafico(g, "09_estacionalidad_respiratoria.png", ancho = 13, alto = 11)
