
# Written by Micheletson Julien and Manting Wang
# ======= LOADING REQUIRED PACKAGES ======= #
rm(list = ls())
library(SpatialEpi)
library(readxl)
library(dplyr)
library(sf)
#library(Factoshiny)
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
library(cols4all)

tmap_mode("plot")

# A single INLA computation thread is sufficient for 17 municipalities and
# avoids automatic CPU-detection problems on some macOS installations.
inla.setOption(num.threads = "1:1")

# =============================================================================
# PUBLICATION-STYLE RISK-MAP FUNCTION
# =============================================================================

# The three panels are ordered from the model estimate to its interpretation:
# (a) posterior mean RR and (b) P(RR > 1) share the upper row, while
# (c) posterior classification spans the full lower row. The same breaks and
# colours are used for every disease group so the maps can be compared
# directly. Municipality names are printed only on the final, larger panel.

make_risk_figure <- function(
  map_data,
  filename,
  width_mm = 132,
  height_mm = 165
) {
  required_columns <- c("RR", "exc", "nom.commune")
  missing_columns <- setdiff(required_columns, names(map_data))

  if (length(missing_columns) > 0) {
    stop(
      "The following columns are required before plotting: ",
      paste(missing_columns, collapse = ", ")
    )
  }

  rr_labels <- c(
    "0.0-0.5", "0.5-1.0", "1.0-1.5",
    "1.5-2.0", "2.0-2.5", "2.5+"
  )
  exc_labels <- c(
    "0.0-0.2", "0.2-0.4", "0.4-0.6",
    "0.6-0.8", "0.8-1.0"
  )

  map_data <- map_data %>%
    mutate(
      risk_class = case_when(
        is.na(exc) ~ "Missing",
        exc > 0.80 ~ "High",
        exc < 0.20 ~ "Low",
        TRUE       ~ "Inconclusive"
      ),
      rr_group = as.character(cut(
        RR,
        breaks = c(-Inf, 0.5, 1, 1.5, 2, 2.5, Inf),
        labels = rr_labels,
        right = FALSE
      )),
      exc_group = as.character(cut(
        exc,
        breaks = c(-Inf, 0.2, 0.4, 0.6, 0.8, Inf),
        labels = exc_labels,
        right = FALSE
      )),
      rr_group = if_else(is.na(rr_group), "Missing", rr_group),
      exc_group = if_else(is.na(exc_group), "Missing", exc_group),
      rr_group = factor(rr_group, levels = c(rr_labels, "Missing")),
      exc_group = factor(exc_group, levels = c(exc_labels, "Missing")),
      risk_class = factor(
        risk_class,
        levels = c("Low", "Inconclusive", "High", "Missing")
      ),
      panel_rr = "(a) Posterior mean RR",
      panel_exc = "(b) Exceedance probability",
      panel_class = "(c) Risk classification"
    )

  rr_colours <- c(
    "0.0-0.5" = "#2166AC",
    "0.5-1.0" = "#67A9CF",
    "1.0-1.5" = "#D1E5F0",
    "1.5-2.0" = "#FDDBC7",
    "2.0-2.5" = "#EF8A62",
    "2.5+" = "#B2182B",
    "Missing" = "#BDBDBD"
  )
  exc_colours <- c(
    "0.0-0.2" = "#FFFFB2",
    "0.2-0.4" = "#FECC5C",
    "0.4-0.6" = "#FD8D3C",
    "0.6-0.8" = "#F03B20",
    "0.8-1.0" = "#BD0026",
    "Missing" = "#BDBDBD"
  )
  risk_colours <- c(
    "Low" = "#4575B4",
    "Inconclusive" = "#D9D9D9",
    "High" = "#D73027",
    "Missing" = "#BDBDBD"
  )

  common_theme <- ggplot2::theme_void(base_family = "Helvetica") +
    ggplot2::theme(
      strip.background = ggplot2::element_rect(
        fill = "grey85",
        colour = "grey35",
        linewidth = 0.4
      ),
      strip.text = ggplot2::element_text(
        size = 8,
        margin = ggplot2::margin(t = 1.5, b = 1.5)
      ),
      plot.margin = ggplot2::margin(2, 5, 2, 5),
      legend.title = ggplot2::element_text(size = 7.5),
      legend.text = ggplot2::element_text(size = 6.5),
      legend.key.height = grid::unit(3.6, "mm"),
      legend.key.width = grid::unit(5.5, "mm"),
      legend.spacing.x = grid::unit(1.0, "mm"),
      legend.margin = ggplot2::margin(1, 2, 1, 2),
      legend.box.background = ggplot2::element_rect(
        colour = "grey45",
        fill = "white",
        linewidth = 0.35
      )
    )

  rr_map <- ggplot2::ggplot(map_data) +
    ggplot2::geom_sf(
      ggplot2::aes(fill = rr_group),
      colour = "grey70",
      linewidth = 0.25
    ) +
    ggplot2::scale_fill_manual(
      values = rr_colours,
      drop = TRUE,
      name = "RR"
    ) +
    ggplot2::coord_sf(datum = NA, expand = FALSE) +
    ggplot2::facet_wrap(ggplot2::vars(panel_rr)) +
    ggplot2::guides(
      fill = ggplot2::guide_legend(
        ncol = 1,
        byrow = TRUE,
        title.position = "top",
        title.hjust = 0
      )
    ) +
    common_theme +
    ggplot2::theme(
      legend.position = "right",
      legend.box.just = "top",
      legend.box.margin = ggplot2::margin(t = 12)
    )

  probability_map <- ggplot2::ggplot(map_data) +
    ggplot2::geom_sf(
      ggplot2::aes(fill = exc_group),
      colour = "grey70",
      linewidth = 0.25
    ) +
    ggplot2::scale_fill_manual(
      values = exc_colours,
      drop = TRUE,
      name = "P(RR > 1)"
    ) +
    ggplot2::coord_sf(datum = NA, expand = FALSE) +
    ggplot2::facet_wrap(ggplot2::vars(panel_exc)) +
    ggplot2::guides(
      fill = ggplot2::guide_legend(
        ncol = 1,
        byrow = TRUE,
        title.position = "top",
        title.hjust = 0
      )
    ) +
    common_theme +
    ggplot2::theme(
      legend.position = "right",
      legend.box.just = "top",
      legend.box.margin = ggplot2::margin(t = 12)
    )

  classification_map <- ggplot2::ggplot(map_data) +
    ggplot2::geom_sf(
      ggplot2::aes(fill = risk_class),
      colour = "grey60",
      linewidth = 0.3
    ) +
    ggplot2::geom_sf_text(
      ggplot2::aes(label = nom.commune),
      fun.geometry = sf::st_point_on_surface,
      size = 2.2,
      check_overlap = TRUE
    ) +
    ggplot2::scale_fill_manual(
      values = risk_colours,
      drop = TRUE,
      name = "Classification"
    ) +
    ggplot2::coord_sf(datum = NA, expand = FALSE) +
    ggplot2::facet_wrap(ggplot2::vars(panel_class)) +
    common_theme +
    ggplot2::theme(
      legend.position = "right",
      legend.box.just = "top",
      legend.box.margin = ggplot2::margin(t = 12),
      legend.title = ggplot2::element_text(size = 8),
      legend.text = ggplot2::element_text(size = 7)
    )

  top_row <- gridExtra::arrangeGrob(
    rr_map,
    grid::nullGrob(),
    probability_map,
    ncol = 3,
    widths = c(1, 0.06, 1)
  )

  bottom_row <- gridExtra::arrangeGrob(
    grid::nullGrob(),
    classification_map,
    grid::nullGrob(),
    ncol = 3,
    # The classification legend is wider, so its container is slightly wider
    # to keep the three actual map areas visually equal in size.
    widths = c(0.23, 0.54, 0.23)
  )

  combined_map <- gridExtra::arrangeGrob(
    top_row,
    bottom_row,
    ncol = 1,
    heights = c(0.50, 0.50)
  )

  grDevices::pdf(
    file = filename,
    width = width_mm / 25.4,
    height = height_mm / 25.4,
    family = "Helvetica",
    useDingbats = FALSE
  )
  grid::grid.newpage()
  grid::grid.draw(combined_map)
  grDevices::dev.off()

  invisible(combined_map)
}

