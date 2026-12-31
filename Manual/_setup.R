library(ggplot2)
library(knitr)
library(kableExtra)
library(FactoMineR)
library(factoextra)
library(ca)
library(vcd)
library(dplyr)
library(tidyr)
library(patchwork)

theme_set(
  theme_minimal(base_size=12) +
  theme(plot.title=element_text(face="bold", size=13),
        plot.subtitle=element_text(colour="#555", size=10),
        axis.title=element_text(size=11),
        legend.position="bottom",
        panel.grid.minor=element_blank())
)

col_bleu   <- "#185fa5"
col_vert   <- "#27ae60"
col_rouge  <- "#c0392b"
col_orange <- "#f39c12"
col_violet <- "#8e44ad"
col_gris   <- "#7f8c8d"

ca_kable <- function(df, cap=NULL, ...) {
  kable(df, caption=cap, booktabs=TRUE, ...) |>
    kable_styling(bootstrap_options=c("striped","hover","condensed"),
                  full_width=FALSE, font_size=12)
}
