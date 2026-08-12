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
	language = {eng},
	journal = {Spatial and Spatio-Temporal Epidemiology},
	author = {Morris, Mitzi and Wheeler-Martin, Katherine and Simpson, Dan and Mooney, Stephen J. and Gelman, Andrew and DiMaggio, Charles},
	month = nov,
	year = {2019},
	pmid = {31677766},
	pmcid = {PMC6830524},
	pages = {100301},
}


@misc{yartsev_standardised_nodate,
	title = {The {Standardised} {Mortality} {Ratio} ({SMR}) {\textbar} {Deranged} {Physiology}},
	url = {https://derangedphysiology.com/main/required-reading/decision-making/Chapter-213/standardised-mortality-ratio-smr},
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
	number = {4},
	urldate = {2026-02-26},
	journal = {Heliyon},
	author = {Peterson, Leif E. and Kovyrshina, Tatiana},
	month = dec,
	year = {2015},
	keywords = {Epidemiology of cancer, Mathematical simulation, Radiation biology},
	pages = {e00048},
}


@article{catelan_hierarchical_2010,
	title = {A hierarchical {Bayesian} approach to multiple testing in disease mapping},
	volume = {52},
	issn = {0323-3847},
	url = {https://pmc.ncbi.nlm.nih.gov/articles/PMC3040294/},
	doi = {10.1002/bimj.200900209},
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
	number = {1},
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


@article{casarin_bayesian_2004,
	title = {Bayesian {Inference} for {Mixtures} of {Stable} {Distributions}},
	doi = {10.2139/ssrn.739791},
	abstract = {In many di\#erent fields such as hydrology, telecommunications, physics of condensed matter and finance, the gaussian model results unsatisfactory and reveals di\#culties in fitting data with skewness, heavy tails and multimodality. The use of stable distributions allows for modelling skewness and heavy tails but gives rise to inferential problems related to the estimation of the stable distributions' parameters. Some recent works have proposed characteristic function based estimation method and MCMC simulation based estimation techniques like the MCMC-EM method and the Gibbs sampling method in a full Bayesian approach. The aim of this work is to generalise the stable distribution framework by introducing a model that accounts also for multimodality. In particular we introduce a stable mixture model and a suitable reparametrisation of the mixture, which allow us to make inference on the mixture parameters. We use a full Bayesian approach and MCMC simulation techniques for the estimation of the posterior distribution. Finally we propose some applications of stable mixtures to financial data.},
	journal = {SSRN Electronic Journal},
	author = {Casarin, Roberto},
	month = may,
	year = {2004},
}



@article{buckle_bayesian_1995,
	title = {Bayesian {Inference} for {Stable} {Distributions}},
	volume = {90},
	issn = {0162-1459},
	url = {https://www.jstor.org/stable/2291072},
	doi = {10.2307/2291072},
	abstract = {Very little work on stable distribution parameter estimation and inference appears in the literature due to the nonexistence of the probability density function. This has led in particular to a dearth of Bayesian work in this area. But Bayesian computation via Markov chain Monte Carlo allows us to sample from the distribution of the parameters of the stable distributions, by exploiting a particular mathematical representation involving the stable density.},
	number = {430},
	urldate = {2026-06-01},
	journal = {Journal of the American Statistical Association},
	author = {Buckle, D. J.},
	year = {1995},
	note = {Publisher: [American Statistical Association, Taylor \& Francis, Ltd.]},
	pages = {605--613},
}



@article{piironen_sparsity_2017,
	title = {Sparsity information and regularization in the horseshoe and other shrinkage priors},
	volume = {11},
	issn = {1935-7524},
	url = {http://arxiv.org/abs/1707.01694},
	doi = {10.1214/17-EJS1337SI},
	abstract = {The horseshoe prior has proven to be a noteworthy alternative for sparse Bayesian estimation, but has previously suffered from two problems. First, there has been no systematic way of specifying a prior for the global shrinkage hyperparameter based on the prior information about the degree of sparsity in the parameter vector. Second, the horseshoe prior has the undesired property that there is no possibility of specifying separately information about sparsity and the amount of regularization for the largest coefficients, which can be problematic with weakly identified parameters, such as the logistic regression coefficients in the case of data separation. This paper proposes solutions to both of these problems. We introduce a concept of effective number of nonzero parameters, show an intuitive way of formulating the prior for the global hyperparameter based on the sparsity assumptions, and argue that the previous default choices are dubious based on their tendency to favor solutions with more unshrunk parameters than we typically expect a priori. Moreover, we introduce a generalization to the horseshoe prior, called the regularized horseshoe, that allows us to specify a minimum level of regularization to the largest values. We show that the new prior can be considered as the continuous counterpart of the spike-and-slab prior with a finite slab width, whereas the original horseshoe resembles the spike-and-slab with an infinitely wide slab. Numerical experiments on synthetic and real world data illustrate the benefit of both of these theoretical advances.},
	number = {2},
	urldate = {2026-07-01},
	journal = {Electronic Journal of Statistics},
	author = {Piironen, Juho and Vehtari, Aki},
	month = jan,
	year = {2017},
	note = {arXiv:1707.01694 [stat.ME]},
	keywords = {Statistics - Methodology},
	file = {Preprint PDF:C\:\\Users\\miche\\Zotero\\storage\\BJL277QS\\Piironen et Vehtari - 2017 - Sparsity information and regularization in the horseshoe and other shrinkage priors.pdf:application/pdf;Snapshot:C\:\\Users\\miche\\Zotero\\storage\\I8SG8ZQ8\\1707.html:text/html},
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
	journal = {Statistical Methods in Medical Research},
	author = {Michal, Victoire and Schmidt, Alexandra M and Freitas, Laís Picinini and Cruz, Oswaldo Gonçalves},
	month = feb,
	year = {2025},
	note = {Publisher: SAGE Publications Ltd STM},
	pages = {307--321},
	file = {SAGE PDF Full Text:C\:\\Users\\miche\\Zotero\\storage\\98L3TG34\\Michal et al. - 2025 - A Bayesian hierarchical model for disease mapping that accounts for scaling and heavy-tailed latent.pdf:application/pdf},
}


@book{banerjee_hierarchical_2025,
	address = {New York},
	edition = {3},
	title = {Hierarchical {Modeling} and {Analysis} for {Spatial} {Data}},
	isbn = {978-1-003-40172-8},
	abstract = {Hierarchical Modeling and Analysis for Spatial Data, Third Edition is the latest edition of this popular and authoritative text on Bayesian modeling and inference for spatial and spatial-temporal data. The text presents a comprehensive and up-to-date treatment of hierarchical and multilevel modeling for spatial and spatio-temporal data within a Bayesian framework. Over the past decade since the second edition, spatial statistics has evolved significantly driven by an explosion in data availability and advances in Bayesian computation. This edition reflects those changes, introducing new methods, expanded applications, and enhanced computational resources to support researchers and practitioners across disciplines, including environmental science, ecology, and public health.
Key features of the third edition:

A dedicated chapter on state-of-the-art Bayesian modeling of large spatial and spatio-temporal datasets
Two new chapters on spatial point pattern analysis, covering both foundational and Bayesian perspectives
A new chapter on spatial data fusion, integrating diverse spatial data sources from different probabilistic mechanisms
An accessible introduction to GPS mapping, geodesic distances, and mathematical cartography
An expanded special topics chapter, including spatial challenges with finite population modeling and spatial directional data
A thoroughly revised chapter on Bayesian inference, featuring an updated review of modern computational techniques
A dedicated GitHub repository providing R programs and solutions to selected exercises, ensuring continued access to evolving software developments

With refreshed content throughout, this edition serves as an essential reference for statisticians, data scientists, and researchers working with spatial data. Graduate students and professionals seeking a deep understanding of Bayesian spatial modeling will find this volume an invaluable resource for both theory and practice.},
	publisher = {Chapman and Hall/CRC},
	author = {Banerjee, Sudipto and Gelfand, Alan E. and Carlin, Bradley P.},
	month = sep,
	year = {2025},
	doi = {10.1201/9781003401728},
}


@article{congdon_representing_2017,
	title = {Representing spatial dependence and spatial discontinuity in ecological epidemiology: a scale mixture approach},
	volume = {31},
	issn = {1436-3259},
	shorttitle = {Representing spatial dependence and spatial discontinuity in ecological epidemiology},
	url = {https://doi.org/10.1007/s00477-016-1292-9},
	doi = {10.1007/s00477-016-1292-9},
	abstract = {Variation in disease risk underlying observed disease counts is increasingly a focus for Bayesian spatial modelling, including applications in spatial data mining. Bayesian analysis of spatial data, whether for disease or other types of event, often employs a conditionally autoregressive prior, which can express spatial dependence commonly present in underlying risks or rates. Such conditionally autoregressive priors typically assume a normal density and uniform local smoothing for underlying risks. However, normality assumptions may be affected or distorted by heteroscedasticity or spatial outliers. It is also desirable that spatial disease models represent variation that is not attributable to spatial dependence. A spatial prior representing spatial heteroscedasticity within a model accommodating both spatial and non-spatial variation is therefore proposed. Illustrative applications are to human TB incidence. A simulation example is based on mainland US states, while a real data application considers TB incidence in 326 English local authorities.},
	language = {en},
	number = {2},
	urldate = {2026-07-08},
	journal = {Stochastic Environmental Research and Risk Assessment},
	author = {Congdon, Peter},
	month = feb,
	year = {2017},
	keywords = {Bayesian, Conditional autoregressive, Heteroscedasticity, Scale mixture, Spatial, Tuberculosis},
	pages = {291--304},
	file = {Full Text PDF:C\:\\Users\\miche\\Zotero\\storage\\WVJ7USHG\\Congdon - 2017 - Representing spatial dependence and spatial discontinuity in ecological epidemiology a scale mixtur.pdf:application/pdf},
}


@article{carpenter_stan_2017,
	title = {Stan: {A} {Probabilistic} {Programming} {Language}},
	volume = {76},
	issn = {1548-7660},
	shorttitle = {Stan},
	doi = {10.18637/jss.v076.i01},
	abstract = {Stan is a probabilistic programming language for specifying statistical models. A Stan program imperatively defines a log probability function over parameters conditioned on specified data and constants. As of version 2.14.0, Stan provides full Bayesian inference for continuous-variable models through Markov chain Monte Carlo methods such as the No-U-Turn sampler, an adaptive form of Hamiltonian Monte Carlo sampling. Penalized maximum likelihood estimates are calculated using optimization methods such as the limited memory Broyden-Fletcher-Goldfarb-Shanno algorithm. Stan is also a platform for computing log densities and their gradients and Hessians, which can be used in alternative algorithms such as variational Bayes, expectation propagation, and marginal inference using approximate integration. To this end, Stan is set up so that the densities, gradients, and Hessians, along with intermediate quantities of the algorithm such as acceptance probabilities, are easily accessible. Stan can be called from the command line using the cmdstan package, through R using the rstan package, and through Python using the pystan package. All three interfaces support sampling and optimization-based inference with diagnostics and posterior analysis. rstan and pystan also provide access to log probabilities, gradients, Hessians, parameter transforms, and specialized plotting.},
	language = {eng},
	journal = {Journal of Statistical Software},
	author = {Carpenter, Bob and Gelman, Andrew and Hoffman, Matthew D. and Lee, Daniel and Goodrich, Ben and Betancourt, Michael and Brubaker, Marcus A. and Guo, Jiqiang and Li, Peter and Riddell, Allen},
	year = {2017},
	pmcid = {PMC9788645},
	pmid = {36568334},
	keywords = {algorithmic differentiation, Bayesian inference, probabilistic program, Stan},
	pages = {1},
	file = {Texte intégral:C\:\\Users\\miche\\Zotero\\storage\\4SYCGBXA\\Carpenter et al. - 2017 - Stan A Probabilistic Programming Language.pdf:application/pdf},
}


@article{elliott2004spatial,
  title={Spatial epidemiology: current approaches and future challenges},
  author={Elliott, Paul and Wartenberg, Daniel},
  journal={Environmental health perspectives},
  volume={112},
  number={9},
  pages={998},
  year={2004}
}

@article{ostfeld2005spatial,
  title={Spatial epidemiology: an emerging (or re-emerging) discipline},
  author={Ostfeld, Richard S and Glass, Gregory E and Keesing, Felicia},
  journal={Trends in ecology \& evolution},
  volume={20},
  number={6},
  pages={328--336},
  year={2005},
  publisher={Elsevier}
}

@article{beale2008methodologic,
  title={Methodologic issues and approaches to spatial epidemiology},
  author={Beale, Linda and Abellan, Juan Jose and Hodgson, Susan and Jarup, Lars},
  journal={Environmental health perspectives},
  volume={116},
  number={8},
  pages={1105},
  year={2008}
}

@article{kelsall2002modeling,
  title={Modeling spatial variation in disease risk: a geostatistical approach},
  author={Kelsall, Julia and Wakefield, Jonathan},
  journal={Journal of the American Statistical Association},
  volume={97},
  number={459},
  pages={692--701},
  year={2002},
  publisher={Taylor \& Francis}
}

@article{douchet2024climate,
  title={Climate-driven models of leptospirosis dynamics in tropical islands from three oceanic basins},
  author={Douchet, L{\'e}a and Menkes, Christophe and Herbreteau, Vincent and Larrieu, Jos{\'e}phine and Bador, Margot and Goarant, Cyrille and Mangeas, Morgan},
  journal={PLoS neglected tropical diseases},
  volume={18},
  number={4},
  pages={e0011717},
  year={2024},
  publisher={Public Library of Science San Francisco, CA USA}
}

@techreport{world2025cyclone,
  title={Cyclone Chido response in Mayotte: situation report No. 1, 4 February 2025},
  author={World Health Organization and others},
  year={2025},
  institution={World Health Organization. Regional Office for Europe}
}

@article{aylin1999national,
  title={A national facility for small area disease mapping and rapid initial assessment of apparent disease clusters around a point source: the UK Small Area Health Statistics Unit},
  author={Aylin, Paul and Maheswaran, Ravi and Wakefield, Jon and Cockings, Samantha and Jarup, Lars and Arnold, Richard and Wheeler, Gideon and Elliott, Paul},
  journal={Journal of Public Health},
  volume={21},
  number={3},
  pages={289--298},
  year={1999},
  publisher={Oxford University Press}
}

@article{macnab2002spatio,
  title={Spatio-temporal modelling of rates for the construction of disease maps},
  author={MacNab, Ying C and Dean, CB},
  journal={Statistics in medicine},
  volume={21},
  number={3},
  pages={347--358},
  year={2002},
  publisher={Wiley Online Library}
}

@article{pascutto2000statistical,
  title={Statistical issues in the analysis of disease mapping data},
  author={Pascutto, C and Wakefield, JC and Best, NG and Richardson, S and Bernardinelli, Luisa and Staines, A and Elliott, P},
  journal={Statistics in medicine},
  volume={19},
  number={17-18},
  pages={2493--2519},
  year={2000},
  publisher={Wiley Online Library}
}

@article{ocana2010common,
  title={Common errors in disease mapping},
  author={Oca{\~n}a-Riola, Ricardo and others},
  journal={Geospatial health},
  volume={4},
  number={2},
  pages={139--154},
  year={2010}
}

@article{quick2019rate,
  title={The rate stabilizing tool: generating stable local-level measures of chronic disease},
  author={Quick, Harrison and Tootoo, Joshua and Li, Ruiyang and Vaughan, Adam S and Schieb, Linda and Casper, Michele and Miranda, Marie Lynn},
  journal={Preventing chronic disease},
  volume={16},
  pages={E38},
  year={2019}
}

@article{fugera2026water,
  title={Water Administration in Mayotte: Islandness in a French Overseas Department},
  author={Fugera, Gaia Olivero},
  journal={Island Studies Journal},
  year={2026},
  publisher={Beewolf Press Limited}
}

@techreport{charlier2022utility,
  title={Utility Services Poverty: Addressing the Problem of Household Deprivation in Mayotte},
  author={CHARLIER, DOROTHEE and LEGENDRE, BERANGERE and Ricci, Olivia},
  year={2022},
  institution={TEPP}
}

@book{lawson2018bayesian,
  title={Bayesian disease mapping: hierarchical modeling in spatial epidemiology},
  author={Lawson, Andrew B},
  year={2018},
  publisher={Chapman and Hall/CRC}
}

@book{banerjee2025hierarchical,
  title={Hierarchical modeling and analysis for spatial data},
  author={Banerjee, Sudipto and Gelfand, Alan E and Carlin, Bradley P},
  year={2025},
  publisher={Chapman and Hall/CRC}
}

@article{de2012bayesian,
  title={Bayesian analysis of conditional autoregressive models},
  author={De Oliveira, Victor},
  journal={Annals of the Institute of Statistical Mathematics},
  volume={64},
  number={1},
  pages={107--133},
  year={2012},
  publisher={Springer}
}

@inproceedings{bilancia2009model,
  title={A model-based scan statistics for detecting geographical clustering of disease},
  author={Bilancia, Massimo and Montrone, Silvestro and Perchinunno, Paola},
  booktitle={International Conference on Computational Science and Its Applications},
  pages={353--368},
  year={2009},
  organization={Springer}
}

@article{andrieu2003introduction,
  title={An introduction to MCMC for machine learning},
  author={Andrieu, Christophe and De Freitas, Nando and Doucet, Arnaud and Jordan, Michael I},
  journal={Machine learning},
  volume={50},
  number={1},
  pages={5--43},
  year={2003},
  publisher={Springer}
}

@article{martino2019integrated,
  title={Integrated nested Laplace approximations (INLA)},
  author={Martino, Sara and Riebler, Andrea},
  journal={arXiv preprint arXiv:1907.01248},
  year={2019}
}

@article{zhang2017hierarchical,
  title={Hierarchical cluster analysis in clinical research with heterogeneous study population: highlighting its visualization with R},
  author={Zhang, Zhongheng and Murtagh, Fionn and Van Van Poucke, Sven and Lin, Su and Lan, Peng},
  journal={Annals of translational medicine},
  volume={5},
  number={4},
  pages={75--75},
  year={2017},
  publisher={AME Publishing Company}
}

@article{de2010typhoide,
  title={La typho{\"\i}de {\`a} Mayotte en 2007-2008},
  author={de Carsalade, Georges-Yves and Decrock, Catherine and Beno{\^\i}t-Cattin, Thierry and Collet, Louis and de Brettes, Anne and Abdou, Mohamed Ahmed},
  journal={Bulletin {\'e}pid{\'e}miologique hebdomadaire},
  number={27-28},
  pages={301--304},
  year={2010}
}

@article{sissoko2008seroprevalence,
  title={Seroprevalence and risk factors of chikungunya virus infection in Mayotte, Indian Ocean, 2005-2006: a population-based survey},
  author={Sissoko, Daouda and Moendandze, Amrat and Malvy, Denis and Giry, Claude and Ezzedine, Khaled and Solet, Jean Louis and Pierre, Vincent},
  journal={PloS one},
  volume={3},
  number={8},
  pages={e3066},
  year={2008},
  publisher={Public Library of Science San Francisco, USA}
}

@article{ortu2023long,
  title={Long lasting anti-IgG chikungunya seropositivity in the Mayotte population will not be enough to prevent future outbreaks: A seroprevalence study, 2019},
  author={Ortu, Giuseppina and Grard, Gilda and Parenton, Fanny and Ruello, Marc and Paty, Marie-Claire and Durand, Guillaume Andr{\'e} and Hassani, Youssouf and De Valk, Henriette and No{\"e}l, Harold and Unono Wa Maore group},
  journal={PLoS One},
  volume={18},
  number={5},
  pages={e0285879},
  year={2023},
  publisher={Public Library of Science San Francisco, CA USA}
}

@article{pocquet2014insecticide,
  title={Insecticide resistance in disease vectors from Mayotte: an opportunity for integrated vector management},
  author={Pocquet, Nicolas and Darriet, Fr{\'e}d{\'e}ric and Zumbo, Betty and Milesi, Pascal and Thiria, Julien and Bernard, Vincent and Toty, C{\'e}line and Labb{\'e}, Pierrick and Chandre, Fabrice},
  journal={Parasites \& Vectors},
  volume={7},
  number={1},
  pages={299},
  year={2014},
  publisher={Springer}
}

@article{rieblerIntuitiveBayesianSpatial2016,
  title = {An Intuitive {{Bayesian}} Spatial Model for Disease Mapping That Accounts for Scaling},
  author = {Riebler, Andrea and S{\o}rbye, Sigrunn H. and Simpson, Daniel and Rue, H{\aa}vard},
  year = 2016,
  month = aug,
  journal = {Statistical Methods in Medical Research},
  volume = {25},
  number = {4},
  pages = {1145--1165},
  issn = {1477-0334},
  doi = {10.1177/0962280216660421},
  abstract = {In recent years, disease mapping studies have become a routine application within geographical epidemiology and are typically analysed within a Bayesian hierarchical model formulation. A variety of model formulations for the latent level have been proposed but all come with inherent issues. In the classical BYM (Besag, York and Molli\'e) model, the spatially structured component cannot be seen independently from the unstructured component. This makes prior definitions for the hyperparameters of the two random effects challenging. There are alternative model formulations that address this confounding; however, the issue on how to choose interpretable hyperpriors is still unsolved. Here, we discuss a recently proposed parameterisation of the BYM model that leads to improved parameter control as the hyperparameters can be seen independently from each other. Furthermore, the need for a scaled spatial component is addressed, which facilitates assignment of interpretable hyperpriors and make these transferable between spatial applications with different graph structures. The hyperparameters themselves are used to define flexible extensions of simple base models. Consequently, penalised complexity priors for these parameters can be derived based on the information-theoretic distance from the flexible model to the base model, giving priors with clear interpretation. We provide implementation details for the new model formulation which preserve sparsity properties, and we investigate systematically the model performance and compare it to existing parameterisations. Through a simulation study, we show that the new model performs well, both showing good learning abilities and good shrinkage behaviour. In terms of model choice criteria, the proposed model performs at least equally well as existing parameterisations, but only the new formulation offers parameters that are interpretable and hyperpriors that have a clear meaning.},
  langid = {english},
  pmid = {27566770},
  keywords = {Bayes Theorem,Bayesian hierarchical model,Disease mapping,Epidemiological Monitoring,integrated nested Laplace approximations,Leroux model,Markov Chains,Normal Distribution,penalised complexity prior,scaling}
}

@report{ars_desus_insee,
 title = {Field {{Surveillance Data}} and {{Recensement de la population de Mayotte 2017}} ({{Unpublished Data}})},
 author = {{Mayotte Regional Health Agency (ARS), Department of Health Security and Health Emergencies (DéSUS)} and {Insee}},
 institution = {Mayotte Regional Health Agency (ARS) and Insee},
 year = {2019},
 annotation = {Unpublished field surveillance data integrated with Insee 2017 population census main exploitation.}
}