# Standalone standardized morbidity ratio map. The legend is placed in a
# dedicated area to the right, so it never covers the municipality polygons.
make_smr_figure <- function(
  map_data,
  filename,
  width_mm = 132,
  height_mm = 115
) {
  if (!"SMR" %in% names(map_data)) {
    stop("The SMR column must be created before plotting.")
  }

  smr_map <- tm_shape(map_data) +
    tm_polygons(
      fill = "SMR",
      fill.scale = tm_scale_intervals(
        style = "pretty",
        values = "brewer.yl_or_rd",
        value.na = "#BDBDBD",
        label.na = "Missing"
      ),
      fill.legend = tm_legend(
        title = "SMR",
        orientation = "portrait",
        position = tm_pos_out("right", "center"),
        title.size = 0.9,
        text.size = 0.8,
        frame = TRUE,
        bg = TRUE,
        bg.color = "white"
      ),
      col = "white",
      lwd = 0.5
    ) +
    tm_text(
      "nom.commune",
      size = 0.45,
      remove.overlap = TRUE
    ) +
    tm_layout(
      frame = FALSE,
      bg.color = "white",
      outer.bg.color = "white",
      inner.margins = c(0.02, 0.02, 0.02, 0.02),
      outer.margins = c(0.01, 0.01, 0.01, 0.01)
    )

  tmap_save(
    smr_map,
    filename = filename,
    width = width_mm,
    height = height_mm,
    units = "mm",
    dpi = 600
  )

  invisible(smr_map)
}

