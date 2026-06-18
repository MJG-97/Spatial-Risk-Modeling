# ======= LOADING REQUIRED PACKAGES ======= #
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

######## Datasets #######
# Socio-demographic sector dataset
socio = read.csv("secteur-socio-demo.csv", check.names = FALSE, row.names = 1)
# Health sector dataset
sante = read.csv("secteur-sante.csv", row.names = 1)
# Water sector dataset
hydrique = read.csv("secteur-hydrique.csv", row.names = 1)
# Arbovirus sector dataset
moustique = read.csv("secteur-moustique.csv", row.names = 1) 


mdo = read.csv("mdo_supporting.csv")


######## Bayesian modeling of diseases #######
# Dengue
mdo$cas.dengue = sante$cas.dengue
# Corrplot: variable correlations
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

# Estimating expected number of cases
E = expected(population = d$pop.totale,cases = d$cas.dengue, n.strata =1)

# Adding expected cases to d which contains commune identifiers
d$E = E
map = d

# Merging map and d
map = st_as_sf(map)

# Building neighborhood matrix
nb = poly2nb(map)

nb2INLA("map.adj", nb)
g = inla.read.graph(filename = "map.adj")

# ui and vi (spatial and random effects)
map$re_u = 1:nrow(map)
map$re_v = 1:nrow(map)

# Covariates
covars = names(mdo[,-c(1,4,12)])

# Formula for modeling
formula1 = as.formula(paste0("cas.dengue ~ ", 
                             paste(covars, collapse = " + "),
                             " + f(re_u, model = 'bym2', graph = g, scale.model = TRUE)"))

# Poisson model
res = inla(formula1, family = "poisson ", data = map, E = E,
           control.predictor = list(compute = TRUE), scale = TRUE,
           control.compute = list(return.marginals.predictor = TRUE, waic=TRUE, dic = TRUE))

fixed = res$summary.fixed

# Creating table with main columns
fixed_table = fixed %>%
  as.data.frame() %>%
  select(mean, sd, `0.025quant`, `0.975quant`) %>%
  rename(
    Estimate = mean,
    `Std. Error` = sd,
    `2.5 %` = `0.025quant`,
    `97.5 %` = `0.975quant`
  ) %>%
  mutate(across(where(is.numeric), ~round(., 3)))  # rounding to 3 decimals

# LaTeX option
kable(fixed_table, format = "latex", booktabs = TRUE,
      caption = "Fixed Effects from Bayesian Hierarchical Model")

covariates_significatives = rownames(fixed)[
  fixed[,"0.025quant"] * fixed[,"0.975quant"] > 0 & 
    rownames(fixed) != "(Intercept)"
]

# Relative risk and 95% CI
map$RR = res$summary.fitted.values[, "mean"]
# lower and upper limits 95% CI
map$LL = res$summary.fitted.values[, "0.025quant"]
map$UL = res$summary.fitted.values[, "0.975quant"]

# Exceedance probabilities for all communes
c = 1
map$exc = sapply(res$marginals.fitted.values,
                 FUN = function(marg){1 - inla.pmarginal(q = c, marginal = marg)})

# RR map
map_RR = tm_shape(map) +
  tm_polygons(
    col = "RR",       
    palette = "Reds",   # red palette for visualizing risk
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
    frame = TRUE,        # adds a frame around the map
    frame.lwd = 2,       # frame thickness
    frame.col = "red"    # frame color
  )


# Exceedance probability
map_exc = tm_shape(map) +
  tm_polygons(
    col = "exc",    
    palette = "Reds",   # red palette for visualizing risk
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
    frame = TRUE,        # adds a frame around the map
    frame.lwd = 2,       # frame thickness
    frame.col = "red"    # frame color
  )


map$risk_significant <- ifelse(map$exc > 0.8, "High",
                               ifelse(map$exc < 0.1, "Low",
                                      "Not significant"))
map$risk_significant = as.factor(map$risk_significant)

# Significant risk map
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
