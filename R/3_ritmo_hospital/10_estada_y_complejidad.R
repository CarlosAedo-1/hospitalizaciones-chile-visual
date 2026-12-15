# =============================================================
# 10 - Estada según severidad y avance de la cirugía ambulatoria (GRD)
# -------------------------------------------------------------
# Preguntas:
#   - ¿Cuánto más se quedan hospitalizados los pacientes más graves?
#     Curvas "ridgeline": la distribución de los días de estada por
#     nivel de severidad GRD (1 = menor, 2 = moderada, 3 = mayor).
#   - ¿Cuánto creció la cirugía mayor ambulatoria (CMA)?
# Resultado: resultados/graficos/10_estada_por_severidad.png
#            resultados/graficos/10_cirugia_ambulatoria.png
#            resultados/tablas/10_estada_por_severidad.csv
# =============================================================

source(here::here("config.R"))
source(here::here("R", "funciones.R"))
library(ggridges)

# En estas bases la severidad 0 corresponde casi solo a cirugía mayor
# ambulatoria (en 2024: 212.041 CMA y 10 hospitalizados), así que en los
# hospitalizados se comparan las severidades 1, 2 y 3.
estada <- leer_intermedio("grd_estada.csv") %>%
  filter(severidad != "Severidad 0") %>%
  group_by(severidad, dias) %>%
  summarise(egresos = sum(egresos), .groups = "drop") %>%
  group_by(severidad) %>%
  mutate(prop = egresos / sum(egresos)) %>%
  ungroup()

# Mediana y percentil 90 por severidad (a partir de la distribución)
resumen <- estada %>%
  arrange(severidad, dias) %>%
  group_by(severidad) %>%
  summarise(egresos = sum(egresos),
            mediana = dias[which(cumsum(prop) >= 0.5)[1]],
            p90     = dias[which(cumsum(prop) >= 0.9)[1]],
            pct_mas_de_14_dias = round(100 * sum(prop[dias > 14]), 1),
            .groups = "drop")
print(resumen)
guardar_csv(resumen, file.path(rutas$tablas, "10_estada_por_severidad.csv"))

g <- ggplot(estada, aes(dias, severidad, height = prop, fill = severidad)) +
  geom_ridgeline(scale = 5, color = "white", linewidth = 0.4, alpha = 0.95) +
  geom_text(data = resumen, inherit.aes = FALSE,
            aes(x = 58, y = severidad, label = paste0("mediana ", mediana, " días · p90 ", p90)),
            vjust = -0.6, hjust = 1, size = 3.6, color = "grey20") +
  scale_fill_manual(values = c("#6baed6", "#2171b5", "#08306b"), guide = "none") +
  scale_x_continuous(breaks = c(0, 7, 14, 21, 28, 45, 60), labels = c(0, 7, 14, 21, 28, 45, "60+"),
                     expand = c(0, 0)) +
  scale_y_discrete(expand = expansion(add = c(0.2, 1.6))) +
  labs(title = "A mayor severidad, estadas más largas y más dispersas",
       subtitle = "Distribución de los días de estada de los pacientes hospitalizados, por severidad GRD, 2019-2025",
       x = "Días de estada", y = NULL, caption = FUENTE_GRD) +
  tema_visual()
guardar_grafico(g, "10_estada_por_severidad.png", ancho = 11, alto = 6.5)

# ---- Cirugía mayor ambulatoria por año ---------------------------
anual <- leer_tabla("02_resumen_grd.csv")
g2 <- ggplot(anual, aes(factor(anio), pct_cma)) +
  geom_col(fill = COLOR_PRINCIPAL, width = 0.7) +
  geom_text(aes(label = paste0(miles(pct_cma, 1), " %")), vjust = -0.5, size = 3.8) +
  geom_text(aes(y = 1, label = paste(hospitales, "hosp.")), vjust = 0, color = "white", size = 3) +
  scale_y_continuous(limits = c(0, max(anual$pct_cma) * 1.15), labels = function(x) paste0(x, " %")) +
  labs(title = "La cirugía mayor ambulatoria gana terreno",
       subtitle = "% de los egresos GRD que son cirugía mayor ambulatoria (sin pernoctar). Abajo: hospitales que informan.",
       x = NULL, y = NULL, caption = FUENTE_GRD) +
  tema_visual()
guardar_grafico(g2, "10_cirugia_ambulatoria.png", ancho = 10, alto = 5.5)
