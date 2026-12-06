# class17_Genomics
Sylvia Chen

This quarto document is to help answer Lab 17 questions.

# Section 1. Proportion of G/G in a population

> Q5. What proportion of the Mexican Ancestry in Los Angeles sample
> population (MXL) are homozygous for the asthma associated SNP (G\|G)?

Downloaded a CSV file from Ensemble
<https://static.ensembl.org/Homo_sapiens/Variation/Sample?db=core;r=17:39655100-40135101;v=rs8067378;vdb=variation;vf=959672880#373531_tablePanel>

Here we read this CSV file.

``` r
mxl <- read.csv("373531-SampleGenotypes-Homo_sapiens_Variation_Sample_rs8067378.csv")
head(mxl)
```

      Sample..Male.Female.Unknown. Genotype..forward.strand. Population.s. Father
    1                  NA19648 (F)                       A|A ALL, AMR, MXL      -
    2                  NA19649 (M)                       G|G ALL, AMR, MXL      -
    3                  NA19651 (F)                       A|A ALL, AMR, MXL      -
    4                  NA19652 (M)                       G|G ALL, AMR, MXL      -
    5                  NA19654 (F)                       G|G ALL, AMR, MXL      -
    6                  NA19655 (M)                       A|G ALL, AMR, MXL      -
      Mother
    1      -
    2      -
    3      -
    4      -
    5      -
    6      -

``` r
table(mxl$Genotype..forward.strand.)
```

    A|A A|G G|A G|G 
     22  21  12   9 

``` r
table(mxl$Genotype..forward.strand.) / nrow(mxl) * 100
```

        A|A     A|G     G|A     G|G 
    34.3750 32.8125 18.7500 14.0625 

> Q6. Back on the ENSEMBLE page, use the “search for a sample” field
> above to find the particular sample HG00109. This is a male from the
> GBR population group. What is the genotype for this sample?

Now let’s look at a different population. Lab work asked for GBR.

``` r
gbr <- read.csv("373522-SampleGenotypes-Homo_sapiens_Variation_Sample_rs8067378.csv")
head(gbr)
```

      Sample..Male.Female.Unknown. Genotype..forward.strand. Population.s. Father
    1                  HG00096 (M)                       A|A ALL, EUR, GBR      -
    2                  HG00097 (F)                       G|A ALL, EUR, GBR      -
    3                  HG00099 (F)                       G|G ALL, EUR, GBR      -
    4                  HG00100 (F)                       A|A ALL, EUR, GBR      -
    5                  HG00101 (M)                       A|A ALL, EUR, GBR      -
    6                  HG00102 (F)                       A|A ALL, EUR, GBR      -
      Mother
    1      -
    2      -
    3      -
    4      -
    5      -
    6      -

Now to answer Q6, find the genotype of sample “HG00109” from a male.

``` r
x <- gbr$Sample..Male.Female.Unknown. == "HG00109 (M)"
gbr[x,"Genotype..forward.strand."]
```

    [1] "G|G"

Just like for MKL, let’s find portion of G\|G in this population.

``` r
round(table(gbr$Genotype..forward.strand.) / nrow(gbr) * 100, 2)
```

      A|A   A|G   G|A   G|G 
    25.27 18.68 26.37 29.67 

This variant that is associated with childhood asthma is more frequent
in the GBR population than the MKL population.

Let’s now dig into this further.

Section population analysis is a considered HW, so it’s in a separate
quarto file named “HW17”. See ya!
