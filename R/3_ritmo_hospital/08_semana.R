# =============================================================
# 08 - La semana hospitalaria (GRD)
# -------------------------------------------------------------
# Pregunta: ¿qué día de la semana ingresan los pacientes, según el
# tipo de ingreso (urgencia, programada, obstétrica)?
# Se usan los años sin pandemia (2019, 2022-2025) y se calcula el
# promedio de ingresos por día de la semana. Para comparar la forma
# de cada tipo, se muestra también un índice: 100 = promedio del tipo.
# Resultado: resultados/graficos/08_semana_hospitalaria.png
#            resultados/tablas/08_ingresos_por_dia_semana.csv
# =============================================================

source(here::here("config.R"))
source(here::here("R", "funciones.R"))
library(patchwork)

diario <- leer_intermedio("grd_diario.csv", col_types = cols(fecha = col_date())) %>%
  mutate(anio = as.integer(format(fecha, "%Y"))) %>%
  filter(!anio %in% ANIOS_PANDEMIA, tipo != "Otro / sin dato",
         fecha <= FECHA_FIN_GRD - 14)                      # sin los días incompletos de 2025

por_dia <- diario %>%
  group_by(fecha, tipo) %>%
  summarise(ingresos = sum(ingresos), .groups = "drop") %>%
  mutate(dia = dia_semana(fecha)) %>%
  group_by(tipo, dia) %>%
  summarise(promedio = mean(ingresos), .groups = "drop") %>%
  group_by(tipo) %>%
  mutate(indice = 100 * promedio / mean(promedio)) %>%
  ungroup() %>%
  mutate(tipo = factor(tipo, levels = names(COLORES_INGRESO)))

guardar_csv(por_dia %>% mutate(across(c(promedio, indice), ~ round(.x, 1))),
            file.path(rutas$tablas, "08_ingresos_por_dia_semana.csv"))

# Panel 1: barras apiladas con el promedio de ingresos
g1 <- ggplot(por_dia, aes(dia, promedio, fill = tipo)) +
  geom_col(width = 0.75) +
  scale_fill_manual(values = COLORES_INGRESO, name = NULL) +
  scale_y_continuous(labels = function(x) miles(x)) +
  labs(x = NULL, y = "Ingresos promedio por día") +
  tema_visual()

# Panel 2: índice (forma de la semana de cada tipo)
g2 <- ggplot(por_dia, aes(dia, indice, color = tipo, group = tipo)) +
  geom_hline(yintercept = 100, color = "grey60", linetype = "dashed") +
  geom_line(linewidth = 1.1) +
  geom_point(size = 2.5) +
  geom_text(data = filter(por_dia, dia == "Domingo"),
            aes(label = paste0(round(indice), "")), hjust = -0.6, size = 3.5, show.legend = FALSE) +
  scale_color_manual(values = COLORES_INGRESO, name = NULL) +
  labs(x = NULL, y = "Índice (100 = promedio del tipo)") +
  tema_visual() +
  theme(legend.position = "none")

g <- (g1 | g2) +
  plot_annotation(
    title = "La semana hospitalaria: las cirugías programadas desaparecen el fin de semana",
    subtitle = "Promedio de ingresos por día de la semana, hospitales públicos GRD, años 2019 y 2022-2025",
    caption = FUENTE_GRD, theme = tema_visual())
guardar_grafico(g, "08_semana_hospitalaria.png", ancho = 13, alto = 6)
