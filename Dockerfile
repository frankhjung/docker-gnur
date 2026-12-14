# Dockerfile for Rmarkdown build tools
#
# Renders Rmd files to HTML using R, knitr, and rmarkdown with pandoc.
#
# Usage:
#   docker build -t gnur .
#   docker run --rm -v "$PWD":/workspace gnur make.R test.Rmd public/test.html

# This is the fall-back default if R_VERSION is not set in build args
ARG R_VERSION=4.6.2
FROM rocker/r-ver:${R_VERSION}

ARG R_VERSION
ENV R_VERSION=${R_VERSION}

LABEL org.opencontainers.image.description="Render Rmarkdown (Rmd) to HTML" \
  org.opencontainers.image.source="https://github.com/frankhjung/docker-gnur" \
  org.opencontainers.image.authors="Frank H Jung" \
  org.opencontainers.image.version="${R_VERSION}"

# Install system dependencies
RUN DEBIAN_FRONTEND=noninteractive apt-get update && \
  apt-get install -y --no-install-recommends \
  libcurl4-openssl-dev \
  libssl-dev \
  libxml2-dev \
  libuv1-dev \
  make \
  pandoc \
  librsvg2-bin \
  && rm -rf /var/lib/apt/lists/*

# Install R packages
RUN R -e "pkgs <- c( \
  'broom', \
  'dplyr', \
  'forcats', \
  'ggplot2', \
  'knitr', \
  'lubridate', \
  'magrittr', \
  'purrr', \
  'readr', \
  'rlang', \
  'rmarkdown', \
  'scales', \
  'stringr', \
  'tibble', \
  'tidyr', \
  'xml2' \
); install.packages(pkgs); stopifnot(all(pkgs %in% rownames(installed.packages())))"

WORKDIR /workspace

ENTRYPOINT ["Rscript"]
