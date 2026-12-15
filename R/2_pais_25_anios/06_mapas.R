# =============================================================
# 06 - Mapas: ¿dónde se hospitaliza más la gente? (DEIS + Censo 2017)
# -------------------------------------------------------------
# Pregunta: ¿cuánto varía la tasa de hospitalización entre comunas y
# regiones, una vez que se descuenta que algunas tienen población más
# envejecida?
#
# Año: 2017, porque coincide con el Censo (población exacta por comuna,
# edad y sexo, incluida en el paquete chilemapas).
# La comuna es la de RESIDENCIA del paciente, no la del hospital.
#
# Dos tasas por 1.000 habitantes:
#   - Cruda: egresos / población x 1.000.
#   - Ajustada por edad (método directo): la tasa que tendría la comuna
#     si su población tuviera la misma estructura de edad que Chile.
#     Así, una comuna envejecida no aparece "alta" solo por su edad.
#   Los egresos sin edad (anonimizados) se reparten según la distribución
#   por edad conocida del mismo territorio (ver paso 3).
# Resultado: resultados/graficos/06_mapa_comunas.png
#            resultados/graficos/06_mapa_gran_santiago.png
#            resultados/graficos/06_regiones_cruda_vs_ajustada.png
#            resultados/tablas/06_tasas_comuna.csv y 06_tasas_region.csv
# =============================================================

source(here::here("config.R"))
source(here::here("R", "funciones.R"))
suppressPackageStartupMessages({
  library(sf)
  library(chilemapas)
  library(patchwork)
})

regiones <- leer_insumo("regiones.csv")

# ---- 1. Población Censo 2017 por comuna y década de edad ---------
poblacion <- chilemapas::censo_2017_comunas %>%
  mutate(edad = limpiar_edad(as.character(edad))) %>%      # "0 a 4" y "5 a 9" -> "0-9", etc.
  group_by(comuna = codigo_comuna, edad) %>%
  summarise(poblacion = sum(poblacion), .groups = "drop")

# Población estándar: Chile 2017 por edad
estandar <- poblacion %>% group_by(edad) %>% summarise(pob_estandar = sum(poblacion))

# ---- 2. Egresos del año por comuna y edad -------------------------
egresos <- leer_intermedio("deis_comuna.csv", col_types = cols(comuna = "c", edad = "c")) %>%
  filter(anio == ANIO_MAPA)

# ---- 3. Función de tasas (sirve para comunas y regiones) -----------
# Algunos egresos vienen SIN EDAD (registros anonimizados). No se reparten
# parejo: en 2017, en la región de Arica y Parinacota más de la mitad no
# trae edad. Para no subestimar la tasa ajustada, esos egresos se
# reparten según la distribución por edad conocida del mismo territorio:
#   tasa ajustada = (tasa ajustada con edad conocida) x (egresos totales / egresos con edad)
# Los territorios con más de 20 % sin edad quedan marcados.
calcular_tasas <- function(egresos_te, poblacion_te) {
  # egresos_te y poblacion_te: columnas territorio, edad, egresos / poblacion
  totales <- egresos_te %>%
    group_by(territorio) %>%
    summarise(egresos_con_edad = sum(egresos[!is.na(edad)]),   # primero: después "egresos" se reemplaza
              egresos = sum(egresos), .groups = "drop")
  pob <- poblacion_te %>% group_by(territorio) %>% summarise(poblacion = sum(poblacion), .groups = "drop")
  ajustada <- egresos_te %>%
    filter(!is.na(edad)) %>%
    group_by(territorio, edad) %>% summarise(egresos = sum(egresos), .groups = "drop") %>%
    right_join(poblacion_te, by = c("territorio", "edad")) %>%
    mutate(egresos = coalesce(as.numeric(egresos), 0)) %>%
    left_join(estandar, by = "edad") %>%
    group_by(territorio) %>%
    # si un grupo de edad no tiene población (comunas muy pequeñas), su tasa se toma como 0
    summarise(tasa_edad_conocida = 1000 * sum(if_else(poblacion > 0, egresos / poblacion, 0) * pob_estandar) /
                sum(pob_estandar),
              .groups = "drop")
  totales %>%
    inner_join(pob, by = "territorio") %>%
    left_join(ajustada, by = "territorio") %>%
    mutate(pct_sin_edad   = 100 * (1 - egresos_con_edad / egresos),
           tasa_cruda     = 1000 * egresos / poblacion,
           tasa_ajustada  = tasa_edad_conocida * egresos / egresos_con_edad,
           muchos_sin_edad = pct_sin_edad > 20)
}

