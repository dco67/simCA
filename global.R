# ============================================================
#  simCA — Analyse des Correspondances Simple et Multiple
#  global.R — packages, fonctions, exemples réels
# ============================================================

options(shiny.maxRequestSize = 30 * 1024^2)

library(shiny)
library(bslib)
library(DT)
library(ggplot2)
library(plotly)
library(FactoMineR)
library(factoextra)
library(ca)          # AC non symétrique, diagnostics avancés
library(vcd)         # données et mosaics
library(dplyr)
library(tidyr)
library(haven)

`%||%` <- function(x, y) if (is.null(x) || length(x) == 0) y else x

# ============================================================
# COULEURS ET THÈME
# ============================================================
col_bleu   <- "#185fa5"
col_vert   <- "#27ae60"
col_rouge  <- "#c0392b"
col_orange <- "#f39c12"
col_violet <- "#8e44ad"
col_gris   <- "#7f8c8d"

palette_axes <- c(col_bleu, col_rouge, col_vert, col_orange, col_violet)

theme_ca <- theme_minimal(base_size = 12) +
  theme(
    plot.title    = element_text(face = "bold", size = 13),
    plot.subtitle = element_text(colour = "#555", size = 10),
    axis.title    = element_text(size = 11),
    legend.position = "bottom",
    panel.grid.minor = element_blank()
  )

