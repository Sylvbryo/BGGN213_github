# Class 06: R functions
Sylvia Chen

## Quarto Markdown Notes

- **bold**, *Italic*, *Italic2*, line break back slash”“,
  Underscore<sub>cool</sub>, ~~strikethrough~~
- **command + return:** run the code line you’re on
- **option + command + I:** insert code chunk
- **ctrl + L:** clear the console
- **command + shift + c**: comment out a section

## Background

All functions in R have at least 3 things:

- a ***name*** (we pick this and use it to call the functions)
- input ***arguments*** (one or more comma separated inputs)
- the ***body*** (the line of R code that do the work of the function)

## A first function

Let’s write a function to add some numbers

``` r
add <- function(x, y=0){
  x + y
  # default y is 0
}
```

we can test it out

``` r
add(1,100) # can write out x=,y= but no need
```

    [1] 101

``` r
add(c(1,2,10), 100) # give x as a vector
```

    [1] 101 102 110

``` r
add(100) # note that by default y=0
```

    [1] 100

Function arguments can be *required* or *optional*. This just means that
they have a default fall back value that is used if the user doesn’t
supply one.

What if I wanted to run our `add()` function on three inputs?\
Then we need to add more variables!

``` r
add2 <- function(x, y=0, z){
  x + y + z
  # default y is 0
}
```

``` r
add2(1,100,1)
```

    [1] 102

***Side-note***: R has the ability to take any number of inputs that you
don’t have to spell out like our `x`,`y`, and `z` via `...` called
“dots” or “elipses” intput arguments.

``` r
sidenote <- function(...){
  ans <- sum(...)
  return(ans)
}
```

``` r
sidenote(1,2,3,4)
```

    [1] 10

We can explicitly output or **return** a value from a function with the
special function `return()`. It’s often a good idea to use this even
though we might not need it.

## A DNA sequence generator

Write a wee function to generate random nucleotide sequences of a user
specified length.

A useful function to get us started here is the base R `sample()`
function.

``` r
# sample () function randomly picking numbers, size is to return how many stuff out.
sample(x=1:10, size=3) 
```

    [1] 8 9 6

Let’s make a random multi-nucleotide sequence using the `sample()`
function.

``` r
# replace() is to allow repeatedly using the letters.
sample(x=c("A","T","G","C"), size=10, replace=TRUE)
```

     [1] "G" "G" "A" "G" "A" "C" "T" "C" "C" "A"

Let’s now make a function, a working “snipet” of code that does what we
want!

``` r
generate_dna <- function(seqlength=25){
  sample(x=c("A","T","G","C"), size=seqlength, replace=TRUE)
}
```

``` r
generate_dna()
```

     [1] "T" "T" "A" "G" "G" "T" "T" "C" "A" "G" "C" "T" "A" "G" "C" "T" "T" "G" "C"
    [20] "T" "G" "T" "C" "T" "T"

``` r
x <- generate_dna(10)
print(paste("x is", paste(x, collapse = "")))
```

    [1] "x is CGATTAGCTA"

``` r
cat("x is", x)
```

    x is C G A T T A G C T A

### Optional format switch

At the minute our lovely function returns sequences like this: “G” “G”
“A” “C” “C” “T” “T” i.e. a multi-element character vector with one
nucleotide per element of the vector.

We may want it to look like this instead: “GGACCTT”, which will likely
be more useful.

A base R function that might help us here is `paste()`.

``` r
# Paste produce a character vector containing one string
paste(generate_dna(10),collapse = "")
```

    [1] "TAACACCAAC"

Now fix the function we had earlier:

``` r
generate_dna2 <- function(seqlength=25){
  n <- sample(x=c("A","T","G","C"), size=seqlength, replace=TRUE)
  paste(n, collapse="")
}
```

``` r
generate_dna2(10)
```

    [1] "AACGCTCTTC"

``` r
generate_dna2() # Remember default is 25
```

    [1] "ATAAACGAAGAGCCCGGCCCACTCG"

We want to allow the user to pick the format, for this. we can use
TRUE/FALSE kind of input arguments…

