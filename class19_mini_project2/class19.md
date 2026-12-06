# Class 19
Sylvia Chen

- [Background](#background)
- [1. Investigating pertussis cases by
  year](#1-investigating-pertussis-cases-by-year)
- [2. A tale of two vaccines (wP &
  aP)](#2-a-tale-of-two-vaccines-wp--ap)
- [3. Exploring CMI-PB data](#3-exploring-cmi-pb-data)
  - [The CMI-PB API returns JSON
    data](#the-cmi-pb-api-returns-json-data)
  - [Working with dates](#working-with-dates)
  - [Joining multiple tables](#joining-multiple-tables)
- [4. Examine IgG Ab titer levels](#4-examine-igg-ab-titer-levels)
- [5. Obtaining CMI-PB RNASeq data](#5-obtaining-cmi-pb-rnaseq-data)
- [6. Working with larger datasets
  \[OPTIONAL\]](#6-working-with-larger-datasets-optional)
  - [Working with long format data](#working-with-long-format-data)

## Background

Pertussis (more commonly known as whooping cough) is a highly contagious
respiratory disease caused by the bacterium Bordetella pertussis.

## 1. Investigating pertussis cases by year

I have downded the CSV format archival file of the data in my current
directory.

> Q1. Using either the archival file (pertussis.csv) or the most recent
> data on the NNDSS assign the CDC pertussis case number data to a data
> frame called cdc and use ggplot to make a plot of cases numbers over
> time. To this plot add a line for the introduction of the first
> pertussis vaccine in 1946. You can use the geom_vline() function to
> add this line. See example below.

``` r
library(readr)
cdc <- read_csv("pertussis.csv")
head(cdc)
```

    # A tibble: 6 × 3
       Year  Cases Status   
      <dbl>  <dbl> <chr>    
    1  1922 107473 Finalized
    2  1923 164191 Finalized
    3  1924 165418 Finalized
    4  1925 152003 Finalized
    5  1926 202210 Finalized
    6  1927 181411 Finalized

``` r
library(ggplot2)
baseplot<- ggplot(cdc, aes(x = Year, y = Cases)) +
  geom_line() +
  geom_point() +
  geom_vline(xintercept = 1946,
             color = "blue",
             linetype = "dashed") +
  scale_y_continuous(labels = scales::comma) +
  labs(title = "Pertussis Cases by Year (1922-2025)",
       x = "Year",
       y = "Number of cases")
baseplot
```

![](class19_files/figure-commonmark/unnamed-chunk-2-1.png)

## 2. A tale of two vaccines (wP & aP)

Two types of pertussis vaccines have been developed: **whole-cell
pertussis (wP) and acellular pertussis (aP).** The first vaccines were
composed of ‘whole cell’ (wP) inactivated bacteria. The latter aP
vaccines use purified antigens of the bacteria (the most important
pertussis components for our immune system, see Figure 2). These aP
vaccines were developed to have less side effects than the older wP
vaccines and are now the only form administered in the United States.

> Q2. Using the `ggplot geom_vline()` function add lines to your
> previous plot for the 1992 switch to the aP vaccine (DTaP), along with
> the roll-out of “booster shots” in 2005 (Tdap). You can also add a
> line for your birthday or any other notable event that you think might
> be relevant. See example in the hint below. What do you notice about
> case numbers around these events? Tip

``` r
baseplot +
  geom_vline(xintercept = 1992, color = "red", linetype = "dashed") +
  geom_vline(xintercept = 2005, color = "darkgreen", linetype = "dashed") +
  geom_vline(xintercept = 2000, color = "pink", linetype = "dashed") +
  annotate("text", x = 1946, y = 270000, label = "wP (1946)",
           color = "blue", hjust = -0.1) +
  annotate("text", x = 1992, y = 270000, label = "aP (1992)",
           color = "red", hjust = -0.1) +
  annotate("text", x = 2005, y = 270000, label = "aP (2005)",
           color = "darkgreen", hjust = -0.1) +
  annotate("text", x = 2000, y = 250000, label = "myBD (2000)",
           color = "pink", hjust = -0.1)
```

![](class19_files/figure-commonmark/unnamed-chunk-3-1.png)

> Q3. Describe in your own words what happened after the introduction of
> the aP vaccine? Do you have a possible explanation for the observed
> trend? Discuss this with your classmates and/or instructor.

Pertussis cases gradually increased after the introduction of the aP
vaccine. I think this could be partly due to the shorter-lasting
immunity induced by the aP vaccine, leaving vaccinated individuals
susceptible to infection again over time. However, the increase in
reported cases could also reflect improved detection rather than an
actual increase in infections.

## 3. Exploring CMI-PB data

Why is this vaccine-preventable disease on the upswing? To answer this
question we need to investigate the mechanisms underlying waning
protection against pertussis. This requires evaluation of
pertussis-specific immune responses over time in wP and aP vaccinated
individuals.

The CMI-PB project aims to provide the scientific community with this
very information. In particular, CMI-PB tracks and makes freely
available long-term humoral and cellular immune response data for a
large number of individuals who received either DTwP or DTaP combination
vaccines in infancy followed by Tdap booster vaccinations.

### The CMI-PB API returns JSON data

The CMI-PB API (like most APIs) sends responses in JSON format. Briefly,
JSON data is formatted as a series of key-value pairs, where a
particular word (“key”) is associated with a particular value.

To read these types of files into R we will use the `read_json()`
function from the jsonlite package.

``` r
# Allows us to read, write and process JSON data
library(jsonlite)
# Now read the main subject database table from the CMI-PB API
subject <- read_json("https://www.cmi-pb.org/api/subject", simplifyVector = TRUE) 
head(subject, 5)
```

      subject_id infancy_vac biological_sex              ethnicity  race
    1          1          wP         Female Not Hispanic or Latino White
    2          2          wP         Female Not Hispanic or Latino White
    3          3          wP         Female                Unknown White
    4          4          wP           Male Not Hispanic or Latino Asian
    5          5          wP           Male Not Hispanic or Latino Asian
      year_of_birth date_of_boost      dataset
    1    1986-01-01    2016-09-12 2020_dataset
    2    1968-01-01    2019-01-28 2020_dataset
    3    1983-01-01    2016-10-10 2020_dataset
    4    1988-01-01    2016-08-29 2020_dataset
    5    1991-01-01    2016-08-29 2020_dataset

> Q4. How many aP and wP infancy vaccinated subjects are in the dataset?

``` r
table(subject$infancy_vac)
```

    aP wP 
    87 85 

> Q5. How many Male and Female subjects/patients are in the dataset?

``` r
table(subject$biological_sex)
```

    Female   Male 
       112     60 

> Q6. What is the breakdown of race and biological sex (e.g. number of
> Asian females, White males etc…)?

``` r
table(subject$race, subject$biological_sex)
```

                                               
                                                Female Male
      American Indian/Alaska Native                  0    1
      Asian                                         32   12
      Black or African American                      2    3
      More Than One Race                            15    4
      Native Hawaiian or Other Pacific Islander      1    1
      Unknown or Not Reported                       14    7
      White                                         48   32

### Working with dates

Two of the columns of subject contain dates in the Year-Month-Day
format. Recall from our last mini-project that dates and times can be
annoying to work with at the best of times. However, in R we have the
excellent lubridate package, which can make life allot easier. Here is a
quick example to get you started:

``` r
library(lubridate)
# What is today’s date (at the time I am writing this obviously)
today()
```

    [1] "2026-12-06"

``` r
# How many days have passed since new year 2000
today() - ymd("2000-01-01")
```

    Time difference of 9836 days

``` r
# What is this in years?
time_length( today() - ymd("2000-01-01"),  "years")
```

    [1] 26.9295

> Q7. Using this approach determine (i) the average age of wP
> individuals, (ii) the average age of aP individuals; and (iii) are
> they significantly different?

See code below. The average age of wP individuals is 38 years. The
average age of aP individuals is 29 years. Yes, they are significantly
different (p = 2.37 × 10⁻²³).

``` r
library(lubridate)
library(dplyr)
```

``` r
# Calculate age in days
subject$age <- today() - ymd(subject$year_of_birth)

# aP
ap <- subject |> filter(infancy_vac == "aP")
round(summary(time_length(ap$age, "years")))
```

       Min. 1st Qu.  Median    Mean 3rd Qu.    Max. 
         24      28      29      29      30      36 

``` r
# wP
wp <- subject |> filter(infancy_vac == "wP")
round(summary(time_length(wp$age, "years")))
```

       Min. 1st Qu.  Median    Mean 3rd Qu.    Max. 
         24      34      36      38      41      59 

``` r
# Statistical test
t.test(time_length(wp$age, "years"),
       time_length(ap$age, "years"))
```

        Welch Two Sample t-test

    data:  time_length(wp$age, "years") and time_length(ap$age, "years")
    t = 12.918, df = 104.03, p-value < 2.2e-16
    alternative hypothesis: true difference in means is not equal to 0
    95 percent confidence interval:
      7.407351 10.094058
    sample estimates:
    mean of x mean of y 
     37.57555  28.82485 

> Q8. Determine the age of all individuals at time of boost?

``` r
int <- ymd(subject$date_of_boost) - ymd(subject$year_of_birth)
age_at_boost <- time_length(int, "year")
head(age_at_boost)
```

    [1] 30.69678 51.07461 33.77413 28.65982 25.65914 28.77481

> Q9. With the help of a faceted boxplot or histogram (see below), do
> you think these two groups are significantly different?

See code below. The wP group is significantly older and has a wider age
distribution than the aP group. This is expected because the wP vaccine
was introduced earlier. But age could be a confounding factor when
comparing immune responses between the two groups.

``` r
ggplot(subject) +
  aes(time_length(age, "year"),
      fill = as.factor(infancy_vac)) +
  geom_histogram(show.legend = FALSE) +
  facet_wrap(vars(infancy_vac), nrow = 2) +
  xlab("Age in years")
```

![](class19_files/figure-commonmark/unnamed-chunk-13-1.png)

### Joining multiple tables

Read the specimen and ab_titer tables into R and store the data as
specimen and titer named data frames.

``` r
# Complete the API URLs...
specimen <- read_json("https://www.cmi-pb.org/api/v5_1/specimen", simplifyVector = TRUE)
titer <- read_json("https://www.cmi-pb.org/api/v5_1/plasma_ab_titer", simplifyVector = TRUE)
head(specimen)
```

      specimen_id subject_id actual_day_relative_to_boost
    1           1          1                           -3
    2           2          1                            1
    3           3          1                            3
    4           4          1                            7
    5           5          1                           11
    6           6          1                           32
      planned_day_relative_to_boost specimen_type visit
    1                             0         Blood     1
    2                             1         Blood     2
    3                             3         Blood     3
    4                             7         Blood     4
    5                            14         Blood     5
    6                            30         Blood     6

> Q10. Complete the code to join specimen and subject tables to make a
> new merged data frame containing all specimen records along with their
> associated subject details:

``` r
meta <- left_join(specimen, subject)
dim(meta)
```

    [1] 1503   14

``` r
head(meta)
```

      specimen_id subject_id actual_day_relative_to_boost
    1           1          1                           -3
    2           2          1                            1
    3           3          1                            3
    4           4          1                            7
    5           5          1                           11
    6           6          1                           32
      planned_day_relative_to_boost specimen_type visit infancy_vac biological_sex
    1                             0         Blood     1          wP         Female
    2                             1         Blood     2          wP         Female
    3                             3         Blood     3          wP         Female
    4                             7         Blood     4          wP         Female
    5                            14         Blood     5          wP         Female
    6                            30         Blood     6          wP         Female
                   ethnicity  race year_of_birth date_of_boost      dataset
    1 Not Hispanic or Latino White    1986-01-01    2016-09-12 2020_dataset
    2 Not Hispanic or Latino White    1986-01-01    2016-09-12 2020_dataset
    3 Not Hispanic or Latino White    1986-01-01    2016-09-12 2020_dataset
    4 Not Hispanic or Latino White    1986-01-01    2016-09-12 2020_dataset
    5 Not Hispanic or Latino White    1986-01-01    2016-09-12 2020_dataset
    6 Not Hispanic or Latino White    1986-01-01    2016-09-12 2020_dataset
             age
    1 14949 days
    2 14949 days
    3 14949 days
    4 14949 days
    5 14949 days
    6 14949 days

> Q11. Now using the same procedure join meta with titer data so we can
> further analyze this data in terms of time of visit aP/wP, male/female
> etc.

``` r
abdata <- left_join(titer, meta)
dim(abdata)
```

    [1] 61956    21

> Q12. How many specimens (i.e. entries in abdata) do we have for each
> isotype?

``` r
table(abdata$isotype)
```

      IgE   IgG  IgG1  IgG2  IgG3  IgG4 
     6698  7265 11993 12000 12000 12000 

``` r
table(abdata$antigen)
```

        ACT   BETV1      DT   FELD1     FHA  FIM2/3   LOLP1     LOS Measles     OVA 
       1970    1970    6318    1970    6712    6318    1970    1970    1970    6318 
        PD1     PRN      PT     PTM   Total      TT 
       1970    6712    6712    1970     788    6318 

## 4. Examine IgG Ab titer levels

``` r
igg <- abdata |> filter(isotype == "IgG")
head(igg)
```

      specimen_id isotype is_antigen_specific antigen        MFI MFI_normalised
    1           1     IgG                TRUE      PT   68.56614       3.736992
    2           1     IgG                TRUE     PRN  332.12718       2.602350
    3           1     IgG                TRUE     FHA 1887.12263      34.050956
    4          19     IgG                TRUE      PT   20.11607       1.096366
    5          19     IgG                TRUE     PRN  976.67419       7.652635
    6          19     IgG                TRUE     FHA   60.76626       1.096457
       unit lower_limit_of_detection subject_id actual_day_relative_to_boost
    1 IU/ML                 0.530000          1                           -3
    2 IU/ML                 6.205949          1                           -3
    3 IU/ML                 4.679535          1                           -3
    4 IU/ML                 0.530000          3                           -3
    5 IU/ML                 6.205949          3                           -3
    6 IU/ML                 4.679535          3                           -3
      planned_day_relative_to_boost specimen_type visit infancy_vac biological_sex
    1                             0         Blood     1          wP         Female
    2                             0         Blood     1          wP         Female
    3                             0         Blood     1          wP         Female
    4                             0         Blood     1          wP         Female
    5                             0         Blood     1          wP         Female
    6                             0         Blood     1          wP         Female
                   ethnicity  race year_of_birth date_of_boost      dataset
    1 Not Hispanic or Latino White    1986-01-01    2016-09-12 2020_dataset
    2 Not Hispanic or Latino White    1986-01-01    2016-09-12 2020_dataset
    3 Not Hispanic or Latino White    1986-01-01    2016-09-12 2020_dataset
    4                Unknown White    1983-01-01    2016-10-10 2020_dataset
    5                Unknown White    1983-01-01    2016-10-10 2020_dataset
    6                Unknown White    1983-01-01    2016-10-10 2020_dataset
             age
    1 14949 days
    2 14949 days
    3 14949 days
    4 16045 days
    5 16045 days
    6 16045 days

> Q13. Complete the following code to make a summary boxplot of Ab titer
> levels (MFI) for all antigens:

``` r
ggplot(igg) +
  aes(MFI_normalised, antigen) +
  geom_boxplot()
```

![](class19_files/figure-commonmark/unnamed-chunk-20-1.png)

> Q14. What antigens show differences in the level of IgG antibody
> titers recognizing them over time? Why these and not others? To help
> address this question you can modify your simple boxplot code above to
> facet by visit (i.e. a proxy for the time of sample collection) and
> limit the x-axis to 0-75 MFI units.

See code below. PT, PRN, FHA, and FIM2/3 show increased IgG antibody
titers after vaccination, particularly around visits 4-6, followed by a
decline. This is expected because these are pertussis antigens targeted
by the booster vaccine.And OVA is not a vaccine antigen, so its antibody
levels remain relatively unchanged.

``` r
ggplot(igg) +
  aes(MFI_normalised, antigen) +
  geom_boxplot() +
  xlim(0, 75) +
  facet_wrap(vars(visit), nrow = 2)
```

![](class19_files/figure-commonmark/unnamed-chunk-21-1.png)

We can attempt to examine differences between wP and aP here by setting
color and/or facet values of the plot to include infancy_vac status (see
below). However these plots tend to be rather busy and thus hard to
interpret easily.

``` r
ggplot(igg) +
  aes(MFI_normalised, antigen, col=infancy_vac ) +
  geom_boxplot(show.legend = FALSE) + 
  facet_wrap(vars(visit), nrow=2) +
  xlim(0,75) +
  theme_bw()
```

![](class19_files/figure-commonmark/unnamed-chunk-22-1.png)

Another version of this plot adding infancy_vac to the faceting:

``` r
igg |>
ggplot() +
  aes(MFI_normalised, antigen, col=infancy_vac ) +
  geom_boxplot(show.legend = FALSE) + 
  xlim(0,75) +
  facet_wrap(vars(infancy_vac, visit), nrow=2)
```

![](class19_files/figure-commonmark/unnamed-chunk-23-1.png)

``` r
ggplot(igg) +
  aes(MFI_normalised, antigen, col=infancy_vac ) +
  geom_boxplot(show.legend = FALSE) + 
  facet_wrap(vars(infancy_vac), nrow=2) +
  xlim(0,75) +
  theme_bw()
```

![](class19_files/figure-commonmark/unnamed-chunk-24-1.png)

> Q15. Filter to pull out only two specific antigens for analysis and
> create a boxplot for each. You can chose any you like. Below I picked
> a “control” antigen (“OVA”, that is not in our vaccines) and a clear
> antigen of interest (“FIM2/3”, one of the key virulence factors
> produced by the bacterium B. pertussis).

``` r
igg |>
  filter(antigen %in% c("FIM2/3", "OVA")) |>
  filter(visit %in% c(1:8)) |>
  ggplot() +
  aes(x = MFI_normalised,
      y = antigen,
      col = infancy_vac) +
  geom_boxplot(show.legend = TRUE) +
  facet_wrap(vars(visit), nrow = 2) +
  theme_bw()
```

![](class19_files/figure-commonmark/unnamed-chunk-25-1.png)

> Q16. What do you notice about these two antigens time courses? What
> other antigens follow this trend of FIM2/3 and why?

FIM2/3-specific IgG levels increase after the booster vaccination, peak
around visit 5, and then decline, while OVA-specific IgG levels remain
relatively unchanged. Other pertussis antigens, such as PT, FHA, and
PRN, show similar trends because they are also targeted by the booster
vaccine.

> Q17. Do you see any clear difference in aP vs. wP responses?

Both aP and wP groups show similar overall antibody response patterns.
There is no obvious difference between the two groups based on these
plots, although statistical analysis is needed to confirm this. Antibody
levels alone may not fully explain the differences in long-term
immunity.

Lets finish this section by looking at the 2021 dataset IgG PT antigen
levels time-course:

``` r
abdata |> 
  filter(dataset == "2021_dataset") |> 
  filter(isotype == "IgG") |>
  filter(antigen == "PT") |>
  ggplot() +
    aes(x=planned_day_relative_to_boost,
        y=MFI_normalised,
        col=infancy_vac,
        group=subject_id) +
    geom_point() +
    geom_line() +
    geom_vline(xintercept=0, linetype="dashed") +
    geom_vline(xintercept=14, linetype="dashed") +
  labs(title="2021 dataset IgG PT",
       subtitle = "Dashed lines indicate day 0 (pre-boost) and 14 (apparent peak levels)")
```

![](class19_files/figure-commonmark/unnamed-chunk-26-1.png)

## 5. Obtaining CMI-PB RNASeq data

For RNA-Seq data the API query mechanism quickly hits the web browser
interface limit for file size. We will present alternative download
mechanisms for larger CMI-PB datasets in the next section. However, we
can still do “targeted” RNA-Seq querys via the web accessible API.

For example we can obtain RNA-Seq results for a specific ENSEMBLE gene
identifier or multiple identifiers combined with the & character:

> For example use the following URL
> https://www.cmi-pb.org/api/v2/rnaseq?versioned_ensembl_gene_id=eq.ENSG00000211896.7

The link above is for the key gene involved in expressing any IgG1
antibody, namely the IGHG1 gene. Let’s read available RNA-Seq data for
this gene into R and investigate the time course of it’s gene expression
values.

``` r
url <- "https://www.cmi-pb.org/api/v2/rnaseq?versioned_ensembl_gene_id=eq.ENSG00000211896.7"

rna <- read_json(url, simplifyVector = TRUE) 
```

To facilitate further analysis we need to “join” the rna expression data
with our metadata meta, which is itself a join of sample and specimen
data. This will allow us to look at this genes TPM expression values
over aP/wP status and at different visits (i.e. times):

``` r
#meta <- inner_join(specimen, subject)
ssrna <- inner_join(rna, meta)
```

> Q18. Make a plot of the time course of gene expression for IGHG1 gene
> (i.e. a plot of visit vs. tpm).

``` r
ggplot(ssrna) +
  aes(visit, tpm, group = subject_id) +
  geom_point() +
  geom_line(alpha = 0.2)
```

![](class19_files/figure-commonmark/unnamed-chunk-29-1.png)

> Q19.: Change your last plot to use x axis of
> planned_day_relative_to_boost and filter to include only days less
> than 100. What do you notice about the expression of this gene
> (i.e. when is it at it’s maximum level)?

``` r
ssrna |>
  filter(planned_day_relative_to_boost < 100) |>
  ggplot() +
  aes(planned_day_relative_to_boost, tpm, group = subject_id) +
  geom_point() +
  geom_line(alpha = 0.2)
```

![](class19_files/figure-commonmark/unnamed-chunk-30-1.png)

> Q20. Does this pattern in time match the trend of antibody titer data?
> If not, why not? What peaks first gene expression or antibody levels?

IGHG1 gene expression peaks earlier (day 7) than antibody titers (day
14). This is because antibody production occurs downstream of gene
expression. Antibodies also persist and accumulate in circulation, so
antibody levels can remain high even after gene expression decreases.

## 6. Working with larger datasets \[OPTIONAL\]

As API based RNA-Seq querys can quickly become large requests, CMI-PB
makes CSV files available for download. We will take their “2023
longitudinal RNA-Seq data” file (named
`2023LD_pbmc_gene_expression.tsv`) from here: \<
https://www.cmi-pb.org/downloads/cmipb_challenge_datasets/current/3rd_challenge/post_challenge_data_release/2023LD_pbmc_gene_expression.tsv
\>

``` r
# Change for your downloaded file path
rnaseq <- read.delim("2023LD_pbmc_gene_expression.tsv")
head(rnaseq,3)
```

      versioned_ensembl_gene_id specimen_id raw_count     tpm
    1        ENSG00000000003.14         962         9   1.147
    2         ENSG00000000005.5         962         0   0.000
    3        ENSG00000000419.12         962       273 130.712

``` r
dim(rnaseq)
```

    [1] 21530043        4

### Working with long format data

Note that our rnadata is in so-called “long” format rather than the more
conventional “wide” format tables of expression data that we have worked
with in the past (where rows represent genes and different columns
represent counts in different experiments with a column per experiment).
Here we have genes in the rows but have we counts for all experiments
collated together in one column. Along with this we have our now
familiar specimen_id column to tell us which experiment the values come
from.

Lets have a look at how many genes we have reported for each specimen_id
with our old friend the table() function.

``` r
n_genes <- table(rnaseq$specimen_id)
head( n_genes , 10)
```

      940   942   943   944   945   946   947   955   956   957 
    58347 58347 58347 58347 58347 58347 58347 58347 58347 58347 

How many specimens?

``` r
length(n_genes)
```

    [1] 369

Check if there are the same number of genes for each specimen

``` r
all(n_genes[1]==n_genes)
```

    [1] TRUE

**Convert to “wide” format** All looks good at this stage so let’s
convert to wider format with the pivot_wider() function from the tidyr
package:

``` r
library(tidyr)

rna_wide <- rnaseq |> 
  select(versioned_ensembl_gene_id, specimen_id, tpm) |>
  pivot_wider(names_from = specimen_id, values_from=tpm)

dim(rna_wide)
```

    [1] 58347   370

``` r
head(rna_wide[,1:7], 3)
```

    # A tibble: 3 × 7
      versioned_ensembl_gene_id  `962`  `965`   `966`   `967`  `968`  `969`
      <chr>                      <dbl>  <dbl>   <dbl>   <dbl>  <dbl>  <dbl>
    1 ENSG00000000003.14          1.15   2.16   0.857   0.493  0.925   2.14
    2 ENSG00000000005.5           0      0      0       0      0       0   
    3 ENSG00000000419.12        131.   132.   171.    126.    99.8   120.  

``` r
sessionInfo()
```

    R version 4.6.1 (2026-06-24)
    Platform: aarch64-apple-darwin23
    Running under: macOS Tahoe 26.7.1

    Matrix products: default
    BLAS:   /Library/Frameworks/R.framework/Versions/4.6/Resources/lib/libRblas.0.dylib 
    LAPACK: /Library/Frameworks/R.framework/Versions/4.6/Resources/lib/libRlapack.dylib;  LAPACK version 3.12.1

    locale:
    [1] en_US.UTF-8/en_US.UTF-8/en_US.UTF-8/C/en_US.UTF-8/en_US.UTF-8

    time zone: America/Los_Angeles
    tzcode source: internal

    attached base packages:
    [1] stats     graphics  grDevices utils     datasets  methods   base     

    other attached packages:
    [1] tidyr_1.3.2     dplyr_1.2.1     lubridate_1.9.5 jsonlite_2.0.0 
    [5] ggplot2_4.0.3   readr_2.2.0    

    loaded via a namespace (and not attached):
     [1] bit_4.6.0          gtable_0.3.6       compiler_4.6.1     crayon_1.5.3      
     [5] tidyselect_1.2.1   parallel_4.6.1     scales_1.4.0       yaml_2.3.12       
     [9] fastmap_1.2.0      R6_2.6.1           labeling_0.4.3     generics_0.1.4    
    [13] knitr_1.52         tibble_3.3.1       pillar_1.11.1      RColorBrewer_1.1-3
    [17] tzdb_0.5.0         rlang_1.3.0        utf8_1.2.6         xfun_0.62         
    [21] S7_1.0.1           bit64_4.8.6        otel_0.2.0         timechange_0.4.0  
    [25] cli_3.6.6          withr_3.0.3        magrittr_2.0.5     digest_0.6.39     
    [29] grid_4.6.1         vroom_1.7.1        rstudioapi_0.19.0  hms_1.1.4         
    [33] lifecycle_1.0.5    vctrs_0.7.3        evaluate_1.0.5     glue_1.8.1        
    [37] farver_2.1.2       purrr_1.2.2        rmarkdown_2.32     tools_4.6.1       
    [41] pkgconfig_2.0.3    htmltools_0.5.9   