# ============================================================
# EXEMPLES RÉELS — AC SIMPLE
# ============================================================
exemples_acs <- list(

  hair_eye = list(
    nom  = "HairEyeColor — Cheveux × Yeux",
    desc = "592 étudiants de l'Université du Delaware classés selon deux caractères pigmentaires. Un exemple classique d'association génétique forte.",
    variables = list(
      lignes   = "Couleur des cheveux (4) : Black, Brown, Red, Blond",
      colonnes = "Couleur des yeux (4) : Brown, Blue, Hazel, Green"
    ),
    question = "Les couleurs de cheveux et d'yeux sont-elles associées ? Quelles combinaisons sont surreprésentées par rapport à l'indépendance ?",
    attendu  = "Association forte : Blond ↔ Blue et Black ↔ Brown. Un gradient de pigmentation domine la première dimension.",
    taille   = "N = 592, tableau 4 × 4",
    ref  = "Snee, R.D. (1974). Graphical display of two-way contingency tables. The American Statistician, 28, 9–12.",
    charger = function() {
      data(HairEyeColor)
      margin.table(HairEyeColor, c(1, 2))
    }
  ),

  fumeurs = list(
    nom  = "Fumeurs — Statut × Département",
    desc = "Répartition des habitudes tabagiques selon le département dans une entreprise britannique. L'exemple canonique de Greenacre pour introduire l'ACS.",
    variables = list(
      lignes   = "Département (5) : SM (Senior Managers), SC (Senior Clerks), SE (Senior Executives), SS (Secretaries), Admin",
      colonnes = "Statut tabagique (5) : Aucun, ExFumeur, Léger (1–9/j), Modéré (10–19/j), Fort (20+/j)"
    ),
    question = "Certains départements sont-ils caractérisés par un profil tabagique particulier ? Les managers fument-ils différemment des secrétaires ?",
    attendu  = "Dim.1 : gradient de consommation (non-fumeurs ↔ fumeurs forts). SC associés aux fumeurs modérés, SS aux ex-fumeurs.",
    taille   = "N = 193, tableau 5 × 5",
    ref  = "Greenacre, M. (1984). Theory and Applications of Correspondence Analysis. Academic Press.",
    charger = function() {
      matrix(c(
        4, 2, 3, 2,  3,
        4, 3, 7, 4,  4,
        25,10,12, 5,  7,
        18, 5, 7, 2,  2,
        10, 7, 9, 3,  5
      ), nrow=5, byrow=TRUE,
      dimnames=list(
        Département = c("SM","SC","SE","SS","Admin"),
        Statut = c("Aucun","ExFumeur","Léger","Modéré","Fort")))
    }
  ),

  arthritis = list(
    nom  = "Arthritis — Traitement × Amélioration",
    desc = "Essai clinique randomisé sur la polyarthrite rhumatoïde. Les patients reçoivent un traitement actif ou un placebo ; l'amélioration est évaluée à 3 niveaux après 24 semaines.",
    variables = list(
      lignes   = "Traitement (2) : Placebo, Treated (traitement actif)",
      colonnes = "Amélioration (3) : None (aucune), Some (partielle), Marked (marquée)"
    ),
    question = "Le traitement actif améliore-t-il l'état des patients ? L'amélioration est-elle uniformément distribuée entre les deux groupes ?",
    attendu  = "Association nette : Treated ↔ Marked et Placebo ↔ None. L'ACS visualise l'effet thérapeutique.",
    taille   = "N = 84, tableau 2 × 3",
    ref  = "Koch & Edwards (1988). Biopharmaceutical Statistics for Drug Development. Marcel Dekker.",
    charger = function() {
      data("Arthritis", package="vcd")
      xtabs(~ Treatment + Improved, data=Arthritis)
    }
  ),

  titanic = list(
    nom  = "Titanic — Classe × Survie",
    desc = "Données sur les 2201 passagers et membres d'équipage du RMS Titanic lors du naufrage du 14–15 avril 1912. Un exemple emblématique d'inégalité sociale face au risque.",
    variables = list(
      lignes   = "Classe (4) : 1st, 2nd, 3rd, Crew (équipage)",
      colonnes = "Survie (2) : No (décédé), Yes (survivant)"
    ),
    question = "La probabilité de survie varie-t-elle selon la classe sociale ? La règle 'femmes et enfants d'abord' a-t-elle été appliquée uniformément ?",
    attendu  = "1re classe fortement associée à la survie, équipage et 3e classe au décès. Un seul axe suffit (tableau 4×2 → 1 dimension).",
    taille   = "N = 2201, tableau 4 × 2",
    ref  = "Dawson, R.J.M. (1995). The 'unusual episode' data revisited. Journal of Statistics Education, 3(3).",
    charger = function() {
      data(Titanic)
      margin.table(Titanic, c(1, 4))
    }
  ),

  ucb = list(
    nom  = "UCBAdmissions — Admission × Sexe",
    desc = "Admissions aux études supérieures à l'UC Berkeley en 1973. Exemple classique du paradoxe de Simpson : une apparente discrimination envers les femmes s'inverse quand on contrôle le département.",
    variables = list(
      lignes   = "Décision d'admission (2) : Admitted, Rejected",
      colonnes = "Sexe (2) : Female, Male",
      note     = "Note : le tableau complet inclut 6 départements (A–F). L'ACS du tableau agrégé révèle l'association globale ; l'analyse par département révèle le paradoxe."
    ),
    question = "Y a-t-il discrimination par sexe à l'admission ? Comment le département d'inscription modifie-t-il cette conclusion ?",
    attendu  = "Globalement : les hommes semblent avantagés. Par département : l'avantage s'inverse ou disparaît — les femmes postulent aux départements plus sélectifs.",
    taille   = "N = 4526, tableau 2 × 2 (agrégé) ou 2 × 2 × 6 (complet)",
    ref  = "Bickel, P.J., Hammel, E.A. & O'Connell, J.W. (1975). Sex bias in graduate admissions. Science, 187, 398–404.",
    charger = function() {
      data(UCBAdmissions)
      margin.table(UCBAdmissions, c(1, 2))
    }
  ),

  gss = list(
    nom  = "GSS — Confession × Race",
    desc = "Extrait de l'enquête sociale générale américaine (General Social Survey). Croise l'appartenance religieuse et la race des répondants, révélant une forte ségrégation confessionnelle.",
    variables = list(
      lignes   = "Confession (4) : Protestant, Catholique, Juif, Autre",
      colonnes = "Race (3) : Blanc, Noir, Autre"
    ),
    question = "L'appartenance religieuse est-elle associée à la race aux États-Unis ? Certaines confessions sont-elles quasi-exclusivement liées à un groupe racial ?",
    attendu  = "Association forte : les Noirs sont très majoritairement Protestants (Églises évangéliques). Les Juifs et Catholiques sont presque exclusivement Blancs.",
    taille   = "N ≈ 1993, tableau 4 × 3",
    ref  = "Agresti, A. (2002). Categorical Data Analysis (2e éd.). Wiley.",
    charger = function() {
      matrix(c(
        1228, 426,  50,
         462,  24,  22,
         110,   0,   3,
          84,  42,  18
      ), nrow=4, byrow=TRUE,
      dimnames=list(
        Confession = c("Protestant","Catholique","Juif","Autre"),
        Race = c("Blanc","Noir","Autre")))
    }
  ),

  elections_haiti = list(
    nom  = "Haïti 2011 — Candidats × Régions (simulé)",
    desc = "Données simulées à partir des résultats du premier tour de l'élection présidentielle haïtienne de 2011. Illustre la géographie électorale et les bases régionales des candidats.",
    variables = list(
      lignes   = "Régions (10) : Ouest, Nord, Sud, Artibonite, Centre, NordOuest, NordEst, SudEst, Nippes, GrandeAnse",
      colonnes = "Candidats (5) : Martelly, Manigat, Célestin, Baker, Moïse"
    ),
    question = "Chaque candidat a-t-il une base régionale distincte ? Certaines régions votent-elles de façon similaire ? L'ACS peut-elle révéler des blocs régionaux ?",
    attendu  = "Les candidats proches d'une région y sont surreprésentés. Les régions du Nord tendent à se regrouper, distinctes du département de l'Ouest.",
    taille   = "N ≈ 18 000 votes simulés, tableau 10 × 5",
    ref  = "Données simulées à titre pédagogique. Coulombe (2025).",
    charger = function() {
      set.seed(2011)
      candidats <- c("Martelly","Manigat","Célestin","Baker","Moise")
      regions   <- c("Ouest","Nord","Sud","Artibonite","Centre",
                     "NordOuest","NordEst","SudEst","Nippes","GrandeAnse")
      probs <- matrix(c(
        0.35,0.20,0.18,0.12,0.15,
        0.25,0.30,0.15,0.18,0.12,
        0.28,0.22,0.20,0.15,0.15,
        0.30,0.18,0.22,0.16,0.14,
        0.22,0.28,0.20,0.18,0.12,
        0.20,0.32,0.18,0.17,0.13,
        0.18,0.35,0.20,0.15,0.12,
        0.26,0.20,0.25,0.16,0.13,
        0.24,0.22,0.28,0.14,0.12,
        0.27,0.19,0.26,0.15,0.13
      ), nrow=10, byrow=TRUE,
      dimnames=list(regions, candidats))
      tab <- t(sapply(1:10, function(i)
        rmultinom(1, sample(800:3000, 1), probs[i,])))
      dimnames(tab) <- list(regions, candidats)
      tab
    }
  )
)

