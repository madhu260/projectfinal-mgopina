FROM rstudio/plumber

RUN apt-get update -qq && apt-get install -y libssl-dev libcurl4-gnutls-dev libpng-dev pandoc

# packages in api.R
RUN R -e "install.packages(c('readxl', 'janitor', 'recipes' , 'parsnip', 'workflows', 'tibble',  'ranger'), repos='https://cloud.r-project.org')"

COPY api.R api.R
COPY data/us_superstore.xls data/us_superstore.xls

EXPOSE 8000

ENTRYPOINT ["R", "-e", \
    "pr <- plumber::plumb('api.R'); pr$run(host='0.0.0.0', port=8000)"]
