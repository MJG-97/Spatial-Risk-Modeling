# =============================================================================
# SUPPORTING INFORMATION: CONSTRUCTION OF MUNICIPAL DISCRIMINANT VARIABLES
# =============================================================================
# This script performs PCA and HCPC analyses for four sectors:
# 1. Sociodemographic sector
# 2. Health sector
# 3. Water-related sector
# 4. Vector-borne disease sector
# The resulting synthetic variables are standardized and combined into a final dataset.
# =============================================================================

# =============================================================================
# 1. LOADING REQUIRED PACKAGES
# =============================================================================

library(dplyr)
library(tibble)
library(sf)
library(FactoMineR)
library(tmap)
library(readr)

# Set tmap mode to static plotting
tmap_mode("plot")

# =============================================================================
# 2. LOADING DATASETS
# =============================================================================

# Sociodemographic sector dataset
socio <- read.csv("secteur-socio-demo.csv", check.names = FALSE, row.names = 1)

# Health sector dataset
sante <- read.csv("secteur-sante.csv", row.names = 1)

# Water-related sector dataset
hydrique <- read.csv("secteur-hydrique.csv", row.names = 1)

# Vector-borne disease sector dataset
moustique <- read.csv("secteur-moustique.csv", row.names = 1)

# =============================================================================
# 3. AUXILIARY FUNCTIONS
# =============================================================================

#' Rename axes from HCPC output
#' @param axecl A data frame containing axis descriptions from HCPC
#' @return A data frame with renamed axes
rename_axes <- function(axecl) {
  if (length(axecl$Dim) == 0 || all(axecl$Dim == "No data available in table")) {
    for (i in 1:length(axecl$Dim)) {
      axecl[i, 1] <- as.character(0)
    }
  } else {
    axecl$Dim <- gsub("Dim\\.", "", axecl$Dim)
    axecl$Dim <- as.character(axecl$Dim)
    axecl$Dim <- gsub(", ", ",", axecl$Dim)
  }
  return(axecl)
}

#' Create municipality map
#' @param data Data frame containing municipality data with class information
#' @param class_col Name of the column containing class assignments
#' @param title Title for the map
#' @param filename Output filename for the map
create_municipality_map <- function(data, class_col, title, filename) {
  
  # Load Mayotte shapefile
  Mayotte <- st_read("Mayotte/976_Commune.shp", 
                     options = "ENCODING=ISO-8859-1", 
                     quiet = TRUE)
  
  # Prepare map data
  map <- st_as_sf(Mayotte) %>%
    select(-c(OBJECTID, codegeo, pop2007, pop2012)) %>%
    rename(nom.commune = 1) %>%
    mutate(nom.commune = c(
      "Dzaoudzi", "Pamandzi", "Acoua", "Mamoudzou", "Démbéni",
      "Bouéni", "Kani-Kéli", "Chirongui", "Bandrélé", "Bandraboua",
      "Koungou", "MTsangamouji", "Tsingoni", "Chiconi", "Ouangani",
      "Sada", "MTsamboro"
    ))
  
  # Join with data
  map_joined <- left_join(data, map, by = "nom.commune") %>%
    select(c(nom.commune, all_of(class_col), geometry)) %>%
    st_as_sf()
  
  # Create map
  map_plot <- tm_shape(map_joined) +
    tm_polygons(
      col = class_col,
      palette = "Reds",
      border.col = "white",
      lwd = 0.3,
      title = "Class"
    ) +
    tm_text(
      "nom.commune",
      size = 0.4,
      remove.overlap = TRUE
    ) +
    tm_layout(
      legend.outside = TRUE,
      frame = TRUE,
      frame.lwd = 2,
      frame.col = "red",
      title = title
    )
  
  # Save map
  tmap_save(
    map_plot,
    filename,
    width = 270,
    height = 120,
    units = "mm",
    dpi = 600
  )
  
  return(map_plot)
}

# =============================================================================
# 4. SOCIODEMOGRAPHIC SECTOR ANALYSIS
# =============================================================================

cat("\n=== Sociodemographic Sector Analysis ===\n")

# 4.1 Principal Component Analysis
res.PCA.socio <- PCA(socio, ncp = 2, graph = FALSE)