# ============================================================
# EXEMPLES RÉELS — AC MULTIPLE
# ============================================================
exemples_acm <- list(

  tea = list(
    nom  = "Tea — Habitudes de consommation de thé",
    desc = "300 consommateurs français décrivent leurs habitudes de thé. L'exemple de référence de FactoMineR pour l'ACM, illustrant comment des comportements de consommation forment des profils distincts.",
    variables = list(
      vars = paste(
        "Tea (3) : black, Earl Grey, green |",
        "How (3) : alone, lemon, milk |",
        "how (2) : tea bag, unpackaged |",
        "sugar (2) : No sugar, sugar |",
        "where (3) : chain store, tea shop, both |",
        "always (2) : always, Not always")
    ),
    question = "Existe-t-il des profils distincts de consommateurs de thé ? Les choix du type de thé, du mode de préparation et du lieu d'achat sont-ils liés entre eux ?",
    attendu  = "Dim.1 : gradient 'ordinaire' (Earl Grey + lait + grande surface) ↔ 'connaisseur' (thé vert + nature + boutique). 2–3 profils distincts via HCPC.",
    taille   = "N = 300, Q = 6 variables, K = 18 modalités",
    ref  = "Pagès, J. (2004). Multiple Factor Analysis. FactoMineR package.",
    charger = function() {
      data(tea, package="FactoMineR")
      tea[, c("Tea","How","how","sugar","where","always")]
    }
  ),

  hdv2003 = list(
    nom  = "HDV2003 — Enquête Histoire de Vie",
    desc = "Extrait de l'enquête Histoire de Vie 2003 de l'INSEE sur 2000 individus. Utilisée en sociologie française pour analyser les pratiques culturelles et la stratification sociale — dans la tradition de Pierre Bourdieu.",
    variables = list(
      vars = paste(
        "sexe (2) : Homme, Femme |",
        "age.rec (6) : tranches d'âge |",
        "nivetud (8) : niveau d'études (aucun → grande école) |",
        "prat.relig (6) : pratique religieuse (jamais → plusieurs fois/sem.) |",
        "trav.imp (4) : importance du travail (Peu important → Très important) |",
        "clso (3) : sentiment d'appartenance à une classe sociale (Oui, Non, NSP)")
    ),
    question = "Existe-t-il des profils socio-culturels distincts dans la société française ? Instruction, religion et rapport au travail sont-ils structurés par des axes sociaux latents ?",
    attendu  = "Dim.1 : capital culturel (instruction élevée + religion faible ↔ instruction basse + pratique religieuse forte). Dim.2 : genre et rapport au travail.",
    taille   = "N = 2000, Q = 6 variables",
    ref  = "INSEE (2003). Enquête Histoire de Vie. Disponible via le package questionr (Barnier et al.).",
    charger = function() {
      if (!requireNamespace("questionr", quietly=TRUE))
        stop("Package 'questionr' requis. Installez-le avec : install.packages('questionr')")
      data(hdv2003, package="questionr")
      vars <- c("sexe","age.rec","nivetud","prat.relig","trav.imp","clso")
      df <- hdv2003[, intersect(vars, names(hdv2003))]
      for (cn in names(df)) df[[cn]] <- as.factor(df[[cn]])
      df
    }
  ),

  health = list(
    nom  = "Health — Profil de santé",
    desc = "Données sur les comportements de santé et l'état de santé perçu. Illustre comment l'ACM peut identifier des profils de santé distincts combinant plusieurs dimensions.",
    variables = list(
      vars = "Variables catégorielles sur : état de santé perçu, activité physique, alimentation, tabac, alcool, suivi médical (nombre de variables selon la version du package)"
    ),
    question = "Existe-t-il des profils de santé distincts ? Les comportements à risque (tabac, alcool, sédentarité) sont-ils corrélés entre eux ?",
    attendu  = "Un gradient santé favorable ↔ défavorable sur Dim.1, potentiellement croisé par l'âge ou le genre sur Dim.2.",
    taille   = "N variable selon la version, Q = variables de santé catégorielles",
    ref  = "FactoMineR package. Lê, S., Josse, J. & Husson, F. (2008). Journal of Statistical Software, 25(1).",
    charger = function() {
      if (!requireNamespace("FactoMineR", quietly=TRUE))
        stop("Package 'FactoMineR' requis.")
      data(health, package="FactoMineR")
      df <- health
      for (cn in names(df)) if (is.character(df[[cn]])) df[[cn]] <- as.factor(df[[cn]])
      df[, sapply(df, is.factor)]
    }
  ),

  poison = list(
    nom  = "Poison — Intoxication alimentaire",
    desc = "Enquête épidémiologique sur 55 individus ayant souffert d'une intoxication alimentaire lors d'un repas collectif. L'ACM permet d'identifier quels aliments sont associés à quels symptômes.",
    variables = list(
      vars = paste(
        "Symptômes (5) : Nausea, Vomiting, Abdominals, Fever, Diarrhae — chacun en Oui/Non |",
        "Aliments (4) : Potato, Fish, Mayo (mayonnaise), Cheese — chacun en Oui/Non")
    ),
    question = "Quels aliments sont associés aux symptômes les plus graves ? Y a-t-il un aliment 'coupable' principal ? Les symptômes forment-ils des syndromes distincts ?",
    attendu  = "La mayonnaise et le poisson sont généralement associés aux symptômes gastro-intestinaux. L'ACM révèle le profil de l'intoxication typique.",
    taille   = "N = 55, Q = 9 variables binaires (Oui/Non)",
    ref  = "Lê, S., Josse, J. & Husson, F. (2008). FactoMineR: An R package for multivariate analysis. Journal of Statistical Software, 25(1).",
    charger = function() {
      data(poison, package="FactoMineR")
      poison[, c("Nausea","Vomiting","Abdominals","Fever",
                 "Diarrhae","Potato","Fish","Mayo","Cheese")]
    }
  ),

  attitudes_haiti = list(
    nom  = "Haïti — Profil socio-politique (simulé)",
    desc = "Enquête simulée sur 500 répondants haïtiens. Illustre comment l'ACM peut révéler des gradients socio-économiques et des clivages politiques dans un contexte haïtien.",
    variables = list(
      vars = paste(
        "Region (2) : Urbaine, Rurale |",
        "Instruction (3) : Primaire, Secondaire, Superieur |",
        "Revenu (3) : Bas, Moyen, Élevé |",
        "Participation (2) : Oui, Non (participation électorale) |",
        "Confiance (3) : Faible, Moyenne, Élevée (confiance institutionnelle) |",
        "MediaPrincipal (4) : Radio, TV, ReseauxSociaux, Journaux")
    ),
    question = "Existe-t-il des profils socio-politiques distincts en Haïti ? La participation électorale et la confiance institutionnelle sont-elles liées au capital économique et géographique ?",
    attendu  = "Dim.1 : gradient capital socio-économique (Urbain + Supérieur + Élevé ↔ Rural + Primaire + Bas). Dim.2 : engagement civique (participation + confiance).",
    taille   = "N = 500 individus simulés, Q = 6 variables",
    ref  = "Données simulées à titre pédagogique. Coulombe (2025).",
    charger = function() {
      set.seed(2024)
      N <- 500
      data.frame(
        Region      = sample(c("Urbaine","Rurale"), N, replace=TRUE, prob=c(.45,.55)),
        Instruction = sample(c("Primaire","Secondaire","Superieur"), N, replace=TRUE, prob=c(.50,.35,.15)),
        Revenu      = sample(c("Bas","Moyen","Élevé"), N, replace=TRUE, prob=c(.60,.30,.10)),
        Participation = sample(c("Oui","Non"), N, replace=TRUE, prob=c(.55,.45)),
        Confiance   = sample(c("Faible","Moyenne","Élevée"), N, replace=TRUE, prob=c(.50,.35,.15)),
        MediaPrincipal = sample(c("Radio","TV","ReseauxSociaux","Journaux"), N, replace=TRUE, prob=c(.40,.30,.20,.10))
      )
    }
  )
)

