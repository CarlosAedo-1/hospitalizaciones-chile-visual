# =============================================================
# 07 - Calendario de ingresos hospitalarios 2019-2025 (GRD)
# -------------------------------------------------------------
# Pregunta: ¿cómo late el hospital público día a día?
# Gráfico tipo "calendario de calor": cada cuadro es un día, las filas
# son los días de la semana y las columnas las semanas del año.
# El color es el número de ingresos del día.
# OJO: los hospitales que informan GRD pasaron de 65 (2019) a 76 (2025),
# así que parte del aumento entre años es mayor cobertura, no más demanda.
# Resultado: resultados/graficos/07_calendario_ingresos.png
#            resultados/graficos/07_serie_diaria.png
#            resultados/tablas/07_dias_extremos.csv
#            resultados/tablas/07_cambio_pandemia_por_tipo.csv
# =============================================================

source(here::here("config.R"))
source(here::here("R", "funciones.R"))

diario <- leer_intermedio("grd_diario.csv", col_types = cols(fecha = col_date())) %>%
  group_by(fecha) %>%
  summarise(ingresos = sum(ingresos), .groups = "drop") %>%
  # completa días sin registros (si hubiera) con 0
  complete(fecha = seq(FECHA_INICIO_GRD, FECHA_FIN_GRD, by = "day"), fill = list(ingresos = 0)) %>%
  mutate(anio   = as.integer(format(fecha, "%Y")),
         mes    = as.integer(format(fecha, "%m")),
         dia    = dia_semana(fecha),
         semana = as.integer(format(fecha, "%W"))) %>%   # semana del año, empieza el lunes
  group_by(anio) %>%
  mutate(indice = 100 * ingresos / median(ingresos)) %>%   # 100 = día típico del año (para la tabla)
  ungroup()

# Los últimos días de 2025 están incompletos (pacientes aún hospitalizados
# al cierre de la base): se marcan para no confundirlos con una caída real.
ULTIMOS_INCOMPLETOS <- 14
diario <- diario %>% mutate(incompleto = fecha > FECHA_FIN_GRD - ULTIMOS_INCOMPLETOS)

# ---- Calendario ------------------------------------------------
# Etiquetas de los meses: la semana en que empieza cada mes
etiquetas_mes <- diario %>%
  filter(anio == 2024, format(fecha, "%d") == "01") %>%
  transmute(semana, mes = MESES[mes])

g <- ggplot(diario, aes(semana, dia, fill = ingresos)) +
  geom_tile(color = "white", linewidth = 0.25) +
  geom_tile(data = filter(diario, incompleto), fill = "grey85", color = "white", linewidth = 0.25) +
  facet_wrap(~anio, ncol = 1, strip.position = "left") +
  scale_fill_viridis_c(option = "magma", direction = -1, name = "Ingresos del día",
                       labels = function(x) miles(x)) +
  scale_x_continuous(breaks = etiquetas_mes$semana, labels = etiquetas_mes$mes, expand = c(0, 0)) +
  scale_y_discrete(limits = rev(DIAS_SEMANA), labels = rev(substr(DIAS_SEMANA, 1, 2))) +
  labs(title = "El latido del hospital público: ingresos día a día, 2019-2025",
       subtitle = paste0("Cada cuadro es un día. Los fines de semana y feriados se ven claros; ",
                         "el hueco de la pandemia (desde marzo de 2020), también.\n",
                         "Gris: últimos ", ULTIMOS_INCOMPLETOS, " días de 2025 (base aún incompleta). ",
                         "Los hospitales informantes pasan de 65 a 76 en el período."),
       x = NULL, y = NULL, caption = FUENTE_GRD) +
  tema_visual(11) +
  theme(panel.grid = element_blank(), strip.placement = "outside",
        strip.text.y.left = element_text(angle = 0, face = "bold"),
        legend.key.width = unit(2, "cm"))
guardar_grafico(g, "07_calendario_ingresos.png", ancho = 13, alto = 11)

# ---- Serie diaria con promedio móvil de 7 días ------------------
serie <- diario %>%
  filter(!incompleto) %>%
  arrange(fecha) %>%
  mutate(promedio_7d = as.numeric(stats::filter(ingresos, rep(1 / 7, 7), sides = 2)))

g2 <- ggplot(serie, aes(fecha)) +
  annotate("rect", xmin = as.Date("2020-03-01"), xmax = as.Date("2021-12-31"),
           ymin = -Inf, ymax = Inf, fill = COLOR_PANDEMIA, alpha = 0.6) +
  annotate("text", x = as.Date("2020-12-31"), y = max(serie$ingresos) * 1.02,
           label = "Pandemia COVID-19", color = "grey35", size = 3.5) +
  geom_line(aes(y = ingresos), color = "grey75", linewidth = 0.2) +
  geom_line(aes(y = promedio_7d), color = COLOR_PRINCIPAL, linewidth = 0.8) +
  scale_y_continuous(labels = function(x) miles(x), limits = c(0, NA)) +
  scale_x_date(date_breaks = "1 year", date_labels = "%Y") +
  labs(title = "Ingresos diarios a hospitales públicos que codifican GRD",
       subtitle = "Gris: cada día. Azul: promedio móvil de 7 días.",
       x = NULL, y = "Ingresos por día", caption = FUENTE_GRD) +
  tema_visual()
guardar_grafico(g2, "07_serie_diaria.png", ancho = 11, alto = 5)

# ---- Tabla: días con más y menos ingresos (sin los días incompletos)
extremos <- diario %>%
  filter(!incompleto) %>%
  arrange(desc(ingresos)) %>%
  slice(c(1:10, (n() - 9):n())) %>%
  transmute(fecha, dia, ingresos, indice = round(indice))
guardar_csv(extremos, file.path(rutas$tablas, "07_dias_extremos.csv"))

# ---- Tabla: caída de 2020 según tipo de ingreso ----------------------
por_tipo <- leer_intermedio("grd_diario.csv", col_types = cols(fecha = col_date())) %>%
  mutate(anio = as.integer(format(fecha, "%Y"))) %>%
  filter(anio %in% c(ANIO_BASE, ANIOS_PANDEMIA), tipo != "Otro / sin dato") %>%
  group_by(tipo, anio) %>%
  summarise(ingresos = sum(ingresos), .groups = "drop") %>%
  pivot_wider(names_from = anio, values_from = ingresos, names_prefix = "ingresos_") %>%
  mutate(cambio_2020_pct = round(100 * (ingresos_2020 / ingresos_2019 - 1), 1),
         cambio_2021_pct = round(100 * (ingresos_2021 / ingresos_2019 - 1), 1))
print(por_tipo)
guardar_csv(por_tipo, file.path(rutas$tablas, "07_cambio_pandemia_por_tipo.csv"))
