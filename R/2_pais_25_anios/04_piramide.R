# =============================================================
# 04 - Pirámide de egresos por edad y sexo (DEIS)
# -------------------------------------------------------------
# Pregunta: ¿quiénes se hospitalizan hoy y quiénes se hospitalizaban
# hace 25 años?
# La "pirámide" muestra el % de los egresos del año en cada grupo de
# edad y sexo (sin los registros sin edad o sin sexo).
#   - Gráfico fijo: 2025 (barras) contra 2001 (contorno negro).
#   - Animación: un cuadro por año, de 2001 a 2025 (GIF).
#   - Línea: % de egresos de personas de 60 años o más.
# OJO: es la pirámide de los EGRESOS, no de la población. Las mujeres de
# 20 a 39 años pesan mucho por los partos (capítulo "Embarazo y parto").
# Resultado: resultados/graficos/04_piramide_2001_2025.png
#            resultados/graficos/04_piramide_animada.gif
#            resultados/graficos/04_mayores_60.png
#            resultados/tablas/04_piramide.csv
# =============================================================

source(here::here("config.R"))
source(here::here("R", "funciones.R"))
library(gganimate)

piramide <- leer_intermedio("deis_anual.csv") %>%
  filter(!is.na(edad), !is.na(sexo)) %>%
  group_by(anio, sexo, edad) %>%
  summarise(egresos = sum(egresos), .groups = "drop") %>%
  group_by(anio) %>%
  mutate(pct = 100 * egresos / sum(egresos)) %>%
  ungroup() %>%
  mutate(edad = factor(edad, levels = ORDEN_EDAD),
         # Hombres a la izquierda (negativo), mujeres a la derecha
         x = if_else(sexo == "Hombre", -pct, pct))
guardar_csv(piramide %>% mutate(pct = round(pct, 2)) %>% select(-x),
            file.path(rutas$tablas, "04_piramide.csv"))

limite <- ceiling(max(piramide$pct))
eje_x  <- scale_y_continuous(limits = c(-limite, limite), labels = function(x) paste0(abs(x), " %"))

# ---- Fijo: 2025 vs 2001 -------------------------------------------
inicio <- filter(piramide, anio == min(ANIOS_DEIS))
final  <- filter(piramide, anio == max(ANIOS_DEIS))
g <- ggplot(final, aes(edad, x, fill = sexo)) +
  geom_col(width = 0.85, alpha = 0.9) +
  geom_col(data = inicio, fill = NA, color = "black", width = 0.85, linewidth = 0.5) +
  geom_hline(yintercept = 0, color = "grey30") +
  annotate("text", x = 10.4, y = -limite * 0.6, label = "Hombres", fontface = "bold", color = COLORES_SEXO["Hombre"]) +
  annotate("text", x = 10.4, y =  limite * 0.6, label = "Mujeres", fontface = "bold", color = COLORES_SEXO["Mujer"]) +
  coord_flip(clip = "off") + eje_x +
  scale_fill_manual(values = COLORES_SEXO, guide = "none") +
  labs(title = paste("Los hospitalizados envejecen:", max(ANIOS_DEIS), "contra", min(ANIOS_DEIS)),
       subtitle = paste0("% de los egresos del año por edad y sexo. Barras: ", max(ANIOS_DEIS),
                         ". Contorno negro: ", min(ANIOS_DEIS), "."),
       x = "Edad (años)", y = NULL, caption = FUENTE_DEIS) +
  tema_visual()
guardar_grafico(g, "04_piramide_2001_2025.png", ancho = 10, alto = 7)

# ---- Animación 2001 -> 2025 ---------------------------------------
# Necesita el paquete gifski (o, si no está, usa magick).
animacion <- ggplot(piramide, aes(edad, x, fill = sexo)) +
  geom_col(width = 0.85) +
  geom_hline(yintercept = 0, color = "grey30") +
  coord_flip() + eje_x +
  scale_fill_manual(values = COLORES_SEXO, name = NULL) +
  labs(title = "Egresos hospitalarios por edad y sexo: {closest_state}",
       subtitle = "% de los egresos del año", x = "Edad (años)", y = NULL, caption = FUENTE_DEIS) +
  tema_visual(14) +
  transition_states(anio, transition_length = 1, state_length = 2) +
  ease_aes("cubic-in-out")

renderizador <- if (requireNamespace("gifski", quietly = TRUE)) gifski_renderer() else magick_renderer()
gif <- animate(animacion, nframes = 3 * length(ANIOS_DEIS), fps = 5, end_pause = 10,
               width = 900, height = 650, res = 110, renderer = renderizador)
anim_save(file.path(rutas$graficos, "04_piramide_animada.gif"), gif)
message("  gráfico: 04_piramide_animada.gif")

# ---- % de egresos de 60 años o más ---------------------------------
mayores <- leer_tabla("03_resumen_anual.csv")
extremos <- filter(mayores, anio %in% range(anio))
g3 <- ggplot(mayores, aes(anio, pct_60_y_mas)) +
  geom_area(fill = COLOR_PRINCIPAL, alpha = 0.15) +
  geom_line(color = COLOR_PRINCIPAL, linewidth = 1.2) +
  geom_point(data = extremos, color = COLOR_PRINCIPAL, size = 3) +
  geom_text(data = extremos, aes(label = paste0(miles(pct_60_y_mas, 1), " %")), vjust = -1.1, size = 4) +
  scale_y_continuous(limits = c(0, NA), labels = function(x) paste0(x, " %"),
                     expand = expansion(mult = c(0, 0.15))) +
  scale_x_continuous(breaks = seq(2001, 2025, 4)) +
  labs(title = "Cada vez más egresos son de personas de 60 años o más",
       subtitle = "% de los egresos con edad conocida",
       x = NULL, y = NULL, caption = FUENTE_DEIS) +
  tema_visual()
guardar_grafico(g3, "04_mayores_60.png", ancho = 10, alto = 5)
