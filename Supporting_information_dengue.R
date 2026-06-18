# ======= CHARGEMENT DES PACKAGES NECESSAIRES ======= #
library(SpatialEpi)
library(readxl)
library(dplyr)
library(sf)
library(Factoshiny)
library(FactoMineR)
library(factoextra)
library(cluster)
library(tibble)
library(missMDA)
library(sp)
library(mapview)
library(leaflet)
library(RColorBrewer)
library(ClustOfVar)
library(ClustGeo)
library(xtable)
library(knitr)
library(purrr)
library(leafpop)
library(spdep)
library(INLA)
library(tmap)
library(tmap)
library(cols4all)

tmap_mode("plot")

######## Les jeux de données #######
# Le jeu de données du secteur socio-démographique
socio = read.csv("secteur-socio-demo.csv", check.names = FALSE, row.names = 1)
# Le jeu de données de secteur santé
sante = read.csv("secteur-sante.csv", row.names = 1)
# Le jeu de données du secteur hydrique
hydrique = read.csv("secteur-hydrique.csv", row.names = 1)
# Le jeu de données du secteur des arboviroses
moustique = read.csv("secteur-moustique.csv", row.names = 1) 


mdo = read.csv("mdo_supporting.csv")


######## Modélisation bayésienne des maladies #######
# Diphtérie
mdo$cas.dengue = sante$cas.dengue
# Corrplot : corrélation des variables
corrplot::corrplot(cor(mdo[,-c(1, 4)]), type = "upper")



Mayotte = st_read("Mayotte/976_Commune.shp", options = "ENCODING=ISO-8859-1")
map = st_as_sf(Mayotte) %>%
  select(-c(OBJECTID, codegeo, pop2007, pop2012)) %>%
  rename(nom.commune = 1)

nom = c("Dzaoudzi",     "Pamandzi",     "Acoua",        "Mamoudzou",   
        "Démbéni",      "Bouéni",       "Kani-Kéli",    "Chirongui",   
        "Bandrélé",     "Bandraboua",   "Koungou",      "MTsangamouji",
        "Tsingoni",     "Chiconi",      "Ouangani",     "Sada",        
        "MTsamboro")
map$nom.commune = nom


d = mdo %>%
  left_join(map, by = "nom.commune") 

# On estime le nombre de cas attendu
E = expected(population = d$pop.totale,cases = d$cas.dengue, n.strata =1)

# On ajoute les cas attendus à d qui contient les identifiants des Communes
d$E = E
map = d

# On fusionne map et d
map = st_as_sf(map)

# La matrice des voisinages est construit
nb = poly2nb(map)

nb2INLA("map.adj", nb)
g = inla.read.graph(filename = "map.adj")

# ui et vi (effets spatial et aléatoire)
map$re_u = 1:nrow(map)
map$re_v = 1:nrow(map)

# Les covariables
covars = names(mdo[,-c(1,4,12)])

# La formule pour la modélisation
formula1 = as.formula(paste0("cas.dengue ~ ", 
                             paste(covars, collapse = " + "),
                             " + f(re_u, model = 'bym2', graph = g, scale.model = TRUE)"))

# Modèle de Poisson
res = inla(formula1, family = "poisson ", data = map, E = E,
           control.predictor = list(compute = TRUE), scale = TRUE,
           control.compute = list(return.marginals.predictor = TRUE, waic=TRUE, dic = TRUE))

fixed = res$summary.fixed

# Créer un tableau avec les colonnes principales
fixed_table = fixed %>%
  as.data.frame() %>%
  select(mean, sd, `0.025quant`, `0.975quant`) %>%
  rename(
    Estimate = mean,
    `Std. Error` = sd,
    `2.5 %` = `0.025quant`,
    `97.5 %` = `0.975quant`
  ) %>%
  mutate(across(where(is.numeric), ~round(., 3)))  # arrondir à 3 décimales

# Option LaTeX
kable(fixed_table, format = "latex", booktabs = TRUE,
      caption = "Fixed Effects from Bayesian Hierarchical Model")

covariates_significatives = rownames(fixed)[
  fixed[,"0.025quant"] * fixed[,"0.975quant"] > 0 & 
    rownames(fixed) != "(Intercept)"
]

# Risque relatif et IC 95%
map$RR = res$summary.fitted.values[, "mean"]
# lower and upper limits 95% CI
map$LL = res$summary.fitted.values[, "0.025quant"]
map$UL = res$summary.fitted.values[, "0.975quant"]

# Probabilités de dépassement pour toutes les communes
c = 1
map$exc = sapply(res$marginals.fitted.values,
                 FUN = function(marg){1 - inla.pmarginal(q = c, marginal = marg)})

# Carte RR contact
map_RR = tm_shape(map) +
  tm_polygons(
    col = "RR",       
    palette = "Reds",   # palette rouge pour visualiser le risque
    border.col = "white",
    lwd = 0.3,
    title = "RR"
  ) +
  tm_text(
    "nom.commune",
    size = 0.4,
    remove.overlap = TRUE
  ) +
  tm_layout(
    legend.outside = TRUE,
    frame = TRUE,        # met un cadre autour de la carte
    frame.lwd = 2,       # épaisseur du cadre
    frame.col = "red"    # couleur du cadre
  )


# Proba dépassement
map_exc = tm_shape(map) +
  tm_polygons(
    col = "exc",    
    palette = "Reds",   # palette rouge pour visualiser le risque
    border.col = "white",
    lwd = 0.3,
    title = "P(RR > 1)"
  ) +
  tm_text(
    "nom.commune",
    size = 0.4,
    remove.overlap = TRUE
  ) +
  tm_layout(
    legend.outside = TRUE,
    frame = TRUE,        # met un cadre autour de la carte
    frame.lwd = 2,       # épaisseur du cadre
    frame.col = "red"    # couleur du cadre
  )


map$risk_significant <- ifelse(map$exc > 0.8, "High",
                               ifelse(map$exc < 0.1, "Low",
                                      "Not significant"))
map$risk_significant = as.factor(map$risk_significant)

# Carte des risques significatifs
map_sig <- tm_shape(map) +
  tm_polygons(col = "risk_significant",
              palette = c("Low" = "blue",
                          "Not significant" = "cyan",
                          "High" = "red"),
              title = "Risk") +
  tm_text("nom.commune", size = 0.4, remove.overlap = TRUE) +
  tm_layout(legend.outside = TRUE)


tmap_rr_exc_sig = 
  tmap_arrange(
    map_RR,
    map_exc,
    map_sig,
    ncol = 2
  )


tmap_save(
  tmap_rr_exc_sig,
  "Figure_RR_exc_dengue.pdf",
  width = 270,
  height = 120,
  units = "mm",
  dpi = 600
)
