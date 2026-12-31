# ============================================================
#  simCA — Analyse des Correspondances Simple et Multiple
#  app.R — UI + Server
# ============================================================

source("global.R")

# ============================================================
# UI
# ============================================================
ui <- page_navbar(
  title  = "Analyse des correspondances",
  theme  = bs_theme(version=5, bootswatch="flatly"),
  bg     = "#2c3e50",
  inverse= TRUE,
  header = tagList(
    tags$style(HTML("
      .banner {
        background: linear-gradient(135deg, #2c3e50, #8e44ad);
        color: white; padding: 1rem 1.25rem;
        margin-bottom: 1rem; border-radius: 0 0 12px 12px;
      }
      .banner h1 { margin:0; font-size:1.8rem; font-weight:300; }
      .banner p  { margin:.35rem 0 0 0; opacity:.92; }
      .badge-acs { background:#185fa5; color:white; padding:2px 8px;
                   border-radius:12px; font-size:0.78rem; }
      .badge-acm { background:#8e44ad; color:white; padding:2px 8px;
                   border-radius:12px; font-size:0.78rem; }
      /* Sidebar collant */
      .sidebar-ca {
        position: sticky;
        top: 70px;
        background: #f8f9fa;
        border: 1px solid #dee2e6;
        border-radius: 10px;
        padding: 0.9rem 1rem;
        font-size: 0.87rem;
        max-height: calc(100vh - 90px);
        overflow-y: auto;
      }
      .sidebar-ca h6 {
        color: #185fa5;
        font-weight: 700;
        margin-bottom: 0.8rem;
        border-bottom: 2px solid #185fa5;
        padding-bottom: 4px;
      }
      .sidebar-ca .form-label { font-size: 0.82rem; font-weight: 600; }
      .sidebar-ca .form-control,
      .sidebar-ca .form-select { font-size: 0.83rem; }
    "))
  ),

  # ======================================================
  # INTRODUCTION
  # ======================================================
  nav_panel("📖 Introduction",
    div(class="container-fluid py-3", style="max-width:960px;",
      div(class="banner",
        tags$h1("Analyse des Correspondances"),
        tags$p("Exploration visuelle des associations entre variables catégorielles",
               " — Simple (ACS) et Multiple (ACM)")
      ),
      navset_pill(

        # ── Qu'est-ce que l'AC ? ─────────────────────────
        nav_panel("Qu'est-ce que l'AC ?", br(),
          h4("L'analyse des correspondances en bref"),
          p("L'analyse des correspondances (AC) est une méthode d'exploration
            multivariée pour données catégorielles. Elle projette simultanément
            les modalités de deux variables (ACS) ou de plusieurs variables (ACM)
            dans un espace de faible dimension — une ", tags$strong("carte"),
            " — où la ", tags$strong("proximité entre points traduit une association."),
            " C'est pour les données catégorielles ce que l'ACP est pour les données continues."),

          # Deux variantes
          fluidRow(
            column(6,
              div(style="background:#f0f7ff;border:2px solid #185fa5;border-radius:10px;
                         padding:1rem;height:100%;",
                div(style="text-align:center;margin-bottom:0.5rem;",
                    tags$span(class="badge-acs", style="font-size:1rem;padding:4px 14px;",
                              "ACS")),
                tags$h6(style="color:#185fa5;text-align:center;",
                        "Analyse des Correspondances Simple"),
                tags$ul(style="font-size:0.87rem;padding-left:1.2rem;",
                  tags$li(strong("Données :"), " tableau de contingence I × J"),
                  tags$li(strong("Variables :"), " exactement 2 variables catégorielles"),
                  tags$li(strong("Résultat :"), " biplot lignes + colonnes"),
                  tags$li(strong("Inertie :"), " χ²/N"),
                  tags$li(strong("Exemple :"), " Couleur cheveux × yeux")
                )
              )
            ),
            column(6,
              div(style="background:#f8f0ff;border:2px solid #8e44ad;border-radius:10px;
                         padding:1rem;height:100%;",
                div(style="text-align:center;margin-bottom:0.5rem;",
                    tags$span(class="badge-acm", style="font-size:1rem;padding:4px 14px;",
                              "ACM")),
                tags$h6(style="color:#8e44ad;text-align:center;",
                        "Analyse des Correspondances Multiple"),
                tags$ul(style="font-size:0.87rem;padding-left:1.2rem;",
                  tags$li(strong("Données :"), " tableau individus × Q variables"),
                  tags$li(strong("Variables :"), " ≥ 2 variables catégorielles"),
                  tags$li(strong("Résultat :"), " carte modalités ± individus"),
                  tags$li(strong("Inertie :"), " corrigée (Benzécri)"),
                  tags$li(strong("Exemple :"), " Enquête habitudes de thé")
                )
              )
            )
          ),

          br(),
          # Règle de lecture
          div(style="background:#fff8e1;border-left:4px solid #f39c12;
                     padding:0.8rem 1rem;border-radius:0 8px 8px 0;margin:1rem 0;",
            tags$strong("⚠️ Règle de lecture fondamentale :"), tags$br(),
            tags$ul(style="margin:0.4rem 0 0 0;",
              tags$li("Un point-ligne ", tags$strong("proche"), " d'un point-colonne →
                       combinaison ", tags$strong("surreprésentée"),
                       " par rapport à l'indépendance"),
              tags$li("Un point-ligne ", tags$strong("éloigné"), " d'un point-colonne →
                       combinaison ", tags$strong("sous-représentée")),
              tags$li("Un point ", tags$strong("proche de l'origine"), " → profil proche
                       du profil moyen, peu discriminant")
            )
          ),

          # Analogie ACP
          div(style="background:#f8f9fa;border-radius:8px;padding:0.8rem 1rem;margin-top:0.8rem;",
            tags$strong("🔗 Lien avec d'autres méthodes :"),
            tags$table(style="width:100%;margin-top:0.5rem;font-size:0.85rem;",
              tags$tr(
                tags$td(style="font-weight:600;color:#185fa5;width:20%;","ACP"),
                tags$td("Données continues → variance → composantes principales")),
              tags$tr(
                tags$td(style="font-weight:600;color:#185fa5;","ACS/ACM"),
                tags$td("Données catégorielles → inertie du χ² → axes factoriels")),
              tags$tr(
                tags$td(style="font-weight:600;color:#555;","Log-linéaire"),
                tags$td("Même données que l'ACS, mais teste formellement les associations")),
              tags$tr(
                tags$td(style="font-weight:600;color:#555;","CAH/HCPC"),
                tags$td("Souvent combinée à l'ACM pour identifier des profils-types"))
            )
          )
        ),

        # ── ACS vs ACM ───────────────────────────────────
        nav_panel("ACS vs ACM", br(),
          h4("Choisir la bonne méthode"),

          # Arbre de décision
          div(style="background:#f8f9fa;border-radius:10px;padding:1rem;margin-bottom:1rem;",
            tags$h6(style="color:#185fa5;font-weight:700;", "🌳 Arbre de décision"),
            div(style="font-size:0.87rem;line-height:2;",
              div(style="border-left:3px solid #185fa5;padding-left:1rem;margin:4px 0;",
                tags$strong("Mes données sont catégorielles ?"), tags$br(),
                div(style="margin-left:1rem;",
                  div("✅ Oui → continuer"),
                  div("❌ Non → ACP (continues) ou AFM (mixtes)")
                )
              ),
              div(style="border-left:3px solid #185fa5;padding-left:1rem;margin:4px 0;",
                tags$strong("J'ai exactement 2 variables ?"), tags$br(),
                div(style="margin-left:1rem;",
                  div("✅ Oui → ", tags$span(class="badge-acs","ACS")),
                  div("❌ Non (≥ 3 variables) → ", tags$span(class="badge-acm","ACM"))
                )
              ),
              div(style="border-left:3px solid #f39c12;padding-left:1rem;margin:4px 0;",
                tags$strong("Mon objectif est confirmatoire ?"), tags$br(),
                div(style="margin-left:1rem;",
                  div("✅ Oui → Modèles log-linéaires ou χ² (pas l'AC)"),
                  div("❌ Non (exploratoire) → AC appropriée")
                )
              )
            )
          ),

          # Tableau comparatif
          div(style="overflow-x:auto;",
            tags$table(class="table table-bordered table-sm",
              style="font-size:0.87rem;",
              tags$thead(style="background:#f0f0f0;",
                tags$tr(
                  tags$th("Critère"),
                  tags$th(tags$span(class="badge-acs","ACS")),
                  tags$th(tags$span(class="badge-acm","ACM"))
                )
              ),
              tags$tbody(
                tags$tr(tags$td(strong("Données d'entrée")),
                  tags$td("Tableau I × J (contingence)"),
                  tags$td("Tableau n × Q (individus × variables)")),
                tags$tr(tags$td(strong("Nb de variables")),
                  tags$td("2"),
                  tags$td("≥ 2 (idéalement ≥ 3)")),
                tags$tr(tags$td(strong("Unités représentées")),
                  tags$td("Modalités lignes + colonnes"),
                  tags$td("Modalités + individus")),
                tags$tr(tags$td(strong("Mesure d'association")),
                  tags$td("Inertie totale = χ²/N"),
                  tags$td("Inertie brute = K/Q−1 → corriger")),
                tags$tr(tags$td(strong("Sélection des axes")),
                  tags$td("Scree plot, % cumulé"),
                  tags$td("Kaiser modifié : λ > 1/Q")),
                tags$tr(tags$td(strong("Packages R")),
                  tags$td(tags$code("CA() | ca::ca()")),
                  tags$td(tags$code("MCA() + HCPC()"))),
                tags$tr(tags$td(strong("Résultat typique")),
                  tags$td("Gradient ou groupes de modalités"),
                  tags$td("Profils-types, axes sociaux"))
              )
            )
          )
        ),

        # ── Concepts clés ─────────────────────────────────
        nav_panel("Concepts clés", br(),
          h4("Vocabulaire essentiel"),

          # Tableau glossaire enrichi
          div(style="font-size:0.87rem;",
            lapply(list(
              list(terme="Profil",
                   def="Distribution conditionnelle d'une ligne ou colonne.",
                   detail="Le profil de la ligne i : r_i = (n_ij / n_i+)_j. L'AC compare les profils entre eux — deux lignes aux profils identiques sont superposées sur la carte.",
                   formule="r_i(j) = n_ij / n_i+",
                   couleur=col_bleu),
              list(terme="Inertie totale",
                   def="Dispersion globale des profils autour du profil moyen.",
                   detail="Analogue de la variance totale en ACP. Plus l'inertie est grande, plus les associations entre variables sont fortes. Un χ² significatif justifie l'AC.",
                   formule="φ² = χ²/N",
                   couleur=col_bleu),
              list(terme="Valeur propre λ_k",
                   def="Inertie expliquée par l'axe k. La somme = inertie totale.",
                   detail="La première valeur propre est toujours la plus grande. Le scree plot les représente en ordre décroissant.",
                   formule="Σ λ_k = φ²",
                   couleur=col_bleu),
              list(terme="Contribution absolue",
                   def="Part de l'inertie de l'axe k due à la modalité m.",
                   detail="Une contribution > 100/K (K = nb modalités) signale une modalité influente — elle a 'construit' cet axe. Somme sur toutes les modalités = 100%.",
                   formule="ctr_mk = f_m × G_mk² / λ_k × 100",
                   couleur=col_orange),
              list(terme="cos² (qualité de représentation)",
                   def="Part de la distance à l'origine expliquée par les axes retenus.",
                   detail="cos² ≥ 0.5 : modalité bien représentée. cos² < 0.3 : position sur la carte peu fiable — interpréter avec prudence.",
                   formule="cos²_mk = G_mk² / Σ_k G_mk²",
                   couleur=col_vert),
              list(terme="Correction de Benzécri (ACM)",
                   def="Recalibrage des valeurs propres pour des % d'inertie interprétables.",
                   detail="En ACM brute, l'inertie = K/Q−1 quelle que soit la force des associations. Benzécri corrige en ne retenant que les axes avec λ > 1/Q.",
                   formule="λ̃_k = (Q/(Q−1))² × (λ_k − 1/Q)²",
                   couleur=col_violet)
            ), function(item) {
              div(style=paste0("border-left:4px solid ", item$couleur,
                               ";padding:0.6rem 1rem;margin:8px 0;",
                               "border-radius:0 6px 6px 0;background:#f8f9fa;"),
                div(style="display:flex;justify-content:space-between;align-items:baseline;",
                  tags$strong(style=paste0("color:", item$couleur, ";font-size:0.95rem;"),
                              item$terme),
                  tags$code(style="font-size:0.78rem;color:#555;background:#eee;
                                   padding:1px 6px;border-radius:4px;",
                            item$formule)
                ),
                p(style="margin:3px 0 2px;", item$def),
                tags$em(style="font-size:0.82rem;color:#666;", item$detail)
              )
            })
          )
        ),

        # ── Géométrie ────────────────────────────────────
        nav_panel("Géométrie", br(),
          h4("La géométrie de l'AC"),

          div(style="background:#f0f7ff;border-left:3px solid #185fa5;
                     padding:0.8rem 1rem;border-radius:0 8px 8px 0;margin-bottom:1rem;",
            tags$strong("Idée centrale :"),
            " L'AC représente les profils comme des points dans un espace
              géométrique, en utilisant une ", tags$strong("distance pondérée"),
            " (distance du χ²) qui tient compte des fréquences marginales."),

          # Distance du chi²
          div(style="margin-bottom:1rem;",
            tags$h6(style="color:#185fa5;font-weight:700;", "1. La distance du χ²"),
            p(style="font-size:0.87rem;",
              paste0("La distance entre deux profils-lignes i et i' est pondérée par l'inverse ",
                     "des fréquences marginales des colonnes. Une modalité rare ",
                     "(f_j petit) est plus discriminante — elle reçoit un poids plus grand.")),
            div(style="background:#f8f9fa;border-radius:6px;padding:0.6rem 1rem;
                       font-family:monospace;font-size:0.85rem;text-align:center;",
              "d²(i, i') = Σⱼ (1/f_+j) × (r_ij − r_i'j)²"
            ),
            div(style="font-size:0.83rem;color:#555;margin-top:6px;",
              tags$strong("Propriété clé :"), " l'équivalence distributionnelle — ",
              "fusionner deux colonnes aux profils identiques ne change pas les distances
               entre lignes.")
          ),

          # Inertie
          div(style="margin-bottom:1rem;",
            tags$h6(style="color:#185fa5;font-weight:700;", "2. L'inertie"),
            p(style="font-size:0.87rem;",
              "L'inertie totale φ² = χ²/N mesure la dispersion des profils autour
               du profil moyen (l'origine). Un axe factoriel maximise l'inertie
               projetée — il capte la direction de plus grande variabilité."),
            div(style="background:#f8f9fa;border-radius:6px;padding:0.6rem 1rem;
                       font-family:monospace;font-size:0.85rem;text-align:center;",
              "φ² = Σᵢ fᵢ₊ × d²(rᵢ, r̄) = χ²/N = Σₖ λₖ"
            )
          ),

          # Relation barycentriqe
          div(style="margin-bottom:1rem;",
            tags$h6(style="color:#185fa5;font-weight:700;",
                    "3. La relation barycentriqe (transition)"),
            div(style="background:#f0f7ee;border-left:3px solid #27ae60;
                       padding:0.8rem 1rem;border-radius:0 8px 8px 0;",
              p(style="font-size:0.87rem;margin:0;",
                "La position d'une ligne sur la carte est le ", tags$strong("barycentre pondéré"),
                " des positions des colonnes — et vice versa. C'est pourquoi deux modalités
                 proches ont des profils similaires."),
              div(style="font-family:monospace;font-size:0.82rem;margin-top:6px;
                         text-align:center;",
                "F_ik = (1/√λₖ) × Σⱼ rᵢⱼ × G_jk"
              )
            )
          ),

          # Types de cartes
          div(
            tags$h6(style="color:#185fa5;font-weight:700;", "4. Carte symétrique vs asymétrique"),
            tags$table(class="table table-sm table-bordered",
              style="font-size:0.85rem;",
              tags$thead(tags$tr(
                tags$th("Type"), tags$th("Lignes"), tags$th("Colonnes"), tags$th("Usage")
              )),
              tags$tbody(
                tags$tr(
                  tags$td(strong("Symétrique")),
                  tags$td("Coord. principales"),
                  tags$td("Coord. principales"),
                  tags$td("Vue globale équilibrée")
                ),
                tags$tr(
                  tags$td(strong("Asymétrique (lignes)")),
                  tags$td("Coord. principales"),
                  tags$td("Coord. standard"),
                  tags$td("Distances lignes exactes")
                ),
                tags$tr(
                  tags$td(strong("Asymétrique (colonnes)")),
                  tags$td("Coord. standard"),
                  tags$td("Coord. principales"),
                  tags$td("Distances colonnes exactes")
                )
              )
            ),
            div(style="font-size:0.82rem;color:#c0392b;",
              "⚠️ Sur une carte ", tags$strong("symétrique"), ", les distances entre
               un point-ligne et un point-colonne ne sont pas directement comparables —
               ils appartiennent à deux espaces métriques différents.")
          )
        ),

        # ── Guide d'utilisation ───────────────────────────
        nav_panel("Guide d'utilisation", br(),
          h4("Démarche d'analyse recommandée"),

          div(style="background:#fff8e1;border-left:4px solid #f39c12;
                     padding:0.8rem 1rem;border-radius:0 8px 8px 0;margin-bottom:1rem;",
            tags$strong("Rappel :"),
            " L'AC est ", tags$strong("exploratoire"), " — elle génère des hypothèses
              plutôt qu'elle ne les teste. Toujours valider par les contributions
              et les cos² avant d'interpréter."),

          # ACS
          tags$h5(tags$span(class="badge-acs","ACS"), " — 6 étapes"),
          tags$ol(style="font-size:0.87rem;line-height:2;",
            tags$li(strong("Vérifier l'association"), " — χ² significatif ? Inertie φ² = χ²/N"),
            tags$li(strong("Choisir le tableau"), " — éviter les cellules < 5 (ajouter 0.5 si nécessaire)"),
            tags$li(strong("Sélectionner les axes"), " — scree plot, coude, % cumulé ≥ 70%"),
            tags$li(strong("Identifier les modalités influentes"), " — contribution > 100/K"),
            tags$li(strong("Lire la carte"), " — proximités, pôles, thème de chaque axe"),
            tags$li(strong("Vérifier le cos²"), " — ignorer les modalités avec cos² < 0.3")
          ),

          br(),
          # ACM
          tags$h5(tags$span(class="badge-acm","ACM"), " — 7 étapes"),
          tags$ol(style="font-size:0.87rem;line-height:2;",
            tags$li(strong("Préparer les données"), " — facteurs, pas de NA, modalités suffisamment fréquentes (> 5%)"),
            tags$li(strong("Appliquer Kaiser modifié"), " — retenir axes avec λ > 1/Q"),
            tags$li(strong("Lire l'inertie corrigée"), " — correction de Benzécri pour des % interprétables"),
            tags$li(strong("Nommer les axes"), " — contributions + dimdesc() + démarche en 3 étapes"),
            tags$li(strong("Lire la carte"), " — modalités proches de l'origine = fréquentes, peu discriminantes"),
            tags$li(strong("Superposer les individus"), " — si N raisonnable (< 500)"),
            tags$li(strong("Classifier avec HCPC"), " — identifier 3–5 profils-types")
          ),

          br(),
          # Interprétation des axes - rappel
          div(style="background:#f8f9fa;border-radius:8px;padding:0.8rem 1rem;",
            tags$strong("🔑 Les 3 étapes pour interpréter un axe :"),
            tags$ol(style="margin:0.5rem 0 0 0;font-size:0.87rem;line-height:1.8;",
              tags$li(strong("Qui contribue ?"), " — modalités avec contribution > 100/K"),
              tags$li(strong("Qui s'oppose ?"), " — pôle + vs pôle − parmi les modalités influentes"),
              tags$li(strong("Quel thème ?"), " — un concept commun à toute l'opposition")
            ),
            div(style="font-size:0.82rem;color:#888;margin-top:6px;",
              "Vérifier : cos² ≥ 0.5 (fiable), plusieurs modalités des deux côtés,
               axe interprétable comme un seul concept.")
          )    # fin div(3-étapes)
        )      # fin nav_panel Guide
      )        # fin navset_pill
    ) 
  ),            # fin nav_panel Introduction

  # ======================================================
  # PARAMÈTRES
  # ======================================================
  nav_panel("⚙️ Paramètres",
    div(class="container-fluid py-3",
      fluidRow(
        column(3,
          div(style="margin-bottom:10px;",
            radioButtons("source_ca", "Source de données :",
              choices=c("Données simulées"="sim",
                        "Exemple réel"="reel"),
              selected="reel", inline=FALSE)
          )
        ),
        column(3,
          div(style="margin-bottom:14px;",
            radioButtons("mode_ca", "Type d'analyse :",
              choices=c("AC Simple (ACS)"="acs",
                        "AC Multiple (ACM)"="acm"),
              selected="acs", inline=FALSE)
          )
        )
      ),

      # ── Mode Exemple réel ──────────────────────────────
      conditionalPanel("input.source_ca == 'reel'",
        fluidRow(
          column(5,
            card(
              card_header("📊 Exemple"),
              conditionalPanel("input.mode_ca == 'acs'",
                selectInput("exemple_acs", NULL,
                  choices=list(
                    "── Exemples classiques ──" = list(
                      "HairEyeColor — Cheveux × Yeux"              = "hair_eye",
                      "Fumeurs — Statut × Département"             = "fumeurs",
                      "Arthritis — Traitement × Amélioration"      = "arthritis",
                      "Titanic — Classe × Survie"                  = "titanic",
                      "UCBAdmissions — Admission × Sexe"           = "ucb",
                      "GSS — Confession × Race"                    = "gss"
                    ),
                    "── Données haïtiennes ──" = list(
                      "Haïti 2011 — Candidats × Régions (simulé)"  = "elections_haiti"
                    )
                  ), selected="hair_eye")
              ),
              conditionalPanel("input.mode_ca == 'acm'",
                selectInput("exemple_acm", NULL,
                  choices=list(
                    "── Exemples classiques ──" = list(
                      "Tea — Habitudes de consommation de thé"      = "tea",
                      "Poison — Intoxication alimentaire"            = "poison",
                      "Health — Profil de santé"                     = "health",
                      "HDV2003 — Enquête Histoire de Vie (questionr)" = "hdv2003"
                    ),
                    "── Données haïtiennes ──" = list(
                      "Haïti — Profil socio-politique (simulé)"      = "attitudes_haiti"
                    )
                  ), selected="tea")
              ),
              br(),
              actionButton("charger_exemple_ca", "▶ Charger l'exemple",
                           class="btn-primary w-100")
            )
          ),
          column(7,
            card(
              card_header("ℹ️ Description"),
              uiOutput("info_exemple_ca")
            )
          )
        )
      ),

      # ── Mode Simulé ACS ───────────────────────────────
      conditionalPanel("input.source_ca == 'sim' && input.mode_ca == 'acs'",
        card(
          card_header("⚙️ Tableau de contingence simulé"),
          navset_pill(
            nav_panel("Aléatoire",
              br(),
              fluidRow(
                column(3, numericInput("sim_nlignes", "Nb lignes (I) :",
                           value=4, min=2, max=10, step=1)),
                column(3, numericInput("sim_ncols", "Nb colonnes (J) :",
                           value=4, min=2, max=10, step=1)),
                column(3, numericInput("sim_ntotal", "Effectif total :",
                           value=500, min=50, max=10000, step=50)),
                column(3, numericInput("sim_seed", "Graine :",
                           value=123, min=1, step=1))
              ),
              sliderInput("sim_association",
                "Force de l'association (0 = indépendance, 1 = max) :",
                min=0, max=1, value=0.5, step=0.05, width="100%"),
              div(style="text-align:center;margin-top:8px;",
                actionButton("generer_ca", "▶ Générer le tableau",
                             class="btn-primary btn-lg",
                             style="border-radius:20px;padding:8px 35px;"))
            ),
            nav_panel("Profils contrôlés",
              br(),
              div(style="background:#f0f7ff;border-left:3px solid #185fa5;
                         padding:0.6rem 1rem;border-radius:0 6px 6px 0;
                         margin-bottom:10px;font-size:0.85rem;",
                tags$strong("Principe :"),
                " Spécifiez directement les profils-lignes (% par colonne).
                  Cela permet de placer les lignes exactement où vous souhaitez
                  sur la carte des correspondances."),
              fluidRow(
                column(4, numericInput("sim_nlignes_p", "Nb lignes (I) :",
                           value=3, min=2, max=6, step=1)),
                column(4, numericInput("sim_ncols_p", "Nb colonnes (J) :",
                           value=3, min=2, max=6, step=1)),
                column(4, numericInput("sim_ntotal_p", "Effectif total :",
                           value=300, min=50, max=5000, step=50))
              ),
              uiOutput("profils_libres_ui"),
              div(style="text-align:center;margin-top:8px;",
                actionButton("generer_profils", "▶ Générer depuis profils",
                             class="btn-success btn-lg",
                             style="border-radius:20px;padding:8px 35px;"))
            )
          )
        )
      ),

      # ── Mode Simulé ACM ───────────────────────────────
      conditionalPanel("input.source_ca == 'sim' && input.mode_ca == 'acm'",
        card(
          card_header("⚙️ Données ACM simulées"),
          fluidRow(
            column(4, numericInput("sim_nobs", "Nb individus (N) :",
                       value=300, min=50, max=5000, step=50)),
            column(4, numericInput("sim_nvars", "Nb variables (2–6) :",
                       value=4, min=2, max=6, step=1)),
            column(4, numericInput("sim_seed_acm", "Graine :",
                       value=42, min=1, step=1))
          ),
          sliderInput("sim_association_acm",
            "Force de l'association entre variables (0 = indépendance) :",
            min=0, max=1, value=0.5, step=0.05, width="100%"),
          uiOutput("sim_vars_acm_ui"),
          div(style="text-align:center;margin-top:8px;",
            actionButton("generer_acm", "▶ Générer les données",
                         class="btn-primary btn-lg",
                         style="border-radius:20px;padding:8px 35px;"))
        )
      ),

      card(
        card_header("🔧 Calcul"),
        numericInput("n_axes", "Nb d'axes à calculer :",
                     value=5, min=2, max=10, step=1)
      )
    )
  ),

  # ======================================================
  # DONNÉES
  # ======================================================
  nav_panel("📊 Données",
    div(class="container-fluid py-3",
      uiOutput("donnees_ui")
    )
  ),

  # ======================================================
  # ANALYSE
  # ======================================================
  nav_panel("🔬 Analyse",
    div(class="container-fluid py-3",
      uiOutput("analyse_ui")
    )
  ),

  # ======================================================
  # VISUALISATIONS
  # ======================================================
  nav_panel("📈 Visualisations",
    div(class="container-fluid py-3",
      fluidRow(
        column(3, uiOutput("sidebar_visu"),
               br(),
               div(style="text-align:center;",
                 downloadButton("dl_carte_png",
                   "📥 Carte (PNG)",
                   class="btn-outline-secondary btn-sm w-100",
                   style="border-radius:20px;font-size:0.82rem;"))),
        column(9, uiOutput("visu_ui"))
      )
    )
  ),

  # ======================================================
  # CONTRIBUTIONS
  # ======================================================
  nav_panel("🔢 Contributions",
    div(class="container-fluid py-3",
      fluidRow(
        column(3, uiOutput("sidebar_contrib")),
        column(9, uiOutput("contrib_ui"))
      )
    )
  ),

  # ======================================================
  # INTERPRÉTATION
  # ======================================================
  nav_panel("📖 Interprétation",
    div(class="container-fluid py-3",
      fluidRow(
        column(3, uiOutput("sidebar_interp")),
        column(9,
          uiOutput("interp_ui"),
          hr(),
          div(style="text-align:center;margin:1.5rem 0;",
            downloadButton("telecharger_rapport_ca",
              "📄 Générer le rapport complet (HTML)",
              class="btn-primary btn-lg",
              style="border-radius:25px;padding:12px 30px;"))
        )
      )
    )
  ),

  # ======================================================
  # SYNTAXE
  # ======================================================
  nav_panel("💻 Syntaxe",
    div(class="container-fluid py-3",
      navset_pill(
        nav_panel("R", br(),
          p("Code R reproductible pour l'analyse courante."),
          downloadButton("dl_syntaxe_r_ca",
            "⬇ Télécharger le code R (.R)",
            class="btn-primary btn-sm",
            style="margin-bottom:12px;border-radius:20px;"),
          verbatimTextOutput("syntaxe_r_ca")),
        nav_panel("Stata", br(),
          p("Syntaxe Stata équivalente."),
          downloadButton("dl_syntaxe_stata_ca",
            "⬇ Télécharger (.do)",
            class="btn-primary btn-sm",
            style="margin-bottom:12px;border-radius:20px;"),
          verbatimTextOutput("syntaxe_stata_ca")),
        nav_panel("SPSS", br(),
          p("Syntaxe SPSS équivalente."),
          downloadButton("dl_syntaxe_spss_ca",
            "⬇ Télécharger (.sps)",
            class="btn-primary btn-sm",
            style="margin-bottom:12px;border-radius:20px;"),
          verbatimTextOutput("syntaxe_spss_ca"))
      )
    )
  ),

  # ======================================================
  # LABORATOIRE
  # ======================================================
  nav_panel("🧪 Laboratoire",
    div(class="container-fluid py-3", style="max-width:960px;",
      div(style="background:linear-gradient(135deg,#2c3e50,#8e44ad);
                 color:white;padding:1rem 1.4rem;border-radius:10px;
                 margin-bottom:1.2rem;",
        tags$h4(style="margin:0;font-weight:300;","🧪 Laboratoire guidé"),
        tags$p(style="margin:0.4rem 0 0;opacity:0.9;font-size:0.9rem;",
          "Exercices progressifs pour maîtriser l'ACS et l'ACM.")
      ),
      uiOutput("labo_ca_ui")
    )
  ),
  # Lien vers le manuel
  nav_spacer(),
  nav_item(tags$head(tags$style(HTML("
  a.lien-manuel { display: inline-block; padding: 8px 20px !important; border: 2px solid #0d6efd !important; border-radius: 8px !important;
    background: #fff !important; color: #0a58ca !important; font-size: 19px; font-weight: 600; line-height: 1.4; white-space: nowrap; text-decoration: none; }
  a.lien-manuel:hover, a.lien-manuel:focus { background: #0d6efd !important; color: #fff !important; }
  @media (max-width: 600px) { a.lien-manuel { padding: 6px 9px !important; font-size: 16px; } }
  li:has(> a.lien-manuel), .nav-item:has(> a.lien-manuel) { margin-left: auto; }
  .navbar .nav-link.active { color: #fff !important; font-weight: 700; }
  .navbar a.lien-manuel, .nav a.lien-manuel { padding: 4px 14px !important; font-size: 18px; }
"))),
    tags$a("📖 Manuel", class = "lien-manuel", target = "_blank", rel = "noopener",
      title = "Ouvrir le manuel : Analyse des correspondances",
      href = "https://dcstats.org/simCA/"))

)

# ============================================================
# SERVER
# ============================================================
server <- function(input, output, session) {

  # ── Widget sidebar axes/options ──────────────────────────
  sidebar_axes_ui <- function(mode="acs", show_carte=TRUE,
                               show_indiv=FALSE) {
    div(class="sidebar-ca",
      tags$h6("⚙️ Options du plan"),
      # Sélecteur visuel d'axes avec scree plot miniature
      div(style="margin-bottom:8px;",
        tags$label(class="form-label", "Plan factoriel :"),
        uiOutput("axe_selector_ui")
      ),
      hr(style="margin:8px 0;"),
      if (show_carte) {
        div(style="margin-bottom:8px;",
          tags$label(class="form-label", "Type de carte (ACS) :"),
          conditionalPanel("input.mode_ca == 'acs'",
            selectInput("type_carte", NULL,
              choices=c(
                "Symétrique"="symetrique",
                "Asymétrique (lignes en princ.)"="asymetrique_lignes",
                "Asymétrique (colonnes en princ.)"="asymetrique_cols"),
              selected="symetrique",
              width="100%"))
        )
      } else NULL,
      if (show_indiv) {
        div(
          conditionalPanel("input.mode_ca == 'acm'",
            checkboxInput("afficher_individus",
              "Afficher les individus", value=FALSE)),
          conditionalPanel("input.mode_ca == 'acm'",
            checkboxInput("acm_ellipses",
              "Ellipses par variable", value=FALSE)),
          conditionalPanel("input.mode_ca == 'acm'",
            checkboxInput("acm_col_contrib",
              "Colorier par contribution", value=TRUE))
        )
      } else NULL,
      hr(style="margin:8px 0;"),
      numericInput("taille_pts", "Taille des points :", 
                   value=4, min=2, max=8, width="100%")
    )
  }

  # ── Données réactives ──────────────────────────────────
  donnees_ca    <- reactiveVal(NULL)  # tableau (ACS) ou data.frame (ACM)
  res_ca_obj    <- reactiveVal(NULL)  # résultat CA() ou MCA()
  mode_courant  <- reactiveVal("acs")
  source_info   <- reactiveVal(list(nom="", ref=""))

  # Synchroniser le mode
  observe({ mode_courant(input$mode_ca) })

  # ── Chargement exemple réel ────────────────────────────
  observeEvent(input$charger_exemple_ca, {
    mode <- input$mode_ca
    if (mode == "acs") {
      ex <- exemples_acs[[input$exemple_acs]]
    } else {
      ex <- exemples_acm[[input$exemple_acm]]
    }
    req(!is.null(ex))
    tryCatch({
      dat <- ex$charger()
      donnees_ca(dat)
      res_ca_obj(NULL)
      source_info(list(nom=ex$nom, ref=ex$ref))
      isolate(ajuster_ca())
      showNotification(
        tagList(icon("check-circle"), " Exemple ", tags$strong(ex$nom),
                " chargé et analysé"),
        type="message", duration=4)
    }, error=function(e) {
      showNotification(paste("Erreur :", e$message), type="error")
    })
  })

  # ── Génération simulée ACS ─────────────────────────────
  observeEvent(input$generer_ca, {
    req(input$mode_ca == "acs")
    tab <- simuler_tableau_acs(
      n_lignes=input$sim_nlignes,
      n_cols=input$sim_ncols,
      n_total=input$sim_ntotal,
      force_association=input$sim_association,
      seed=input$sim_seed
    )
    donnees_ca(tab)
    res_ca_obj(NULL)
    source_info(list(nom="Données simulées", ref=""))
    isolate(ajuster_ca())
    showNotification("Tableau simulé généré et analysé.", type="message")
  })

  # ── UI profils libres ACS ─────────────────────────────
  output$profils_libres_ui <- renderUI({
    ni <- input$sim_nlignes_p %||% 3
    nj <- input$sim_ncols_p   %||% 3
    noms_lignes <- paste0("L", seq_len(ni))
    noms_cols   <- paste0("C", seq_len(nj))
    # Profils par défaut : uniforme + légère variation diagonale
    tagList(
      p(em(style="font-size:0.82rem;color:#666;",
        "Entrez les proportions (%) pour chaque ligne. Les valeurs seront
         normalisées automatiquement pour sommer à 100%.")),
      lapply(seq_len(ni), function(i) {
        # Profil de départ : surreprésenter la colonne i
        vals_defaut <- rep(round(100/nj, 0), nj)
        vals_defaut[((i-1) %% nj) + 1] <- vals_defaut[((i-1) %% nj) + 1] + 20
        fluidRow(
          column(2, br(), tags$strong(paste0("Ligne ", i, " :"),
                          style="font-size:0.88rem;")),
          lapply(seq_len(nj), function(j) {
            column(max(1, floor(10/nj)),
              numericInput(paste0("prof_", i, "_", j),
                           paste0("C", j),
                           value=vals_defaut[j],
                           min=0, max=100, step=5))
          })
        )
      })
    )
  })

  observeEvent(input$generer_profils, {
    req(input$mode_ca == "acs")
    ni <- input$sim_nlignes_p %||% 3
    nj <- input$sim_ncols_p   %||% 3
    N  <- input$sim_ntotal_p  %||% 300
    # Récupérer les profils saisis
    profs <- matrix(0, ni, nj)
    for (i in seq_len(ni))
      for (j in seq_len(nj)) {
        v <- input[[paste0("prof_", i, "_", j)]] %||% (100/nj)
        profs[i, j] <- max(0, v)
      }
    # Normaliser chaque ligne à 1
    profs <- profs / rowSums(profs)
    # Générer le tableau à partir des profils
    # Marges lignes uniformes par défaut
    marg_r <- rep(N/ni, ni)
    tab <- round(profs * marg_r)
    tab[tab < 1] <- 1  # éviter les zéros
    dimnames(tab) <- list(
      paste0("L", seq_len(ni)),
      paste0("C", seq_len(nj)))
    donnees_ca(tab)
    res_ca_obj(NULL)
    source_info(list(nom="Profils contrôlés (simulé)", ref=""))
    isolate(ajuster_ca())
    showNotification("Tableau généré depuis les profils spécifiés.",
                     type="message")
  })

  # ── UI variables simulées ACM ──────────────────────────
  output$sim_vars_acm_ui <- renderUI({
    n <- input$sim_nvars %||% 4
    tagList(lapply(seq_len(n), function(i) {
      fluidRow(
        column(4, textInput(paste0("sim_var_nom_", i),
               paste0("Variable ", i, " :"),
               value=paste0("Var", i))),
        column(4, numericInput(paste0("sim_var_nmod_", i),
               "Modalités :", value=3, min=2, max=6)),
        column(4, br(), em(style="font-size:0.82rem;color:#888;",
               "Les noms seront Mod1, Mod2..."))
      )
    }))
  })

  # ── Génération simulée ACM ─────────────────────────────
  observeEvent(input$generer_acm, {
    req(input$mode_ca == "acm")
    n <- input$sim_nvars %||% 4
    vars_config <- lapply(seq_len(n), function(i) {
      nm  <- input[[paste0("sim_var_nom_", i)]] %||% paste0("Var", i)
      nmod <- input[[paste0("sim_var_nmod_", i)]] %||% 3
      list(nom=nm, modalites=paste0("Mod", seq_len(nmod)))
    })
    df <- simuler_donnees_acm(input$sim_nobs, vars_config,
                               seed=input$sim_seed_acm,
                               force_association=input$sim_association_acm %||% 0.5)
    donnees_ca(df)
    res_ca_obj(NULL)
    source_info(list(nom="Données simulées ACM", ref=""))
    isolate(ajuster_ca())
    showNotification("Données ACM simulées et analysées.", type="message")
  })

  # ── Description exemple ────────────────────────────────
  output$info_exemple_ca <- renderUI({
    ex <- if (input$mode_ca == "acs")
      exemples_acs[[input$exemple_acs]]
    else
      exemples_acm[[input$exemple_acm]]
    req(!is.null(ex))

    mode <- input$mode_ca

    # Bloc variables
    vars_ui <- if (!is.null(ex$variables)) {
      vl <- ex$variables
      div(style="background:#f8f9fa;border-radius:6px;padding:0.5rem 0.8rem;
                 margin:6px 0;font-size:0.83rem;",
        tags$strong("📋 Variables :"), tags$br(),
        if (mode=="acs") tagList(
          if (!is.null(vl$lignes))   div(tags$em("Lignes : "),   vl$lignes),
          if (!is.null(vl$colonnes)) div(tags$em("Colonnes : "), vl$colonnes),
          if (!is.null(vl$note))     div(style="color:#888;font-style:italic;
                                              margin-top:3px;", vl$note)
        ) else {
          if (!is.null(vl$vars)) div(vl$vars) else NULL
        }
      )
    } else NULL

    # Bloc question
    qst_ui <- if (!is.null(ex$question)) {
      div(style="background:#f0f7ff;border-left:3px solid #185fa5;
                 padding:0.5rem 0.8rem;border-radius:0 6px 6px 0;
                 margin:6px 0;font-size:0.83rem;",
        tags$strong("❓ Question de recherche :"), tags$br(),
        ex$question)
    } else NULL

    # Bloc attendu
    att_ui <- if (!is.null(ex$attendu)) {
      div(style="background:#f0f7ee;border-left:3px solid #27ae60;
                 padding:0.5rem 0.8rem;border-radius:0 6px 6px 0;
                 margin:6px 0;font-size:0.83rem;",
        tags$strong("💡 Structure attendue :"), tags$br(),
        ex$attendu)
    } else NULL

    # Taille et référence
    meta_ui <- div(
      style="font-size:0.80rem;color:#666;margin-top:6px;",
      if (!is.null(ex$taille))
        div(tags$strong("Taille : "), ex$taille),
      div(style="margin-top:3px;",
          tags$em(paste0("Réf. : ", ex$ref)))
    )

    div(
      p(style="font-size:0.87rem;margin-bottom:6px;", ex$desc),
      vars_ui,
      qst_ui,
      att_ui,
      meta_ui
    )
  })

  # ── Ajustement CA / MCA ────────────────────────────────
  ajuster_ca <- reactive({
    dat <- donnees_ca()
    req(!is.null(dat))
    mode <- mode_courant()
    n_ax <- input$n_axes %||% 5
    tryCatch({
      if (mode == "acs") {
        req(is.matrix(dat) || is.data.frame(dat) && !is.data.frame(dat))
        if (is.data.frame(dat)) dat <- as.matrix(dat)
        res <- CA(dat, ncp=n_ax, graph=FALSE)
      } else {
        req(is.data.frame(dat))
        # S'assurer que toutes les colonnes sont des facteurs
        for (cn in names(dat))
          dat[[cn]] <- as.factor(dat[[cn]])
        res <- MCA(dat, ncp=n_ax, graph=FALSE)
      }
      res_ca_obj(res)
      res
    }, error=function(e) {
      showNotification(paste("Erreur analyse :", e$message),
                       type="error", duration=10)
      NULL
    })
  })

  # ── Onglet Données ─────────────────────────────────────
  output$donnees_ui <- renderUI({
    dat <- donnees_ca()
    if (is.null(dat)) return(
      div(class="alert alert-warning",
        "⚠️ Aucune donnée disponible. Allez dans ⚙️ Paramètres."))

    mode <- mode_courant()

    if (mode == "acs") {
      # ACS : tableau de contingence
      if (!is.matrix(dat)) dat <- as.matrix(dat)
      N      <- sum(dat)
      chi2_t <- suppressWarnings(chisq.test(dat, correct=FALSE))
      iner   <- round(chi2_t$statistic / N, 4)

      # ── Bloc χ² proéminent ───────────────────────────
      local({
        p_val   <- chi2_t$p.value
        signif  <- p_val < 0.05
        etoiles <- if (p_val < .001) "***" else if (p_val < .01) "**" else if (p_val < .05) "*" else ""
        p_fmt   <- if (p_val < .001) "< .001" else paste0("= ", round(p_val, 3))
        col_bg  <- if (signif) "#f0f7ee" else "#fff8e1"
        col_brd <- if (signif) "#27ae60"  else "#f39c12"
        col_txt <- if (signif) "#1e8449"  else "#b7770d"
        msg     <- if (signif)
          paste0("✅ L'association est significative (p ", p_fmt, " ", etoiles,
                 ") — l'AC est justifiée.")
       else
          paste0("⚠️ L'association n'est pas significative (p ", p_fmt,
                 ") — interpréter l'AC avec prudence.")
        force <- if (iner >= 0.30) "forte"
                 else if (iner >= 0.10) "modérée"
                 else if (iner >= 0.05) "faible"
                 else "très faible"

        div(style=paste0("background:", col_bg, ";border:2px solid ", col_brd, ";",
                         "border-radius:10px;padding:0.9rem 1.2rem;margin-bottom:12px;"),
          fluidRow(
            column(8,
              div(style=paste0("font-size:0.95rem;font-weight:600;color:", col_txt, ";"),
                msg),
              div(style="font-size:0.83rem;color:#555;margin-top:4px;",
                sprintf("χ²(%d) = %.2f  |  N = %d  |  Inertie totale φ² = %.4f (%s)",
                  chi2_t$parameter, chi2_t$statistic, N, iner, force))
            ),
            column(4, style="text-align:right;",
              div(style=paste0("display:inline-block;background:", col_brd, ";",
                               "color:white;border-radius:8px;padding:0.4rem 1rem;",
                               "font-size:0.85rem;font-weight:600;"),
                sprintf("φ² = %.4f", iner)),
              tags$br(),
              div(style="font-size:0.75rem;color:#888;margin-top:3px;",
                sprintf("Tableau %d × %d", nrow(dat), ncol(dat)))
            )
          )
        )
      })

      navset_card_tab(
        nav_panel("Tableau observé",
          DTOutput("dt_tableau_obs")
        ),
        nav_panel("Mosaic plot",
          p(em("Largeur des colonnes proportionnelle aux marges.
                Couleur = résidu de Pearson : bleu = surreprésentation,
                rouge = sous-représentation par rapport à l'indépendance.")),
          plotOutput("mosaic_acs", height=420)
        ),
        nav_panel("Profils lignes (%)",
          p(em("Chaque ligne = distribution conditionnelle de la colonne
                sachant la ligne. Somme = 100% par ligne.")),
          DTOutput("dt_profils_lignes")
        ),
        nav_panel("Profils colonnes (%)",
          p(em("Chaque colonne = distribution conditionnelle de la ligne
                sachant la colonne. Somme = 100% par colonne.")),
          DTOutput("dt_profils_cols")
        ),
        nav_panel("Profil moyen",
          p(em("Le profil moyen (profil de la marge) sert de référence :
                c'est ce qu'on observerait sous l'indépendance.")),
          DTOutput("dt_profil_moyen")
        ),
        nav_panel("💾 Export",
  div(style="padding:1rem;",
    radioButtons("export_format_data", "Format :",
      choices=c("CSV"="csv","Stata (.dta)"="dta",
                "SPSS (.sav)"="sav"),
      selected="csv", inline=TRUE),
    conditionalPanel("input.mode_ca == 'acs'",
      radioButtons("export_shape_acs", "Structure (ACS) :",
        choices=c("Tableau de contingence"="contingence",
                  "Format long (ligne, colonne, effectif)"="long"),
        selected="contingence", inline=TRUE)
    ),
    conditionalPanel("input.mode_ca == 'acm'",
      radioButtons("export_shape_acm", "Structure (ACM) :",
        choices=c("Large (individus × variables)"="large",
                  "Long (individu, variable, modalité)"="long"),
        selected="large", inline=TRUE)
    ),
    br(),
    downloadButton("dl_donnees", "📥 Télécharger les données",
                   class="btn-primary btn-lg",
                   style="border-radius:20px;")
  )
)
      )
} else {
      # ACM : tableau individus × variables
      navset_card_tab(
        nav_panel("Données brutes",
          div(style="font-size:0.87rem;color:#555;margin-bottom:8px;",
            sprintf("N = %d individus, %d variables catégorielles",
              nrow(dat), ncol(dat))),
          DTOutput("dt_acm_brut")
        ),
        nav_panel("Tableau disjonctif",
          p(em("Le tableau disjonctif complet code chaque modalité en 0/1.
                L'ACM est l'ACS de ce tableau.")),
          DTOutput("dt_disjonctif")
        ),
        nav_panel("Distributions marginales",
          uiOutput("dt_marginals_acm")
        ),
        nav_panel("💾 Export",
          div(style="padding:1rem;",
            radioButtons("export_format_data", "Format :",
              choices=c("CSV"="csv","Stata (.dta)"="dta",
                        "SPSS (.sav)"="sav"),
              selected="csv", inline=TRUE),
            conditionalPanel("input.mode_ca == 'acm'",
              radioButtons("export_shape_acm", "Structure (ACM) :",
                choices=c("Large (individus × variables)"="large"),
                selected="large", inline=TRUE)
            ),
            br(),
            downloadButton("dl_donnees", "📥 Télécharger les données",
                           class="btn-primary btn-lg",
                           style="border-radius:20px;")
          )
        )
      )
    }
  })

  # Mosaic plot ACS
  output$mosaic_acs <- renderPlot({
    dat <- donnees_ca()
    req(!is.null(dat), mode_courant()=="acs")
    if (!is.matrix(dat)) dat <- as.matrix(dat)
    vcd::mosaic(dat, shade=TRUE,
                labeling=vcd::labeling_border(rot_labels=c(0,0),
                                              just_labels="center"),
                main=paste0("Mosaic plot — ", source_info()$nom))
  })

  # Tableau observé ACS
  output$dt_tableau_obs <- renderDT({
    dat <- donnees_ca()
    req(!is.null(dat), mode_courant()=="acs")
    if (!is.matrix(dat)) dat <- as.matrix(dat)
    datatable(as.data.frame(dat), rownames=TRUE,
      options=list(pageLength=15, scrollX=TRUE, searching=FALSE))
  })

  output$dt_profils_lignes <- renderDT({
    dat <- donnees_ca()
    req(!is.null(dat), mode_courant()=="acs")
    if (!is.matrix(dat)) dat <- as.matrix(dat)
    pl <- profils_lignes(dat)
    datatable(pl, rownames=TRUE,
      options=list(pageLength=15, scrollX=TRUE, searching=FALSE))
  })

  output$dt_profils_cols <- renderDT({
    dat <- donnees_ca()
    req(!is.null(dat), mode_courant()=="acs")
    if (!is.matrix(dat)) dat <- as.matrix(dat)
    pc <- profils_colonnes(dat)
    datatable(pc, rownames=TRUE,
      options=list(pageLength=15, scrollX=TRUE, searching=FALSE))
  })

  output$dt_profil_moyen <- renderDT({
    dat <- donnees_ca()
    req(!is.null(dat), mode_courant()=="acs")
    if (!is.matrix(dat)) dat <- as.matrix(dat)
    pm <- round(colSums(dat) / sum(dat) * 100, 2)
    df <- data.frame(Colonne=names(pm), `Profil moyen (%)`=pm,
                     check.names=FALSE)
    datatable(df, rownames=FALSE,
      options=list(pageLength=15, searching=FALSE))
  })

  output$dt_acm_brut <- renderDT({
    dat <- donnees_ca()
    req(!is.null(dat), mode_courant()=="acm")
    datatable(dat, rownames=TRUE,
      options=list(pageLength=12, scrollX=TRUE, searching=TRUE))
  })

  output$dt_disjonctif <- renderDT({
    dat <- donnees_ca()
    req(!is.null(dat), mode_courant()=="acm")
    for (cn in names(dat)) dat[[cn]] <- as.factor(dat[[cn]])
    disj <- as.data.frame(model.matrix(~ . - 1, data=dat))
    datatable(head(disj, 50), rownames=TRUE,
      caption="Affichage limité aux 50 premières lignes.",
      options=list(pageLength=12, scrollX=TRUE, searching=FALSE))
  })

  output$dt_marginals_acm <- renderUI({
    dat <- donnees_ca()
    req(!is.null(dat), mode_courant()=="acm")
    # Créer un DTOutput par variable
    tagList(lapply(seq_along(names(dat)), function(i) {
      cn <- names(dat)[i]
      div(style="margin-bottom:1.2rem;",
        tags$strong(style="font-size:0.95rem;", cn),
        DTOutput(paste0("dt_marg_var_", i)))
    }))
  })

  # Render un DT par variable ACM
  observe({
    dat <- donnees_ca()
    req(!is.null(dat), mode_courant()=="acm")
    for (i in seq_along(names(dat))) {
      local({
        idx <- i
        cn  <- names(dat)[idx]
        output[[paste0("dt_marg_var_", idx)]] <- renderDT({
          freq <- table(donnees_ca()[[cn]])
          pct  <- round(prop.table(freq)*100, 1)
          df   <- data.frame(
            Modalite = names(freq),
            N        = as.vector(freq),
            Pct      = as.vector(pct),
            check.names=FALSE)
          names(df)[3] <- "%"
          datatable(df, rownames=FALSE,
            options=list(dom="t", pageLength=nrow(df),
                         searching=FALSE, info=FALSE))
        })
      })
    }
  })

  # ── Onglet Analyse ─────────────────────────────────────
  output$analyse_ui <- renderUI({
    dat <- donnees_ca()
    if (is.null(dat)) return(
      div(class="alert alert-warning",
        "⚠️ Chargez des données dans ⚙️ Paramètres, puis cliquez ▶ Analyser."))

    mode <- mode_courant()

    tagList(
      div(style="text-align:center;margin-bottom:0.8rem;",
        actionButton("btn_analyser", "🔄 Relancer l'analyse",
                     class="btn-outline-success btn-sm",
                     style="border-radius:20px;")),

      uiOutput("resultats_analyse_ui")
    )
  })

  observeEvent(input$btn_analyser, {
    ajuster_ca()
  })

  # Relancer automatiquement quand n_axes change
  observeEvent(input$n_axes, {
    if (!is.null(donnees_ca())) {
      isolate(ajuster_ca())
    }
  }, ignoreInit=TRUE)

  # Sélecteur d'axes dynamique — affiché après analyse
  output$axe_selector_ui <- renderUI({
    res <- res_ca_obj()
    if (is.null(res)) return(
      div(style="color:#888;font-size:0.82rem;font-style:italic;",
          "Lancez l'analyse pour sélectionner les axes."))
    eig     <- as.matrix(get_eigenvalue(res))
    n_dim   <- min(nrow(eig), input$n_axes %||% 5)
    pct     <- round(as.numeric(eig[seq_len(n_dim), 2]), 1)
    choices <- setNames(seq_len(n_dim),
      paste0("Dim.", seq_len(n_dim), " (", pct, "%)"))
    tagList(
      fluidRow(
        column(6,
          selectInput("axe1", "Horizontal :", choices=choices,
                      selected=1, width="100%")),
        column(6,
          selectInput("axe2", "Vertical :", choices=choices,
                      selected=min(2, n_dim), width="100%"))
      )
    )
  })

  output$resultats_analyse_ui <- renderUI({
    res <- res_ca_obj()
    if (is.null(res)) return(NULL)
    # Déduire le mode depuis l'objet res (plus fiable que mode_courant())
    mode <- if (inherits(res, "CA")) "acs" else "acm"
    if (mode != mode_courant()) return(NULL)  # éviter désynchronisation

    navset_card_tab(

      nav_panel("📊 Valeurs propres",
        div(style="background:#f0f7ff;border-left:3px solid #185fa5;
                   padding:0.6rem 1rem;border-radius:0 6px 6px 0;
                   margin-bottom:10px;font-size:0.87rem;",
          uiOutput("resume_inertie")
        ),
        fluidRow(
          column(7, plotlyOutput("scree_plot", height=340)),
          column(5, br(), DTOutput("dt_eigenvalues"))
        )
      ),

      nav_panel("📍 Coordonnées",
        if (mode=="acs") {
          fluidRow(
            column(6,
              tags$h6(style="color:#185fa5;font-weight:600;margin-bottom:6px;",
                      "Lignes"),
              DTOutput("dt_coord_lignes")),
            column(6,
              tags$h6(style="color:#c0392b;font-weight:600;margin-bottom:6px;",
                      "Colonnes"),
              DTOutput("dt_coord_cols"))
          )
        } else {
          fluidRow(
            column(6,
              tags$h6(style="color:#8e44ad;font-weight:600;margin-bottom:6px;",
                      "Modalités"),
              DTOutput("dt_coord_mod")),
            column(6,
              tags$h6(style="color:#555;font-weight:600;margin-bottom:6px;",
                      "Individus (50 premiers)"),
              DTOutput("dt_coord_ind"))
          )
        }
      ),

      nav_panel("📐 Contributions",
        if (mode=="acs") {
          tagList(
            fluidRow(style="margin-bottom:8px;",
              column(6,
                tags$h6(style="color:#185fa5;font-weight:600;margin-bottom:4px;",
                        "Contributions absolues — Lignes"),
                DTOutput("dt_contrib_r")),
              column(6,
                tags$h6(style="color:#c0392b;font-weight:600;margin-bottom:4px;",
                        "Contributions absolues — Colonnes"),
                DTOutput("dt_contrib_c"))
            ),
            hr(style="margin:10px 0;"),
            fluidRow(
              column(6,
                tags$h6(style="color:#185fa5;font-weight:600;margin-bottom:4px;",
                        "cos² — Lignes"),
                DTOutput("dt_cos2_r")),
              column(6,
                tags$h6(style="color:#c0392b;font-weight:600;margin-bottom:4px;",
                        "cos² — Colonnes"),
                DTOutput("dt_cos2_c"))
            )
          )
        } else {
          tagList(
            fluidRow(style="margin-bottom:8px;",
              column(6,
                tags$h6(style="color:#8e44ad;font-weight:600;margin-bottom:4px;",
                        "Contributions absolues — Modalités"),
                DTOutput("dt_contrib_mod")),
              column(6,
                tags$h6(style="color:#8e44ad;font-weight:600;margin-bottom:4px;",
                        "cos² — Modalités"),
                DTOutput("dt_cos2_mod"))
            ),
            hr(style="margin:10px 0;"),
            fluidRow(
              column(6,
                tags$h6(style="color:#555;font-weight:600;margin-bottom:4px;",
                        "cos² — Individus (top 20)"),
                DTOutput("dt_cos2_ind")),
              column(6)
            )
          )
        }
      )
    )
  })

  # Sidebars pour Analyse, Visualisations, Contributions
  output$sidebar_visu <- renderUI({
    sidebar_axes_ui(mode=mode_courant(), show_carte=TRUE, show_indiv=TRUE)
  })
  output$sidebar_interp <- renderUI({
    sidebar_axes_ui(mode=mode_courant(), show_carte=FALSE, show_indiv=FALSE)
  })
  output$sidebar_contrib <- renderUI({
    sidebar_axes_ui(mode=mode_courant(), show_carte=FALSE, show_indiv=FALSE)
  })

  # Résumé inertie
  output$resume_inertie <- renderUI({
    res <- res_ca_obj()
    req(!is.null(res))
    eig  <- get_eigenvalue(res)
    mode <- mode_courant()
    n_dim <- min(5, nrow(eig))
    eig_mat <- as.matrix(eig)
    pct2  <- sum(as.numeric(eig_mat[1:2, 2]))
    if (mode=="acs") {
      inertie_tot <- sum(as.numeric(eig_mat[, 1]))
      span(
        sprintf("Inertie totale = %.4f | ", inertie_tot),
        sprintf("Dim1+Dim2 = %.1f%% de l'inertie | ", pct2),
        sprintf("Seuil sélection : coude dans le scree plot")
      )
    } else {
      Q <- tryCatch(ncol(res$call$X), error=function(e)
                    length(res$var$coord) %||% 4)  # nb de variables
      seuil_kaiser <- 1/Q^2
      span(
        sprintf("Dim1+Dim2 = %.1f%% (inertie modifiée) | ", pct2),
        sprintf("Seuil Kaiser modifié : λ > 1/Q² = %.4f", seuil_kaiser)
      )
    }
  })

  # Scree plot
  output$scree_plot <- renderPlotly({
    res <- res_ca_obj()
    req(!is.null(res))
    eig  <- get_eigenvalue(res)
    type <- mode_courant()
    plot_scree(eig, type=type, max_axes=input$n_axes)
  })

  # Tableaux valeurs propres
  output$dt_eigenvalues <- renderDT({
    res <- res_ca_obj()
    req(!is.null(res))
    eig_raw <- as.matrix(get_eigenvalue(res))
    lam     <- as.numeric(eig_raw[, 1])
    dat <- donnees_ca()
    N   <- if (inherits(res, "CA")) sum(dat) else nrow(dat) * ncol(dat)
    eig <- data.frame(
      Dimension       = paste0("Dim.", seq_len(nrow(eig_raw))),
      `λ_k`           = round(lam, 5),
      `χ² (N×λ_k)`   = round(lam * N, 2),
      `% Inertie`     = round(as.numeric(eig_raw[, 2]), 2),
      `% Cumulé`      = round(as.numeric(eig_raw[, 3]), 2),
      check.names     = FALSE
    )
    datatable(eig, rownames=FALSE,
      options=list(pageLength=10, searching=FALSE)) |>
      formatRound(c("λ_k","χ² (N×λ_k)","% Inertie","% Cumulé"), 3)
  })

  # Tableaux coordonnées ACS
  make_dt_coord_full <- function(mass_v, coord_m, cos2_m) {
    # Sécuriser : forcer numérique
    mass_v  <- tryCatch(as.numeric(mass_v),  error=function(e) NULL)
    coord_m <- tryCatch(as.matrix(coord_m),  error=function(e) NULL)
    cos2_m  <- tryCatch(as.matrix(cos2_m),   error=function(e) NULL)
    req(!is.null(coord_m))
    
    quality <- if (!is.null(cos2_m))
      round(rowSums(cos2_m), 3)
    else
      rep(NA, nrow(coord_m))
    
    df <- if (!is.null(mass_v) && length(mass_v) == nrow(coord_m))
      data.frame(
        Mass    = round(mass_v, 4),
        Quality = quality,
        round(as.data.frame(coord_m), 4),
        check.names = FALSE)
    else
      data.frame(
        Quality = quality,
        round(as.data.frame(coord_m), 4),
        check.names = FALSE)
    
    datatable(df, rownames=TRUE,
      options=list(pageLength=15, scrollX=TRUE, searching=FALSE)) |>
      formatStyle("Quality",
        backgroundColor = styleInterval(c(0.3, 0.5),
          c("#fff3cd","#fff8e1","#d4edda")))
  }

  output$dt_coord_lignes <- renderDT({
    res <- res_ca_obj()
    req(!is.null(res), mode_courant()=="acs")
    rows <- get_ca_row(res)
    make_dt_coord_full(rows$mass, rows$coord, rows$cos2)
  })
  output$dt_coord_cols <- renderDT({
    res <- res_ca_obj()
    req(!is.null(res), mode_courant()=="acs")
    cols <- get_ca_col(res)
    make_dt_coord_full(cols$mass, cols$coord, cols$cos2)
  })
  output$dt_coord_mod <- renderDT({
    res <- res_ca_obj()
    req(!is.null(res), mode_courant()=="acm")
    make_dt_coord_full(res$var$mass, res$var$coord, res$var$cos2)
  })
  output$dt_coord_ind <- renderDT({
    res <- res_ca_obj()
    req(!is.null(res), mode_courant()=="acm")
    make_dt_coord_full(res$ind$mass, res$ind$coord, res$ind$cos2)
  })

  # Tableaux contributions / cos²
  make_dt_pct <- function(df, digits=2) {
    datatable(round(df, digits), rownames=TRUE,
      options=list(pageLength=15, scrollX=TRUE, searching=FALSE))
  }

  output$dt_contrib_r   <- renderDT({ res <- res_ca_obj(); req(!is.null(res), mode_courant()=="acs"); make_dt_pct(as.data.frame(get_ca_row(res)$contrib)) })
  output$dt_contrib_c   <- renderDT({ res <- res_ca_obj(); req(!is.null(res), mode_courant()=="acs"); make_dt_pct(as.data.frame(get_ca_col(res)$contrib)) })
  output$dt_cos2_r      <- renderDT({ res <- res_ca_obj(); req(!is.null(res), mode_courant()=="acs"); make_dt_pct(as.data.frame(get_ca_row(res)$cos2), 3) })
  output$dt_cos2_c      <- renderDT({ res <- res_ca_obj(); req(!is.null(res), mode_courant()=="acs"); make_dt_pct(as.data.frame(get_ca_col(res)$cos2), 3) })
  output$dt_contrib_mod <- renderDT({ res <- res_ca_obj(); req(!is.null(res), mode_courant()=="acm"); make_dt_pct(as.data.frame(res$var$contrib)) })
  output$dt_cos2_mod    <- renderDT({ res <- res_ca_obj(); req(!is.null(res), mode_courant()=="acm"); make_dt_pct(as.data.frame(res$var$cos2), 3) })
  output$dt_cos2_ind    <- renderDT({ res <- res_ca_obj(); req(!is.null(res), mode_courant()=="acm"); make_dt_pct(as.data.frame(res$ind$cos2), 3) })

  # ── Onglet Visualisations ──────────────────────────────
  output$visu_ui <- renderUI({
    res <- res_ca_obj()
    if (is.null(res)) return(
      div(class="alert alert-info",
        "💡 Lancez l'analyse dans 🔬 Analyse avant de visualiser."))
    mode <- mode_courant()

    if (mode == "acs") {
      navset_card_tab(
        nav_panel("🗺️ Carte",
          div(style="background:#f0f7ff;border-left:3px solid #185fa5;
                     padding:0.5rem 1rem;border-radius:0 6px 6px 0;
                     margin-bottom:8px;font-size:0.85rem;",
            tags$strong("Lecture : "),
            "Survolez les points pour voir les coordonnées. ",
            "Un point-ligne proche d'un point-colonne indique une surreprésentation."),
          plotlyOutput("plot_carte_acs", height=500)
        ),
        nav_panel("🔵 Nuage lignes",
          plotlyOutput("plot_lignes_seul", height=450)
        ),
        nav_panel("🔴 Nuage colonnes",
          plotlyOutput("plot_cols_seul", height=450)
        )
      )
    } else {
      navset_card_tab(
        nav_panel("🗺️ Carte ACM",
          div(style="background:#f0f7ff;border-left:3px solid #8e44ad;
                     padding:0.5rem 1rem;border-radius:0 6px 6px 0;
                     margin-bottom:8px;font-size:0.85rem;",
            tags$strong("Lecture : "),
            "Modalités proches = souvent observées ensemble. ",
            "Modalités proches de l'origine = fréquentes ou peu discriminantes."),
          fluidRow(
            column(6, checkboxInput("acm_ellipses",
              "Afficher les ellipses de confiance par variable", value=FALSE)),
            column(6, checkboxInput("acm_col_contrib",
              "Colorier par contribution", value=TRUE))
          ),
          plotlyOutput("plot_carte_acm", height=500)
        ),
        nav_panel("👤 Individus",
          plotlyOutput("plot_individus_acm", height=450)
        ),
        nav_panel("🔵 Classification (CAH)",
          div(style="background:#f0f7ff;border-left:3px solid #185fa5;
                     padding:0.5rem 1rem;border-radius:0 6px 6px 0;
                     margin-bottom:8px;font-size:0.85rem;",
            "Combinaison de l'ACM avec une classification hiérarchique (HCPC).
             Les individus sont coloriés selon leur groupe."),
          numericInput("n_clusters", "Nombre de clusters :", value=3, min=2, max=8),
          actionButton("btn_hcpc", "▶ Lancer la classification",
                       class="btn-primary btn-sm",
                       style="margin-bottom:10px;border-radius:20px;"),
          plotOutput("plot_hcpc", height=500)
        )
      )
    }
  })

  output$plot_carte_acs <- renderPlotly({
    res <- res_ca_obj()
    req(!is.null(res), mode_courant()=="acs")
    plot_carte_acs(res, axe1=as.integer(input$axe1 %||% 1), axe2=as.integer(input$axe2 %||% 2),
                   type_carte=input$type_carte,
                   taille_pts=input$taille_pts)
  })

  output$scree_visu <- renderPlotly({
    res <- res_ca_obj()
    req(!is.null(res))
    plot_scree(get_eigenvalue(res), type=mode_courant(),
               max_axes=input$n_axes)
  })

  output$scree_visu_acm <- renderPlotly({
    res <- res_ca_obj()
    req(!is.null(res), mode_courant()=="acm")
    plot_scree(get_eigenvalue(res), type="acm", max_axes=input$n_axes)
  })

  output$plot_lignes_seul <- renderPlotly({
    res <- res_ca_obj()
    req(!is.null(res), mode_courant()=="acs")
    rows  <- get_ca_row(res)
    eig   <- as.matrix(get_eigenvalue(res))
    pct   <- round(as.numeric(eig[, 2]), 1)
    a1    <- as.integer(input$axe1 %||% 1); a2 <- as.integer(input$axe2 %||% 2)
    df    <- as.data.frame(rows$coord)
    df$x     <- as.numeric(df[, a1])
    df$y     <- as.numeric(df[, a2])
    df$label <- rownames(df)
    df$cos2  <- rowSums(rows$cos2[, c(a1,a2)])
    p <- ggplot(df, aes(x=x, y=y,
                         text=paste0(label, "<br>cos²=", round(cos2,3)))) +
      geom_hline(yintercept=0, linetype="dashed", color=col_gris) +
      geom_vline(xintercept=0, linetype="dashed", color=col_gris) +
      geom_point(size=input$taille_pts, color=col_bleu, alpha=0.85) +
      labs(x=paste0("Dim.", a1," (",pct[a1],"%)"),
           y=paste0("Dim.", a2," (",pct[a2],"%)"),
           title="Nuage des points-lignes") + theme_ca
    ggplotly(p, tooltip="text") |>
      add_annotations(
        x=df$x, y=df$y, text=df$label,
        xref="x", yref="y", showarrow=FALSE,
        xshift=8, yshift=8, font=list(size=11, color=col_bleu),
        bgcolor="rgba(255,255,255,0.7)", borderpad=2) |>
      layout(hoverlabel=list(bgcolor="white"))
  })

  output$plot_cols_seul <- renderPlotly({
    res <- res_ca_obj()
    req(!is.null(res), mode_courant()=="acs")
    cols <- get_ca_col(res)
    eig  <- as.matrix(get_eigenvalue(res))
    pct  <- round(as.numeric(eig[, 2]), 1)
    a1   <- as.integer(input$axe1 %||% 1); a2 <- as.integer(input$axe2 %||% 2)
    df   <- as.data.frame(cols$coord)
    df$x     <- as.numeric(df[, a1])
    df$y     <- as.numeric(df[, a2])
    df$label <- rownames(df)
    df$cos2  <- rowSums(cols$cos2[, c(a1,a2)])
    p <- ggplot(df, aes(x=x, y=y,
                         text=paste0(label, "<br>cos²=", round(cos2,3)))) +
      geom_hline(yintercept=0, linetype="dashed", color=col_gris) +
      geom_vline(xintercept=0, linetype="dashed", color=col_gris) +
      geom_point(size=input$taille_pts, color=col_rouge, alpha=0.85) +
      labs(x=paste0("Dim.", a1," (",pct[a1],"%)"),
           y=paste0("Dim.", a2," (",pct[a2],"%)"),
           title="Nuage des points-colonnes") + theme_ca
    ggplotly(p, tooltip="text") |>
      add_annotations(
        x=df$x, y=df$y, text=df$label,
        xref="x", yref="y", showarrow=FALSE,
        xshift=8, yshift=8, font=list(size=11, color=col_rouge),
        bgcolor="rgba(255,255,255,0.7)", borderpad=2) |>
      layout(hoverlabel=list(bgcolor="white"))
  })

  output$plot_carte_acm <- renderPlotly({
    res <- res_ca_obj()
    req(!is.null(res), mode_courant()=="acm")
    dat <- donnees_ca()
    a1  <- as.integer(input$axe1 %||% 1); a2 <- as.integer(input$axe2 %||% 2)
    eig <- as.matrix(get_eigenvalue(res))
    pct <- round(as.numeric(eig[,2]), 1)

    # Coordonnées modalités
    var_coord  <- as.data.frame(res$var$coord)
    mod_names  <- rownames(var_coord)
    var_of_mod <- sub("_.*", "", mod_names)

    # Colorier par contribution ou par variable
    col_var <- if (isTRUE(input$acm_col_contrib)) {
      contrib_tot <- rowSums(res$var$contrib[, c(a1,a2)])
      contrib_tot
    } else {
      var_of_mod
    }

    df_mod <- data.frame(
      x        = as.numeric(var_coord[, a1]),
      y        = as.numeric(var_coord[, a2]),
      label    = mod_names,
      variable = var_of_mod,
      cos2     = rowSums(res$var$cos2[, c(a1,a2)]),
      stringsAsFactors=FALSE)

    tooltip <- paste0(df_mod$label,
      "<br>Dim.", a1, " : ", round(df_mod$x,3),
      "<br>Dim.", a2, " : ", round(df_mod$y,3),
      "<br>cos2 : ", round(df_mod$cos2,3))

    vars_uniq <- unique(var_of_mod)
    pal <- setNames(palette_axes[seq_along(vars_uniq)], vars_uniq)

    p <- ggplot(df_mod, aes(x=x, y=y, color=variable, text=tooltip)) +
      geom_hline(yintercept=0, color=col_gris, linetype="dashed", linewidth=0.5) +
      geom_vline(xintercept=0, color=col_gris, linetype="dashed", linewidth=0.5)

    # Individus
    if (isTRUE(input$afficher_individus) && !is.null(res$ind$coord)) {
      ind_coord <- as.data.frame(res$ind$coord)
      df_ind <- data.frame(
        x=as.numeric(ind_coord[,a1]),
        y=as.numeric(ind_coord[,a2]))
      p <- p + geom_point(data=df_ind, aes(x=x,y=y),
                          color=col_gris, size=1.5, alpha=0.3,
                          inherit.aes=FALSE)
    }

    p <- p +
      geom_point(size=input$taille_pts, alpha=0.85) +
      scale_color_manual(values=pal, name="Variable") +
      labs(x=paste0("Dim.", a1, " (", pct[a1], "%)"),
           y=paste0("Dim.", a2, " (", pct[a2], "%)"),
           title="Carte ACM — Nuage des modalites") +
      theme_ca

    ggplotly(p, tooltip="text") |>
      add_annotations(
        x=df_mod$x, y=df_mod$y, text=df_mod$label,
        xref="x", yref="y", showarrow=FALSE,
        xshift=8, yshift=8, font=list(size=10),
        bgcolor="rgba(255,255,255,0.7)", borderpad=2) |>
      layout(hoverlabel=list(bgcolor="white", font=list(size=12)))
  })

  # Classification HCPC
  res_hcpc <- eventReactive(input$btn_hcpc, {
    res <- res_ca_obj()
    req(!is.null(res), mode_courant()=="acm")
    withProgress(message="Classification en cours...", value=0.5, {
      hcpc <- tryCatch(
        HCPC(res, nb.clust=input$n_clusters %||% 3,
             graph=FALSE, consol=TRUE),
        error=function(e) {
          showNotification(paste("Erreur HCPC:", e$message),
                           type="error"); NULL})
      incProgress(0.5)
      hcpc
    })
  })

  output$plot_hcpc <- renderPlot({
    hcpc <- res_hcpc()
    req(!is.null(hcpc))
    a1 <- as.integer(input$axe1 %||% 1); a2 <- as.integer(input$axe2 %||% 2)
    tryCatch(
      fviz_cluster(hcpc, axes=c(a1,a2),
                   geom="point", alpha=0.6,
                   main="Classification HCPC sur carte ACM") +
        theme_ca,
      error=function(e)
        plot(0, main=paste("Erreur:", e$message), type="n"))
  })

  output$plot_individus_acm <- renderPlotly({
    res <- res_ca_obj()
    req(!is.null(res), mode_courant()=="acm")
    eig <- as.matrix(get_eigenvalue(res))
    pct <- round(as.numeric(eig[, 2]), 1)
    a1  <- as.integer(input$axe1 %||% 1); a2 <- as.integer(input$axe2 %||% 2)
    df  <- as.data.frame(res$ind$coord)
    df$label <- rownames(df)
    df$x <- as.numeric(df[, a1])
    df$y <- as.numeric(df[, a2])
    p <- ggplot(df, aes(x=x, y=y, text=label)) +
      geom_hline(yintercept=0, linetype="dashed", color=col_gris) +
      geom_vline(xintercept=0, linetype="dashed", color=col_gris) +
      geom_point(size=2, color=col_gris, alpha=0.5) +
      labs(x=paste0("Dim ", a1," (",pct[a1],"%)"),
           y=paste0("Dim ", a2," (",pct[a2],"%)"),
           title="Nuage des individus") + theme_ca
    ggplotly(p, tooltip="text") |>
      layout(hoverlabel=list(bgcolor="white"))
  })

  # ── Onglet Contributions ───────────────────────────────
  output$contrib_ui <- renderUI({
    res <- res_ca_obj()
    if (is.null(res)) return(
      div(class="alert alert-info",
        "💡 Lancez l'analyse dans 🔬 Analyse."))
    mode <- mode_courant()
    a1   <- as.integer(input$axe1 %||% 1); a2 <- as.integer(input$axe2 %||% 2)

    if (mode == "acs") {
      layout_columns(col_widths=c(6,6),
        card(card_header(paste0("Contributions Dim.", a1, " — Lignes")),
             plotlyOutput("plt_contrib_r_a1", height=320)),
        card(card_header(paste0("Contributions Dim.", a2, " — Lignes")),
             plotlyOutput("plt_contrib_r_a2", height=320)),
        card(card_header(paste0("Contributions Dim.", a1, " — Colonnes")),
             plotlyOutput("plt_contrib_c_a1", height=320)),
        card(card_header(paste0("Contributions Dim.", a2, " — Colonnes")),
             plotlyOutput("plt_contrib_c_a2", height=320)),
        card(card_header(paste0("cos² Lignes — Dim.", a1, "+", a2)),
             plotlyOutput("plt_cos2_r", height=320)),
        card(card_header(paste0("cos² Colonnes — Dim.", a1, "+", a2)),
             plotlyOutput("plt_cos2_c", height=320))
      )
    } else {
      layout_columns(col_widths=c(6,6),
        card(card_header(paste0("Contributions Dim.", a1, " — Modalités")),
             plotlyOutput("plt_contrib_mod_a1", height=350)),
        card(card_header(paste0("Contributions Dim.", a2, " — Modalités")),
             plotlyOutput("plt_contrib_mod_a2", height=350)),
        card(card_header(paste0("cos² Modalités — Dim.", a1, "+", a2)),
             plotlyOutput("plt_cos2_mod", height=350)),
        card(card_header("cos² Individus (top 20)"),
             plotlyOutput("plt_cos2_ind", height=350))
      )
    }
  })

  output$plt_contrib_r_a1 <- renderPlotly({
    res <- res_ca_obj(); req(!is.null(res), mode_courant()=="acs")
    plot_contributions(as.data.frame(get_ca_row(res)$contrib),
                       axe=as.integer(input$axe1 %||% 1), type="lignes", couleur=col_bleu)
  })
  output$plt_contrib_r_a2 <- renderPlotly({
    res <- res_ca_obj(); req(!is.null(res), mode_courant()=="acs")
    plot_contributions(as.data.frame(get_ca_row(res)$contrib),
                       axe=as.integer(input$axe2 %||% 2), type="lignes", couleur=col_bleu)
  })
  output$plt_contrib_c_a1 <- renderPlotly({
    res <- res_ca_obj(); req(!is.null(res), mode_courant()=="acs")
    plot_contributions(as.data.frame(get_ca_col(res)$contrib),
                       axe=as.integer(input$axe1 %||% 1), type="colonnes", couleur=col_rouge)
  })
  output$plt_contrib_c_a2 <- renderPlotly({
    res <- res_ca_obj(); req(!is.null(res), mode_courant()=="acs")
    plot_contributions(as.data.frame(get_ca_col(res)$contrib),
                       axe=as.integer(input$axe2 %||% 2), type="colonnes", couleur=col_rouge)
  })
  output$plt_cos2_r <- renderPlotly({
    res <- res_ca_obj(); req(!is.null(res), mode_courant()=="acs")
    plot_cos2(as.data.frame(get_ca_row(res)$cos2),
              axe1=as.integer(input$axe1 %||% 1), axe2=as.integer(input$axe2 %||% 2), type="lignes")
  })
  output$plt_cos2_c <- renderPlotly({
    res <- res_ca_obj(); req(!is.null(res), mode_courant()=="acs")
    plot_cos2(as.data.frame(get_ca_col(res)$cos2),
              axe1=as.integer(input$axe1 %||% 1), axe2=as.integer(input$axe2 %||% 2), type="colonnes")
  })

  output$plt_contrib_mod_a1 <- renderPlotly({
    res <- res_ca_obj(); req(!is.null(res), mode_courant()=="acm")
    plot_contributions(as.data.frame(res$var$contrib),
                       axe=as.integer(input$axe1 %||% 1), type="modalités", couleur=col_violet)
  })
  output$plt_contrib_mod_a2 <- renderPlotly({
    res <- res_ca_obj(); req(!is.null(res), mode_courant()=="acm")
    plot_contributions(as.data.frame(res$var$contrib),
                       axe=as.integer(input$axe2 %||% 2), type="modalités", couleur=col_violet)
  })
  output$plt_cos2_mod <- renderPlotly({
    res <- res_ca_obj(); req(!is.null(res), mode_courant()=="acm")
    plot_cos2(as.data.frame(res$var$cos2),
              axe1=as.integer(input$axe1 %||% 1), axe2=as.integer(input$axe2 %||% 2), type="modalités")
  })
  output$plt_cos2_ind <- renderPlotly({
    res <- res_ca_obj(); req(!is.null(res), mode_courant()=="acm")
    cos2_df <- as.data.frame(res$ind$cos2)
    # Top 20 individus selon cos² total sur les deux axes
    a1 <- as.integer(input$axe1 %||% 1); a2 <- as.integer(input$axe2 %||% 2)
    cos2_df$tot <- as.numeric(cos2_df[, a1]) + as.numeric(cos2_df[, a2])
    cos2_df <- head(cos2_df[order(-cos2_df$tot),], 20)
    plot_cos2(cos2_df[, c(a1, a2), drop=FALSE],
              axe1=1, axe2=2, type="individus (top 20)")
  })

  # ── Onglet Interprétation ──────────────────────────────
  output$interp_ui <- renderUI({
    res <- res_ca_obj()
    if (is.null(res)) return(
      div(class="alert alert-info",
        "💡 Lancez l'analyse dans 🔬 Analyse pour obtenir l'interprétation."))

    mode <- mode_courant()
    eig  <- get_eigenvalue(res)
    a1   <- as.integer(input$axe1 %||% 1); a2 <- as.integer(input$axe2 %||% 2)
    eig_mat2 <- as.matrix(eig)
    pct  <- round(as.numeric(eig_mat2[, 2]), 1)
    pct2 <- round(sum(pct[c(a1,a2)]), 1)
    si   <- source_info()

    # Qualité globale du plan
    qualite_msg <- if (pct2 >= 70)
      span(style="color:#27ae60;font-weight:600;",
           sprintf("✅ Excellent : le plan Dim.%d × Dim.%d explique %.1f%% de l'inertie.", a1, a2, pct2))
    else if (pct2 >= 50)
      span(style="color:#f39c12;font-weight:600;",
           sprintf("⚠️ Acceptable : %.1f%% expliqué. Consultez les axes 3+ pour les résidus.", pct2))
    else
      span(style="color:#c0392b;font-weight:600;",
           sprintf("❌ Insuffisant : %.1f%% seulement. Le plan retenu perd beaucoup d'information.", pct2))

    # ── Interprétation automatique enrichie ─────────────────
    # Filtre : coordonnée extrême + contribution > seuil + cos² > 0.3
    interp_auto <- tryCatch({

      # Fonction helper : top N modalités filtrées
      top_filtre <- function(coord_vec, contrib_vec, cos2_vec,
                              positif=TRUE, n=3, seuil_contrib=NULL,
                              seuil_cos2=0.3) {
        idx <- if (positif) order(-coord_vec) else order(coord_vec)
        nms <- names(coord_vec)[idx]
        s_c <- seuil_contrib %||% (100 / length(coord_vec))
        # Garder si contribution > seuil OU cos² > seuil
        ok  <- (contrib_vec[nms] > s_c | cos2_vec[nms] > seuil_cos2)
        nms_ok <- nms[ok][seq_len(min(n, sum(ok)))]
        # Si aucun passe le filtre, prendre le top sans filtre
        if (length(nms_ok) == 0) nms[seq_len(min(n, length(nms)))]
        else nms_ok
      }

      fmt_mod <- function(nms, coord_v, contrib_v, cos2_v) {
        paste(sapply(nms, function(nm) {
          q <- if (cos2_v[nm] >= 0.5) "✅" else if (cos2_v[nm] >= 0.3) "⚠️" else "❓"
          sprintf("%s %s (c=%.0f%%, cos²=%.2f)",
                  q, nm, contrib_v[nm], cos2_v[nm])
        }), collapse="
")
      }

      if (mode=="acs") {
        rows <- get_ca_row(res); cols <- get_ca_col(res)
        cr_c <- as.data.frame(rows$coord)
        cc_c <- as.data.frame(cols$coord)
        cr_k <- as.data.frame(rows$contrib)
        cc_k <- as.data.frame(cols$contrib)
        cr_s <- as.data.frame(rows$cos2)
        cc_s <- as.data.frame(cols$cos2)

        mk <- function(mat, ax, pos) {
          v_c <- setNames(mat$coord[,ax],    rownames(mat$coord))
          v_k <- setNames(mat$contrib[,ax],  rownames(mat$contrib))
          v_s <- setNames(mat$cos2[,ax],     rownames(mat$cos2))
          nms <- top_filtre(v_c, v_k, v_s, positif=pos, n=3)
          list(nms=nms, txt=fmt_mod(nms, v_c, v_k, v_s))
        }

        list(type="acs",
          d1_rp=mk(rows,a1,TRUE),  d1_rn=mk(rows,a1,FALSE),
          d1_cp=mk(cols,a1,TRUE),  d1_cn=mk(cols,a1,FALSE),
          d2_rp=mk(rows,a2,TRUE),  d2_rn=mk(rows,a2,FALSE),
          d2_cp=mk(cols,a2,TRUE),  d2_cn=mk(cols,a2,FALSE))
      } else {
        v_c <- setNames(res$var$coord[,a1],  rownames(res$var$coord))
        v_k <- setNames(res$var$contrib[,a1],rownames(res$var$contrib))
        v_s <- setNames(res$var$cos2[,a1],   rownames(res$var$cos2))
        v_c2<- setNames(res$var$coord[,a2],  rownames(res$var$coord))
        v_k2<- setNames(res$var$contrib[,a2],rownames(res$var$contrib))
        v_s2<- setNames(res$var$cos2[,a2],   rownames(res$var$cos2))
        d1p <- top_filtre(v_c,  v_k,  v_s,  TRUE,  n=4)
        d1n <- top_filtre(v_c,  v_k,  v_s,  FALSE, n=4)
        d2p <- top_filtre(v_c2, v_k2, v_s2, TRUE,  n=4)
        d2n <- top_filtre(v_c2, v_k2, v_s2, FALSE, n=4)
        list(type="acm",
          d1_pos=list(nms=d1p, txt=fmt_mod(d1p,v_c, v_k, v_s)),
          d1_neg=list(nms=d1n, txt=fmt_mod(d1n,v_c, v_k, v_s)),
          d2_pos=list(nms=d2p, txt=fmt_mod(d2p,v_c2,v_k2,v_s2)),
          d2_neg=list(nms=d2n, txt=fmt_mod(d2n,v_c2,v_k2,v_s2)))
      }
    }, error=function(e) NULL)

    tagList(
      div(style="background:#f8f9fa;border-radius:8px;padding:1rem;margin-bottom:1rem;",
        tags$h5(style="color:#185fa5;", "📊 Synthèse de l'analyse"),
        tags$table(style="width:100%;font-size:0.9rem;",
          tags$tr(
            tags$td(style="color:#666;width:40%;","Source"),
            tags$td(style="font-weight:600;", si$nom)),
          tags$tr(
            tags$td(style="color:#666;","Mode"),
            tags$td(style="font-weight:600;",
                    if(mode=="acs") "Analyse des Correspondances Simple (ACS)"
                    else "Analyse des Correspondances Multiple (ACM)")),
          tags$tr(
            tags$td(style="color:#666;","Plan retenu"),
            tags$td(style="font-weight:600;",
                    sprintf("Dim.%d (%.1f%%) × Dim.%d (%.1f%%)",
                            a1, pct[a1], a2, pct[a2]))),
          tags$tr(
            tags$td(style="color:#666;","Inertie expliquée"),
            tags$td(qualite_msg))
        )
      ),

      div(style="background:#fff;border:1px solid #e4e4e4;border-radius:8px;
                 padding:1rem;margin-bottom:0.8rem;",
        tags$h6(style="color:#185fa5;font-weight:700;","🔍 Guide de lecture"),
        if (mode=="acs") {
          tagList(
            div(style="border-left:3px solid #185fa5;padding:0.5rem 1rem;margin:6px 0;font-size:0.87rem;",
              tags$strong("Règle de proximité :"),
              " Un point-ligne proche d'un point-colonne → cette combinaison est surreprésentée par rapport à l'indépendance."),
            div(style="border-left:3px solid #c0392b;padding:0.5rem 1rem;margin:6px 0;font-size:0.87rem;",
              tags$strong("Modalités influentes (contributions) :"),
              " Les modalités avec contribution > 1/I (lignes) ou 1/J (colonnes) définissent l'axe."),
            div(style="border-left:3px solid #27ae60;padding:0.5rem 1rem;margin:6px 0;font-size:0.87rem;",
              tags$strong("Qualité (cos²) :"),
              " cos² < 0.5 : modalité mal représentée sur ce plan — interpréter avec prudence."),
            div(style="border-left:3px solid #f39c12;padding:0.5rem 1rem;margin:6px 0;font-size:0.87rem;",
              tags$strong("Carte asymétrique vs symétrique :"),
              " La carte symétrique facilite la lecture globale mais les distances entre lignes et colonnes ne sont pas directement comparables. La carte asymétrique est plus rigoureuse pour comparer un nuage à l'autre.")
          )
        } else {
          tagList(
            div(style="border-left:3px solid #8e44ad;padding:0.5rem 1rem;margin:6px 0;font-size:0.87rem;",
              tags$strong("Règle de proximité ACM :"),
              " Deux modalités proches → souvent observées chez les mêmes individus. Modalités proches de l'origine → fréquentes, peu discriminantes."),
            div(style="border-left:3px solid #185fa5;padding:0.5rem 1rem;margin:6px 0;font-size:0.87rem;",
              tags$strong("Inertie modifiée (Benzécri) :"),
              " L'inertie brute en ACM est artificellement gonflée par le nombre de modalités. La correction de Benzécri donne une mesure plus interprétable."),
            div(style="border-left:3px solid #27ae60;padding:0.5rem 1rem;margin:6px 0;font-size:0.87rem;",
              tags$strong("Sélection des axes :"),
              " Règle de Kaiser modifiée : retenir les axes avec λ > 1/Q² où Q = nombre de variables."),
            div(style="border-left:3px solid #c0392b;padding:0.5rem 1rem;margin:6px 0;font-size:0.87rem;",
              tags$strong("Individus supplémentaires :"),
              " En ACM, les individus peuvent être projetés sur la carte sans influencer l'analyse — utile pour valider des groupes.")
          )
        }
      ),

      # ── Interprétation automatique ─────────────────────
      if (!is.null(interp_auto)) {

        # Légende des icônes qualité
        legende <- div(
          style="font-size:0.78rem;color:#666;margin-bottom:6px;",
          "✅ cos² ≥ 0.5 (bien représenté) | ⚠️ cos² ≥ 0.3 | ❓ cos² < 0.3 — interpréter avec prudence")

        bloc_axe <- function(num, pct_ax, col_bg, col_bord,
                              txt_lp_r, txt_ln_r, txt_lp_c, txt_ln_c,
                              txt_lp_m, txt_ln_m, type) {
          if (type=="acs") {
            div(style=paste0("border-left:4px solid ", col_bord,
                             ";background:", col_bg,
                             ";padding:0.6rem 1rem;border-radius:0 6px 6px 0;",
                             "margin:6px 0;font-size:0.84rem;"),
              tags$strong(paste0("Axe ", num, " (", pct_ax, "%) :")),
              tags$table(style="width:100%;margin-top:4px;",
                tags$tr(
                  tags$td(style="width:50%;vertical-align:top;padding-right:8px;",
                    tags$em(style="color:#185fa5;","Pôle + — Lignes :"), tags$br(),
                    tags$pre(style="font-size:0.78rem;background:transparent;border:none;margin:0;",
                      txt_lp_r),
                    tags$em(style="color:#185fa5;","Colonnes :"), tags$br(),
                    tags$pre(style="font-size:0.78rem;background:transparent;border:none;margin:0;",
                      txt_lp_c)
                  ),
                  tags$td(style="width:50%;vertical-align:top;",
                    tags$em(style="color:#c0392b;","Pôle − — Lignes :"), tags$br(),
                    tags$pre(style="font-size:0.78rem;background:transparent;border:none;margin:0;",
                      txt_ln_r),
                    tags$em(style="color:#c0392b;","Colonnes :"), tags$br(),
                    tags$pre(style="font-size:0.78rem;background:transparent;border:none;margin:0;",
                      txt_ln_c)
                  )
                )
              )
            )
          } else {
            div(style=paste0("border-left:4px solid ", col_bord,
                             ";background:", col_bg,
                             ";padding:0.6rem 1rem;border-radius:0 6px 6px 0;",
                             "margin:6px 0;font-size:0.84rem;"),
              tags$strong(paste0("Axe ", num, " (", pct_ax, "%) :")),
              tags$table(style="width:100%;margin-top:4px;",
                tags$tr(
                  tags$td(style="width:50%;vertical-align:top;padding-right:8px;",
                    tags$em(style="color:#8e44ad;","Pôle + :"), tags$br(),
                    tags$pre(style="font-size:0.78rem;background:transparent;border:none;margin:0;",
                      txt_lp_m)
                  ),
                  tags$td(style="width:50%;vertical-align:top;",
                    tags$em(style="color:#27ae60;","Pôle − :"), tags$br(),
                    tags$pre(style="font-size:0.78rem;background:transparent;border:none;margin:0;",
                      txt_ln_m)
                  )
                )
              )
            )
          }
        }

        div(style="background:#fff;border:1px solid #e4e4e4;border-radius:8px;
                   padding:1rem;margin-top:0.8rem;",
          tags$h6(style="color:#8e44ad;font-weight:700;",
                  "🤖 Interprétation automatique des axes"),
          legende,
          if (interp_auto$type == "acs") tagList(
            bloc_axe(a1, pct[a1], "#f8fbff", "#185fa5",
                     interp_auto$d1_rp$txt, interp_auto$d1_rn$txt,
                     interp_auto$d1_cp$txt, interp_auto$d1_cn$txt,
                     NULL, NULL, "acs"),
            bloc_axe(a2, pct[a2], "#fff8f8", "#c0392b",
                     interp_auto$d2_rp$txt, interp_auto$d2_rn$txt,
                     interp_auto$d2_cp$txt, interp_auto$d2_cn$txt,
                     NULL, NULL, "acs")
          ) else tagList(
            bloc_axe(a1, pct[a1], "#f8f0ff", "#8e44ad",
                     NULL, NULL, NULL, NULL,
                     interp_auto$d1_pos$txt, interp_auto$d1_neg$txt, "acm"),
            bloc_axe(a2, pct[a2], "#f0f7ee", "#27ae60",
                     NULL, NULL, NULL, NULL,
                     interp_auto$d2_pos$txt, interp_auto$d2_neg$txt, "acm")
          )
        )
      },
      # ── Note dimdesc ──────────────────────────────────────
      div(style="font-size:0.83rem;color:#666;margin-top:0.8rem;
                 background:#f8f9fa;border-radius:6px;padding:0.8rem;",
        tags$em("💡 Pour une analyse formelle des associations par axe, ",
                "utilisez ", tags$code("dimdesc()"), " directement dans R ",
                "(voir onglet 💻 Syntaxe). Les contributions absolues et cos² ",
                "dans 🔬 Analyse suffisent pour l'interprétation visuelle.")
      )
      
    )
  })

  # ── Syntaxe R ──────────────────────────────────────────
  output$syntaxe_r_ca <- renderText({
    dat  <- donnees_ca()
    req(!is.null(dat))
    mode <- mode_courant()
    si   <- source_info()
    a1   <- as.integer(input$axe1 %||% 1); a2 <- as.integer(input$axe2 %||% 2)

    if (mode == "acs") {
      lines <- c(
        "# ── Packages ────────────────────────────────────────",
        "library(FactoMineR)",
        "library(factoextra)",
        "library(ca)         # pour alternatives et diagnostics",
        "",
        paste0("# ── Source : ", si$nom, " ──────────────────────────"),
        # Code de chargement spécifique à l'exemple
        switch(input$exemple_acs %||% "custom",
          hair_eye = c(
            'data(HairEyeColor)',
            'tab <- margin.table(HairEyeColor, c(1, 2))'),
          fumeurs = c(
            '# Tableau Greenacre (1984)',
            'tab <- matrix(c(',
            '  4,2,3,2,3, 4,3,7,4,4, 25,10,12,5,7,',
            '  18,5,7,2,2, 10,7,9,3,5),',
            '  nrow=5, byrow=TRUE,',
            '  dimnames=list(',
            '    Dept=c("SM","SC","SE","SS","Admin"),',
            '    Statut=c("Aucun","ExFumeur","Leger","Modere","Fort")))'),
          arthritis = c(
            'library(vcd)',
            'data("Arthritis", package="vcd")',
            'tab <- xtabs(~ Treatment + Improved, data=Arthritis)'),
          titanic = c(
            'data(Titanic)',
            'tab <- margin.table(Titanic, c(1, 4))'),
          ucb = c(
            'data(UCBAdmissions)',
            'tab <- margin.table(UCBAdmissions, c(1, 2))  # Admission x Sexe',
            '# Ou par département :',
            '# tab <- margin.table(UCBAdmissions, c(1, 3))'),
          gss = c(
            '# Tableau GSS Religion x Race',
            'tab <- matrix(c(1228,426,50, 462,24,22, 110,0,3, 84,42,18),',
            '  nrow=4, byrow=TRUE,',
            '  dimnames=list(',
            '    Confession=c("Protestant","Catholique","Juif","Autre"),',
            '    Race=c("Blanc","Noir","Autre")))'),
          elections_haiti = c(
            '# Voir la fonction de simulation dans global.R',
            '# (données électorales haïtiennes simulées)'),
          c('# Chargez votre tableau de contingence :',
            'tab <- read.csv("votre_tableau.csv", row.names=1)')
        ),
        "",
        "# ── Vérification préalable ────────────────────────────",
        "chisq.test(tab)                    # association significative ?",
        paste0("cat('Inertie totale :', round(chisq.test(tab)$statistic/sum(tab), 4))"),
        "",
        "# ── Analyse des correspondances (FactoMineR) ─────────",
        paste0("res_ca <- CA(tab, ncp=", input$n_axes, ", graph=FALSE)"),
        "",
        "# ── Valeurs propres et inertie ───────────────────────",
        "get_eigenvalue(res_ca)",
        "fviz_screeplot(res_ca, addlabels=TRUE)",
        "",
        "# ── Carte symétrique ─────────────────────────────────",
        paste0("fviz_ca_biplot(res_ca, axes=c(", a1, ",", a2, "),"),
        "               repel=TRUE)  # éviter le chevauchement des labels",
        "",
        "# ── Carte asymétrique (lignes en coord. principales) ─",
        paste0("fviz_ca_biplot(res_ca, axes=c(", a1, ",", a2, "),"),
        "               map='rowprincipal', repel=TRUE)",
        "",
        "# ── Coordonnées, contributions, cos² ─────────────────",
        "get_ca_row(res_ca)$coord     # coordonnées lignes",
        "get_ca_col(res_ca)$coord     # coordonnées colonnes",
        "get_ca_row(res_ca)$contrib   # contributions lignes",
        "get_ca_col(res_ca)$contrib   # contributions colonnes",
        "get_ca_row(res_ca)$cos2      # cos² lignes",
        "get_ca_col(res_ca)$cos2      # cos² colonnes",
        "",
        "# ── Alternative : package ca ─────────────────────────",
        "res_ca2 <- ca::ca(tab)",
        "summary(res_ca2)",
        "plot(res_ca2)"
      )
    } else {
      lines <- c(
        "# ── Packages ────────────────────────────────────────",
        "library(FactoMineR)",
        "library(factoextra)",
        "",
        paste0("# ── Source : ", si$nom, " ──────────────────────────"),
        switch(input$exemple_acm %||% "custom",
          tea = c(
            'data(tea, package="FactoMineR")',
            'dat <- tea[, c("Tea","How","how","sugar","where","always")]',
            'for (cn in names(dat)) dat[[cn]] <- as.factor(dat[[cn]])'),
          poison = c(
            'data(poison, package="FactoMineR")',
            'dat <- poison[, c("Nausea","Vomiting","Abdominals","Fever",',
            '                  "Diarrhae","Potato","Fish","Mayo","Cheese")]',
            'for (cn in names(dat)) dat[[cn]] <- as.factor(dat[[cn]])'),
          health = c(
            'data(health, package="FactoMineR")',
            'dat <- health[, sapply(health, is.factor)]'),
          hdv2003 = c(
            '# install.packages("questionr")',
            'data(hdv2003, package="questionr")',
            'vars <- c("sexe","age.rec","nivetud","prat.relig","trav.imp","clso")',
            'dat <- hdv2003[, intersect(vars, names(hdv2003))]',
            'for (cn in names(dat)) dat[[cn]] <- as.factor(dat[[cn]])'),
          attitudes_haiti = c(
            '# Voir la fonction de simulation dans global.R'),
          c('# Charger votre tableau individus x variables :',
            'dat <- read.csv("vos_donnees.csv")',
            'for (cn in names(dat)) dat[[cn]] <- as.factor(dat[[cn]])')
        ),
        "",
        "# ── ACM (FactoMineR) ─────────────────────────────────",
        paste0("res_mca <- MCA(dat, ncp=", input$n_axes, ", graph=FALSE)"),
        "",
        "# ── Inertie et valeurs propres ───────────────────────",
        "get_eigenvalue(res_mca)",
        "fviz_screeplot(res_mca, addlabels=TRUE)",
        "",
        "# ── Carte des modalités ───────────────────────────────",
        paste0("fviz_mca_var(res_mca, axes=c(", a1, ",", a2, "),"),
        "             repel=TRUE, col.var='contrib',",
        "             gradient.cols=c('#00AFBB','#E7B800','#FC4E07'))",
        "",
        "# ── Carte individus + modalités ──────────────────────",
        paste0("fviz_mca_biplot(res_mca, axes=c(", a1, ",", a2, "),"),
        "                repel=TRUE, alpha.ind=0.3)",
        "",
        "# ── Contributions et cos² ────────────────────────────",
        "res_mca$var$contrib   # contributions des modalités",
        "res_mca$var$cos2      # cos² des modalités",
        "res_mca$ind$coord     # coordonnées des individus",
        "",
        "# ── Individus supplémentaires ─────────────────────────",
        "# MCA(dat, ind.sup=c(1,2,3), graph=FALSE)  # exclure des individus",
        "",
        "# ── Combiner avec la CAH ─────────────────────────────",
        paste0("res_hcpc <- HCPC(res_mca, nb.clust=-1, graph=FALSE)"),
        "fviz_cluster(res_hcpc)"
      )
    }
    paste(lines, collapse="\n")
  })

  output$syntaxe_stata_ca <- renderText({
    req(!is.null(donnees_ca()))
    mode <- mode_courant()
lines <- if (mode=="acs") c(
      "* ── Analyse des correspondances simple — Stata ──────────",
      "* Stata 15+ : commandes ca (format long) ou camat (tableau)",
      "",
      "* ── Option 1 : données format LONG (ligne, colonne, freq) ──",
      "* (utiliser l'export CSV format long depuis l'onglet Données)",
      "import delimited using \"donnees_ca.csv\", clear",
      "encode ligne,   gen(ligne_num)",
      "encode colonne, gen(colonne_num)",
      "",
      "* Analyse des correspondances :",
      "ca ligne_num colonne_num [fweight=freq], dim(2) plot",
      "",
      "* Options de normalisation (choisir une) :",
      "*   ca ... , normalize(symmetric)   // symétrique — défaut",
      "*   ca ... , normalize(row)         // lignes principales",
      "*   ca ... , normalize(column)      // colonnes principales",
      "*   ca ... , normalize(principal)   // les deux principales",
      "",
      "* Post-estimation :",
      "estat coordinates   // coordonnées des points",
      "estat distances     // distances entre points",
      "estat inertia       // inertie par dimension",
      "",
      "* ── Option 2 : données format TABLEAU → camat ───────────",
      "* Le fichier DTA/CSV contient le tableau sans noms de lignes.",
      "* Reconstruire la matrice avec les vrais noms :",
      "",
      paste0("* Étape 1 : use \"donnees_ca.dta\", clear"),
      paste0("mkmat ",
             paste(colnames(donnees_ca()), collapse=" "),
             ", matrix(F)"),
      paste0("matrix colnames F = ",
             paste(colnames(donnees_ca()), collapse=" ")),
      paste0("matrix rownames F = ",
             paste(rownames(donnees_ca()), collapse=" ")),
      "",
      "camat F, dim(2) plot",
      "",
      "* Note : Stata est moins flexible que R pour l'AC.",
      "* FactoMineR (R) est recommandé pour une analyse complète."
    ) else c(
      "* ── Analyse des correspondances multiple — Stata ────────",
      "* Stata 15+ : commande mca",
      "",
      "* Importer les données (format large : individus x variables) :",
      "import delimited using \"donnees_acm.csv\", clear",
      "",
      "* Encoder les variables catégorielles :",
      "foreach var of varlist _all {",
      "    encode `var', gen(`var'_num)",
      "}",
      "",
      "* Analyse des correspondances multiple :",
      "mca *_num, dim(4) plot",
      "",
      "* Ou avec sélection explicite :",
      "* mca var1_num var2_num var3_num var4_num, dim(4) plot",
      "",
      "* Options de normalisation :",
      "*   mca ... , normalize(standard)   // standard — défaut",
      "*   mca ... , normalize(principal)  // coordonnées principales",
      "",
      "* Post-estimation :",
      "estat coordinates   // coordonnées des modalités",
      "estat summarize     // statistiques descriptives",
      "",
      "* Note : la correction de Benzécri et les cos² ne sont",
      "* pas disponibles nativement dans Stata — utiliser R."
    )
    paste(lines, collapse="\n")
  })

output$syntaxe_spss_ca <- renderText({
    req(!is.null(donnees_ca()))
    mode <- mode_courant()
    lines <- if (mode=="acs") c(
      "* ── Analyse des correspondances simple — SPSS ───────────",
      "",
      "* Option 1 : données format LONG avec pondération",
      "* (utiliser l'export CSV format long depuis l'onglet Données)",
      "GET FILE='donnees_ca.csv'.",
      "WEIGHT BY freq.",
      "",
      "CORRESPONDENCE",
      "  TABLE = ligne(1 I) BY colonne(1 J)",
      "  /DIMENSIONS = 2",
      "  /MEASURE = CHISQ",
      "  /STANDARDIZE = RCMEANS",
      "  /NORMALIZATION = SYMMETRICAL",
      "  /PRINT = TABLE RPOINTS CPOINTS CONTRIBUTIONS",
      "  /PLOT = BIPLOT(2).",
      "",
      "* Remplacer I et J par le nombre réel de modalités.",
      "* Normalisations disponibles :",
      "*   SYMMETRICAL  — symétrique (défaut)",
      "*   RPRINCIPAL   — lignes principales",
      "*   CPRINCIPAL   — colonnes principales",
      "",
      "* Option 2 : via le menu",
      "* Analyze → Dimension Reduction → Correspondence Analysis."
    ) else c(
      "* ── Analyse des correspondances multiple — SPSS ─────────",
      "",
      "* Données format LARGE (individus × variables) :",
      "GET FILE='donnees_acm.sav'.",
      "",
      "* Procédure MULTIPLE CORRESPONDENCE (Optimal Scaling) :",
      "MULTIPLE CORRESPONDENCE",
      paste0("  /VARIABLES = ",
             paste(sapply(names(donnees_ca()), function(v)
               paste0(v, "(1 ", nlevels(donnees_ca()[[v]]), ")")),
               collapse="\n             ")),
      paste0("  /ANALYSIS = ",
             paste(names(donnees_ca()), collapse=" ")),
      "  /DIMENSIONS = 2",
      "  /NORMALIZATION = VPRINCIPAL",
      "  /PRINT = SUMMARY OBJECT VARCOORD DISCRIMINATION",
      "  /PLOT = OBJECT VARIANCE JOINTCAT DISCRIMINATION.",
      "",
      "* Alternative menu :",
      "* Analyze → Dimension Reduction → Optimal Scaling",
      "* → All variables multiple nominal"
    )
    paste(lines, collapse="\n")
  })

  # Downloads syntaxe
  output$dl_syntaxe_r_ca <- downloadHandler(
    filename=function() paste0("ca_syntaxe_", format(Sys.Date(),"%Y%m%d"), ".R"),
    content=function(file) writeLines(output$syntaxe_r_ca(), file)
  )
  output$dl_syntaxe_stata_ca <- downloadHandler(
    filename=function() paste0("ca_syntaxe_", format(Sys.Date(),"%Y%m%d"), ".do"),
    content=function(file) writeLines(output$syntaxe_stata_ca(), file)
  )
  output$dl_syntaxe_spss_ca <- downloadHandler(
    filename=function() paste0("ca_syntaxe_", format(Sys.Date(),"%Y%m%d"), ".sps"),
    content=function(file) writeLines(output$syntaxe_spss_ca(), file)
  )

  # ── Laboratoire ────────────────────────────────────────
  labo_ca_exercices <- list(

    ex1 = list(
      titre   = "Exercice 1 — HairEyeColor : première carte ACS",
      niveau  = "Débutant",
      couleur = col_bleu,
      mode    = "acs",
      exemple = "hair_eye",
      contexte = "Le tableau HairEyeColor croise la couleur des cheveux (4 modalités)
        et la couleur des yeux (4 modalités) pour 592 étudiants. C'est l'exemple
        classique pour apprendre à lire une carte des correspondances.",
      etapes = list(
        "Dans ⚙️ Paramètres, sélectionnez ACS + Exemple réel → HairEyeColor → ▶ Charger",
        "Dans 📊 Données, examinez le tableau et les profils lignes : quels cheveux ont le profil le plus différent des autres ?",
        "Dans 🔬 Analyse, cliquez ▶ Lancer l'analyse. Quel % d'inertie explique Dim.1 ?",
        "Dans 📈 Visualisations → Carte, identifiez les modalités proches : quelle couleur de cheveux est associée à quelle couleur d'yeux ?",
        "Dans 🔢 Contributions, identifiez les modalités qui définissent l'axe 1"
      ),
      questions = list(
        list(q="Q1 — Quelle association la carte révèle-t-elle entre cheveux blonds et yeux bleus ?",
             r="Les points 'Blond' (cheveux) et 'Blue' (yeux) sont proches sur la carte, indiquant une surreprésentation de cette combinaison par rapport à l'indépendance. C'est l'association la plus forte du tableau, confirmée par un résidu de Pearson très élevé."),
        list(q="Q2 — Que signifie une modalité proche de l'origine du repère ?",
             r="Une modalité proche de l'origine a un profil proche du profil moyen (profil de la marge). Elle est peu discriminante — sa distribution conditionnelle est presque identique à la distribution marginale. Elle contribue peu aux axes et est souvent mal représentée (cos² faible)."),
        list(q="Q3 — Le plan Dim.1 × Dim.2 est-il suffisant pour interpréter l'analyse ?",
             r="Vérifiez le % cumulé de Dim.1 + Dim.2. Pour HairEyeColor, les deux premières dimensions expliquent généralement 90%+ de l'inertie totale — le plan est très satisfaisant. Si le % était < 70%, il faudrait examiner aussi la Dim.3.")
      )
    ),

    ex2 = list(
      titre   = "Exercice 2 — Fumeurs : carte symétrique vs asymétrique",
      niveau  = "Intermédiaire",
      couleur = col_orange,
      mode    = "acs",
      exemple = "fumeurs",
      contexte = "Le tableau des fumeurs (Greenacre 1984) croise 5 départements d'une
        entreprise et 5 niveaux de consommation tabagique. C'est l'exemple canonique
        pour comprendre la différence entre cartes symétrique et asymétrique.",
      etapes = list(
        "Chargez l'exemple 'Fumeurs × Département' dans ⚙️ Paramètres (mode ACS)",
        "Dans 🔬 Analyse, lancez l'analyse. Notez l'inertie de Dim.1 et Dim.2",
        "Dans 📈 Visualisations → Carte, comparez la carte symétrique avec les cartes asymétriques",
        "Dans 🔢 Contributions → cos² Colonnes : quelles catégories de fumeurs sont mal représentées ?",
        "Interprétez : quel département est le plus associé aux non-fumeurs ?"
      ),
      questions = list(
        list(q="Q1 — Quelle est la différence principale entre carte symétrique et asymétrique ?",
             r="Dans la carte symétrique, les deux nuages (lignes et colonnes) sont en coordonnées principales. Dans la carte asymétrique, un nuage est en coordonnées principales et l'autre en coordonnées standard. La carte asymétrique permet de comparer directement un profil-ligne à un profil-colonne : si un point-ligne et un point-colonne coïncident, le profil de cette ligne est identique au profil de cette colonne. La carte symétrique facilite la lecture globale mais les distances inter-nuages ne sont pas directement interprétables."),
        list(q="Q2 — Comment identifier le département le plus 'atypique' par rapport aux autres ?",
             r="Le département le plus éloigné de l'origine est le plus atypique — son profil s'écarte le plus du profil moyen de l'entreprise. Vérifiez sa contribution absolue à l'axe 1 : si elle est élevée (> 1/5 = 20%), ce département définit l'axe."),
        list(q="Q3 — Que signifie un cos² faible pour une modalité comme 'Modéré' ?",
             r="Un cos² faible signifie que la modalité est mal représentée sur le plan Dim.1 × Dim.2. Son inertie propre est principalement captée par des dimensions supplémentaires (Dim.3, Dim.4...). Il faut examiner d'autres plans factoriels avant de conclure sur le positionnement de cette modalité.")
      )
    ),

    ex3 = list(
      titre   = "Exercice 3 — ACM : profil socio-politique haïtien",
      niveau  = "Intermédiaire",
      couleur = col_rouge,
      mode    = "acm",
      exemple = "attitudes_haiti",
      contexte = "Enquête simulée sur 500 répondants haïtiens décrivant leur profil
        socio-démographique et politique : région (Urbaine/Rurale), niveau d'instruction,
        revenu, participation électorale, confiance institutionnelle, média principal.",
      etapes = list(
        "Dans ⚙️ Paramètres, sélectionnez ACM + Exemple réel → Haïti — Profil socio-politique → ▶ Charger",
        "Dans 🔬 Analyse, lancez l'ACM. Examinez le scree plot et sélectionnez les axes pertinents",
        "Dans 📈 Carte ACM, identifiez les groupes de modalités proches",
        "Dans 🔢 Contributions, quelles modalités définissent Dim.1 et Dim.2 ?",
        "Activez 'Afficher les individus' dans ⚙️ Paramètres et observez la distribution"
      ),
      questions = list(
        list(q="Q1 — Comment identifier les 'axes sociaux' dans une ACM haïtienne ?",
             r="En ACM, les axes factoriels traduisent des gradients sociaux. Si Dim.1 oppose 'Urbain + Supérieur + Élevé' à 'Rural + Primaire + Bas', c'est un gradient de capital social et économique. Si Dim.2 oppose 'Participation Oui + Confiance Élevée' à 'Participation Non + Confiance Faible', c'est un gradient d'engagement civique. Les contributions absolues des modalités à chaque axe permettent de nommer l'axe."),
        list(q="Q2 — Pourquoi les modalités fréquentes (ex. Rural, Bas revenu) sont-elles proches de l'origine ?",
             r="En ACM, les modalités très fréquentes ont un profil proche du profil moyen de l'échantillon — elles sont peu discriminantes. Elles contribuent peu aux axes et apparaissent proches de l'origine. Ce n'est pas un défaut : cela signifie qu'elles ne permettent pas de distinguer des sous-groupes d'individus. Les modalités rares (Supérieur, Élevé) sont souvent plus éloignées de l'origine et plus informatives."),
        list(q="Q3 — Comment interpréter la proximité 'Participation Non' et 'Confiance Faible' ?",
             r="Si ces deux modalités sont proches sur la carte ACM, elles sont souvent observées chez les mêmes individus. Cela suggère une association entre abstention électorale et défiance institutionnelle dans cet échantillon haïtien simulé — cohérent avec les observations empiriques sur la participation politique en contexte de faible légitimité institutionnelle.")
      )
    ),

    ex4 = list(
      titre   = "Exercice 4 — Haïti 2011 : votes × régions",
      niveau  = "Avancé",
      couleur = col_vert,
      mode    = "acs",
      exemple = "elections_haiti",
      contexte = "Tableau simulé des résultats du premier tour de l'élection présidentielle
        haïtienne de 2011 pour 5 candidats (Martelly, Manigat, Célestin, Baker, Moïse)
        dans 10 régions géographiques. L'AC permet d'identifier les bases régionales
        des candidats.",
      etapes = list(
        "Chargez l'exemple 'Haïti 2011 — Votes × Régions' (mode ACS)",
        "Dans 📊 Données → Profils lignes : quelles régions ont les profils les plus différents ?",
        "Lancez l'ACS. Le plan Dim.1 × Dim.2 est-il suffisant ?",
        "Dans la carte, identifiez les candidats avec une base régionale forte (éloignés de l'origine)",
        "Changez le type de carte en 'asymétrique (colonnes principales)' et réinterprétez"
      ),
      questions = list(
        list(q="Q1 — Quel candidat a la base régionale la plus concentrée géographiquement ?",
             r="Le candidat dont le point est le plus éloigné de l'origine a le profil de votes le plus atypique — il surperformé fortement dans certaines régions et sous-performé dans d'autres. Son cos² élevé sur Dim.1 ou Dim.2 confirme qu'il est bien représenté sur ce plan. Les régions proches de son point sont ses bastions électoraux."),
        list(q="Q2 — Comment interpréter un candidat proche de l'origine de la carte ?",
             r="Un candidat proche de l'origine a un profil de votes régional proche du profil moyen national. Il recueille des votes de façon relativement uniforme dans toutes les régions — pas de bastion fort, pas de région défavorable. C'est typiquement un candidat 'panhaïtien' ou dont les votes reflètent la distribution démographique globale."),
        list(q="Q3 — En quoi l'AC apporte-t-elle plus que de simples pourcentages par région ?",
             r="Les pourcentages bruts montrent les résultats région par région mais ne permettent pas de visualiser simultanément tous les candidats dans toutes les régions. L'AC identifie les structures latentes : des groupes de régions ayant des profils de votes similaires, et des groupes de candidats ayant des bases électorales similaires. La carte révèle des affinités qui ne sont pas évidentes dans un tableau de chiffres.")
      )
    ),

    # ── Exercice 5 — Profils contrôlés ─────────────────
    ex5 = list(
      titre   = "Exercice 5 — Géométrie : construire une carte par les profils",
      niveau  = "Avancé",
      couleur = col_violet,
      mode    = "acs",
      exemple = NULL,   # mode simulé — pas d'exemple réel
      contexte = "Cet exercice exploite le mode 'Profils contrôlés' pour comprendre
        directement le lien entre un profil-ligne et sa position sur la carte.
        Vous construisez le tableau vous-même en fixant les pourcentages,
        et vous prédisez où les points apparaîtront avant de lancer l'analyse.",
      etapes = list(
        "Dans ⚙️ Paramètres : sélectionnez ACS + Données simulées → onglet 'Profils contrôlés'",
        "Fixez 3 lignes, 3 colonnes. Saisissez des profils très différents :",
        "   L1 : 80% C1, 10% C2, 10% C3  (très associé à C1)",
        "   L2 : 10% C1, 80% C2, 10% C3  (très associé à C2)",
        "   L3 : 33% C1, 33% C2, 33% C3  (profil moyen)",
        "Avant de cliquer ▶ Générer, prédisez : L3 sera-t-elle proche de l'origine ?",
        "Générez et lancez l'analyse. Vérifiez votre prédiction dans 📈 Visualisations",
        "Modifiez L1 pour qu'elle se rapproche du profil moyen : 40/30/30. La carte change-t-elle ?"
      ),
      questions = list(
        list(
          q="Q1 — Pourquoi L3 (profil uniforme) est-elle proche de l'origine ?",
          r="Le profil moyen (profil de la marge) correspond à l'indépendance — c'est la distribution
             des colonnes qu'on observerait si les lignes n'étaient pas associées aux colonnes.
             L3 avec 33%/33%/33% a exactement le même profil que la marge (supposée uniforme).
             Sa distance du χ² au profil moyen est donc nulle — elle se projette à l'origine.
             C'est la définition géométrique de 'non discriminant'."
        ),
        list(
          q="Q2 — Que se passe-t-il si L1 et L2 ont des profils identiques ?",
          r="Si deux lignes ont des profils identiques, leur distance du χ² est nulle.
             L'AC les projette au même point. C'est l'équivalence distributionnelle :
             deux lignes aux distributions identiques sont interchangeables du point de vue de l'AC.
             Essayez : mettez L1 = L2 = 70/20/10 et observez que les deux points se superposent."
        ),
        list(
          q="Q3 — Comment la force de l'association influence-t-elle l'inertie totale ?",
          r="Plus les profils sont différents du profil moyen, plus l'inertie est grande.
             Avec L1=80/10/10 et L2=10/80/10, les profils sont très atypiques → inertie élevée.
             Avec L1=40/30/30 et L2=30/40/30, les profils sont proches du profil moyen → inertie faible.
             L'inertie φ² = χ²/N mesure exactement cette dispersion des profils."
        ),
        list(
          q="Q4 — Quel est l'effet de la taille N sur la carte (pas sur le χ²) ?",
          r="Surprenant : la carte ne change pas avec N ! Les coordonnées factorielles
             ne dépendent que des profils (proportions), pas des effectifs absolus.
             En revanche, χ² = N × φ² : doubler N double le χ² sans changer l'inertie φ²
             ni les positions sur la carte. La taille n'affecte que la significativité,
             pas la structure visuelle."
        )
      )
    )
  )

  output$labo_ca_ui <- renderUI({
    panels <- lapply(names(labo_ca_exercices), function(id) {
      ex  <- labo_ca_exercices[[id]]

      etapes_ui <- tags$ol(
        style="font-size:0.88rem;line-height:1.8;padding-left:1.2rem;",
        lapply(ex$etapes, tags$li))

      qs_ui <- lapply(seq_along(ex$questions), function(qi) {
        qobj <- ex$questions[[qi]]
        div(style="margin:10px 0;",
          div(style=paste0("background:#f8f9fa;border-left:3px solid ",
                           ex$couleur, ";padding:0.6rem 1rem;",
                           "border-radius:0 6px 6px 0;font-size:0.88rem;"),
            tags$strong(qobj$q)),
          tags$details(
            tags$summary(style=paste0("cursor:pointer;font-size:0.82rem;",
                                      "color:", ex$couleur, ";font-weight:600;"),
              "▶ Voir la réponse"),
            div(style="background:#f0f7ee;border-left:3px solid #27ae60;
                       padding:0.6rem 1rem;border-radius:0 6px 6px 0;
                       margin-top:4px;font-size:0.85rem;line-height:1.6;",
              qobj$r)
          )
        )
      })

      # Trouver le nom de l'exemple
      ex_nom <- if (is.null(ex$exemple))
        NULL   # laboratoire sur données simulées : aucun exemple à charger
      else if (ex$mode == "acs")
        exemples_acs[[ex$exemple]]$nom
      else
        exemples_acm[[ex$exemple]]$nom

      div(style=paste0("border:1px solid #e0e0e0;border-radius:10px;",
                       "margin-bottom:1.2rem;overflow:hidden;"),
        div(style=paste0("background:", ex$couleur, ";color:white;",
                         "padding:0.8rem 1.2rem;"),
          div(style="display:flex;justify-content:space-between;align-items:center;",
            tags$h5(style="margin:0;font-weight:600;", ex$titre),
            span(style="background:rgba(255,255,255,0.25);padding:2px 10px;
                        border-radius:20px;font-size:0.78rem;", ex$niveau))
        ),
        div(style="padding:1rem 1.2rem;",
          div(style="background:#f8f9fa;border-radius:6px;padding:0.7rem 1rem;
                     margin-bottom:1rem;font-size:0.87rem;line-height:1.6;",
            tags$strong("📋 Contexte : "), ex$contexte),
          # Bouton chargement rapide (si exemple réel) ou navigation (si simulé)
          if (!is.null(ex$exemple)) {
            div(style=paste0("background:", ex$couleur, "15;border:1px solid ",
                             ex$couleur, "40;border-radius:6px;padding:0.6rem 1rem;",
                             "margin-bottom:1rem;display:flex;align-items:center;gap:12px;"),
              div(style="flex:1;font-size:0.85rem;",
                tags$strong("🔗 Exemple : "),
                span(style=paste0("color:", ex$couleur, ";font-weight:700;"), ex_nom)),
              actionButton(paste0("labo_ca_charger_", id),
                "▶ Charger cet exemple",
                class="btn-sm btn-primary",
                style=paste0("background:", ex$couleur,
                             ";border-color:", ex$couleur,
                             ";font-size:0.8rem;white-space:nowrap;"))
            )
          } else {
            div(style=paste0("background:", ex$couleur, "15;border:1px solid ",
                             ex$couleur, "40;border-radius:6px;padding:0.6rem 1rem;",
                             "margin-bottom:1rem;font-size:0.85rem;"),
              tags$strong("🎯 Mode : "),
              span(style=paste0("color:", ex$couleur, ";font-weight:700;"),
                "Données simulées → Profils contrôlés"),
              tags$br(),
              span(style="color:#666;font-size:0.82rem;",
                "Allez dans ⚙️ Paramètres → Données simulées → Profils contrôlés")
            )
          },
          div(style="margin-bottom:1rem;",
            tags$strong(style="font-size:0.9rem;", "📌 Étapes à suivre :"),
            etapes_ui),
          hr(style="margin:0.8rem 0;"),
          tags$strong(style="font-size:0.9rem;", "❓ Questions :"),
          br(), br(),
          tagList(qs_ui)
        )
      )
    })
    tagList(panels)
  })

  # Boutons chargement rapide laboratoire
  lapply(names(labo_ca_exercices), function(id) {
    observeEvent(input[[paste0("labo_ca_charger_", id)]], {
      ex <- labo_ca_exercices[[id]]
      updateRadioButtons(session, "mode_ca", selected=ex$mode)
      if (is.null(ex$exemple)) {
        # Exercice en mode simulé → basculer sur Profils contrôlés
        updateRadioButtons(session, "source_ca", selected="sim")
        showNotification(
          tagList(icon("info-circle"),
                  " Allez dans ⚙️ Paramètres → Données simulées → ",
                  tags$strong("Profils contrôlés")),
          type="message", duration=6)
      } else {
        updateRadioButtons(session, "source_ca", selected="reel")
        if (ex$mode == "acs")
          updateSelectInput(session, "exemple_acs", selected=ex$exemple)
        else
          updateSelectInput(session, "exemple_acm", selected=ex$exemple)
        exs <- if (ex$mode=="acs") exemples_acs else exemples_acm
        ex_data <- exs[[ex$exemple]]
        tryCatch({
          dat <- ex_data$charger()
          donnees_ca(dat)
          res_ca_obj(NULL)
          source_info(list(nom=ex_data$nom, ref=ex_data$ref))
          showNotification(
            tagList(icon("check-circle"), " Exemple ",
                    tags$strong(ex_data$nom), " chargé !"),
            type="message", duration=4)
        }, error=function(e) {
          showNotification(paste("Erreur :", e$message), type="error")
        })
      }
    }, ignoreInit=TRUE)
  })

  # ── Téléchargement carte PNG ──────────────────────────
  output$dl_carte_png <- downloadHandler(
    filename = function()
      paste0("CA_carte_", format(Sys.Date(), "%Y%m%d"), ".png"),
    content = function(file) {
      res  <- res_ca_obj()
      req(!is.null(res))
      a1   <- as.integer(input$axe1 %||% 1)
      a2   <- as.integer(input$axe2 %||% 2)
      mode <- mode_courant()
      withProgress(message="Export en cours...", value=0.5, {
        tryCatch({
          if (mode=="acs") {
            map_type <- switch(input$type_carte %||% "symetrique",
              symetrique         = "biplot",
              asymetrique_lignes = "rowprincipal",
              asymetrique_cols   = "colprincipal",
              "biplot")
            p <- fviz_ca_biplot(res, axes=c(a1,a2),
                                map=map_type, repel=TRUE) +
              theme_minimal(base_size=13)
          } else {
            p <- fviz_mca_biplot(res, axes=c(a1,a2),
                                 repel=TRUE, alpha.ind=0.3) +
              theme_minimal(base_size=13)
          }
          ggplot2::ggsave(file, plot=p, width=10, height=8,
                          dpi=150, bg="white")
        }, error=function(e) {
          showNotification(paste("Erreur export:", e$message),
                           type="error")
        })
        incProgress(0.5)
      })
    }
  )

  # ── Rapport ────────────────────────────────────────────
  output$telecharger_rapport_ca <- downloadHandler(
    filename=function()
      paste0("CA_rapport_", format(Sys.Date(),"%Y%m%d"), ".html"),
    content=function(file) {
      res  <- res_ca_obj()
      dat  <- donnees_ca()
      if (is.null(res) || is.null(dat)) {
        showNotification("Lancez d'abord l'analyse.", type="warning")
        return()
      }
      stamp   <- format(Sys.time(), "%Y%m%d_%H%M%S")
      tmp_out <- file.path(tempdir(), paste0("rapport_ca_", stamp, ".html"))
      tmp_res <- file.path(tempdir(), paste0("ca_res_", stamp, ".rds"))
      tmp_dat <- file.path(tempdir(), paste0("ca_dat_", stamp, ".rds"))
      tmp_rmd <- file.path(tempdir(), paste0("rapport_ca_", stamp, ".Rmd"))

      # Sauvegarder les objets et copier le Rmd
      saveRDS(res, tmp_res)
      saveRDS(dat, tmp_dat)
      file.copy("rapport_ca.Rmd", tmp_rmd, overwrite=TRUE)

      si <- source_info()
      withProgress(message="Génération du rapport...", value=0.5, {
        ok <- tryCatch({
          rmarkdown::render(
            input       = tmp_rmd,
            output_file = tmp_out,
            params      = list(
              res        = tmp_res,
              dat        = tmp_dat,
              mode_ca    = mode_courant(),
              axe1       = as.integer(input$axe1 %||% 1),
              axe2       = as.integer(input$axe2 %||% 2),
              source_nom = si$nom,
              source_ref = si$ref %||% "",
              type_carte = input$type_carte %||% "symetrique"
            ),
            envir  = new.env(parent=globalenv()),
            quiet  = TRUE)
          TRUE
        }, error=function(e) {
          showNotification(paste("Erreur rapport:", e$message),
                           type="error", duration=15)
          FALSE
        })
        incProgress(0.5)
      })
      if (ok && file.exists(tmp_out))
        file.copy(tmp_out, file, overwrite=TRUE)
      else
        showNotification("Le rapport n'a pas pu être généré.", type="error")
    }
  )
  
  output$dl_donnees <- downloadHandler(
  filename = function() {
    ext <- switch(input$export_format_data,
                  csv="csv", dta="dta", sav="sav")
    paste0("donnees_ca_", format(Sys.Date(),"%Y%m%d"), ".", ext)
  },
  content = function(file) {
    dat  <- donnees_ca()
    req(!is.null(dat))
    mode <- mode_courant()
    fmt  <- input$export_format_data
    
    # ── Préparer le data frame à exporter ──
    df_out <- tryCatch({
      if (mode == "acs") {
        if (input$export_shape_acs == "contingence") {
          as.data.frame.matrix(dat)
        } else {
          # Format long
          df_long <- as.data.frame(as.table(dat))
          names(df_long) <- c("ligne", "colonne", "freq")
          df_long
        }
      } else {
        if (input$export_shape_acm == "large") {
          as.data.frame(dat)
        } else {
          # Format long
          tidyr::pivot_longer(as.data.frame(dat),
            cols=everything(),
            names_to="Variable",
            values_to="Modalite") |>
          dplyr::mutate(Individu=rep(seq_len(nrow(dat)),
                        ncol(dat))) |>
          dplyr::select(Individu, Variable, Modalite)
        }
      }
    }, error=function(e) as.data.frame(dat))
    
    # ── Exporter selon le format ──
    if (fmt == "csv") {
      write.csv(df_out, file, row.names=(mode=="acs" &&
                input$export_shape_acs == "contingence"))
    } else if (fmt == "dta") {
      haven::write_dta(df_out, file)
    } else if (fmt == "sav") {
      haven::write_sav(df_out, file)
    }
  }
)


}

shinyApp(ui, server)