# 4.2 Hierarchical Clustering on Principal Components
res.HCPC.socio <- HCPC(res.PCA.socio, nb.clust = 3, graph = FALSE, consol = FALSE)

# 4.3 Extract individual coordinates
ind.coord.socio <- data.frame(res.PCA.socio$ind$coord) %>%
  rownames_to_column("nom.commune")

# 4.4 Prepare dataset with coordinates and clusters
socio.mod <- socio %>%
  rownames_to_column("nom.commune") %>%
  left_join(ind.coord.socio, by = "nom.commune")

socio.mod$classe <- res.HCPC.socio$data.clust$clust

# 4.5 Extract axes describing each cluster
axecl1.socio <- data.frame(res.HCPC.socio$desc.axes[[2]]$`1`) %>%
  rownames_to_column("Dim") %>%
  rename_axes()

axecl2.socio <- data.frame(res.HCPC.socio$desc.axes[[2]]$`2`) %>%
  rownames_to_column("Dim") %>%
  rename_axes()

axecl3.socio <- data.frame(res.HCPC.socio$desc.axes[[2]]$`3`) %>%
  rownames_to_column("Dim") %>%
  rename_axes()

# 4.6 Add axes information to dataset
socio.mod$axe <- NA
for (i in 1:nrow(socio.mod)) {
  id <- socio.mod$classe[i]
  if (id == 1) {
    socio.mod$axe[i] <- paste(axecl1.socio$Dim, collapse = ", ")
  } else if (id == 2) {
    socio.mod$axe[i] <- paste(axecl2.socio$Dim, collapse = ", ")
  } else if (id == 3) {
    socio.mod$axe[i] <- paste(axecl3.socio$Dim, collapse = ", ")
  }
}

# 4.7 Extract and standardize discriminant variables
socio.disc <- socio.mod %>%
  select(nom.commune, Dim.1, Dim.2) %>%
  rename(vd.socio1 = Dim.1, vd.socio2 = Dim.2)

socio.disc$vd.socio1 <- scale(socio.disc$vd.socio1)
socio.disc$vd.socio2 <- scale(socio.disc$vd.socio2)

# 4.8 Create map
create_municipality_map(
  data = socio.mod,
  class_col = "classe",
  title = "Sociodemographic Profiles",
  filename = "map_socio_class.pdf"
)


# =============================================================================
# 5. HEALTH SECTOR ANALYSIS
# =============================================================================

# 5.1 Principal Component Analysis
res.PCA.sante <- PCA(sante, ncp = 2, graph = FALSE)

# 5.2 Hierarchical Clustering on Principal Components
res.HCPC.sante <- HCPC(res.PCA.sante, nb.clust = 4, graph = FALSE, consol = TRUE)

# 5.3 Extract individual coordinates
ind.coord.sante <- data.frame(res.PCA.sante$ind$coord) %>%
  rownames_to_column("nom.commune")

# 5.4 Prepare dataset with coordinates and clusters
sante.mod <- sante %>%
  rownames_to_column("nom.commune") %>%
  left_join(ind.coord.sante, by = "nom.commune")

sante.mod$classe <- res.HCPC.sante$data.clust$clust

# 5.5 Extract axes describing each cluster
axecl1.sante <- data.frame(res.HCPC.sante$desc.axes[[2]]$`1`) %>%
  rownames_to_column("Dim") %>%
  rename_axes()

axecl2.sante <- data.frame(res.HCPC.sante$desc.axes[[2]]$`2`) %>%
  rownames_to_column("Dim") %>%
  rename_axes()

axecl3.sante <- data.frame(res.HCPC.sante$desc.axes[[2]]$`3`) %>%
  rownames_to_column("Dim") %>%
  rename_axes()

axecl4.sante <- data.frame(res.HCPC.sante$desc.axes[[2]]$`4`) %>%
  rownames_to_column("Dim") %>%
  rename_axes()

# 5.6 Add axes information to dataset
sante.mod$axe <- NA
for (i in 1:nrow(sante.mod)) {
  id <- sante.mod$classe[i]
  if (id == 1) {
    sante.mod$axe[i] <- paste(axecl1.sante$Dim, collapse = ", ")
  } else if (id == 2) {
    sante.mod$axe[i] <- paste(axecl2.sante$Dim, collapse = ", ")
  } else if (id == 3) {
    sante.mod$axe[i] <- paste(axecl3.sante$Dim, collapse = ", ")
  } else if (id == 4) {
    sante.mod$axe[i] <- paste(axecl4.sante$Dim, collapse = ", ")
  }
}