# ---- 4. Tasas por comuna y por región --------------------------------
tasas <- calcular_tasas(egresos %>% rename(territorio = comuna),
                        poblacion %>% rename(territorio = comuna)) %>%
  rename(comuna = territorio) %>%
  left_join(chilemapas::codigos_territoriales %>% select(comuna = codigo_comuna, nombre_comuna),
            by = "comuna") %>%
  mutate(codigo_region = substr(comuna, 1, 2),
         poblacion_pequena = poblacion < 5000) %>%   # tasas inestables: pocas personas
  left_join(regiones %>% select(codigo_region, region = nombre_corto, zona), by = "codigo_region") %>%
  arrange(desc(tasa_ajustada))
guardar_csv(tasas %>% mutate(across(c(starts_with("tasa"), pct_sin_edad), ~ round(.x, 1))),
            file.path(rutas$tablas, "06_tasas_comuna.csv"))
message("Comunas con tasa: ", nrow(tasas), " | con más de 20 % sin edad: ", sum(tasas$muchos_sin_edad),
        " | sin polígono en el mapa: ", sum(!tasas$comuna %in% chilemapas::mapa_comunas$codigo_comuna))

tasas_region <- calcular_tasas(egresos %>% mutate(territorio = substr(comuna, 1, 2)),
                               poblacion %>% mutate(territorio = substr(comuna, 1, 2)) %>%
                                 group_by(territorio, edad) %>% summarise(poblacion = sum(poblacion), .groups = "drop")) %>%
  rename(codigo_region = territorio) %>%
  left_join(regiones, by = "codigo_region") %>%
  arrange(as.integer(orden_norte_sur))
print(tasas_region %>% select(nombre_corto, tasa_cruda, tasa_edad_conocida, tasa_ajustada, pct_sin_edad))
guardar_csv(tasas_region %>% mutate(across(c(starts_with("tasa"), pct_sin_edad), ~ round(.x, 1))),
            file.path(rutas$tablas, "06_tasas_region.csv"))

# ---- 5. Mapa comunal en tres columnas (norte, centro, sur) ---------
# Chile es muy largo: se corta en tres zonas y se ponen lado a lado,
# todas a la MISMA escala. Para eso se "mueve" el centro y el sur
# (se les suma un desplazamiento en grados) para que queden a la
# derecha del norte y con el borde superior a la misma altura.
# Se excluyen Isla de Pascua y Juan Fernández, y se recorta en la longitud
# -76° para sacar las islas San Félix y San Ambrosio (comuna de Valparaíso).
sf_use_s2(FALSE)   # recorte simple en grados (sin geometría esférica)
mapa <- chilemapas::mapa_comunas %>%
  st_as_sf() %>%
  filter(!codigo_comuna %in% c("05201", "05104")) %>%
  st_crop(xmin = -76, xmax = -66, ymin = -56.5, ymax = -17) %>%
  left_join(tasas %>% select(codigo_comuna = comuna, tasa_ajustada), by = "codigo_comuna") %>%
  left_join(regiones %>% select(codigo_region, zona), by = "codigo_region")

crs_mapa <- st_crs(mapa)
borde_superior <- st_bbox(filter(mapa, zona == "Norte"))[["ymax"]]
x_siguiente <- st_bbox(filter(mapa, zona == "Norte"))[["xmax"]] + 1.5   # 1,5 grados de separación
columnas <- list(filter(mapa, zona == "Norte"))
titulos <- tibble(zona = "Norte", x = mean(st_bbox(columnas[[1]])[c("xmin", "xmax")]))
for (z in c("Centro", "Sur")) {
  parte <- filter(mapa, zona == z)
  caja  <- st_bbox(parte)
  dx <- x_siguiente - caja[["xmin"]]
  dy <- borde_superior - caja[["ymax"]]
  st_geometry(parte) <- (st_geometry(parte) + c(dx, dy)) %>% st_set_crs(crs_mapa)
  columnas[[z]] <- parte
  titulos <- bind_rows(titulos, tibble(zona = z, x = mean(st_bbox(parte)[c("xmin", "xmax")])))
  x_siguiente <- st_bbox(parte)[["xmax"]] + 1.5
}
mapa_columnas <- bind_rows(columnas)

