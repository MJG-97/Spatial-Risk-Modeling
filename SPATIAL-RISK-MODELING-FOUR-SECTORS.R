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


######## PCA - HCA - SELECTION OF DISCRIMINANT VARIABLES - VISUALIZATION #######
# Socio-demographic sector
res.PCA=PCA(socio,ncp=2,graph=FALSE)
# plot.PCA(res.PCA,choix='var',title="PCA variable graph", habillage = "cos2")
# plot.PCA(res.PCA,title="PCA individual graph")


# Classification on PCA results
res.HCPC=HCPC(res.PCA,nb.clust=3,graph=FALSE, consol = FALSE)
# plot.HCPC(res.HCPC,choice='tree',title='Hierarchical tree')
# plot.HCPC(res.HCPC,choice='map',draw.tree=FALSE,title='Factor plan')
# 

# Individual coordinates
ind.coord = data.frame(res.PCA$ind$coord) %>%
  rownames_to_column("nom.commune")

socio.mod = socio %>%
  rownames_to_column("nom.commune")

# Adding individual coordinates to the dataset
socio.mod = left_join(socio.mod, ind.coord, by = "nom.commune")

# Initial clustered dataset
socio.mod$classe = res.HCPC$data.clust$clust


cl1 = socio.mod[socio.mod$classe == 1,] %>%
  select(nom.commune)

cl2 = socio.mod[socio.mod$classe == 2,] %>%
  select(nom.commune)

cl3 = socio.mod[socio.mod$classe == 3,] %>%
  select(nom.commune)

# Class description by variables
desc1 = data.frame(res.HCPC$desc.var[[2]]$`1`)
desc2 = data.frame(res.HCPC$desc.var[[2]]$`2`)
desc3 = data.frame(res.HCPC$desc.var[[2]]$`3`)

# Axes describing each class
axecl1 = data.frame(res.HCPC$desc.axes[[2]]$`1`) %>%
  rownames_to_column("Dim")

axecl2 = data.frame(res.HCPC$desc.axes[[2]]$`2`) %>%
  rownames_to_column("Dim")

axecl3 = data.frame(res.HCPC$desc.axes[[2]]$`3`) %>%
  rownames_to_column("Dim")


# Rename axes
changer.nom.axe = function(axecl) {
  if (length(axecl$Dim) == 0 || all(axecl$Dim == "No data available in table")) {
    for(i in 1:length(axecl$Dim)){
      axecl[i,1] = as.character(0)
    }
  } else {
    axecl$Dim = gsub("Dim\\.", "", axecl$Dim)
    axecl$Dim = c(as.character(axecl$Dim))
  }
  axecl$Dim = c(as.character(axecl$Dim))
  axecl$Dim = c(gsub(", ", ",", axecl$Dim))
  return(axecl)
}

axecl1 = changer.nom.axe(axecl1)
axecl2 = changer.nom.axe(axecl2)
axecl3 = changer.nom.axe(axecl3)


# Adding axes that characterize the classes
for (i in 1:nrow(socio.mod)){
  id = socio.mod$classe[i]
  if (id == 1) {
    socio.mod$axe[i] = paste(axecl1$Dim, collapse = ", ")
  } else if (id == 2) {
    socio.mod$axe[i] = paste(axecl2$Dim, collapse = ", ")
  } else if (id == 3) {
    socio.mod$axe[i] = paste(axecl3$Dim, collapse = ", ")
  }}


# Discriminant variables dataset
socio.disc = socio.mod[,c("nom.commune", "Dim.1", "Dim.2", "pop.totale") ] %>%
  rename(vd.socio1 = 2, vd.socio2 = 3)

socio.disc$vd.socio1 = (socio.disc$vd.socio1 - mean(socio.disc$vd.socio1))/sd(socio.disc$vd.socio1)
socio.disc$vd.socio2 = (socio.disc$vd.socio2 - mean(socio.disc$vd.socio2))/sd(socio.disc$vd.socio2)

# Class mapping
# Mayotte communes map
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


# Joining map and socio.mod for visualization
map1 = left_join(socio.mod, map, by = "nom.commune") %>%
  select(c(nom.commune, classe, geometry))
map1 = st_as_sf(map1)


# Health sector
# Principal component analysis
res.PCA=PCA(sante,ncp=2,graph=FALSE)
# plot.PCA(res.PCA,choix='var',title="PCA variable graph")
# plot.PCA(res.PCA,title="PCA individual graph", ylim = c(-3, 5), xlim = c(-7, 12))
# 