``` r
generate_dna <- function(seqlength=25, fasta=TRUE){
  
  n <- sample(x=c("A","T","G","C"), size=seqlength, replace=TRUE)
  
  cat("Hello bro.\n") #cat: concatenate characters
  
  if (fasta){
    cat("We want the fasta files.\n")
    paste(n, collapse="")
  }
  else{
    cat("We are not printing out a faste sequence.\n")
    return(n)
  }
}
```

``` r
x1 <- generate_dna(6,fasta=FALSE)
```

    Hello bro.
    We are not printing out a faste sequence.

``` r
x1
```

    [1] "A" "C" "C" "C" "A" "A"

``` r
x2 <- generate_dna(6,fasta=TRUE)
```

    Hello bro.
    We want the fasta files.

``` r
x2
```

    [1] "GAACTG"

We want FASTA format like the rest of the world uses. FASTA sequence we
need a ID line!

> len6 AGAGTCCTCATG

``` r
generate_dna <- function(seqlength=25, fasta=TRUE){
  
  n <- sample(x=c("A","T","G","C"), size=seqlength, replace=TRUE)
  
  if (fasta){
    id <- paste(">len",seqlength, sep="") 
    n <- paste(n, collapse="")
    cat(id,n,sep="\n") #new line = \n 
    # Here if you do (cat,"\n",n) you would have a space in front of the sequence. If you do sep=that will separate the two arguments.
  }
  return(n)
}
```

``` r
x <- generate_dna(10)
```

    >len10
    TCGCAGGGTA

> Q. Write a function called `generate_protein()` that makes random
> peptide sequences of a user specified length in FASTA format?

``` r
generate_protein <- function(aalength=15, fasta=TRUE){
  
  aaseq <- c("A", "R", "N", "D", "C", "Q", "E", "G", "H", "I", 
                 "L", "K", "M", "F", "P", "S", "T", "W", "Y", "V")
  
  n <- sample(aaseq,size=aalength,replace=TRUE)
  
  if(fasta){
    id <- paste(">Protein_Seq_",aalength,sep="")
    n <- paste(n,collapse="")
    cat(id,n,sep="\n")
    cat("\n")
  }
  else{
    cat("User doesn't not want a FASTA sequence.")
    n <- paste(n,collapse="")
    n
  }
  return(n)
}
```

``` r
ans <- generate_protein(20, fasta=TRUE)
```

    >Protein_Seq_20
    GGERFCSQGVFMWNFFQMVE

> Q. Use our new `generate_protein()` function to make a series of
> random protein sequences ranging from 6 to 13 amino acids in length.

First method is to use a **For Loop**:

``` r
for(i in 6:13){
  
  x <- generate_protein(i)
  # cat("checking length:",nchar(x),"\n")
}
```

    >Protein_Seq_6
    IEWFNG

    >Protein_Seq_7
    QNAYPNI

    >Protein_Seq_8
    MPMHHSKK

    >Protein_Seq_9
    HCPFAVTMH

    >Protein_Seq_10
    EIMFVACCAG

    >Protein_Seq_11
    EGKKQTADEKH

    >Protein_Seq_12
    ESVNRHAPPMYK

    >Protein_Seq_13
    QMSCFLITIILWG

Another method is to use the `sapply()` function:

``` r
m <- sapply(6:13,generate_protein)
```

    >Protein_Seq_6
    QGILPA

    >Protein_Seq_7
    PRFHMQM

    >Protein_Seq_8
    CIDVPKEQ

    >Protein_Seq_9
    CQSEHVGLL

    >Protein_Seq_10
    DVIGQAPCCC

    >Protein_Seq_11
    EIVDYITHFTS

    >Protein_Seq_12
    CKQCILWVFMKD

    >Protein_Seq_13
    WVNDEETFKDLVQ

> Q. Are these sequences unique in Nature? (Are they in the “nr”
> databases?): To test this, we will BLASTp all of them against the NR
> databases.

| Length | Coverage | %ide  | Unique? |
|--------|----------|-------|---------|
| 6      | 100%     | 100%  | NO      |
| 7      | 100%     | 100%  | NO      |
| 8      | 100%     | 100%  | NO      |
| 9      | 89%      | 100%  | YES     |
| 10     | 100%     | 83.3% | YES     |
| 11     | 75%      | 81.8% | YES     |

CONNECTING findings to immunology: The sequences become “UNIQUE” when
its length is around 9. This is because in nature for MHCI molecules the
binding length of epitope is around 8-9 AA.
