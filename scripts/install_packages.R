# These are the packages that the report needs
packages_needed <- c("dplyr", "tidyr", "ggplot2", "skimr", "e1071", "knitr", "rmarkdown")

# Which packages are already on this computer
packages_installed <- rownames(installed.packages())

# The packages we still need to install
packages_missing <- setdiff(packages_needed, packages_installed)

# Install them if there are any
if (length(packages_missing) > 0) {
  install.packages(packages_missing)
}