# Hierarchical classification on PCA results
res.HCPC=HCPC(res.PCA,nb.clust=4,consol=TRUE,graph=FALSE)
# plot.HCPC(res.HCPC,choice='tree',title='Hierarchical tree')
# plot.HCPC(res.HCPC,choice='map',draw.tree=FALSE,title='Factor plan')


# Individual coordinates
ind.coord = data.frame(res.PCA$ind$coord) %>%
  rownames_to_column("nom.commune")

# Adding individual coordinates to the dataset
sante.mod = sante %>%
  rownames_to_column("nom.commune")
sante.mod = left_join(sante.mod, ind.coord, by = "nom.commune")

# Initial clustered dataset
sante.mod$classe = res.HCPC$data.clust$clust


# Class description
desc1 = data.frame(res.HCPC$desc.var[[2]]$`1`)
desc2 = data.frame(res.HCPC$desc.var[[2]]$`2`)
desc3 = data.frame(res.HCPC$desc.var[[2]]$`3`)
desc4 = data.frame(res.HCPC$desc.var[[2]]$`4`)


# Axis processing
axecl1 = data.frame(res.HCPC$desc.axes[[2]]$`1`) %>%
  rownames_to_column("Dim")

axecl2 = data.frame(res.HCPC$desc.axes[[2]]$`2`) %>%
  rownames_to_column("Dim")

axecl3 = data.frame(res.HCPC$desc.axes[[2]]$`3`) %>%
  rownames_to_column("Dim")

axecl4 = data.frame(res.HCPC$desc.axes[[2]]$`4`) %>%
  rownames_to_column("Dim")

# Rename axes
axecl1 = changer.nom.axe(axecl1)
axecl2 = changer.nom.axe(axecl2)
axecl3 = changer.nom.axe(axecl3)
axecl4 = changer.nom.axe(axecl4)


# Adding characteristic axes
for (i in 1:nrow(sante.mod)) {
  id = sante.mod$classe[i]
  if (id == 1) {
    sante.mod$axe[i] = paste(axecl1$Dim, collapse = ", ")
  } else if (id == 2) {
    sante.mod$axe[i] = paste(axecl2$Dim, collapse = ", ")
  } else if (id == 3) {
    sante.mod$axe[i] = paste(axecl3$Dim, collapse = ", ")
  }else if (id == 4) {
    sante.mod$axe[i] = paste(axecl4$Dim, collapse = ", ")
  }}


# Discriminant variables
sante.disc = sante.mod[,c("nom.commune", "Dim.1", "Dim.2") ] %>%
  rename(vd.sante1 = 2, vd.sante2 = 3) %>%
  column_to_rownames("nom.commune") %>%
  scale()  %>%
  data.frame()  %>%
  rownames_to_column("nom.commune")


# ======= MAPPING ======= #
# Geographic data preparation
map = st_as_sf(Mayotte) %>%
  select(-c(OBJECTID, codegeo, pop2007, pop2012)) %>%
  rename(nom.commune = 1) %>%
  mutate(nom.commune = c(
    "Dzaoudzi", "Pamandzi", "Acoua", "Mamoudzou", "Démbéni", 
    "Bouéni", "Kani-Kéli", "Chirongui", "Bandrélé", "Bandraboua", 
    "Koungou", "MTsangamouji", "Tsingoni", "Chiconi", "Ouangani", 
    "Sada", "MTsamboro"
  ))

# Joining with clustered data
map1 = left_join(sante.mod, map, by = "nom.commune") %>%
  select(c(nom.commune, classe, geometry))
map1 = st_as_sf(map1)

# Water sector
# Principal component analysis
res.PCA0 = PCA(hydrique,ncp=3,graph=FALSE)
coord13 = data.frame(res.PCA0$ind$coord) %>%
  rownames_to_column("nom.commune") %>%
  slice(13)

# Principal component analysis with supplementary individual
res.PCA = PCA(hydrique,ncp=3,graph=FALSE, ind.sup = 13)
# plot.PCA(res.PCA,choix='var',title="PCA variable graph")
# plot.PCA(res.PCA,title="PCA individual graph", ylim = c(-3, 4), xlim = c(-6, 11))
# 

