#!/usr/bin/env Rscript

# Render R Markdown (.Rmd) to HTML.
#
# Usage:
#   Rscript make.R <output.html>
#   Rscript make.R <source.Rmd> <output.html>

#' Parse CLI arguments into source and output paths
#'
#' @param args Character vector of trailing CLI arguments.
#' @return Named list with `source_file` and `output_file`.
parse_args <- function(args) {
  if (length(args) == 1L) {
    output_file <- args[1L]
    source_file <- sub("\\.html$", ".Rmd", output_file)
  } else if (length(args) == 2L) {
    source_file <- args[1L]
    output_file <- args[2L]
  } else {
    stop("Expected 1 or 2 arguments: [source.Rmd] <output.html>", call. = FALSE)
  }

  if (!endsWith(output_file, ".html")) {
    stop("Output file must end with .html", call. = FALSE)
  }

  if (!file.exists(source_file)) {
    stop(sprintf("Source file not found: %s", source_file), call. = FALSE)
  }

  list(source_file = source_file, output_file = output_file)
}

#' Render an R Markdown file to self-contained HTML
#'
#' @param source_file Path to the input `.Rmd` file.
#' @param output_file Path to the output `.html` file.
#' @return Invisibly returns the rendered output path.
render_html <- function(source_file, output_file) {
  output_dir <- dirname(output_file)
  if (!dir.exists(output_dir)) {
    dir.create(output_dir, recursive = TRUE)
  }

  rmarkdown::render(
    input = source_file,
    output_format = rmarkdown::html_document(
      css = "files/article.css",
      theme = NULL,
      highlight = NULL,
      self_contained = TRUE
    ),
    output_file = basename(output_file),
    output_dir = output_dir
  )
}

if (sys.nframe() == 0L) {
  paths <- parse_args(commandArgs(trailingOnly = TRUE))
  render_html(paths$source_file, paths$output_file)
}