# ============================================================
# FONCTIONS — SIMULATION AC SIMPLE
# ============================================================
simuler_tableau_acs <- function(n_lignes, n_cols, n_total,
                                 noms_lignes=NULL, noms_cols=NULL,
                                 force_association=0.5, seed=123) {
  set.seed(seed)
  # Profils de probabilité avec association contrôlée
  p_ind <- outer(runif(n_lignes)+1, runif(n_cols)+1)
  p_ind <- p_ind / sum(p_ind)
  # Perturbation pour créer l'association
  p_assoc <- matrix(0, n_lignes, n_cols)
  for (i in seq_len(min(n_lignes, n_cols))) {
    p_assoc[i, i] <- force_association / min(n_lignes, n_cols)
  }
  p_assoc <- p_assoc / sum(p_assoc) * force_association
  p_mix <- (1 - force_association) * p_ind + p_assoc
  p_mix <- abs(p_mix) / sum(abs(p_mix))
  tab <- matrix(
    as.vector(rmultinom(1, n_total, as.vector(p_mix))),
    nrow=n_lignes,
    dimnames=list(
      noms_lignes %||% paste0("L", seq_len(n_lignes)),
      noms_cols   %||% paste0("C", seq_len(n_cols))
    )
  )
  tab
}

# ============================================================
# FONCTIONS — SIMULATION ACM
# ============================================================
simuler_donnees_acm <- function(n_obs, vars_config, seed=123,
                                force_association=0) {
  # vars_config : liste de list(nom, modalites, probs)
  # force_association : 0 = variables indépendantes, 1 = association maximale
  set.seed(seed)
  nv <- length(vars_config)

  if (force_association <= 0 || nv < 2) {
    # Indépendance totale
    df <- data.frame(lapply(vars_config, function(v) {
      factor(sample(v$modalites, n_obs, replace=TRUE,
                    prob=v$probs %||% rep(1/length(v$modalites),
                                          length(v$modalites))),
             levels=v$modalites)
    }))
  } else {
    # Créer des profils latents (classes cachées)
    # Plus force_association est élevée, plus les individus d'une classe
    # tendent à partager les mêmes modalités sur toutes les variables
    n_classes <- max(2, min(5, sapply(vars_config, function(v)
      length(v$modalites)) |> min()))
    class_assign <- sample(seq_len(n_classes), n_obs, replace=TRUE)

    df <- data.frame(lapply(vars_config, function(v) {
      nmod <- length(v$modalites)
      probs_base <- v$probs %||% rep(1/nmod, nmod)
      modalites_vec <- character(n_obs)
      for (k in seq_len(n_classes)) {
        idx_k <- which(class_assign == k)
        if (length(idx_k) == 0) next
        # Profil de la classe k : concentrer sur la modalité k (mod. cyclique)
        mod_fav <- ((k - 1) %% nmod) + 1
        probs_k <- probs_base * (1 - force_association) +
          (tabulate(mod_fav, nmod) / 1) * force_association
        probs_k <- pmax(probs_k, 0.001)
        probs_k <- probs_k / sum(probs_k)
        modalites_vec[idx_k] <- sample(v$modalites, length(idx_k),
                                        replace=TRUE, prob=probs_k)
      }
      factor(modalites_vec, levels=v$modalites)
    }))
  }
  names(df) <- sapply(vars_config, function(v) v$nom)
  df
}