# Hierarchical classification on PCA results
res.HCPC = HCPC(res.PCA,nb.clust=4,consol=TRUE,graph=FALSE)
# plot.HCPC(res.HCPC,choice='tree',title='Hierarchical tree')
# plot.HCPC(res.HCPC,choice='map',draw.tree=FALSE,title='Factor plan')


# Individual coordinates
ind.coord = data.frame(res.PCA$ind$coord) %>%
  rownames_to_column("nom.commune")

hydrique.mod = hydrique[-13,] %>%
  rownames_to_column("nom.commune")

# Adding individual coordinates to the dataset
hydrique.mod = left_join(hydrique.mod, ind.coord, by = "nom.commune")

# Initial clustered dataset
hydrique.mod$classe = res.HCPC$data.clust$clust

hydrique.mod13 = hydrique[13,] %>%
  rownames_to_column("nom.commune") 

# Adding coordinates of individual 13 to sante3.mod
hydrique.mod13$Dim.1 = coord13$Dim.1
hydrique.mod13$Dim.2 = coord13$Dim.2
hydrique.mod13$Dim.3 = coord13$Dim.3


# Creating special class 
hydrique.mod13$classe = "special"
hydrique.mod = rbind(hydrique.mod, hydrique.mod13)


# Class description
desc1 = data.frame(res.HCPC$desc.var[[2]]$`1`)
desc2 = data.frame(res.HCPC$desc.var[[2]]$`2`)
desc3 = data.frame(res.HCPC$desc.var[[2]]$`3`)
desc4 = data.frame(res.HCPC$desc.var[[2]]$`4`)


# Axis processing
axecl1 = data.frame(res.HCPC$desc.axes[[2]]$`1`) %>%
  rownames_to_column("Dim")

axecl2 = data.frame(res.HCPC$desc.axes[[2]]$`2`) %>%
  rownames_to_column("Dim")

axecl3 = data.frame(res.HCPC$desc.axes[[2]]$`3`) %>%
  rownames_to_column("Dim")

axecl4 = data.frame(res.HCPC$desc.axes[[2]]$`4`) %>%
  rownames_to_column("Dim")


# Rename axes
axecl1 = changer.nom.axe(axecl1)
axecl2 = changer.nom.axe(axecl2)
axecl3 = changer.nom.axe(axecl3)
axecl4 = changer.nom.axe(axecl4)


# Adding characteristic axes
for (i in 1:nrow(hydrique.mod)) {
  id = hydrique.mod$classe[i]
  if (id == 1) {
    hydrique.mod$axe[i] = paste(axecl1$Dim, collapse = ", ")
  } else if (id == 2) {
    hydrique.mod$axe[i] = paste(axecl2$Dim, collapse = ", ")
  } else if (id == 3) {
    hydrique.mod$axe[i] = paste(axecl3$Dim, collapse = ", ")
  }else if (id == 4) {
    hydrique.mod$axe[i] = paste(axecl4$Dim, collapse = ", ")
  }}



# Discriminant variables
hydrique.disc = hydrique.mod[,c("nom.commune", "Dim.1", "Dim.2", "Dim.3") ]%>%
  rename(vd.hydrique1 = 2, vd.hydrique2 = 3, vd.hydrique3 = 4) %>%
  column_to_rownames("nom.commune") %>%
  scale()  %>%
  data.frame()  %>%
  rownames_to_column("nom.commune")


# Geographic data preparation
map = st_as_sf(Mayotte) %>%
  select(-c(OBJECTID, codegeo, pop2007, pop2012)) %>%
  rename(nom.commune = 1) %>%
  mutate(nom.commune = c(
    "Dzaoudzi", "Pamandzi", "Acoua", "Mamoudzou", "Démbéni", 
    "Bouéni", "Kani-Kéli", "Chirongui", "Bandrélé", "Bandraboua", 
    "Koungou", "MTsangamouji", "Tsingoni", "Chiconi", "Ouangani", 
    "Sada", "MTsamboro"
  ))


# Adding map to the dataset with classes
map1 = left_join(hydrique.mod, map, by = "nom.commune") %>%
  select(c(nom.commune, classe, geometry))
map1 = st_as_sf(map1)


# Arbovirus sector
# Principal component analysis
res.PCA=PCA(moustique,ncp=2,graph=FALSE)
# plot.PCA(res.PCA,choix='var',title="PCA variable graph", habillage = "cos2", select = "cos2 0.99")
# plot.PCA(res.PCA,title="PCA individual graph", ylim = c(-7, 15), xlim = c(-12, 12))