# 5.7 Extract and standardize discriminant variables
sante.disc <- sante.mod %>%
  select(nom.commune, Dim.1, Dim.2) %>%
  rename(vd.sante1 = Dim.1, vd.sante2 = Dim.2)

sante.disc$vd.sante1 <- scale(sante.disc$vd.sante1)
sante.disc$vd.sante2 <- scale(sante.disc$vd.sante2)

# 5.8 Create map
create_municipality_map(
  data = sante.mod,
  class_col = "classe",
  title = "Health Profiles",
  filename = "map_sante_class.pdf"
)


# =============================================================================
# 6. WATER-RELATED SECTOR ANALYSIS
# =============================================================================

# Note: Municipality 13 (the 13th row) is treated as a supplementary individual
# in the PCA and is therefore excluded from the construction of HCPC clusters.
# Its principal component coordinates are calculated from the PCA and
# subsequently reintroduced into the dataset.

# 6.1 Principal Component Analysis with supplementary individual
res.PCA.hydrique <- PCA(hydrique, ncp = 3, graph = FALSE, ind.sup = 13)

# 6.2 Extract coordinates of supplementary individual (municipality 13)
coord13 <- data.frame(res.PCA.hydrique$ind$coord) %>%
  rownames_to_column("nom.commune") %>%
  slice(13)

# 6.3 Hierarchical Clustering on Principal Components (excluding supplementary individual)
res.HCPC.hydrique <- HCPC(res.PCA.hydrique, nb.clust = 4, graph = FALSE, consol = TRUE)

# 6.4 Extract individual coordinates (excluding supplementary individual)
ind.coord.hydrique <- data.frame(res.PCA.hydrique$ind$coord) %>%
  rownames_to_column("nom.commune")

# 6.5 Prepare dataset with coordinates and clusters
hydrique.mod <- hydrique[-13, ] %>%
  rownames_to_column("nom.commune") %>%
  left_join(ind.coord.hydrique, by = "nom.commune")

hydrique.mod$classe <- res.HCPC.hydrique$data.clust$clust

# 6.6 Reintroduce supplementary individual (municipality 13)
hydrique.mod13 <- hydrique[13, ] %>%
  rownames_to_column("nom.commune")

# Add coordinates of individual 13
hydrique.mod13$Dim.1 <- coord13$Dim.1
hydrique.mod13$Dim.2 <- coord13$Dim.2
hydrique.mod13$Dim.3 <- coord13$Dim.3

# Create special class for supplementary individual
hydrique.mod13$classe <- "special"

# Combine datasets
hydrique.mod <- bind_rows(hydrique.mod, hydrique.mod13)

# 6.7 Extract axes describing each cluster
axecl1.hydrique <- data.frame(res.HCPC.hydrique$desc.axes[[2]]$`1`) %>%
  rownames_to_column("Dim") %>%
  rename_axes()

axecl2.hydrique <- data.frame(res.HCPC.hydrique$desc.axes[[2]]$`2`) %>%
  rownames_to_column("Dim") %>%
  rename_axes()

axecl3.hydrique <- data.frame(res.HCPC.hydrique$desc.axes[[2]]$`3`) %>%
  rownames_to_column("Dim") %>%
  rename_axes()

axecl4.hydrique <- data.frame(res.HCPC.hydrique$desc.axes[[2]]$`4`) %>%
  rownames_to_column("Dim") %>%
  rename_axes()

# 6.8 Add axes information to dataset
hydrique.mod$axe <- NA
for (i in 1:nrow(hydrique.mod)) {
  id <- hydrique.mod$classe[i]
  if (id == 1) {
    hydrique.mod$axe[i] <- paste(axecl1.hydrique$Dim, collapse = ", ")
  } else if (id == 2) {
    hydrique.mod$axe[i] <- paste(axecl2.hydrique$Dim, collapse = ", ")
  } else if (id == 3) {
    hydrique.mod$axe[i] <- paste(axecl3.hydrique$Dim, collapse = ", ")
  } else if (id == 4) {
    hydrique.mod$axe[i] <- paste(axecl4.hydrique$Dim, collapse = ", ")
  } else if (id == "special") {
    hydrique.mod$axe[i] <- "Supplementary individual"
  }
}

