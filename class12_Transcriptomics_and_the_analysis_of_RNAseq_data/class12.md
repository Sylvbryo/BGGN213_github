# class12: RNAseq
Sylvia Chen

- [Background](#background)
- [Data Import](#data-import)
- [Analysis](#analysis)
- [DESeq analysis](#deseq-analysis)
- [Save our results](#save-our-results)
- [Summary results figure](#summary-results-figure)
- [Adding annotation data](#adding-annotation-data)

## Background

The data for this hands-on session comes from a published RNA-seq
experiment where airway smooth muscle cells were treated with
dexamethasone, a synthetic glucocorticoid steroid with anti-inflammatory
effects.

## Data Import

``` r
counts <- read.csv("airway_scaledcounts.csv", row.names=1)
metadata <- read.csv("airway_metadata.csv")
```

``` r
head(counts)
```

                    SRR1039508 SRR1039509 SRR1039512 SRR1039513 SRR1039516
    ENSG00000000003        723        486        904        445       1170
    ENSG00000000005          0          0          0          0          0
    ENSG00000000419        467        523        616        371        582
    ENSG00000000457        347        258        364        237        318
    ENSG00000000460         96         81         73         66        118
    ENSG00000000938          0          0          1          0          2
                    SRR1039517 SRR1039520 SRR1039521
    ENSG00000000003       1097        806        604
    ENSG00000000005          0          0          0
    ENSG00000000419        781        417        509
    ENSG00000000457        447        330        324
    ENSG00000000460         94        102         74
    ENSG00000000938          0          0          0

``` r
head(metadata)
```

              id     dex celltype     geo_id
    1 SRR1039508 control   N61311 GSM1275862
    2 SRR1039509 treated   N61311 GSM1275863
    3 SRR1039512 control  N052611 GSM1275866
    4 SRR1039513 treated  N052611 GSM1275867
    5 SRR1039516 control  N080611 GSM1275870
    6 SRR1039517 treated  N080611 GSM1275871

> Q1. How many genes are in this dataset?

``` r
nrow(counts)
```

    [1] 38694

> Q2. How many total samples (experiments) and of those how many
> “controls”?

``` r
nrow(metadata)
```

    [1] 8

``` r
table(metadata$dex)
```

    control treated 
          4       4 

``` r
# Another way
sum(metadata$dex == "control")
```

    [1] 4

## Analysis

Let’s extract out just the “control” samples and then a separate
data.frame with the “treated” samples.

In “counts”, rows are genes, columns are samples.

``` r
# Control Table
control.ins = metadata$dex == "control"
control.counts = counts[,control.ins]
# Treated Table
treated.ins = metadata$dex == "treated"
treated.counts = counts[,treated.ins]
```

``` r
head(control.counts)
```

                    SRR1039508 SRR1039512 SRR1039516 SRR1039520
    ENSG00000000003        723        904       1170        806
    ENSG00000000005          0          0          0          0
    ENSG00000000419        467        616        582        417
    ENSG00000000457        347        364        318        330
    ENSG00000000460         96         73        118        102
    ENSG00000000938          0          1          2          0

``` r
head(treated.counts)
```

                    SRR1039509 SRR1039513 SRR1039517 SRR1039521
    ENSG00000000003        486        445       1097        604
    ENSG00000000005          0          0          0          0
    ENSG00000000419        523        371        781        509
    ENSG00000000457        258        237        447        324
    ENSG00000000460         81         66         94         74
    ENSG00000000938          0          0          0          0

``` r
control.means <- rowMeans(control.counts)
treated.means <- rowMeans(treated.counts)
meancounts <- data.frame(control.means, treated.means)
head(meancounts,10)
```

                    control.means treated.means
    ENSG00000000003        900.75        658.00
    ENSG00000000005          0.00          0.00
    ENSG00000000419        520.50        546.00
    ENSG00000000457        339.75        316.50
    ENSG00000000460         97.25         78.75
    ENSG00000000938          0.75          0.00
    ENSG00000000971       5219.00       6687.50
    ENSG00000001036       2327.00       1785.75
    ENSG00000001084        755.75        578.00
    ENSG00000001167        527.75        348.25

``` r
plot(meancounts)
```

![](class12_files/figure-commonmark/unnamed-chunk-11-1.png)

``` r
library(ggplot2)
ggplot(meancounts) + aes(control.means,treated.means) + geom_point(alpha=0.2)
```

![](class12_files/figure-commonmark/unnamed-chunk-12-1.png)

``` r
plot(meancounts,log ="xy")
```

    Warning in xy.coords(x, y, xlabel, ylabel, log): 15032 x values <= 0 omitted
    from logarithmic plot

    Warning in xy.coords(x, y, xlabel, ylabel, log): 15281 y values <= 0 omitted
    from logarithmic plot

![](class12_files/figure-commonmark/unnamed-chunk-13-1.png)

``` r
library(ggplot2)
ggplot(meancounts) + aes(control.means,treated.means) + geom_point(alpha=0.2) + scale_x_log10() + scale_y_log10()
```

    Warning in scale_x_log10(): log-10 transformation introduced infinite values.

    Warning in scale_y_log10(): log-10 transformation introduced infinite values.

![](class12_files/figure-commonmark/unnamed-chunk-14-1.png)

We often use the concept of “fold-change” this is just the log fraction
of treated/control. It’s the ratio of the average expression value in
one condition A relative to another condition A (fold change =
expression in condition B/expression in condition A).

- Fold change \> 1 means the gene is upregulated, higher expression in
  condition B.
- Fold change \< 1 means the gene is downregulated, lower expression in
  condition B (a fold change of 0.5 is often described as a 2-fold
  decrease).
- F fold change of 1 means there is no change in expression between the
  two groups.

``` r
meancounts$log2fc <- log2(meancounts$treated.means/meancounts$control.means)

head(meancounts)
```

                    control.means treated.means      log2fc
    ENSG00000000003        900.75        658.00 -0.45303916
    ENSG00000000005          0.00          0.00         NaN
    ENSG00000000419        520.50        546.00  0.06900279
    ENSG00000000457        339.75        316.50 -0.10226805
    ENSG00000000460         97.25         78.75 -0.30441833
    ENSG00000000938          0.75          0.00        -Inf

The odd NaN and -Inf values in here are all due to the zero count genes
that we need to remove before doing any real analysis - as we can’t say
anything about them anyway (we have no data for them!) Let’s remove the
genes with counts less than 10.

``` r
to.keep <- rowSums(meancounts[,1:2]) > 10
mycounts <- meancounts[to.keep,]
head(mycounts)
```

                    control.means treated.means      log2fc
    ENSG00000000003        900.75        658.00 -0.45303916
    ENSG00000000419        520.50        546.00  0.06900279
    ENSG00000000457        339.75        316.50 -0.10226805
    ENSG00000000460         97.25         78.75 -0.30441833
    ENSG00000000971       5219.00       6687.50  0.35769358
    ENSG00000001036       2327.00       1785.75 -0.38194109

> Q. How many genes do we have left after this filter?

``` r
nrow(mycounts)
```

    [1] 16490

> Q. How many genes are “up regulated” with a log2fc \>= +2?

``` r
sum(mycounts$log2fc>=2)
```

    [1] 127

## DESeq analysis

Ok let’s do this properly and put some stats behind these numbers…

``` r
library(DESeq2)
```

For DESeq, we need to supply three things in a very specific data
structure:

- countData (our counts, the table of genes in the rows and cols as
  samples)
- colData (metadata)
- design (what you want to compare, the setup of our experiments)

``` r
## dds = DEseq dataset
dds <- DESeqDataSetFromMatrix(countData = counts,
                              colData = metadata,
                              design = ~dex)
```

    converting counts to integer mode

    Warning in DESeqDataSet(se, design = design, ignoreRank): some variables in
    design formula are characters, converting to factors

``` r
dds <- DESeq(dds)
```

    estimating size factors

    estimating dispersions

    gene-wise dispersion estimates

    mean-dispersion relationship

    final dispersion estimates

    fitting model and testing

``` r
res <- results(dds)
head(res)
```

    log2 fold change (MLE): dex treated vs control 
    Wald test p-value: dex treated vs control 
    DataFrame with 6 rows and 6 columns
                      baseMean log2FoldChange     lfcSE      stat    pvalue
                     <numeric>      <numeric> <numeric> <numeric> <numeric>
    ENSG00000000003 747.194195      -0.350703  0.168242 -2.084514 0.0371134
    ENSG00000000005   0.000000             NA        NA        NA        NA
    ENSG00000000419 520.134160       0.206107  0.101042  2.039828 0.0413675
    ENSG00000000457 322.664844       0.024527  0.145134  0.168996 0.8658000
    ENSG00000000460  87.682625      -0.147143  0.256995 -0.572550 0.5669497
    ENSG00000000938   0.319167      -1.732289  3.493601 -0.495846 0.6200029
                         padj
                    <numeric>
    ENSG00000000003  0.163017
    ENSG00000000005        NA
    ENSG00000000419  0.175937
    ENSG00000000457  0.961682
    ENSG00000000460  0.815805
    ENSG00000000938        NA

Adjusted P-value is to account for multiple comparisons…When you run a
single hypothesis test at a significance level of α = 0.05, you accept a
5% chance of a false positive (Type I error). However, if you run 100
tests on the same dataset, the probability that at least one of them
will produce a “significant” result purely by chance jumps dramatically.

This is scale by the number of tests.

## Save our results

``` r
write.csv(res, file="my_results.csv")
```

## Summary results figure

A common summary figure combines log2 fold changes with adjusted
P-values and is called a Volcano plot:

``` r
ggplot(res) + aes(log2FoldChange,-log(padj)) + geom_point(alpha=0.2) +
  geom_vline(xintercept = c(+2,-2),col="red",linetype="dashed") + 
  geom_hline(yintercept = -log(0.05),col="blue",linetype="dashed")
```

    Warning: Removed 23549 rows containing missing values or values outside the scale range
    (`geom_point()`).

![](class12_files/figure-commonmark/unnamed-chunk-24-1.png)

Let’s add some color.

``` r
my_cols <- rep("gray",nrow(res))
my_cols[res$log2FoldChange >= 2] <- "pink"
my_cols[res$log2FoldChange <= -2] <- "lightblue"
my_cols[res$padj > 0.05] <- "gray"
```

``` r
ggplot(res) + 
  aes(log2FoldChange,-log(padj)) +
  geom_point(col = my_cols) +
  geom_vline(xintercept = c(+2,-2),col="darkgrey",linetype="dashed") + 
  geom_hline(yintercept = -log(0.05),col="darkgrey",linetype="dashed") +
  theme_classic()
```

    Warning: Removed 23549 rows containing missing values or values outside the scale range
    (`geom_point()`).

![](class12_files/figure-commonmark/unnamed-chunk-26-1.png)

## Adding annotation data

Use \`BiocManager::install(““)” to install “AnnotationDbi” and
“org.Hs.eg.db”.

``` r
library(AnnotationDbi)
library(org.Hs.eg.db)
```

``` r
columns(org.Hs.eg.db)
```

     [1] "ACCNUM"       "ALIAS"        "ENSEMBL"      "ENSEMBLPROT"  "ENSEMBLTRANS"
     [6] "ENTREZID"     "ENZYME"       "EVIDENCE"     "EVIDENCEALL"  "GENENAME"    
    [11] "GENETYPE"     "GO"           "GOALL"        "IPI"          "MAP"         
    [16] "OMIM"         "ONTOLOGY"     "ONTOLOGYALL"  "PATH"         "PFAM"        
    [21] "PMID"         "PROSITE"      "REFSEQ"       "SYMBOL"       "UCSCKG"      
    [26] "UNIPROT"     

``` r
res$symbol <- mapIds(org.Hs.eg.db,
                     keys=rownames(res), # current IDs
                     keytype= "ENSEMBL", # current ID format
                     column = "SYMBOL") # the new format I want to map to
```

    'select()' returned 1:many mapping between keys and columns

``` r
res$genename <- mapIds(org.Hs.eg.db,
                       keys=rownames(res),
                       keytype="ENSEMBL",
                       column="GENENAME")
```

    'select()' returned 1:many mapping between keys and columns

``` r
res$genename <- mapIds(org.Hs.eg.db,
                       keys=rownames(res),
                       keytype="ENSEMBL",
                       column="ENTREZID")
```

    'select()' returned 1:many mapping between keys and columns

``` r
head(res)
```

    log2 fold change (MLE): dex treated vs control 
    Wald test p-value: dex treated vs control 
    DataFrame with 6 rows and 8 columns
                      baseMean log2FoldChange     lfcSE      stat    pvalue
                     <numeric>      <numeric> <numeric> <numeric> <numeric>
    ENSG00000000003 747.194195      -0.350703  0.168242 -2.084514 0.0371134
    ENSG00000000005   0.000000             NA        NA        NA        NA
    ENSG00000000419 520.134160       0.206107  0.101042  2.039828 0.0413675
    ENSG00000000457 322.664844       0.024527  0.145134  0.168996 0.8658000
    ENSG00000000460  87.682625      -0.147143  0.256995 -0.572550 0.5669497
    ENSG00000000938   0.319167      -1.732289  3.493601 -0.495846 0.6200029
                         padj      symbol    genename
                    <numeric> <character> <character>
    ENSG00000000003  0.163017      TSPAN6        7105
    ENSG00000000005        NA        TNMD       64102
    ENSG00000000419  0.175937        DPM1        8813
    ENSG00000000457  0.961682       SCYL3       57147
    ENSG00000000460  0.815805       FIRRM       55732
    ENSG00000000938        NA         FGR        2268

``` r
write.csv(res, file="my_results_annotated.csv")
```