# ============================================================
# FONCTIONS — EXTRACTION RÉSULTATS CA SIMPLE
# ============================================================
extraire_resultats_acs <- function(res_ca, n_axes=2) {
  # Inertie
  eig  <- get_eigenvalue(res_ca)

  # Coordonnées lignes
  rows <- get_ca_row(res_ca)
  coord_r <- as.data.frame(rows$coord[, 1:min(n_axes, ncol(rows$coord))])
  contrib_r <- as.data.frame(rows$contrib[, 1:min(n_axes, ncol(rows$contrib))])
  cos2_r    <- as.data.frame(rows$cos2[, 1:min(n_axes, ncol(rows$cos2))])

  # Coordonnées colonnes
  cols <- get_ca_col(res_ca)
  coord_c <- as.data.frame(cols$coord[, 1:min(n_axes, ncol(cols$coord))])
  contrib_c <- as.data.frame(cols$contrib[, 1:min(n_axes, ncol(cols$contrib))])
  cos2_c    <- as.data.frame(cols$cos2[, 1:min(n_axes, ncol(cols$cos2))])

  list(eig=eig, coord_r=coord_r, contrib_r=contrib_r, cos2_r=cos2_r,
       coord_c=coord_c, contrib_c=contrib_c, cos2_c=cos2_c)
}