# 6.9 Extract and standardize discriminant variables
hydrique.disc <- hydrique.mod %>%
  select(nom.commune, Dim.1, Dim.2, Dim.3) %>%
  rename(vd.hydrique1 = Dim.1, vd.hydrique2 = Dim.2, vd.hydrique3 = Dim.3)

hydrique.disc$vd.hydrique1 <- scale(hydrique.disc$vd.hydrique1)
hydrique.disc$vd.hydrique2 <- scale(hydrique.disc$vd.hydrique2)
hydrique.disc$vd.hydrique3 <- scale(hydrique.disc$vd.hydrique3)

# 6.10 Create map
create_municipality_map(
  data = hydrique.mod,
  class_col = "classe",
  title = "Water-Related Disease Profiles",
  filename = "map_hydrique_class.pdf"
)


# =============================================================================
# 7. VECTOR-BORNE DISEASE SECTOR ANALYSIS
# =============================================================================

cat("\n=== Vector-Borne Disease Sector Analysis ===\n")

# 7.1 Principal Component Analysis
res.PCA.moustique <- PCA(moustique, ncp = 2, graph = FALSE)

# 7.2 Hierarchical Clustering on Principal Components
res.HCPC.moustique <- HCPC(res.PCA.moustique, nb.clust = 3, graph = FALSE, consol = FALSE)

# 7.3 Extract individual coordinates
ind.coord.moustique <- data.frame(res.PCA.moustique$ind$coord) %>%
  rownames_to_column("nom.commune")

# 7.4 Prepare dataset with coordinates and clusters
moustique.mod <- moustique %>%
  rownames_to_column("nom.commune") %>%
  left_join(ind.coord.moustique, by = "nom.commune")

moustique.mod$classe <- res.HCPC.moustique$data.clust$clust

# 7.5 Extract axes describing each cluster
axecl1.moustique <- data.frame(res.HCPC.moustique$desc.axes[[2]]$`1`) %>%
  rownames_to_column("Dim") %>%
  rename_axes()

axecl2.moustique <- data.frame(res.HCPC.moustique$desc.axes[[2]]$`2`) %>%
  rownames_to_column("Dim") %>%
  rename_axes()

axecl3.moustique <- data.frame(res.HCPC.moustique$desc.axes[[2]]$`3`) %>%
  rownames_to_column("Dim") %>%
  rename_axes()

# 7.6 Add axes information to dataset
moustique.mod$axe <- NA
for (i in 1:nrow(moustique.mod)) {
  id <- moustique.mod$classe[i]
  if (id == 1) {
    moustique.mod$axe[i] <- paste(axecl1.moustique$Dim, collapse = ", ")
  } else if (id == 2) {
    moustique.mod$axe[i] <- paste(axecl2.moustique$Dim, collapse = ", ")
  } else if (id == 3) {
    moustique.mod$axe[i] <- paste(axecl3.moustique$Dim, collapse = ", ")
  }
}

# 7.7 Extract and standardize discriminant variables
moustique.disc <- moustique.mod %>%
  select(nom.commune, Dim.1, Dim.2) %>%
  rename(vd.moustique1 = Dim.1, vd.moustique2 = Dim.2)

moustique.disc$vd.moustique1 <- scale(moustique.disc$vd.moustique1)
moustique.disc$vd.moustique2 <- scale(moustique.disc$vd.moustique2)

# 7.8 Create map
create_municipality_map(
  data = moustique.mod,
  class_col = "classe",
  title = "Vector-Borne Disease Profiles",
  filename = "map_vector_class.pdf"
)


# =============================================================================
# 8. COMBINE ALL DISCRIMINANT VARIABLES
# =============================================================================

# Join all discriminant variable datasets
mdo <- socio.disc %>%
  left_join(sante.disc, by = "nom.commune") %>%
  left_join(hydrique.disc, by = "nom.commune") %>%
  left_join(moustique.disc, by = "nom.commune")