rango <- quantile(tasas$tasa_ajustada[!tasas$poblacion_pequena], c(0.02, 0.98), na.rm = TRUE)
escala <- scale_fill_viridis_c(option = "rocket", direction = -1, limits = rango,
                               oob = scales::squish, na.value = "grey90",
                               name = "Egresos por 1.000 hab.\n(ajustada por edad)")

g <- ggplot(mapa_columnas) +
  geom_sf(aes(fill = tasa_ajustada), color = "white", linewidth = 0.05) +
  geom_text(data = titulos, aes(x = x, y = borde_superior + 0.8, label = zona),
            fontface = "bold", size = 5) +
  escala +
  labs(title = paste("¿Dónde se hospitaliza más la gente? Tasa de egresos por comuna de residencia,", ANIO_MAPA),
       subtitle = paste("Tasa ajustada por edad (población estándar: Chile, Censo 2017). Las tres zonas están a la misma escala.\n",
                        "La escala de color se corta en los percentiles 2 y 98 para que los extremos no tapen el resto."),
       caption = paste(FUENTE_DEIS, "Población y mapas: Censo 2017 (INE) vía paquete chilemapas.")) +
  theme_void() +
  theme(plot.title = element_text(face = "bold", size = 15),
        plot.subtitle = element_text(color = "grey30"),
        plot.caption = element_text(color = "grey45", hjust = 0),
        legend.position = "right")
guardar_grafico(g, "06_mapa_comunas.png", ancho = 11, alto = 11)

# ---- 6. Zoom al Gran Santiago ---------------------------------------
# Provincia de Santiago (131xx) más Puente Alto y San Bernardo
santiago <- mapa %>% filter(substr(codigo_comuna, 1, 3) == "131" | codigo_comuna %in% c("13201", "13401")) %>%
  left_join(tasas %>% select(codigo_comuna = comuna, nombre_comuna), by = "codigo_comuna") %>%
  # chilemapas escribe los nombres sin tildes: se corrigen los de esta zona
  mutate(nombre_comuna = recode(nombre_comuna,
                                "Conchali" = "Conchalí", "Estacion Central" = "Estación Central",
                                "Maipu" = "Maipú", "Nunoa" = "Ñuñoa", "Penalolen" = "Peñalolén",
                                "San Joaquin" = "San Joaquín", "San Ramon" = "San Ramón"))
g2 <- ggplot(santiago) +
  geom_sf(aes(fill = tasa_ajustada), color = "white", linewidth = 0.3) +
  geom_sf_text(aes(label = str_wrap(nombre_comuna, 10)), size = 2.2, color = "grey10", lineheight = 0.8) +
  escala +
  labs(title = paste("Gran Santiago: tasa de egresos ajustada por edad,", ANIO_MAPA),
       subtitle = "Misma escala que el mapa nacional", caption = FUENTE_DEIS) +
  theme_void() +
  theme(plot.title = element_text(face = "bold", size = 15), legend.position = "right",
        plot.caption = element_text(color = "grey45", hjust = 0))
guardar_grafico(g2, "06_mapa_gran_santiago.png", ancho = 10, alto = 9)

# ---- 7. Regiones: tasa cruda contra ajustada (pesas) ----------------
reg_largo <- tasas_region %>%
  mutate(nombre_corto = factor(nombre_corto, levels = rev(nombre_corto))) %>%
  select(nombre_corto, Cruda = tasa_cruda, `Ajustada por edad` = tasa_ajustada) %>%
  pivot_longer(-nombre_corto, names_to = "tasa", values_to = "valor")
g3 <- ggplot(reg_largo, aes(valor, nombre_corto)) +
  geom_line(aes(group = nombre_corto), color = "grey70", linewidth = 1.5) +
  geom_point(aes(color = tasa), size = 3.5) +
  geom_text(data = filter(reg_largo, tasa == "Ajustada por edad"),
            aes(label = miles(valor, 0), color = tasa), hjust = -0.6, size = 3.3, show.legend = FALSE) +
  scale_color_manual(values = c("Cruda" = COLOR_NEUTRO, "Ajustada por edad" = COLOR_SUBE), name = NULL) +
  labs(title = paste("Egresos por 1.000 habitantes según región de residencia,", ANIO_MAPA),
       subtitle = "Regiones de norte a sur. Gris: tasa cruda. Rojo: ajustada por edad (población estándar Chile 2017).",
       x = "Egresos por 1.000 habitantes", y = NULL, caption = FUENTE_DEIS) +
  tema_visual()
guardar_grafico(g3, "06_regiones_cruda_vs_ajustada.png", ancho = 10, alto = 7)