# ============================================================
# FONCTIONS — EXTRACTION RÉSULTATS ACM
# ============================================================
extraire_resultats_acm <- function(res_mca, n_axes=2) {
  eig      <- get_eigenvalue(res_mca)
  var_res  <- res_mca$var
  ind_res  <- res_mca$ind

  coord_mod  <- as.data.frame(var_res$coord[, 1:min(n_axes, ncol(var_res$coord))])
  contrib_mod <- as.data.frame(var_res$contrib[, 1:min(n_axes, ncol(var_res$contrib))])
  cos2_mod   <- as.data.frame(var_res$cos2[, 1:min(n_axes, ncol(var_res$cos2))])
  coord_ind  <- as.data.frame(ind_res$coord[, 1:min(n_axes, ncol(ind_res$coord))])
  cos2_ind   <- as.data.frame(ind_res$cos2[, 1:min(n_axes, ncol(ind_res$cos2))])

  list(eig=eig, coord_mod=coord_mod, contrib_mod=contrib_mod,
       cos2_mod=cos2_mod, coord_ind=coord_ind, cos2_ind=cos2_ind)
}

# ============================================================
# FONCTIONS — GRAPHIQUES AC SIMPLE
# ============================================================
plot_scree <- function(eig, type="acs", max_axes=10) {
  n       <- min(nrow(eig), max_axes)
  eig_mat <- as.matrix(eig)
  inertie <- as.numeric(eig_mat[seq_len(n), 2])
  cumul   <- as.numeric(eig_mat[seq_len(n), 3])
  axes    <- paste0("Dim", seq_len(n))
  lbl     <- if (type=="acs") "% Inertie" else "% Inertie modifiée (Benzécri)"

  # Construire directement en plotly — évite les problèmes de sec.axis
  plotly::plot_ly() |>
    # Barres d'inertie par axe
    plotly::add_bars(
      x = axes,
      y = inertie,
      name = lbl,
      marker = list(color=col_bleu, opacity=0.85),
      text = paste0(round(inertie, 1), "%"),
      textposition = "outside",
      hovertemplate = paste0("<b>%{x}</b><br>Inertie : %{y:.1f}%<extra></extra>")
    ) |>
    # Courbe cumulative — sur le même axe Y (0–100%)
    plotly::add_trace(
      x = axes,
      y = cumul,
      type = "scatter",
      mode = "lines+markers+text",
      name = "% Cumulé",
      line = list(color=col_rouge, width=2, dash="dash"),
      marker = list(color=col_rouge, size=8),
      text = paste0(round(cumul, 1), "%"),
      textposition = "top center",
      textfont = list(color=col_rouge, size=11),
      hovertemplate = paste0("<b>%{x}</b><br>Cumulé : %{y:.1f}%<extra></extra>")
    ) |>
    plotly::layout(
      title = list(text="Scree plot — Inertie expliquée", x=0),
      xaxis = list(title="Dimension", categoryorder="array",
                   categoryarray=axes),
      yaxis = list(title="% Inertie", range=c(0, 108),
                   ticksuffix="%"),
      legend = list(orientation="h", y=-0.2),
      hoverlabel = list(bgcolor="white"),
      barmode = "group"
    )
}

