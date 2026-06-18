# Spatial Epidemiology of Infectious Diseases in Mayotte
##  Overview

This repository contains the complete R code for a spatial epidemiological study investigating the distribution and risk factors of infectious diseases across the 17 communes of Mayotte, a French overseas department in the Indian Ocean. The analysis integrates multivariate statistical methods with Bayesian spatial modeling to identify disease hotspots and associated risk factors.

##  Study Area

Mayotte is an archipelago in the Indian Ocean between Madagascar and Mozambique. The study covers all 17 communes, providing comprehensive spatial coverage of the territory.

## 📊 Data Sources

The analysis integrates data from four key sectors:

| Sector | File | Description |
|--------|------|-------------|
| Socio-demographic | `secteur-socio-demo.csv` | Population characteristics, socioeconomic indicators |
| Health | `secteur-sante.csv` | Disease case counts (contact, waterborne, arboviruses) |
| Water | `secteur-hydrique.csv` | Water infrastructure and access indicators |
| Arbovirus | `secteur-moustique.csv` | Vector-related environmental factors |

###  Data Availability

**The datasets are NOT included in this repository** due to confidentiality and privacy restrictions. The data were obtained from the Mayotte Regional Health Agency (ARS Mayotte) and contain sensitive health information.

**To request access to the data:**
- Contact the Mayotte Regional Health Agency (ARS Mayotte) for official data access
- Data will be shared only under appropriate data usage agreements and for legitimate research purposes

##  Methodology

### 1. Dimension Reduction & Clustering
- **Principal Component Analysis (PCA)** applied to each sector using `FactoMineR` and `Factoshiny`
- **Hierarchical Clustering on Principal Components (HCPC)** to identify homogeneous groups of communes
- Extraction and standardization of discriminant variables for each cluster

### 2. Spatial Data Preparation
- Shapefile processing using `sf` package
- Neighborhood matrix construction with `spdep`
- Expected cases calculation via indirect standardization using `SpatialEpi`

### 3. Bayesian Spatial Modeling
- **INLA (Integrated Nested Laplace Approximations)** for fast Bayesian inference
- **BYM2 spatial model** (Besag-York-Mollié) with commune-level neighborhood structure
- **Poisson likelihood** for disease count modeling
- Estimation of:
  - Relative Risks (RR) with 95% Credible Intervals
  - Exceedance probabilities P(RR > 1)

### 4. Visualization
- Static mapping using `tmap`
- Risk maps showing RR distribution and exceedance probabilities
- Significance classification (High/Low/Not significant)


