# class11: AlphaFold2 Structure Predictions
Sylvia Chen

- [Background](#background)
- [HIVP-Pr Monomer](#hivp-pr-monomer)
- [1. Read all AlphaFold2 models](#1-read-all-alphafold2-models)
  - [3. RMSD](#3-rmsd)
  - [3. RMSF per residue](#3-rmsf-per-residue)
- [5. Score residue conservation](#5-score-residue-conservation)

## Background

We ran AlphaFold2 from
[colabfold](https://colab.research.google.com/github/sokrypton/ColabFold/blob/main/AlphaFold2.ipynb#scrollTo=kOblAo-xetgx).

**We will:**

1.  Read all model AF2 files.
2.  Calculate RMSD between all models.
3.  calculate RMSF between all residues of all models.
4.  Examine AF2 scores plDDT and PAW.
5.  Calculate residue conservation scores for all residues.

## HIVP-Pr Monomer

We get a zip archive files from colabfold that I have moved and unzipped
in my project directory.

## 1. Read all AlphaFold2 models

``` r
model_dir <- "hivpr_monomer_94b5b/"
```

``` r
pdb_files <- list.files(model_dir, pattern=".pdb",full.names=T)
```

``` r
library(bio3d)
library(bio3dview)
pdbs <- pdbaln(pdb_files,exefile="msa",fit=T)
```

    Reading PDB files:
    hivpr_monomer_94b5b//hivpr_monomer_94b5b_unrelaxed_rank_001_alphafold2_ptm_model_4_seed_000.pdb
    hivpr_monomer_94b5b//hivpr_monomer_94b5b_unrelaxed_rank_002_alphafold2_ptm_model_5_seed_000.pdb
    hivpr_monomer_94b5b//hivpr_monomer_94b5b_unrelaxed_rank_003_alphafold2_ptm_model_3_seed_000.pdb
    hivpr_monomer_94b5b//hivpr_monomer_94b5b_unrelaxed_rank_004_alphafold2_ptm_model_1_seed_000.pdb
    hivpr_monomer_94b5b//hivpr_monomer_94b5b_unrelaxed_rank_005_alphafold2_ptm_model_2_seed_000.pdb
    .....

    Extracting sequences

    pdb/seq: 1   name: hivpr_monomer_94b5b//hivpr_monomer_94b5b_unrelaxed_rank_001_alphafold2_ptm_model_4_seed_000.pdb 
    pdb/seq: 2   name: hivpr_monomer_94b5b//hivpr_monomer_94b5b_unrelaxed_rank_002_alphafold2_ptm_model_5_seed_000.pdb 
    pdb/seq: 3   name: hivpr_monomer_94b5b//hivpr_monomer_94b5b_unrelaxed_rank_003_alphafold2_ptm_model_3_seed_000.pdb 
    pdb/seq: 4   name: hivpr_monomer_94b5b//hivpr_monomer_94b5b_unrelaxed_rank_004_alphafold2_ptm_model_1_seed_000.pdb 
    pdb/seq: 5   name: hivpr_monomer_94b5b//hivpr_monomer_94b5b_unrelaxed_rank_005_alphafold2_ptm_model_2_seed_000.pdb 

### 3. RMSD

A standard metric in structural biology to look at how far apart
structures are?

``` r
rd <- rmsd(pdbs)
```

    Warning in rmsd(pdbs): No indices provided, using the 99 non NA positions

``` r
library(pheatmap)
colnames(rd) <- paste0("m",1:5)
rownames(rd) <- paste0("m",1:5)
pheatmap(rd)
```

![](class11_files/figure-commonmark/unnamed-chunk-5-1.png)

### 3. RMSF per residue

``` r
rf <- rmsf(pdbs$xyz)
plot(rf, type="h")
```

![](class11_files/figure-commonmark/unnamed-chunk-6-1.png)

Plot the scores:

``` r
plot(pdbs$b[1,], type="l")
points(pdbs$b[2,], type="l", col="red")
points(pdbs$b[3,], type="l", col="blue")
points(pdbs$b[4,], type="l", col="purple")
points(pdbs$b[5,], type="l", col="green")
```

![](class11_files/figure-commonmark/unnamed-chunk-7-1.png)

## 5. Score residue conservation

model_dir = alignment file

``` r
aln_file <- list.files(model_dir,pattern=".a3m",full.names=T)
aln_file
```

    [1] "hivpr_monomer_94b5b//hivpr_monomer_94b5b.a3m"

``` r
aln <- read.fasta(aln_file,to.upper=T)
```

    [1] " ** Duplicated sequence id's: 101 **"

``` r
s <- conserv(aln)
```

Higher value means more conserved.

``` r
plot(s, type='h')
```

![](class11_files/figure-commonmark/unnamed-chunk-11-1.png)

``` r
# consensus sequence at 90% level
consensus(aln, cutoff = "0.9")$seq
```

      [1] "-" "-" "-" "-" "-" "-" "-" "-" "-" "-" "-" "-" "-" "-" "-" "-" "-" "-"
     [19] "-" "-" "-" "-" "-" "-" "D" "T" "G" "A" "-" "-" "-" "-" "-" "-" "-" "-"
     [37] "-" "-" "-" "-" "-" "-" "-" "-" "-" "-" "-" "-" "-" "-" "-" "-" "-" "-"
     [55] "-" "-" "-" "-" "-" "-" "-" "-" "-" "-" "-" "-" "-" "-" "-" "-" "-" "-"
     [73] "-" "-" "-" "-" "-" "-" "-" "-" "-" "-" "-" "-" "-" "-" "-" "-" "-" "-"
     [91] "-" "-" "-" "-" "-" "-" "-" "-" "-" "-" "-" "-" "-" "-" "-" "-" "-" "-"
    [109] "-" "-" "-" "-" "-" "-" "-" "-" "-" "-" "-" "-" "-" "-" "-" "-" "-" "-"
    [127] "-" "-" "-" "-" "-" "-"

``` r
library(bio3dview)

#view.pdbs(pdbs)
```