# install.packages(
#   "INLA",
#   repos = c(
#     getOption("repos"),
#     INLA = "https://inla.r-inla-download.org/R/stable"
#   ),
#   dependencies = TRUE
# )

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
  select(mean, `0.025quant`, `0.975quant`) %>%
  rename(
    `Posterior mean` = mean,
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
rr_threshold <- 1
map$exc = sapply(res$marginals.fitted.values,
                 FUN = function(marg){
                   1 - inla.pmarginal(q = rr_threshold, marginal = marg)
                 })

# Publication-style three-panel map
figure_contact <- make_risk_figure(
  map_data = map,
  filename = "Figure_RR_exc_contact.pdf"
)

print(figure_contact)

######################################################
####### SMR calculation and visualization #######
map$SMR = map$cas.contact / map$E
# The helper reserves a separate right-hand column for the legend.
map_SMR_contact <- make_smr_figure(
  map_data = map,
  filename = "Figure_SMR_contact.pdf"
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
  select(mean, `0.025quant`, `0.975quant`) %>%
  rename(
    `Posterior mean` = mean,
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
rr_threshold <- 1
map$exc = sapply(res$marginals.fitted.values,
                 FUN = function(marg){
                   1 - inla.pmarginal(q = rr_threshold, marginal = marg)
                 })

# Publication-style three-panel map
figure_moustique <- make_risk_figure(
  map_data = map,
  filename = "Figure_RR_exc_moustique.pdf"
)

print(figure_moustique)

######################################################
####### SMR calculation and visualization #######
map$SMR = map$cas.moustique / map$E
# The helper reserves a separate right-hand column for the legend.
map_SMR_moustique <- make_smr_figure(
  map_data = map,
  filename = "Figure_SMR_moustique.pdf"
)
######################################################




# Waterborne diseases 1 (malaria, typhoid, hepatitis, and leptospirosis)
mdo = socio.disc %>%
  left_join(sante.disc, by = "nom.commune") %>%
  left_join(hydrique.disc, by = "nom.commune") %>%
  left_join(moustique.disc, by = "nom.commune")


# Waterborne diseases 1
mdo$cas.hydrique1 = (sante$cas.hydrique + sante$cas.hepa + sante$cas.lepto)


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
  select(mean, `0.025quant`, `0.975quant`) %>%
  rename(
    `Posterior mean` = mean,
    `2.5 %` = `0.025quant`,
    `97.5 %` = `0.975quant`
  ) %>%
  mutate(across(where(is.numeric), ~round(., 3)))

kable(fixed_table, format = "latex", booktabs = TRUE, caption = "Fixed Effects from Bayesian Hierarchical Model")

# Relative risk and exceedance probabilities
map$RR <- res$summary.fitted.values[, "mean"]
map$LL <- res$summary.fitted.values[, "0.025quant"]
map$UL <- res$summary.fitted.values[, "0.975quant"]
rr_threshold <- 1
map$exc <- sapply(
  res$marginals.fitted.values,
  function(marg) {
    1 - inla.pmarginal(q = rr_threshold, marginal = marg)
  }
)

# ======= SMR ======= #
map$SMR <- map$cas.hydrique1 / map$E
map_SMR_hydrique1 <- make_smr_figure(
  map_data = map,
  filename = "Figure_SMR_hydrique1.pdf"
)

# Publication-style three-panel map
figure_hydrique1 <- make_risk_figure(
  map_data = map,
  filename = "Figure_RR_exc_hydrique1.pdf"
)

print(figure_hydrique1)
