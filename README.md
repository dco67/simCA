# Analyse factorielle des correspondances

**Explorer la relation entre variables catégorielles dans un espace multidimensionnel.**

Cette application Shiny, entièrement en français, fait partie de [DCStats](https://dcstats.org), un ensemble gratuit d'applications et de manuels pour apprendre les statistiques.

- [Utiliser l'application en ligne](https://shiny.dcstats.org/simCA/)
- [Consulter le manuel pédagogique](https://dcstats.org/simCA/)

## Dans l'application

- Introduction
- Qu'est-ce que l'AC ?
- ACS vs ACM
- Concepts clés
- Géométrie
- Guide d'utilisation
- Paramètres
- Aléatoire
- Profils contrôlés
- Données
- Analyse
- Visualisations
- Contributions
- Interprétation

## Exécuter l'application localement

Installez R, puis les paquets nécessaires :

```r
install.packages(c("shiny", "bslib", "DT", "ggplot2", "plotly", "FactoMineR", "factoextra", "ca", "vcd", "dplyr", "tidyr", "haven", "knitr", "kableExtra", "rmarkdown"))
```

Depuis le dossier du dépôt :

```r
shiny::runApp()
```

## Licence

Code de l'application : GPL-3.0. Voir le fichier `LICENSE`.

Manuel (dossier `Manual/`) : [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/deed.fr). Vous pouvez le copier, l'adapter et le distribuer à des fins non commerciales, en citant l'auteur et en partageant vos adaptations sous la même licence.

## Auteur

Daniel Coulombe, Ph.D. — <https://dcstats.org>
