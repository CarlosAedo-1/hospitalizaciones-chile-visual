# =============================================================
# 05 - Causas de hospitalización: qué sube, qué baja y la pandemia (DEIS)
# -------------------------------------------------------------
# Preguntas:
#   - ¿Qué causas ganaron o perdieron peso en 25 años?
#     Gráfico de pendiente: % de los egresos de cada capítulo CIE-10,
#     promedio 2001-2003 contra promedio 2023-2025.
#   - ¿Qué causas cayeron (o subieron) con la pandemia y cuáles se recuperaron?
#     Mapa de calor: egresos de cada capítulo como índice, 2019 = 100.
# Resultado: resultados/graficos/05_pendiente_causas.png
#            resultados/graficos/05_pandemia_por_causa.png
#            resultados/tablas/05_causas.csv y 05_indice_2019.csv
# =============================================================

source(here::here("config.R"))
source(here::here("R", "funciones.R"))
library(ggrepel)

por_causa <- leer_intermedio("deis_anual.csv") %>%
  filter(!is.na(capitulo)) %>%
  group_by(anio, capitulo) %>%
  summarise(egresos = sum(egresos), .groups = "drop") %>%
  group_by(anio) %>%
  mutate(pct = 100 * egresos / sum(egresos)) %>%
  ungroup()

# ---- Pendiente: inicio vs final -----------------------------------
causas <- por_causa %>%
  mutate(periodo = case_when(anio %in% ANIOS_INICIO ~ "inicio",
                             anio %in% ANIOS_FINAL  ~ "final")) %>%
  filter(!is.na(periodo)) %>%
  group_by(capitulo, periodo) %>%
  summarise(pct = mean(pct), egresos_anuales = mean(egresos), .groups = "drop") %>%
  pivot_wider(names_from = periodo, values_from = c(pct, egresos_anuales), values_fill = 0) %>%
  mutate(cambio_pp = pct_final - pct_inicio,
         cambio_egresos_pct = 100 * (egresos_anuales_final / egresos_anuales_inicio - 1),
         direccion = case_when(cambio_pp >  0.5 ~ "Gana peso",
                               cambio_pp < -0.5 ~ "Pierde peso",
                               TRUE ~ "Similar")) %>%
  arrange(desc(pct_final))
print(causas, n = 30)
guardar_csv(causas %>% mutate(across(where(is.numeric), ~ round(.x, 2))),
            file.path(rutas$tablas, "05_causas.csv"))

# Se grafican los capítulos que pesan al menos 1,5 % en algún extremo
graficar <- causas %>%
  filter(pmax(pct_inicio, pct_final) >= 1.5) %>%
  select(capitulo, direccion, pct_inicio, pct_final) %>%
  pivot_longer(c(pct_inicio, pct_final), names_to = "periodo", values_to = "pct") %>%
  mutate(x = if_else(periodo == "pct_inicio", 1, 2))

etiqueta_inicio <- paste0(min(ANIOS_INICIO), "-", max(ANIOS_INICIO))
etiqueta_final  <- paste0(min(ANIOS_FINAL), "-", max(ANIOS_FINAL))
colores_dir <- c("Gana peso" = COLOR_SUBE, "Pierde peso" = COLOR_BAJA, "Similar" = COLOR_NEUTRO)

g <- ggplot(graficar, aes(x, pct, group = capitulo, color = direccion)) +
  geom_line(linewidth = 1.1) +
  geom_point(size = 2.5) +
  geom_text_repel(data = filter(graficar, x == 1),
                  aes(label = paste0(capitulo, "  ", miles(pct, 1), " %")),
                  hjust = 1, direction = "y", nudge_x = -0.06, size = 3.4,
                  segment.color = "grey80", min.segment.length = 0, seed = 1) +
  geom_text_repel(data = filter(graficar, x == 2),
                  aes(label = paste0(miles(pct, 1), " %  ", capitulo)),
                  hjust = 0, direction = "y", nudge_x = 0.06, size = 3.4,
                  segment.color = "grey80", min.segment.length = 0, seed = 1) +
  scale_color_manual(values = colores_dir, name = NULL) +
  scale_x_continuous(breaks = c(1, 2), labels = c(etiqueta_inicio, etiqueta_final),
                     limits = c(0.35, 2.65), position = "top") +
  scale_y_continuous(labels = function(x) paste0(x, " %")) +
  labs(title = "¿De qué se hospitaliza Chile? Las causas que ganan y pierden peso",
       subtitle = paste0("% de los egresos por capítulo de la CIE-10 (diagnóstico principal), promedio ",
                         etiqueta_inicio, " contra ", etiqueta_final, ". Capítulos con al menos 1,5 %."),
       x = NULL, y = NULL, caption = FUENTE_DEIS) +
  tema_visual() +
  theme(panel.grid.major.x = element_blank(), axis.text.x = element_text(face = "bold", size = 12))
guardar_grafico(g, "05_pendiente_causas.png", ancho = 11, alto = 9)

# ---- Pandemia: índice 2019 = 100 ------------------------------------
indice <- por_causa %>%
  filter(anio >= 2015, capitulo != "COVID-19 y especiales") %>%
  group_by(capitulo) %>%
  mutate(indice = 100 * egresos / egresos[anio == ANIO_BASE]) %>%
  ungroup() %>%
  # ordena los capítulos según cuánto cayeron en 2020 (los que más cayeron, arriba)
  mutate(capitulo = reorder(capitulo, if_else(anio == 2020, -indice, NA_real_), na.rm = TRUE))
guardar_csv(indice %>% mutate(across(c(pct, indice), ~ round(.x, 1))),
            file.path(rutas$tablas, "05_indice_2019.csv"))

g2 <- ggplot(indice, aes(factor(anio), capitulo, fill = indice)) +
  geom_tile(color = "white", linewidth = 0.5) +
  geom_text(aes(label = round(indice)), size = 2.9,
            color = if_else(abs(indice$indice - 100) > 35, "white", "grey15")) +
  scale_fill_gradient2(low = COLOR_BAJA, mid = "white", high = COLOR_SUBE, midpoint = 100,
                       limits = c(40, 160), oob = scales::squish, name = "Índice\n(2019 = 100)") +
  labs(title = "La huella de la pandemia en cada causa de hospitalización",
       subtitle = paste("Egresos de cada capítulo CIE-10 como índice (2019 = 100).",
                        "Arriba: los capítulos que más cayeron en 2020."),
       x = NULL, y = NULL, caption = FUENTE_DEIS) +
  tema_visual() +
  theme(panel.grid = element_blank(), legend.position = "right")
guardar_grafico(g2, "05_pandemia_por_causa.png", ancho = 11, alto = 8)