# Hierarchical classification on PCA results
res.HCPC=HCPC(res.PCA,nb.clust=3,consol=FALSE,graph=FALSE)
# plot.HCPC(res.HCPC,choice='tree',title='Hierarchical tree')
# plot.HCPC(res.HCPC,choice='map',draw.tree=FALSE,title='Factor plan')


# Preparing clustered data
# Individual coordinates
ind.coord = data.frame(res.PCA$ind$coord) %>%
  rownames_to_column("nom.commune")


# Adding individual coordinates to the dataset
moustique.mod = moustique %>%
  rownames_to_column("nom.commune")

moustique.mod = left_join(moustique.mod, ind.coord, by = "nom.commune")

# Initial clustered dataset
moustique.mod$classe = res.HCPC$data.clust$clust

# Class description
desc1 = data.frame(res.HCPC$desc.var[[2]]$`1`)
desc2 = data.frame(res.HCPC$desc.var[[2]]$`2`)
desc3 = data.frame(res.HCPC$desc.var[[2]]$`3`)
desc4 = data.frame(res.HCPC$desc.var[[2]]$`4`)

# Axis processing
axecl1 = data.frame(res.HCPC$desc.axes[[2]]$`1`) %>%
  rownames_to_column("Dim")

axecl2 = data.frame(res.HCPC$desc.axes[[2]]$`2`) %>%
  rownames_to_column("Dim")

axecl3 = data.frame(res.HCPC$desc.axes[[2]]$`3`) %>%
  rownames_to_column("Dim")

axecl4 = data.frame(res.HCPC$desc.axes[[2]]$`4`) %>%
  rownames_to_column("Dim")

# Rename axes
axecl1 = changer.nom.axe(axecl1)
axecl2 = changer.nom.axe(axecl2)
axecl3 = changer.nom.axe(axecl3)
axecl4 = changer.nom.axe(axecl4)


# Adding characteristic axes
for (i in 1:nrow(moustique.mod)) {
  id = moustique.mod$classe[i]
  if (id == 1) {
    moustique.mod$axe[i] = paste(axecl1$Dim, collapse = ", ")
  } else if (id == 2) {
    moustique.mod$axe[i] = paste(axecl2$Dim, collapse = ", ")
  } else if (id == 3) {
    moustique.mod$axe[i] = paste(axecl3$Dim, collapse = ", ")
  }else if (id == 4) {
    moustique.mod$axe[i] = paste(axecl4$Dim, collapse = ", ")
  }}


# Discriminant variables
moustique.disc = moustique.mod[,c("nom.commune", "Dim.1", "Dim.2") ] %>%
  rename(vd.moustique1 = 2, vd.moustique2 = 3) %>%
  column_to_rownames("nom.commune") %>%
  scale()  %>%
  data.frame()  %>%
  rownames_to_column("nom.commune")


# Geographic data preparation
map = st_as_sf(Mayotte) %>%
  select(-c(OBJECTID, codegeo, pop2007, pop2012)) %>%
  rename(nom.commune = 1) %>%
  mutate(nom.commune = c(
    "Dzaoudzi", "Pamandzi", "Acoua", "Mamoudzou", "Démbéni", 
    "Bouéni", "Kani-Kéli", "Chirongui", "Bandrélé", "Bandraboua", 
    "Koungou", "MTsangamouji", "Tsingoni", "Chiconi", "Ouangani", 
    "Sada", "MTsamboro"
  ))


# Adding map to the dataset with classes
map1 = left_join(moustique.mod, map, by = "nom.commune") %>%
  select(c(nom.commune, classe, geometry))
map1 = st_as_sf(map1)

# Joining discriminant (synthetic) variable datasets
mdo = socio.disc %>%
  left_join(sante.disc, by = "nom.commune") %>%
  left_join(hydrique.disc, by = "nom.commune") %>%
  left_join(moustique.disc, by = "nom.commune") 



######## Bayesian modeling of contact, waterborne, and arbovirus diseases #######
# Contact diseases
mdo$cas.contact = sante$cas.contact

d = mdo %>%  
  left_join(map, by = "nom.commune") 