### 5. References
@article{Julian_Besag,
title = {Bayesian image restoration, with two applications in spatial statistics},
	volume = {43},
	copyright = {1990 Kluwer Academic Publisher},
	issn = {1572-9052},
	url = {https://link.springer.com/article/10.1007/BF00116466},
	doi = {10.1007/BF00116466},
	abstract = {There has been much recent interest in Bayesian image analysis, including such topics as removal of blur and noise, detection of object boundaries, classification of textures, and reconstruction of two- or three-dimensional scenes from noisy lower-dimensional views. Perhaps the most straightforward task is that of image restoration, though it is often suggested that this is an area of relatively minor practical importance. The present paper argues the contrary, since many problems in the analysis of spatial data can be interpreted as problems of image restoration. Furthermore, the amounts of data involved allow routine use of computer intensive methods, such as the Gibbs sampler, that are not yet practicable for conventional images. Two examples are given, one in archeology, the other in epidemiology. These are preceded by a partial review of pixel-based Bayesian image analysis.},
	language = {en},
	number = {1},
	journal = {Annals of the Institute of Statistical Mathematics},
	author = {Besag, Julian and York, Jeremy and Mollié, Annie},
	month = mar,
	year = {1991},
	note = {Company: Springer
Distributor: Springer
Institution: Springer
Label: Springer
Number: 1
Publisher: Kluwer Academic Publishers},
	pages = {1--20},
}


@book{Boreux,
	address = {Paris},
	title = {Pratique du calcul bayésien},
	copyright = {http://www.springer.com/tdm},
	url = {http://link.springer.com/10.1007/978-2-287-99667-2},
	language = {fr},
	publisher = {Springer},
	author = {Boreux, Jean-Jacques and Parent, \'Eric and Bernier, Jacques},
	year = {2010},
	doi = {10.1007/978-2-287-99667-2},
	keywords = {décision en avenir incertain, gestion de l'environnement, Inférence bayésienne, information, modélisation statistique, Observable, risque},
}

@book{Parent,
	address = {Paris},
	series = {Statistique et probabilités appliquées},
	title = {Le raisonnement bayésien},
	copyright = {http://www.springer.com/tdm},
	isbn = {978-2-287-33906-6},
	url = {http://link.springer.com/10.1007/978-2-287-33907-3},
	language = {fr},
	publisher = {Springer},
	author = {Parent, \'Eric and Bernier, Jacques},
	year = {2007},
	doi = {10.1007/978-2-287-33907-3},
	keywords = {algorithms, décision, Inférence bayésienne, information, méthodes de Monte Carlo par Chaines de Markov, modélisation statistique, risque, Simulation},
}

@article{Lindgren,
	title = {Bayesian {Spatial} {Modelling} with {R}-{INLA}},
	volume = {63},
	copyright = {Copyright (c) 2013 Finn Lindgren, Håvard Rue},
	issn = {1548-7660},
	url = {https://doi.org/10.18637/jss.v063.i19},
	doi = {10.18637/jss.v063.i19},
	abstract = {The principles behind the interface to continuous domain spatial models in the RINLA software package for R are described. The integrated nested Laplace approximation (INLA) approach proposed by Rue, Martino, and Chopin (2009) is a computationally effective alternative to MCMC for Bayesian inference. INLA is designed for latent Gaussian models, a very wide and flexible class of models ranging from (generalized) linear mixed to spatial and spatio-temporal models. Combined with the stochastic partial differential equation approach (SPDE, Lindgren, Rue, and Lindström 2011), one can accommodate all kinds of geographically referenced data, including areal and geostatistical ones, as well as spatial point process data. The implementation interface covers stationary spatial models, non-stationary spatial models, and also spatio-temporal models, and is applicable in epidemiology, ecology, environmental risk assessment, as well as general geostatistics.},
	language = {en},
	journal = {Journal of Statistical Software},
	author = {Lindgren, Finn and Rue, Håvard},
	month = feb,
	year = {2015},
	pages = {1--25},
	file = {Texte intégral:C\:\\Users\\miche\\Zotero\\storage\\6WIZZ7VQ\\Lindgren et Rue - 2015 - Bayesian Spatial Modelling with R-INLA.pdf:application/pdf},
}

@article{Pavani,
	title = {Joint spatial modeling of the risks of co-circulating mosquito-borne diseases in {Ceará}, {Brazil}},
	volume = {47},
	issn = {1877-5845},
	url = {https://www.sciencedirect.com/science/article/pii/S1877584523000539},
	doi = {10.1016/j.sste.2023.100616},
	abstract = {Mosquito-borne diseases such as dengue and chikungunya have been co-circulating in the Americas, causing great damage to the population. In 2021, for instance, almost 1.5 million cases were reported on the continent, being Brazil the responsible for most of them. Even though they are transmitted by the same mosquito, it remains unclear whether there exists a relationship between both diseases. In this paper, we model the geographic distributions of dengue and chikungunya over the years 2016 to 2021 in the Brazilian state of Ceará. We use a Bayesian hierarchical spatial model for the joint analysis of two arboviruses that includes spatial covariates as well as specific and shared spatial effects that take into account the potential autocorrelation between the two diseases. Our findings allow us to identify areas with high risk of one or both diseases. Only 7\% of the areas present high relative risk for both diseases, which suggests a competition between viruses. This study advances the understanding of the geographic patterns and the identification of risk factors of dengue and chikungunya being able to help health decision-making.},
	journal = {Spatial and Spatio-temporal Epidemiology},
	author = {Pavani, Jessica and Bastos, Leonardo S. and Moraga, Paula},
	month = nov,
	year = {2023},
	keywords = {Bayesian inference, Chikungunya fever, Dengue fever, Disease mapping, INLA, Spatial modeling},
	pages = {100616},
	file = {ScienceDirect Full Text PDF:C\:\\Users\\miche\\Zotero\\storage\\LSWKMVMX\\Pavani et al. - 2023 - Joint spatial modeling of the risks of co-circulating mosquito-borne diseases in Ceará, Brazil.pdf:application/pdf;ScienceDirect Snapshot:C\:\\Users\\miche\\Zotero\\storage\\BN2AX3BE\\S1877584523000539.html:text/html},
}

@book{KevinRoss,
	title = {An {Introduction} to {Bayesian} {Reasoning} and {Methods}},
	url = {https://bookdown.org/kevin_davisross/bayesian-reasoning-and-methods/},
	abstract = {This textbook presents an introduction to Bayesian reasoning and methods},
	author = {Ross, Kevin},
	file = {Snapshot:C\:\\Users\\miche\\Zotero\\storage\\RL9M2NJA\\bayesian-reasoning-and-methods.html:text/html},
    publisher = {.},
    year = {.}
}

@misc{vaissie_factoshiny_2025,
	title = {Factoshiny: {Perform} {Factorial} {Analysis} from '{FactoMineR}' with a {Shiny} {Application}},
	copyright = {GPL-2 {\textbar} GPL-3 [expanded from: GPL (≥ 2)]},
	shorttitle = {Factoshiny},
	url = {https://cran.r-project.org/web/packages/Factoshiny/index.html},
	abstract = {Perform factorial analysis with a menu and draw graphs interactively thanks to 'FactoMineR' and a Shiny application.},
	author = {Vaissie, Pauline and Monge, Astrid and Husson, Francois},
	month = jan,
	year = {2025},
}


@book{gelman_bayesian_2013,
	title = {Bayesian {Data} {Analysis}, {Third} {Edition}},
	isbn = {978-1-4398-4095-5},
	abstract = {Now in its third edition, this classic book is widely considered the leading text on Bayesian methods, lauded for its accessible, practical approach to analyzing data and solving research problems. Bayesian Data Analysis, Third Edition continues to take an applied approach to analysis using up-to-date Bayesian methods. The authors—all leaders in the statistics community—introduce basic concepts from a data-analytic perspective before presenting advanced methods. Throughout the text, numerous worked examples drawn from real applications and research emphasize the use of Bayesian inference in practice. New to the Third Edition   Four new chapters on nonparametric modeling Coverage of weakly informative priors and boundary-avoiding priors Updated discussion of cross-validation and predictive information criteria Improved convergence monitoring and effective sample size calculations for iterative simulation Presentations of Hamiltonian Monte Carlo, variational Bayes, and expectation propagation New and revised software code   The book can be used in three different ways. For undergraduate students, it introduces Bayesian inference starting from first principles. For graduate students, the text presents effective current approaches to Bayesian modeling and computation in statistics and related fields. For researchers, it provides an assortment of Bayesian methods in applied statistics. Additional materials, including data sets used in the examples, solutions to selected exercises, and software instructions, are available on the book’s web page.},
	language = {en},
	publisher = {CRC Press},
	author = {Gelman, Andrew and Carlin, John B. and Stern, Hal S. and Dunson, David B. and Vehtari, Aki and Rubin, Donald B.},
	month = nov,
	year = {2013},
	note = {Google-Books-ID: ZXL6AQAAQBAJ},
	keywords = {Computers / Mathematical \& Statistical Software, Mathematics / Probability \& Statistics / General, Psychology / Research \& Methodology},
}


@book{lawson_bayesian_2018,
	address = {New York},
	edition = {3},
	title = {Bayesian {Disease} {Mapping}: {Hierarchical} {Modeling} in {Spatial} {Epidemiology}, {Third} {Edition}},
	isbn = {978-1-351-27176-9},
	shorttitle = {Bayesian {Disease} {Mapping}},
	abstract = {Since the publication of the second edition, many new Bayesian tools and methods have been developed for space-time data analysis, the predictive modeling of health outcomes, and other spatial biostatistical areas. Exploring these new developments, Bayesian Disease Mapping: Hierarchical Modeling in Spatial Epidemiology, Third Edition provides an up-to-date, cohesive account of the full range of Bayesian disease mapping methods and applications. 
In addition to the new material, the book also covers more conventional areas such as relative risk estimation, clustering, spatial survival analysis, and longitudinal analysis. After an introduction to Bayesian inference, computation, and model assessment, the text focuses on important themes, including disease map reconstruction, cluster detection, regression and ecological analysis, putative hazard modeling, analysis of multiple scales and multiple diseases, spatial survival and longitudinal studies, spatiotemporal methods, and map surveillance. It shows how Bayesian disease mapping can yield significant insights into georeferenced health data. 
The target audience for this text is public health specialists, epidemiologists, and biostatisticians who need to work with geo-referenced health data.},
	publisher = {Chapman and Hall/CRC},
	author = {Lawson, Andrew B.},
	month = may,
	year = {2018},
	doi = {10.1201/9781351271769},
}

@book{Moraga_P,
	address = {New York},
	title = {Geospatial {Health} {Data}: {Modeling} and {Visualization} with {R}-{INLA} and {Shiny}},
	isbn = {978-0-429-34182-3},
	shorttitle = {Geospatial {Health} {Data}},
	abstract = {Geospatial health data are essential to inform public health and policy. These data can be used to quantify disease burden, understand geographic and temporal patterns, identify risk factors, and measure inequalities. Geospatial Health Data: Modeling and Visualization with R-INLA and Shiny describes spatial and spatio-temporal statistical methods and visualization techniques to analyze georeferenced health data in R. The book covers the following topics:


Manipulating and transforming point, areal, and raster data,


Bayesian hierarchical models for disease mapping using areal and geostatistical data,


Fitting and interpreting spatial and spatio-temporal models with the integrated nested Laplace approximation (INLA) and the stochastic partial differential equation (SPDE) approaches,


Creating interactive and static visualizations such as disease maps and time plots,


Reproducible R Markdown reports, interactive dashboards, and Shiny web applications that facilitate the communication of insights to collaborators and policymakers.

The book features fully reproducible examples of several disease and environmental applications using real-world data such as malaria in The Gambia, cancer in Scotland and USA, and air pollution in Spain. Examples in the book focus on health applications, but the approaches covered are also applicable to other fields that use georeferenced data including epidemiology, ecology, demography or criminology. The book provides clear descriptions of the R code for data importing, manipulation, modelling, and visualization, as well as the interpretation of the results. This ensures contents are fully reproducible and accessible for students, researchers and practitioners.},
	publisher = {Chapman and Hall/CRC},
	author = {Moraga, Paula},
	month = nov,
	year = {2019},
	doi = {10.1201/9780429341823},
}

@book{Gomez,
	address = {New York},
	title = {Bayesian inference with {INLA}},
	isbn = {978-1-315-17558-4},
	abstract = {The integrated nested Laplace approximation (INLA) is a recent computational method that can fit Bayesian models in a fraction of the time required by typical Markov chain Monte Carlo (MCMC) methods. INLA focuses on marginal inference on the model parameters of latent Gaussian Markov random fields models and exploits conditional independence properties in the model for computational speed.

Bayesian Inference with INLA provides a description of INLA and its associated R package for model fitting. This book describes the underlying methodology as well as how to fit a wide range of models with R. Topics covered include generalized linear mixed-effects models, multilevel models, spatial and spatio-temporal models, smoothing methods, survival analysis, imputation of missing values, and mixture models. Advanced features of the INLA package and how to extend the number of priors and latent models available in the package are discussed. All examples in the book are fully reproducible and datasets and R code are available from the book website.

This book will be helpful to researchers from different areas with some background in Bayesian inference that want to apply the INLA method in their work. The examples cover topics on biostatistics, econometrics, education, environmental science, epidemiology, public health, and the social sciences.},
	publisher = {Chapman and Hall/CRC},
	author = {Gomez-Rubio, Virgilio},
	month = feb,
	year = {2020},
	doi = {10.1201/9781315175584},
}

@book{gaetan_modelisation_2008,
	address = {Berlin, Heidelberg},
	title = {Modélisation et statistique spatiales},
	isbn = {978-3-540-79225-3},
	abstract = {Modèle spatial du second ordre et géostatistique.- Champ de Gibbs-Markov sur réseau.- Processus ponctuels spatiaux.- Simulation des modèles spatiaux.- Statistique des modèles spatiaux.},
	language = {Français},
	publisher = {Springer},
	author = {Gaetan, Carlo and Guyon, Xavier},
	year = {2008},
}

@article{morris_bayesian_2019,
	title = {Bayesian hierarchical spatial models: {Implementing} the {Besag} {York} {Mollié} model in stan},
	volume = {31},
	issn = {1877-5853},
	shorttitle = {Bayesian hierarchical spatial models},
	doi = {10.1016/j.sste.2019.100301},
	abstract = {This report presents a new implementation of the Besag-York-Mollié (BYM) model in Stan, a probabilistic programming platform which does full Bayesian inference using Hamiltonian Monte Carlo (HMC). We review the spatial auto-correlation models used for areal data and disease risk mapping, and describe the corresponding Stan implementations. We also present a case study using Stan to fit a BYM model for motor vehicle crashes injuring school-age pedestrians in New York City from 2005 to 2014 localized to census tracts. Stan efficiently fit our multivariable BYM model having a large number of observations (n=2095 census tracts) with small outcome counts {\textless} 10 in the majority of tracts. Our findings reinforced that neighborhood income and social fragmentation are significant correlates of school-age pedestrian injuries. We also observed that nationally-available census tract estimates of commuting methods may serve as a useful indicator of underlying pedestrian densities.},
	language = {eng},
	journal = {Spatial and Spatio-Temporal Epidemiology},
	author = {Morris, Mitzi and Wheeler-Martin, Katherine and Simpson, Dan and Mooney, Stephen J. and Gelman, Andrew and DiMaggio, Charles},
	month = nov,
	year = {2019},
	pmid = {31677766},
	pmcid = {PMC6830524},
	keywords = {Accidents, Traffic, Bayes Theorem, Bayesian inference, Besag-York-Mollié model, Humans, Intrinsic conditional auto-regressive model, Models, Statistical, New York City, Pedestrian injuries, Probabilistic programming, Spatial Analysis, Stan},
	pages = {100301},
}


@misc{yartsev_standardised_nodate,
	title = {The {Standardised} {Mortality} {Ratio} ({SMR}) {\textbar} {Deranged} {Physiology}},
	url = {https://derangedphysiology.com/main/required-reading/decision-making/Chapter-213/standardised-mortality-ratio-smr},
	abstract = {At a basic level, the SMR is a measure of how good your unit is at preventing acute illnesses from killing patients. This seems like an important metric, and},
	language = {en},
	urldate = {2026-02-26},
	author = {Yartsev, Alex},
    year = {.}
}

@article{peterson_adjustment_2015,
	title = {Adjustment of lifetime risks of space radiation-induced cancer by the healthy worker effect and cancer misclassification},
	volume = {1},
	issn = {2405-8440},
	url = {https://www.sciencedirect.com/science/article/pii/S2405844015302942},
	doi = {10.1016/j.heliyon.2015.e00048},
	abstract = {Background. The healthy worker effect (HWE) is a source of bias in occupational studies of mortality among workers caused by use of comparative disease rates based on public data, which include mortality of unhealthy members of the public who are screened out of the workplace. For the US astronaut corp, the HWE is assumed to be strong due to the rigorous medical selection and surveillance. This investigation focused on the effect of correcting for HWE on projected lifetime risk estimates for radiation-induced cancer mortality and incidence. Methods. We performed radiation-induced cancer risk assessment using Poisson regression of cancer mortality and incidence rates among Hiroshima and Nagasaki atomic bomb survivors. Regression coefficients were used for generating risk coefficients for the excess absolute, transfer, and excess relative models. Excess lifetime risks (ELR) for radiation exposure and baseline lifetime risks (BLR) were adjusted for the HWE using standardized mortality ratios (SMR) for aviators and nuclear workers who were occupationally exposed to ionizing radiation. We also adjusted lifetime risks by cancer mortality misclassification among atomic bomb survivors. Results. For all cancers combined (“Nonleukemia”), the effect of adjusting the all-cause hazard rate by the simulated quantiles of the all-cause SMR resulted in a mean difference (not percent difference) in ELR of 0.65\% and mean difference of 4\% for mortality BLR, and mean change of 6.2\% in BLR for incidence. The effect of adjusting the excess (radiation-induced) cancer rate or baseline cancer hazard rate by simulated quantiles of cancer-specific SMRs resulted in a mean difference of −1.2\% in the all-cancer mortality ELR and mean difference of −6.4\% in the mortality BLR. Whereas for incidence, the effect of adjusting by cancer-specific SMRs resulted in a mean change of −14.4\% for the all-cancer BLR. Only cancer mortality risks were adjusted by simulated quantiles for misclassification, and results indicate a mean change of 1.1\% for all-cancer mortality ELR, while the mean change in the all-cancer PC was approximately 4\% for males and 6\% for females. Conclusions. The typical life table approach for projecting lifetime risk of radiation-induced cancer mortality and incidence for astronauts and radiation workers can be improved by adjusting for HWE while simulating the uncertainty of input rates, input excess risk coefficients, and bias correction factors during multiple Monte Carlo realizations of the life table.},
	number = {4},
	urldate = {2026-02-26},
	journal = {Heliyon},
	author = {Peterson, Leif E. and Kovyrshina, Tatiana},
	month = dec,
	year = {2015},
	keywords = {Epidemiology of cancer, Mathematical simulation, Radiation biology},
	pages = {e00048},
	file = {Full Text PDF:C\:\\Users\\miche\\Zotero\\storage\\NVVIS56F\\Peterson et Kovyrshina - 2015 - Adjustment of lifetime risks of space radiation-induced cancer by the healthy worker effect and canc.pdf:application/pdf;ScienceDirect Snapshot:C\:\\Users\\miche\\Zotero\\storage\\75GK7TX7\\S2405844015302942.html:text/html},
}


@article{catelan_hierarchical_2010,
	title = {A hierarchical {Bayesian} approach to multiple testing in disease mapping},
	volume = {52},
	issn = {0323-3847},
	url = {https://pmc.ncbi.nlm.nih.gov/articles/PMC3040294/},
	doi = {10.1002/bimj.200900209},
	abstract = {We propose a Bayesian approach to multiple testing in disease mapping. This study was motivated by a real example regarding the mortality rate for lung cancer, males, in the Tuscan region (Italy). The data are relative to the period 1995–1999 for 287 municipalities. We develop a tri-level hierarchical Bayesian model to estimate for each area the posterior classification probability that is the posterior probability that the municipality belongs to the set of non-divergent areas. We show also the connections of our model with the false discovery rate approach. Posterior classification probabilities are used to explore areas at divergent risk from the reference while controlling for multiple testing. We consider both the Poisson-Gamma and the Besag, York and Mollié model to account for extra Poisson variability in our Bayesian formulation. Posterior inference on classification probabilities is highly dependent on the choice of the prior. We perform a sensitivity analysis and suggest how to rely on subject-specific information to derive informative a priori distributions. Hierarchical Bayesian models provide a sensible way to model classification probabilities in the context of disease mapping.},
	number = {6},
	urldate = {2026-02-26},
	journal = {Biometrical Journal. Biometrische Zeitschrift},
	author = {Catelan, Dolores and Lagazio, Corrado and Biggeri, Annibale},
	month = dec,
	year = {2010},
	pmid = {20809523},
	pmcid = {PMC3040294},
	pages = {784--797},
}

@article{mikhaeil_hierarchical_2026,
	title = {Hierarchical {Bayesian} {Models} to {Mitigate} {Systematic} {Disparities} in {Prediction} with {Proxy} {Outcomes}},
	volume = {189},
	issn = {0964-1998, 1467-985X},
	url = {http://arxiv.org/abs/2403.00639},
	doi = {10.1093/jrsssa/qnae142},
	abstract = {Label bias occurs when the outcome of interest is not directly observable and instead, modeling is performed with proxy labels. When the difference between the true outcome and the proxy label is correlated with predictors, this can yield systematic disparities in predictions for different groups of interest. We propose Bayesian hierarchical measurement models to address these issues. When strong prior information about the measurement process is available, our approach improves accuracy and helps with algorithmic fairness. If prior knowledge is limited, our approach allows assessment of the sensitivity of predictions to the unknown specifications of the measurement process. This can help practitioners gauge if enough substantive information is available to guarantee the desired accuracy and avoid disparate predictions when using proxy outcomes. We demonstrate our approach through practical examples.},
	number = {1},
	urldate = {2026-02-26},
	journal = {Journal of the Royal Statistical Society Series A: Statistics in Society},
	author = {Mikhaeil, Jonas and Gelman, Andrew and Greengard, Philip},
	month = jan,
	year = {2026},
	note = {arXiv:2403.00639 [stat]},
	keywords = {Statistics - Applications, Statistics - Methodology},
	pages = {242--255},
	file = {Preprint PDF:C\:\\Users\\miche\\Zotero\\storage\\7TLJXV6H\\Mikhaeil et al. - 2026 - Hierarchical Bayesian Models to Mitigate Systematic Disparities in Prediction with Proxy Outcomes.pdf:application/pdf;Snapshot:C\:\\Users\\miche\\Zotero\\storage\\2Z2747C2\\2403.html:text/html},
}

@book{brooks_2011_handbook,
  title={Handbook of markov chain monte carlo},
  author={Brooks, Steve and Gelman, Andrew and Jones, Galin and Meng, Xiao-Li},
  year={2011},
  publisher={CRC press}
}


@book{carlin_bayes_1998,
	address = {Boca Raton},
	series = {Monographs on statistics and applied probability},
	title = {Bayes and empirical {Bayes} methods for data analysis},
	isbn = {978-0-412-05611-6},
	language = {eng},
	number = {69},
	publisher = {Chapman \& Hall/CRC},
	author = {Carlin, Bradley P.},
	collaborator = {Louis, Thomas A.},
	year = {1998},
	keywords = {Analysis of variance, Bayesian statistical decision theory, Data processing},
}


@article{besag_bayesian_1991,
	title = {Bayesian image restoration, with two applications in spatial statistics},
	volume = {43},
	copyright = {1990 Kluwer Academic Publisher},
	issn = {1572-9052},
	url = {https://link.springer.com/article/10.1007/BF00116466},
	doi = {10.1007/BF00116466},
	abstract = {There has been much recent interest in Bayesian image analysis, including such topics as removal of blur and noise, detection of object boundaries, classification of textures, and reconstruction of two- or three-dimensional scenes from noisy lower-dimensional views. Perhaps the most straightforward task is that of image restoration, though it is often suggested that this is an area of relatively minor practical importance. The present paper argues the contrary, since many problems in the analysis of spatial data can be interpreted as problems of image restoration. Furthermore, the amounts of data involved allow routine use of computer intensive methods, such as the Gibbs sampler, that are not yet practicable for conventional images. Two examples are given, one in archeology, the other in epidemiology. These are preceded by a partial review of pixel-based Bayesian image analysis.},
	language = {en},
	number = {1},
	urldate = {2025-06-19},
	journal = {Annals of the Institute of Statistical Mathematics},
	author = {Besag, Julian and York, Jeremy and Mollié, Annie},
	month = mar,
	year = {1991},
	note = {Company: Springer
Distributor: Springer
Institution: Springer
Label: Springer
Number: 1
Publisher: Kluwer Academic Publishers},
	pages = {1--20},
	file = {PDF:C\:\\Users\\miche\\Zotero\\storage\\VGXY5NFU\\Besag et al. - 1991 - Bayesian image restoration, with two applications in spatial statistics.pdf:application/pdf},
}


@article{liu_methods_2003,
	title = {Methods for {Estimating} and {Interpreting} {Provider}-{Specific} {Standardized} {Mortality} {Ratios}},
	volume = {4},
	issn = {1387-3741},
	url = {https://pmc.ncbi.nlm.nih.gov/articles/PMC2709867/},
	doi = {10.1023/B:HSOR.0000031400.77979.b6},
	abstract = {Standardized Mortality Ratios (SMRs) are widely used as a measurement of quality of care for profiling and otherwise comparing medical care providers. Invalid estimation or inappropriate interpretation may have serious local and national consequences. Estimating an SMR entails producing provider-specific expected deaths via a statistical model and then computing the “observed/expected” ratio. Appropriate comparison of estimated SMRs requires considering both estimated values and statistical uncertainty. With statistical uncertainty that varies over providers, hypothesis testing to identify poor performers unfairly penalizes large providers; use of direct estimates unfairly penalizes small providers. Since neither approach suffices, we report on a suite of comparisons, each addressing an important aspect of the comparison. Our approach is based on a hierarchical statistical model. Goals include estimating and ranking (percentiling) provider-specific SMRs and calculating the probability that a provider's true SMR percentile falls within a specified percentile range. We present the issues and related statistical models for comparing SMRs and apply our approaches to the 1998 United States Renal Data System (USRDS) dialysis provider data.},
	number = {3},
	urldate = {2026-06-17},
	journal = {Health Serv Outcomes Res Methodol},
	author = {LIU, JIANNONG and LOUIS, THOMAS A. and PAN, WEI and MA, JENNIE Z. and COLLINS, ALLAN J.},
	year = {2003},
	pmid = {19606272},
	pmcid = {PMC2709867},
	pages = {135--149},
	file = {Full Text PDF:C\:\\Users\\miche\\Zotero\\storage\\AVM8DVU3\\LIU et al. - 2003 - Methods for Estimating and Interpreting Provider-Specific Standardized Mortality Ratios.pdf:application/pdf},
}


@misc{lee_locally_2012,
	title = {Locally adaptive spatial smoothing using conditional autoregressive models},
	url = {http://arxiv.org/abs/1205.3641},
	doi = {10.48550/arXiv.1205.3641},
	abstract = {Conditional autoregressive (CAR) models are commonly used to capture spatial correlation in areal unit data, and are typically specified as a prior distribution for a set of random effects, as part of a hierarchical Bayesian model. The spatial correlation structure induced by these models is determined by geographical adjacency, so that two areas have correlated random effects if they share a common border. However, this correlation structure is too simplistic for real data, which are instead likely to include sub-regions of strong correlation as well as locations at which the response exhibits a step-change. Therefore this paper proposes an extension to CAR priors, which can capture such localised spatial correlation. The proposed approach takes the form of an iterative algorithm, which sequentially updates the spatial correlation structure in the data as well as estimating the remaining model parameters. The efficacy of the approach is assessed by simulation, and its utility is illustrated in a disease mapping context, using data on respiratory disease risk in Greater Glasgow, Scotland.},
	urldate = {2026-06-17},
	publisher = {arXiv},
	author = {Lee, Duncan and Mitchell, Richard},
	month = may,
	year = {2012},
	note = {arXiv:1205.3641 [stat.AP]},
	keywords = {Statistics - Applications},
	file = {Preprint PDF:C\:\\Users\\miche\\Zotero\\storage\\B3ERAS4D\\Lee et Mitchell - 2012 - Locally adaptive spatial smoothing using conditional autoregressive models.pdf:application/pdf;Snapshot:C\:\\Users\\miche\\Zotero\\storage\\QHUBF8JH\\1205.html:text/html},
}


@incollection{schmidt_conditional_2018,
	title = {Conditional {Autoregressive} ({CAR}) {Model}},
	copyright = {Copyright © 2018 John Wiley \& Sons, Ltd. All rights reserved.},
	isbn = {978-1-118-44511-2},
	url = {https://onlinelibrary.wiley.com/doi/abs/10.1002/9781118445112.stat08048},
	abstract = {Conditional autoregressive (CAR) models are useful to obtain a multivariate joint distributions of a random vector based on univariate conditional specifications. These conditional specifications are based on Markovian properties such that the conditional distribution of a component of the random vector depends only on a set of neighbors. Conditional autoregressive models are particular cases of Markov random fields. CAR models have been applied in different areas of science; some examples are image analysis, epidemiology, and agriculture. Typically, Gaussian CAR specifications are used as latent structures in hierarchical models for areal level data. In this case, the region of interest is divided into a set of disjoint areas and a CAR random effect is used to account for possible correlation among observations made across the different areas.},
	language = {en},
	urldate = {2026-06-17},
	booktitle = {Wiley {StatsRef}: {Statistics} {Reference} {Online}},
	publisher = {John Wiley \& Sons, Ltd},
	author = {Schmidt, Alexandra M. and Nobre, Widemberg S.},
	year = {2018},
	doi = {10.1002/9781118445112.stat08048},
	note = {\_eprint: https://onlinelibrary.wiley.com/doi/pdf/10.1002/9781118445112.stat08048},
	keywords = {areal data level, Bayesian inference, disease mapping, Gaussian Markov random fields, image analysis, lattice data, spatial statistics},
	pages = {1--11},
	file = {Snapshot:C\:\\Users\\miche\\Zotero\\storage\\47ZTW95C\\9781118445112.html:text/html},
}


@article{michal_bayesian_2025,
	title = {A {Bayesian} hierarchical model for disease mapping that accounts for scaling and heavy-tailed latent effects},
	volume = {34},
	issn = {0962-2802},
	url = {https://doi.org/10.1177/09622802241293776},
	doi = {10.1177/09622802241293776},
	abstract = {In disease mapping, the relative risk of a disease is commonly estimated across different areas within a region of interest. The number of cases in an area is often assumed to follow a Poisson distribution whose mean is decomposed as the product between an offset and the logarithm of the disease’s relative risk. The log risk may be written as the sum of fixed effects and latent random effects. A modified Besag-York-Mollié (BYM2) model decomposes each latent effect into a weighted sum of independent and spatial effects. We build on the BYM2 model to allow for heavy-tailed latent effects and accommodate potentially outlying risks, after accounting for the fixed effects. We assume a scale mixture structure wherein the variance of the latent process changes across areas and allows for outlier identification. We propose two prior specifications for this scale mixture parameter. These are compared through various simulation studies and in the analysis of Zika cases from the first (2015-2016) epidemic in Rio de Janeiro city, Brazil. The simulation studies show that the proposed model always performs at least as well as an alternative available in the literature, and often better, both in terms of widely applicable information criterion, mean squared error and of outlier identification. In particular, the proposed parametrisations are more efficient, in terms of outlier detection, when outliers are neighbours. Our analysis of Zika cases finds 23 out of 160 districts of Rio as potential outliers, after accounting for the socio-development index. Our proposed model may help prioritise interventions and identify potential issues in the recording of cases.},
	language = {EN},
	number = {2},
	urldate = {2026-06-17},
	journal = {Stat Methods Med Res},
	author = {Michal, Victoire and Schmidt, Alexandra M and Freitas, Laís Picinini and Cruz, Oswaldo Gonçalves},
	month = feb,
	year = {2025},
	note = {Publisher: SAGE Publications Ltd STM},
	pages = {307--321},
	file = {SAGE PDF Full Text:C\:\\Users\\miche\\Zotero\\storage\\98L3TG34\\Michal et al. - 2025 - A Bayesian hierarchical model for disease mapping that accounts for scaling and heavy-tailed latent.pdf:application/pdf},
}


@article{ward_bayesian_2023,
	title = {Bayesian spatial modelling of localised {SARS}-{CoV}-2 transmission through mobility networks across {England}},
	volume = {19},
	issn = {1553-7358},
	url = {https://journals.plos.org/ploscompbiol/article?id=10.1371/journal.pcbi.1011580},
	doi = {10.1371/journal.pcbi.1011580},
	abstract = {In the early phases of growth, resurgent epidemic waves of SARS-CoV-2 incidence have been characterised by localised outbreaks. Therefore, understanding the geographic dispersion of emerging variants at the start of an outbreak is key for situational public health awareness. Using telecoms data, we derived mobility networks describing the movement patterns between local authorities in England, which we have used to inform the spatial structure of a Bayesian BYM2 model. Surge testing interventions can result in spatio-temporal sampling bias, and we account for this by extending the BYM2 model to include a random effect for each timepoint in a given area. Simulated-scenario modelling and real-world analyses of each variant that became dominant in England were conducted using our BYM2 model at local authority level in England. Simulated datasets were created using a stochastic metapopulation model, with the transmission rates between different areas parameterised using telecoms mobility data. Different scenarios were constructed to reproduce real-world spatial dispersion patterns that could prove challenging to inference, and we used these scenarios to understand the performance characteristics of the BYM2 model. The model performed better than unadjusted test positivity in all the simulation-scenarios, and in particular when sample sizes were small, or data was missing for geographical areas. Through the analyses of emerging variant transmission across England, we found a reduction in the early growth phase geographic clustering of later dominant variants as England became more interconnected from early 2022 and public health interventions were reduced. We have also shown the recent increased geographic spread and dominance of variants with similar mutations in the receptor binding domain, which may be indicative of convergent evolution of SARS-CoV-2 variants.},
	language = {en},
	number = {11},
	urldate = {2026-06-17},
	journal = {PLOS Computational Biology},
	author = {Ward, Thomas and Morris, Mitzi and Gelman, Andrew and Carpenter, Bob and Ferguson, William and Overton, Christopher and Fyles, Martyn},
	month = nov,
	year = {2023},
	note = {Publisher: Public Library of Science},
	keywords = {England, Geography, Pandemics, Public and occupational health, Reverse transcriptase-polymerase chain reaction, SARS CoV 2, Spatial epidemiology, Virus testing},
	pages = {e1011580},
	file = {Full Text PDF:C\:\\Users\\miche\\Zotero\\storage\\CHFHCCLT\\Ward et al. - 2023 - Bayesian spatial modelling of localised SARS-CoV-2 transmission through mobility networks across Eng.pdf:application/pdf},
}


@article{chen_bayesian_2022,
	title = {A {Bayesian} {Hierarchical} {Spatial} {Model} to {Correct} for {Misreporting} in {Count} {Data}: {Application} to {State}-{Level} {COVID}-19 {Data} in the {United} {States}},
	volume = {19},
	issn = {1661-7827},
	shorttitle = {A {Bayesian} {Hierarchical} {Spatial} {Model} to {Correct} for {Misreporting} in {Count} {Data}},
	url = {https://pmc.ncbi.nlm.nih.gov/articles/PMC8950980/},
	doi = {10.3390/ijerph19063327},
	abstract = {The COVID-19 pandemic that began at the end of 2019 has caused hundreds of millions of infections and millions of deaths worldwide. COVID-19 posed a threat to human health and profoundly impacted the global economy and people’s lifestyles. The United States is one of the countries severely affected by the disease. Evidence shows that the spread of COVID-19 was significantly underestimated in the early stages, which prevented governments from adopting effective interventions promptly to curb the spread of the disease. This paper adopts a Bayesian hierarchical model to study the under-reporting of COVID-19 at the state level in the United States as of the end of April 2020. The model examines the effects of different covariates on the under-reporting and accurate incidence rates and considers spatial dependency. In addition to under-reporting (false negatives), we also explore the impact of over-reporting (false positives). Adjusting for misclassification requires adding additional parameters that are not directly identified by the observed data. Informative priors are required. We discuss prior elicitation and include R functions that convert expert information into the appropriate prior distribution.},
	number = {6},
	urldate = {2026-06-17},
	journal = {Int J Environ Res Public Health},
	author = {Chen, Jinjie and Song, Joon Jin and Stamey, James D.},
	month = mar,
	year = {2022},
	pmid = {35329019},
	pmcid = {PMC8950980},
	pages = {3327},
	file = {Full Text PDF:C\:\\Users\\miche\\Zotero\\storage\\A3JAM4DV\\Chen et al. - 2022 - A Bayesian Hierarchical Spatial Model to Correct for Misreporting in Count Data Application to Stat.pdf:application/pdf},
}


@article{bakka_spatial_2018,
	title = {Spatial modeling with {R}-{INLA}: {A} review},
	volume = {10},
	copyright = {© 2018 Wiley Periodicals, Inc.},
	issn = {1939-0068},
	shorttitle = {Spatial modeling with {R}-{INLA}},
	url = {https://onlinelibrary.wiley.com/doi/abs/10.1002/wics.1443},
	doi = {10.1002/wics.1443},
	abstract = {Coming up with Bayesian models for spatial data is easy, but performing inference with them can be challenging. Writing fast inference code for a complex spatial model with realistically-sized datasets from scratch is time-consuming, and if changes are made to the model, there is little guarantee that the code performs well. The key advantages of R-INLA are the ease with which complex models can be created and modified, without the need to write complex code, and the speed at which inference can be done even for spatial problems with hundreds of thousands of observations. R-INLA handles latent Gaussian models, where fixed effects, structured and unstructured Gaussian random effects are combined linearly in a linear predictor, and the elements of the linear predictor are observed through one or more likelihoods. The structured random effects can be both standard areal model such as the Besag and the BYM models, and geostatistical models from a subset of the Matérn Gaussian random fields. In this review, we discuss the large success of spatial modeling with R-INLA and the types of spatial models that can be fitted, we give an overview of recent developments for areal models, and we give an overview of the stochastic partial differential equation (SPDE) approach and some of the ways it can be extended beyond the assumptions of isotropy and separability. In particular, we describe how slight changes to the SPDE approach leads to straight-forward approaches for nonstationary spatial models and nonseparable space–time models. This article is categorized under: Statistical and Graphical Methods of Data Analysis {\textgreater} Bayesian Methods and Theory Statistical Models {\textgreater} Bayesian Models Data: Types and Structure {\textgreater} Massive Data},
	language = {en},
	number = {6},
	urldate = {2026-06-17},
	journal = {WIREs Computational Statistics},
	author = {Bakka, Haakon and Rue, Håvard and Fuglstad, Geir-Arne and Riebler, Andrea and Bolin, David and Illian, Janine and Krainski, Elias and Simpson, Daniel and Lindgren, Finn},
	year = {2018},
	note = {\_eprint: https://wires.onlinelibrary.wiley.com/doi/pdf/10.1002/wics.1443},
	keywords = {approximate Bayesian inference, Gaussian Markov random fields, Laplace approximations, sparse matrices, spatial statistics, stochastic partial differential equations},
	pages = {e1443},
	file = {Preprint PDF:C\:\\Users\\miche\\Zotero\\storage\\4P5LZYKP\\Bakka et al. - 2018 - Spatial modeling with R-INLA A review.pdf:application/pdf;Snapshot:C\:\\Users\\miche\\Zotero\\storage\\GE5HMA57\\wics.html:text/html},
}


@article{bivand_spatial_2015,
	title = {Spatial {Data} {Analysis} with {R}-{INLA} with {Some} {Extensions}},
	volume = {63},
	copyright = {Copyright (c) 2013 Roger Bivand, Virgilio Gómez-Rubio, Håvard Rue},
	issn = {1548-7660},
	url = {https://doi.org/10.18637/jss.v063.i20},
	doi = {10.18637/jss.v063.i20},
	abstract = {The integrated nested Laplace approximation (INLA) provides an interesting way of approximating the posterior marginals of a wide range of Bayesian hierarchical models. This approximation is based on conducting a Laplace approximation of certain functions and numerical integration is extensively used to integrate some of the models parameters out.
The R-INLA package offers an interface to INLA, providing a suitable framework for data analysis. Although the INLA methodology can deal with a large number of models, only the most relevant have been implemented within R-INLA. However, many other important models are not available for R-INLA yet.
In this paper we show how to fit a number of spatial models with R-INLA, including its interaction with other R packages for data analysis. Secondly, we describe a novel method to extend the number of latent models available for the model parameters. Our approach is based on conditioning on one or several model parameters and fit these conditioned models with R-INLA. Then these models are combined using Bayesian model averaging to provide the final approximations to the posterior marginals of the model.
Finally, we show some examples of the application of this technique in spatial statistics. It is worth noting that our approach can be extended to a number of other fields, and not only spatial statistics.},
	language = {en},
	urldate = {2026-06-17},
	journal = {Journal of Statistical Software},
	author = {Bivand, Roger and Gómez-Rubio, Virgilio and Rue, Håvard},
	month = feb,
	year = {2015},
	pages = {1--31},
}