plot_carte_acs <- function(res, axe1=1, axe2=2,
                            type_carte="symetrique",
                            taille_pts=4, afficher_fleches=FALSE) {
  rows <- get_ca_row(res)
  cols <- get_ca_col(res)
  eig  <- get_eigenvalue(res)
  eig_m <- as.matrix(eig)
  pct  <- round(as.numeric(eig_m[, 2]), 1)

  # Coordonnées selon le type de carte
  if (type_carte == "symetrique") {
    coord_r <- as.data.frame(rows$coord)
    coord_c <- as.data.frame(cols$coord)
  } else if (type_carte == "asymetrique_lignes") {
    # Lignes en coord. principales, colonnes en coord. standard
    coord_r <- as.data.frame(rows$coord)
    # Coord standard = coord / sqrt(valeur propre)
    vp <- sqrt(as.numeric(as.matrix(eig)[, 1]))
    coord_c <- as.data.frame(
      sweep(cols$coord, 2, vp[seq_len(ncol(cols$coord))], "/"))
  } else {
    coord_r <- as.data.frame(rows$coord)
    vp <- sqrt(as.numeric(as.matrix(eig)[, 1]))
    coord_r <- as.data.frame(
      sweep(rows$coord, 2, vp[seq_len(ncol(rows$coord))], "/"))
    coord_c <- as.data.frame(cols$coord)
  }

  # Extraire par indice numérique (robuste quelle que soit la convention de nommage)
  df_r <- data.frame(
    x     = as.numeric(coord_r[, axe1]),
    y     = as.numeric(coord_r[, axe2]),
    label = rownames(coord_r),
    type  = "Lignes",
    stringsAsFactors = FALSE)
  df_c <- data.frame(
    x     = as.numeric(coord_c[, axe1]),
    y     = as.numeric(coord_c[, axe2]),
    label = rownames(coord_c),
    type  = "Colonnes",
    stringsAsFactors = FALSE)
  df <- rbind(df_r, df_c)

  lbl_x <- paste0("Dim.", axe1, " (", pct[axe1], "%)")
  lbl_y <- paste0("Dim.", axe2, " (", pct[axe2], "%)")
  tooltip <- paste0(df$label, "<br>", lbl_x, " : ",
                    round(df$x,3), "<br>", lbl_y, " : ", round(df$y,3))

  p <- ggplot(df, aes(x=x, y=y, color=type, text=tooltip)) +
    geom_hline(yintercept=0, color=col_gris, linetype="dashed", linewidth=0.5) +
    geom_vline(xintercept=0, color=col_gris, linetype="dashed", linewidth=0.5) +
    geom_point(size=taille_pts, alpha=0.85) +
    scale_color_manual(values=c(Lignes=col_bleu, Colonnes=col_rouge),
                       name="Nuage") +
    labs(x=lbl_x, y=lbl_y,
         title=paste0("Carte des correspondances — ", type_carte)) +
    theme_ca
  ggplotly(p, tooltip="text") |>
    add_annotations(
      x=df$x, y=df$y, text=df$label,
      xref="x", yref="y",
      showarrow=FALSE,
      xshift=8, yshift=8,
      font=list(size=11),
      bgcolor="rgba(255,255,255,0.7)",
      borderpad=2
    ) |>
    layout(hoverlabel=list(bgcolor="white", font=list(size=12)))
}

plot_carte_acm <- function(res_mca, axe1=1, axe2=2,
                            afficher_individus=FALSE,
                            colorier_var=TRUE, taille_pts=4) {
  var_coord <- as.data.frame(res_mca$var$coord)
  eig       <- get_eigenvalue(res_mca)
  eig_m2 <- as.matrix(eig)
  pct       <- round(as.numeric(eig_m2[, 2]), 1)

  lbl_a <- paste0("Dim.", axe1)
  lbl_b <- paste0("Dim.", axe2)

  # Identifier la variable de chaque modalité
  mod_names  <- rownames(var_coord)
  var_of_mod <- sub("_.*", "", mod_names)

  df_mod <- data.frame(
    x        = as.numeric(var_coord[, axe1]),
    y        = as.numeric(var_coord[, axe2]),
    label    = mod_names,
    variable = var_of_mod,
    cos2     = rowSums(res_mca$var$cos2[, c(axe1,axe2)]),
    stringsAsFactors = FALSE)

  tooltip_mod <- paste0(df_mod$label,
    "<br>", lbl_a, " : ", round(df_mod$x,3),
    "<br>", lbl_b, " : ", round(df_mod$y,3),
    "<br>cos² : ", round(df_mod$cos2,3))

  # Palette de couleurs par variable
  vars_uniq <- unique(var_of_mod)
  pal <- setNames(palette_axes[seq_along(vars_uniq)], vars_uniq)

  p <- ggplot(df_mod, aes(x=x, y=y, color=variable, text=tooltip_mod)) +
    geom_hline(yintercept=0, color=col_gris, linetype="dashed", linewidth=0.5) +
    geom_vline(xintercept=0, color=col_gris, linetype="dashed", linewidth=0.5)

  if (afficher_individus) {
    ind_coord <- as.data.frame(res_mca$ind$coord)
    df_ind <- data.frame(
      x=as.numeric(ind_coord[, axe1]),
      y=as.numeric(ind_coord[, axe2]),
      label=rownames(ind_coord))
    p <- p + geom_point(data=df_ind, aes(x=x, y=y),
                        color=col_gris, size=1.5, alpha=0.3,
                        inherit.aes=FALSE)
  }

  p <- p +
    geom_point(size=taille_pts, alpha=0.85) +
    scale_color_manual(values=pal, name="Variable") +
    labs(x=paste0("Dim.", axe1, " (", pct[axe1], "%)"),
         y=paste0("Dim.", axe2, " (", pct[axe2], "%)"),
         title="Carte ACM — Nuage des modalites") +
    theme_ca

  ggplotly(p, tooltip="text") |>
    add_annotations(
      x=df_mod$x, y=df_mod$y, text=df_mod$label,
      xref="x", yref="y",
      showarrow=FALSE,
      xshift=8, yshift=8,
      font=list(size=10),
      bgcolor="rgba(255,255,255,0.7)",
      borderpad=2
    ) |>
    layout(hoverlabel=list(bgcolor="white", font=list(size=12)))
}