map = st_as_sf(Mayotte) %>%
  select(-c(OBJECTID, codegeo, pop2007, pop2012)) %>%
  rename(nom.commune = 1) %>%
  mutate(nom.commune = c(
    "Dzaoudzi", "Pamandzi", "Acoua", "Mamoudzou", "Démbéni", 
    "Bouéni", "Kani-Kéli", "Chirongui", "Bandrélé", "Bandraboua", 
    "Koungou", "MTsangamouji", "Tsingoni", "Chiconi", "Ouangani", 
    "Sada", "MTsamboro"
  ))

# Estimating expected number of cases
E = expected(population = d$pop.totale,cases = d$cas.contact, n.strata =1)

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
# covars = setdiff(res_mat, "cas.contact")
covars = names(mdo[,-c(1,4,12)])

# Formula for modeling
formula1 = as.formula(paste0("cas.contact ~ ", 
                             paste(covars, collapse = " + "),
                             " + f(re_u, model = 'bym2', graph = g, scale.model = TRUE)"))

# Poisson model
res = inla(formula1, family = "poisson", data = map, E = E,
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

# Contact RR map
map_RR_contact = tm_shape(map) +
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
map_exc_contact = tm_shape(map) +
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


tmap_rr_exc_sig_contact = 
  tmap_arrange(
    map_RR_contact,
    map_exc_contact,
    map_sig,
    ncol = 2
  )



tmap_save(
  tmap_rr_exc_sig_contact,
  "Figure_RR_exc_contact.pdf",
  width = 270,
  height = 120,
  units = "mm",
  dpi = 600
)

######################################################
####### SMR calculation and visualization #######
map$SMR = map$cas.contact / map$E
# SMR map with tmap
map_SMR_contact = tm_shape(map) +
  tm_polygons(
    col = "SMR",        # color according to SMR
    palette = "Reds",   # red palette for visualizing risk
    border.col = "white",
    lwd = 0.3,
    title = "SMR"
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

# Saving figure 
tmap_save(
  map_SMR_contact,
  filename = "Figure_SMR_contact.pdf",
  width = 270,    # width in mm
  height = 120,   # height in mm
  units = "mm",
  dpi = 600
)

# Arboviruses
mdo = socio.disc %>%
  left_join(sante.disc, by = "nom.commune") %>%
  left_join(hydrique.disc, by = "nom.commune") %>%
  left_join(moustique.disc, by = "nom.commune") 

mdo$cas.moustique = sante$cas.moustique


map = st_as_sf(Mayotte) %>%
  select(-c(OBJECTID, codegeo, pop2007, pop2012)) %>%
  rename(nom.commune = 1) %>%
  mutate(nom.commune = c(
    "Dzaoudzi", "Pamandzi", "Acoua", "Mamoudzou", "Démbéni", 
    "Bouéni", "Kani-Kéli", "Chirongui", "Bandrélé", "Bandraboua", 
    "Koungou", "MTsangamouji", "Tsingoni", "Chiconi", "Ouangani", 
    "Sada", "MTsamboro"
  ))

d = mdo %>%  
  left_join(map, by = "nom.commune") 

# Estimating expected number of cases
E = expected(population = d$pop.totale,cases = d$cas.moustique, n.strata =1)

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
covars = names(mdo[,-c(1, 4, 12)])
# Formula for modeling
formula1 = as.formula(paste0("cas.moustique ~ ", 
                             paste(covars, collapse = " + "),
                             " + f(re_u, model = 'bym2', graph = g, scale.model = TRUE)"))

# Poisson model
res = inla(formula1, family = "poisson", data = map, E = E,
           control.predictor = list(compute = TRUE), scale = TRUE,
           control.compute = list(return.marginals.predictor = TRUE, waic = TRUE, dic = TRUE))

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

# Water RR map
map_RR_moustique = tm_shape(map) +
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
map_exc_moustique = tm_shape(map) +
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

tmap_rr_exc_sig_moustique = 
  tmap_arrange(
    map_RR_moustique,
    map_exc_moustique,
    map_sig,
    ncol = 2
  )

tmap_save(
  tmap_rr_exc_sig_moustique,
  "Figure_RR_exc_moustique.pdf",
  width = 270,
  height = 120,
  units = "mm",
  dpi = 600
)

######################################################
####### SMR calculation and visualization #######
map$SMR = map$cas.moustique / map$E
# SMR map with tmap
map_SMR_moustique = tm_shape(map) +
  tm_polygons(
    col = "SMR",        # color according to SMR
    palette = "Reds",   # red palette for visualizing risk
    border.col = "white",
    lwd = 0.3,
    title = "SMR"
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

# Saving figure
tmap_save(
  map_SMR_moustique,
  filename = "Figure_SMR_moustique.pdf",
  width = 270,    # width in mm
  height = 120,   # height in mm
  units = "mm",
  dpi = 600
)
######################################################




# Waterborne diseases 1 (malaria, typhoid, hepatitis, and leptospirosis)
mdo = socio.disc %>%
  left_join(sante.disc, by = "nom.commune") %>%
  left_join(hydrique.disc, by = "nom.commune") %>%
  left_join(moustique.disc, by = "nom.commune")


# Waterborne diseases 1
mdo$cas.hydrique1 = (sante$cas.palu + sante$cas.hydrique + sante$cas.hepa + sante$cas.lepto)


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
d$pop.totale = socio$pop.totale
E = expected(population = d$pop.totale, cases = d$cas.hydrique1, n.strata =1)
d$E = E

map = st_as_sf(d)
nb = poly2nb(map)
nb2INLA("map.adj", nb)
g = inla.read.graph("map.adj")

map$re_u = 1:nrow(map)
map$re_v = 1:nrow(map)

# covars = setdiff(res_mat, "cas.hydrique1")
covars = names(mdo[,-c(1, 4, 12)])
formula1 = as.formula(paste0("cas.hydrique1 ~ ",
                             paste(covars, collapse = " + "),
                             " + f(re_u, model='bym2', graph=g, scale.model=TRUE)"))

res = inla(formula1, family = "poisson", data = map, E = E,
           control.predictor = list(compute = TRUE), scale = TRUE,
           control.compute = list(return.marginals.predictor = TRUE, waic = TRUE, dic = TRUE))

# Fixed effects results
fixed_table = res$summary.fixed %>%
  as.data.frame() %>%
  select(mean, sd, `0.025quant`, `0.975quant`) %>%
  rename(Estimate = mean, `Std. Error` = sd, `2.5 %` = `0.025quant`, `97.5 %` = `0.975quant`) %>%
  mutate(across(where(is.numeric), ~round(., 3)))

kable(fixed_table, format = "latex", booktabs = TRUE, caption = "Fixed Effects from Bayesian Hierarchical Model")

# Relative risk and exceedance probabilities
map$RR <- res$summary.fitted.values[, "mean"]
map$LL <- res$summary.fitted.values[, "0.025quant"]
map$UL <- res$summary.fitted.values[, "0.975quant"]
c = 1
map$exc <- sapply(res$marginals.fitted.values, function(marg) 1 - inla.pmarginal(q = c, marginal = marg))

# RR and exceedance probability mapping
map_RR_hydrique1 <- tm_shape(map) +
  tm_polygons(col = "RR", palette = "Reds", border.col = "white", lwd = 0.3, title = "RR") +
  tm_text("nom.commune", size = 0.4, remove.overlap = TRUE) +
  tm_layout(legend.outside = TRUE, frame = TRUE, frame.lwd = 2, frame.col = "red")

map_exc_hydrique1 <- tm_shape(map) +
  tm_polygons(col = "exc", palette = "Reds", border.col = "white", lwd = 0.3, title = "P(RR > 1)") +
  tm_text("nom.commune", size = 0.4, remove.overlap = TRUE) +
  tm_layout(legend.outside = TRUE, frame = TRUE, frame.lwd = 2, frame.col = "red")

# ======= SMR ======= #
map$SMR <- map$cas.hydrique1 / map$E

map_SMR_hydrique1 <- tm_shape(map) +
  tm_polygons(col = "SMR", palette = "Reds", border.col = "white", lwd = 0.3, title = "SMR") +
  tm_text("nom.commune", size = 0.4, remove.overlap = TRUE) +
  tm_layout(legend.outside = TRUE, frame = TRUE, frame.lwd = 2, frame.col = "red")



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

tmap_rr_exc_sig_hydrique1 = 
  tmap_arrange(
    map_RR_hydrique1,
    map_exc_hydrique1,
    map_sig,
    
    ncol = 2
  )

tmap_save(
  tmap_rr_exc_sig_hydrique1,
  "Figure_RR_exc_hydrique1.pdf",
  width = 270,
  height = 120,
  units = "mm",
  dpi = 600
)

tmap_save(
  map_SMR_hydrique1,
  "Figure_SMR_hydrique1.pdf",
  width = 270,
  height = 120,
  units = "mm",
  dpi = 600
)