plot_contributions <- function(contrib_df, axe=1, type="lignes",
                                top_n=15, couleur=col_bleu) {
  df  <- data.frame(
    label   = rownames(contrib_df),
    contrib = as.numeric(contrib_df[, axe])
  ) |> arrange(desc(contrib)) |> head(top_n)
  df$label <- factor(df$label, levels=rev(df$label))

  # Seuil moyen
  seuil <- 100 / nrow(contrib_df)

  p <- ggplot(df, aes(x=label, y=contrib,
                       fill=contrib > seuil,
                       text=paste0(label, "<br>Contrib. : ",
                                   round(contrib,2), "%"))) +
    geom_col(alpha=0.85) +
    geom_hline(yintercept=seuil, linetype="dashed",
               color=col_orange, linewidth=1) +
    coord_flip() +
    scale_fill_manual(values=c("FALSE"=col_gris, "TRUE"=couleur),
                      guide="none") +
    labs(x=NULL, y="Contribution (%)",
         title=paste0("Contributions — Dim.", axe, " (", type, ")"),
         subtitle=paste0("Ligne pointillée = contribution moyenne (",
                         round(seuil,1), "%)")) +
    theme_ca

  ggplotly(p, tooltip="text") |>
    layout(hoverlabel=list(bgcolor="white"))
}

plot_cos2 <- function(cos2_df, axe1=1, axe2=2,
                       type="lignes", top_n=15) {
  df <- data.frame(
    label  = rownames(cos2_df),
    cos2_1 = as.numeric(cos2_df[, axe1]),
    cos2_2 = as.numeric(cos2_df[, axe2])
  )
  df$cos2_tot <- df$cos2_1 + df$cos2_2
  df <- df |> arrange(desc(cos2_tot)) |> head(top_n)
  df$label <- factor(df$label, levels=rev(df$label))
  df_long <- tidyr::pivot_longer(df, c(cos2_1, cos2_2),
               names_to="Dimension", values_to="cos2") |>
    mutate(Dimension=ifelse(Dimension=="cos2_1",
                            paste0("Dim.", axe1), paste0("Dim.", axe2)))

  p <- ggplot(df_long, aes(x=label, y=cos2, fill=Dimension,
                             text=paste0(label, "<br>", Dimension,
                                         " : ", round(cos2,3)))) +
    geom_col(alpha=0.85) +
    geom_hline(yintercept=0.5, linetype="dashed",
               color=col_gris, linewidth=0.8) +
    coord_flip() +
    scale_fill_manual(values=c(palette_axes[1], palette_axes[2]),
                      name="Dimension") +
    labs(x=NULL, y="cos²",
         title=paste0("Qualité de représentation (cos²) — ", type),
         subtitle="cos² ≥ 0.5 : bien représenté sur ce plan") +
    theme_ca

  ggplotly(p, tooltip="text") |>
    layout(hoverlabel=list(bgcolor="white"))
}

# ============================================================
# FONCTIONS — PROFILS LIGNES ET COLONNES
# ============================================================
profils_lignes <- function(tab) {
  df <- as.data.frame(tab)
  rs <- rowSums(tab)
  round(sweep(df, 1, rs, "/") * 100, 2)
}

profils_colonnes <- function(tab) {
  df <- as.data.frame(tab)
  cs <- colSums(tab)
  round(sweep(df, 2, cs, "/") * 100, 2)
}

# ============================================================
# FONCTIONS — TABLEAU DE BURT (ACM)
# ============================================================
tableau_burt <- function(df) {
  # Tableau disjonctif complet
  dummies <- model.matrix(~ . - 1, data=df)
  # Tableau de Burt = Z'Z
  B <- t(dummies) %*% dummies
  as.data.frame(B)
}

# ============================================================
# FONCTIONS — INERTIE DU χ² (AC SIMPLE)
# ============================================================
inertie_chi2 <- function(tab) {
  N   <- sum(tab)
  chi2 <- chisq.test(tab, correct=FALSE)$statistic
  round(chi2 / N, 6)
}
