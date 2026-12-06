# class10
Sylvia Chen

- [1. Background](#1-background)
- [2. Data Import](#2-data-import)
- [3. Exploratory analysis](#3-exploratory-analysis)
- [4. Overall Candy Rankings](#4-overall-candy-rankings)
- [5. Taking a look at pricepercent](#5-taking-a-look-at-pricepercent)
- [6. Exploring the correlation
  structure](#6-exploring-the-correlation-structure)
- [7. Principal Component Analysis](#7-principal-component-analysis)
- [8. PCA from Scratch on a mystery
  dataset](#8-pca-from-scratch-on-a-mystery-dataset)
- [9. Summary](#9-summary)

## 1. Background

Today is nearlly Halloween, so let’s get in the mood and analyze some
Hallloween candy data from the website 538.

## 2. Data Import

538 make their “match-up” data available as a CSV file that we can read
it in to R. Here I’m directly using the url as the input.

``` r
url <- "https://raw.githubusercontent.com/fivethirtyeight/data/master/candy-power-ranking/candy-data.csv"
candy = read.csv(url, row.names=1)
head(candy)
```

                 chocolate fruity caramel peanutyalmondy nougat crispedricewafer
    100 Grand            1      0       1              0      0                1
    3 Musketeers         1      0       0              0      1                0
    One dime             0      0       0              0      0                0
    One quarter          0      0       0              0      0                0
    Air Heads            0      1       0              0      0                0
    Almond Joy           1      0       0              1      0                0
                 hard bar pluribus sugarpercent pricepercent winpercent
    100 Grand       0   1        0        0.732        0.860   66.97173
    3 Musketeers    0   1        0        0.604        0.511   67.60294
    One dime        0   0        0        0.011        0.116   32.26109
    One quarter     0   0        0        0.011        0.511   46.11650
    Air Heads       0   0        0        0.906        0.511   52.34146
    Almond Joy      0   1        0        0.465        0.767   50.34755

> Q1. How many different candy types are in this dataset?

85 candy types

``` r
dim(candy)
```

    [1] 85 12

> Q2. How many fruity candy types are in the dataset?

There are 38 fruity candy types.

``` r
sum(candy$fruity)
```

    [1] 38

We can look at `winpercent` variable. This value is the percentage of
people who prefer this candy over another randomly chosen candy from the
dataset (what 538 term a match-up). Higher values indicate a more
popular candy.

Let’s look at Twix.

One way is to use the dollar sign:

``` r
candy["Twix", ]$winpercent
```

    [1] 81.64291

The other way is to use `dplyr` package:

``` r
library(dplyr)
```

    Attaching package: 'dplyr'

    The following objects are masked from 'package:stats':

        filter, lag

    The following objects are masked from 'package:base':

        intersect, setdiff, setequal, union

``` r
candy %>%
  filter(row.names(candy)=="Twix") %>%
  select(winpercent)
```

         winpercent
    Twix   81.64291

> Q3. What is your favorite candy (other than Twix) in the dataset and
> what is it’s winpercent value?

I don’t have a favorite candy, but I’m gonna do the second one in the
file haha which is `3 Musketeers`. It’s winpercent is 67.60294.

``` r
candy["3 Musketeers",]$winpercent
```

    [1] 67.60294

> Q4. What is the winpercent value for “Kit Kat”?

Winpercent value for Kit Kat is 76.7686.

``` r
candy["Kit Kat",]$winpercent
```

    [1] 76.7686

> Q5. What is the winpercent value for “Tootsie Roll Snack Bars”?

Winpercent value for Kit Kat is 49.6535.

``` r
candy["Tootsie Roll Snack Bars",]$winpercent
```

    [1] 49.6535

Now try the **the skimr::skim() function**. This can help give you a
quick overview of a given dataset.

**skimr::skim()** = **package::function()**. This is a syntax tells R to
go into that package called “skimr” and choose the function called
skim(). So we don’t need to use library to call.

``` r
skimr::skim(candy)
```

|                                                  |       |
|:-------------------------------------------------|:------|
| Name                                             | candy |
| Number of rows                                   | 85    |
| Number of columns                                | 12    |
| \_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_   |       |
| Column type frequency:                           |       |
| numeric                                          | 12    |
| \_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_ |       |
| Group variables                                  | None  |

Data summary

**Variable type: numeric**

| skim_variable | n_missing | complete_rate | mean | sd | p0 | p25 | p50 | p75 | p100 | hist |
|:---|---:|---:|---:|---:|---:|---:|---:|---:|---:|:---|
| chocolate | 0 | 1 | 0.44 | 0.50 | 0.00 | 0.00 | 0.00 | 1.00 | 1.00 | ▇▁▁▁▆ |
| fruity | 0 | 1 | 0.45 | 0.50 | 0.00 | 0.00 | 0.00 | 1.00 | 1.00 | ▇▁▁▁▆ |
| caramel | 0 | 1 | 0.16 | 0.37 | 0.00 | 0.00 | 0.00 | 0.00 | 1.00 | ▇▁▁▁▂ |
| peanutyalmondy | 0 | 1 | 0.16 | 0.37 | 0.00 | 0.00 | 0.00 | 0.00 | 1.00 | ▇▁▁▁▂ |
| nougat | 0 | 1 | 0.08 | 0.28 | 0.00 | 0.00 | 0.00 | 0.00 | 1.00 | ▇▁▁▁▁ |
| crispedricewafer | 0 | 1 | 0.08 | 0.28 | 0.00 | 0.00 | 0.00 | 0.00 | 1.00 | ▇▁▁▁▁ |
| hard | 0 | 1 | 0.18 | 0.38 | 0.00 | 0.00 | 0.00 | 0.00 | 1.00 | ▇▁▁▁▂ |
| bar | 0 | 1 | 0.25 | 0.43 | 0.00 | 0.00 | 0.00 | 0.00 | 1.00 | ▇▁▁▁▂ |
| pluribus | 0 | 1 | 0.52 | 0.50 | 0.00 | 0.00 | 1.00 | 1.00 | 1.00 | ▇▁▁▁▇ |
| sugarpercent | 0 | 1 | 0.48 | 0.28 | 0.01 | 0.22 | 0.47 | 0.73 | 0.99 | ▇▇▇▇▆ |
| pricepercent | 0 | 1 | 0.47 | 0.29 | 0.01 | 0.26 | 0.47 | 0.65 | 0.98 | ▇▇▇▇▆ |
| winpercent | 0 | 1 | 50.32 | 14.71 | 22.45 | 39.14 | 47.83 | 59.86 | 84.18 | ▃▇▆▅▂ |

> Q6. Is there any variable/column that looks to be on a different scale
> to the majority of the other columns in the dataset?

`winpercent` is on a different scale (0–100), while the other variables
range from 0 to 1.

> Q7. What do you think a zero and one represent for the
> candy\$chocolate column?

One means this type of candy contains chocolate, and Zero means it
doesn’t contain chocolates.

``` r
candy$chocolate
```

     [1] 1 1 0 0 0 1 1 0 0 0 1 0 0 0 0 0 0 0 0 0 0 0 1 1 1 1 0 1 1 0 0 0 1 1 0 1 1 1
    [39] 1 1 1 0 1 1 0 0 0 1 0 0 0 1 1 1 1 0 1 0 0 1 0 0 1 0 1 1 0 0 0 0 0 0 0 0 1 1
    [77] 1 1 0 1 0 0 0 0 1

## 3. Exploratory analysis

Let’s do a plot to explore our data.

> Q8. Plot a histogram of winpercent values using both base R and
> ggplot2.

Use BaseR function `hist()`

``` r
hist(candy$winpercent)
```

![](class10_files/figure-commonmark/unnamed-chunk-11-1.png)

Use `ggplot` function: Note that `warning=FALSE` will turn off the
warning messages.

``` r
library(ggplot2)
ggplot(candy) +
  aes(winpercent)+
  geom_histogram(binwidth = 8)
```

![](class10_files/figure-commonmark/unnamed-chunk-12-1.png)

> Q9. Is the distribution of winpercent values symmetrical?

No it doesn’t look symmetrical.

> Q10. Is the center of the distribution above or below 50%?

If we use summary to take a look at both `median` and `mean`. It looks
like that `mean` is slightly above 50% and `median` is slightly below
50%. We know that this plot is asymmetrical. So `median` is a better
metric when we are looking at the center of the distribution.

So the anwer is, the center of the distribution is below 50%.

``` r
summary(candy$winpercent)
```

       Min. 1st Qu.  Median    Mean 3rd Qu.    Max. 
      22.45   39.14   47.83   50.32   59.86   84.18 

> Q11. On average is chocolate candy higher or lower ranked than fruit
> candy?

This question is asking: are chocolate candies generally more popular
than fruity candies? So we look at the `mean` of the `winpercent` of
these two groups.

*Hint: the `chocolate`, `fruity`, `nougat` etc. columns indicate if a
given candy has this feature (i.e. one if it has nougat, zero if it does
not etc.). We can turn these into logical (a.k.a. TRUE/FALSE) values
with the `as.logical()` function. We can then use this logical vector to
access the corresponding candy rows (those with TRUE values). For
example to get the `winpercent` values for all nougat containing candy
we can use the code: `candy$winpercent[as.logical(candy$nougat)]`.*

So we can see that chocolate candy on average ranked higher than fruit
candy.

``` r
# Chocolate candies
chocolate <- candy$winpercent[as.logical(candy$chocolate)]

# Fruity candies
fruity <- candy$winpercent[as.logical(candy$fruity)]

mean(chocolate)
```

    [1] 60.92153

``` r
mean(fruity)
```

    [1] 44.11974

> Q12. Is this difference statistically significant?

Yes, this different is statistically significant with a p-value of
2.871e-08.

``` r
t.test(chocolate,fruity)
```

        Welch Two Sample t-test

    data:  chocolate and fruity
    t = 6.2582, df = 68.882, p-value = 2.871e-08
    alternative hypothesis: true difference in means is not equal to 0
    95 percent confidence interval:
     11.44563 22.15795
    sample estimates:
    mean of x mean of y 
     60.92153  44.11974 

## 4. Overall Candy Rankings

> Q13. What are the five least liked candy types in this set?

The five least liked candy types: Nik L Nip, Boston Baked Beans,
Chiclets, Super Bubble, Jawbusters.

``` r
least_like <- candy %>%
  arrange(winpercent) %>%
  head(5)

least_like
```

                       chocolate fruity caramel peanutyalmondy nougat
    Nik L Nip                  0      1       0              0      0
    Boston Baked Beans         0      0       0              1      0
    Chiclets                   0      1       0              0      0
    Super Bubble               0      1       0              0      0
    Jawbusters                 0      1       0              0      0
                       crispedricewafer hard bar pluribus sugarpercent pricepercent
    Nik L Nip                         0    0   0        1        0.197        0.976
    Boston Baked Beans                0    0   0        1        0.313        0.511
    Chiclets                          0    0   0        1        0.046        0.325
    Super Bubble                      0    0   0        0        0.162        0.116
    Jawbusters                        0    1   0        1        0.093        0.511
                       winpercent
    Nik L Nip            22.44534
    Boston Baked Beans   23.41782
    Chiclets             24.52499
    Super Bubble         27.30386
    Jawbusters           28.12744

> Q14. What are the top 5 all time favorite candy types out of this set?

The five top liked candy types: Reese’s Peanut Butter cup, Reese’s
Miniatures, Twix, Kit Kat, Snickers.

``` r
most_like <- candy %>%
  arrange(desc(winpercent)) %>%
  head(5)

most_like
```

                              chocolate fruity caramel peanutyalmondy nougat
    Reese's Peanut Butter cup         1      0       0              1      0
    Reese's Miniatures                1      0       0              1      0
    Twix                              1      0       1              0      0
    Kit Kat                           1      0       0              0      0
    Snickers                          1      0       1              1      1
                              crispedricewafer hard bar pluribus sugarpercent
    Reese's Peanut Butter cup                0    0   0        0        0.720
    Reese's Miniatures                       0    0   0        0        0.034
    Twix                                     1    0   1        0        0.546
    Kit Kat                                  1    0   1        0        0.313
    Snickers                                 0    0   1        0        0.546
                              pricepercent winpercent
    Reese's Peanut Butter cup        0.651   84.18029
    Reese's Miniatures               0.279   81.86626
    Twix                             0.906   81.64291
    Kit Kat                          0.511   76.76860
    Snickers                         0.651   76.67378

> Q15. Make a first barplot of candy ranking based on winpercent values.

``` r
ggplot(candy) + 
  aes(winpercent, rownames(candy)) +
  geom_col() +
  theme(axis.text.y = element_text(size = 15)) +
  ylab("")
```

![](class10_files/figure-commonmark/unnamed-chunk-18-1.png)

> Q16. This is quite ugly, use the reorder() function to get the bars
> sorted by winpercent?

``` r
ggplot(candy) + 
  aes(winpercent, reorder(rownames(candy),winpercent)) +
  geom_col() +
  theme(axis.text.y = element_text(size = 15)) +
  ylab("")
```

![](class10_files/figure-commonmark/unnamed-chunk-19-1.png)

**Time to add some useful color!** Let’s setup a color vector (that
signifies candy type) that we can then use for some future plots. We
start by making a vector of all black values (one for each candy). Then
we overwrite chocolate (for chocolate candy), brown (for candy bars) and
red (for fruity candy) values.

``` r
# Creates a vector of 85 black colors, one per candy (like a blank vector). rep = repeat. It takes the first argument and repeat the number of times you asked for.
my_cols=rep("black", nrow(candy)) 
# Then we overwrite and fill in the color data we want for individual candy to replace the orginal black color.
my_cols[as.logical(candy$chocolate)] = "chocolate"
my_cols[as.logical(candy$bar)] = "brown"
my_cols[as.logical(candy$fruity)] = "red"
my_cols
```

     [1] "brown"     "brown"     "black"     "black"     "red"       "brown"    
     [7] "brown"     "black"     "black"     "red"       "brown"     "red"      
    [13] "red"       "red"       "red"       "red"       "red"       "red"      
    [19] "red"       "black"     "red"       "red"       "chocolate" "brown"    
    [25] "brown"     "brown"     "red"       "chocolate" "brown"     "red"      
    [31] "red"       "red"       "chocolate" "chocolate" "red"       "chocolate"
    [37] "brown"     "brown"     "brown"     "brown"     "brown"     "red"      
    [43] "brown"     "brown"     "red"       "red"       "brown"     "chocolate"
    [49] "black"     "red"       "red"       "chocolate" "chocolate" "chocolate"
    [55] "chocolate" "red"       "chocolate" "black"     "red"       "chocolate"
    [61] "red"       "red"       "chocolate" "red"       "brown"     "brown"    
    [67] "red"       "red"       "red"       "red"       "black"     "black"    
    [73] "red"       "red"       "red"       "chocolate" "chocolate" "brown"    
    [79] "red"       "brown"     "red"       "red"       "red"       "black"    
    [85] "chocolate"

Now we can use `fill=my_cols` to assign the colors.

``` r
ggplot(candy) + 
  aes(winpercent, reorder(rownames(candy),winpercent)) +
  geom_col(fill=my_cols) + # We want our fills to be in this argument!
  ylab("") +
  theme(axis.text.y = element_text(size = 15))
```

![](class10_files/figure-commonmark/unnamed-chunk-21-1.png)

Another way to set the height and width. You can save this in your
directory, and when you render it you have a clean picture.

``` r
ggsave(filename="barplot.png",
       height=30, width=25, units="cm") #by default it takes the last file
```

> Q17. What is the worst ranked chocolate candy?

The worst ranked chocolate candy is “Sixlets”.

> Q18. What is the best ranked fruity candy?

The best ranked fruity candy is “Starburst”.

## 5. Taking a look at pricepercent

We want to add text labels to easily identify a given candy. There is a
regular `geom_label()` that comes with ggplot2. However, as there are
quite a few candies in our dataset lots of these labels will be
overlapping and hard to read. To help with this we can use the
`geom_text_repel()` function from the **ggrepel** package.

*“repel”* part means the label will push each other apart so they don’t
overlap.

``` r
library(ggrepel)

# Make a plot of win vs price
ggplot(candy) +
  aes(winpercent, pricepercent, label=rownames(candy)) +
  geom_point(col=my_cols) + 
  geom_text_repel(col=my_cols, size=3.3, max.overlaps = 5)
```

![](class10_files/figure-commonmark/unnamed-chunk-23-1.png)

> Q19. Which candy type is the highest ranked in terms of winpercent for
> the least money - i.e. offers the most bang for your buck?

Reese’s Miniatures.

> Q20. What are the top 5 most expensive candy types in the dataset and
> of these which is the least popular?

Nik L Nip, Nestle Smarties, Ring pop, Hershey’s Krackel, Hershey’s Milk
Chocolate

We can use the base R function:

``` r
ord <- order(candy$pricepercent, decreasing = TRUE)
head(candy[ord,c(11,12)], n=5 )
```

                             pricepercent winpercent
    Nik L Nip                       0.976   22.44534
    Nestle Smarties                 0.976   37.88719
    Ring pop                        0.965   35.29076
    Hershey's Krackel               0.918   62.28448
    Hershey's Milk Chocolate        0.918   56.49050

Or use the `dplyr` package.

``` r
library(dplyr)
candy |>
  arrange(-pricepercent) |> 
  select(pricepercent, winpercent) |> 
  head(n=5)
```

                             pricepercent winpercent
    Nik L Nip                       0.976   22.44534
    Nestle Smarties                 0.976   37.88719
    Ring pop                        0.965   35.29076
    Hershey's Krackel               0.918   62.28448
    Hershey's Milk Chocolate        0.918   56.49050

*Optional Part*

> Q21. Make a barplot again with `geom_col()` this time using
> `pricepercent` and then improve this step by step, first ordering the
> x-axis by value and finally making a so called “dot chat” or
> “lollipop” chart by swapping `geom_col()` for `geom_point()` +
> `geom_segment()`.

``` r
ggplot(candy) +
  aes(pricepercent, reorder(rownames(candy), pricepercent)) +
    geom_col()
```

![](class10_files/figure-commonmark/unnamed-chunk-26-1.png)

Some people likes to use Lollipop plots. The end of the bar is the
actual value you are actually caring about.

``` r
# Make a lollipop chart of pricepercent
ggplot(candy) +
  aes(pricepercent, reorder(rownames(candy), pricepercent)) +
  geom_segment(aes(yend = reorder(rownames(candy), pricepercent), 
                   xend = 0), col="gray40") +
    geom_point()
```

![](class10_files/figure-commonmark/unnamed-chunk-27-1.png)

## 6. Exploring the correlation structure

*Side-note: This matters especially because PCA operates not on raw data
but on the relationships between variables. Specifically, it finds the
directions that capture the most co-variation in your data.*

The code below calculates the pairwise correlation between all variables
and views the results with the **corrplot** package to plot a
correlation matrix.

``` r
library(corrplot)
```

    corrplot 0.95 loaded

``` r
cij <- cor(candy)
cij
```

                      chocolate      fruity     caramel peanutyalmondy      nougat
    chocolate         1.0000000 -0.74172106  0.24987535     0.37782357  0.25489183
    fruity           -0.7417211  1.00000000 -0.33548538    -0.39928014 -0.26936712
    caramel           0.2498753 -0.33548538  1.00000000     0.05935614  0.32849280
    peanutyalmondy    0.3778236 -0.39928014  0.05935614     1.00000000  0.21311310
    nougat            0.2548918 -0.26936712  0.32849280     0.21311310  1.00000000
    crispedricewafer  0.3412098 -0.26936712  0.21311310    -0.01764631 -0.08974359
    hard             -0.3441769  0.39067750 -0.12235513    -0.20555661 -0.13867505
    bar               0.5974211 -0.51506558  0.33396002     0.26041960  0.52297636
    pluribus         -0.3396752  0.29972522 -0.26958501    -0.20610932 -0.31033884
    sugarpercent      0.1041691 -0.03439296  0.22193335     0.08788927  0.12308135
    pricepercent      0.5046754 -0.43096853  0.25432709     0.30915323  0.15319643
    winpercent        0.6365167 -0.38093814  0.21341630     0.40619220  0.19937530
                     crispedricewafer        hard         bar    pluribus
    chocolate              0.34120978 -0.34417691  0.59742114 -0.33967519
    fruity                -0.26936712  0.39067750 -0.51506558  0.29972522
    caramel                0.21311310 -0.12235513  0.33396002 -0.26958501
    peanutyalmondy        -0.01764631 -0.20555661  0.26041960 -0.20610932
    nougat                -0.08974359 -0.13867505  0.52297636 -0.31033884
    crispedricewafer       1.00000000 -0.13867505  0.42375093 -0.22469338
    hard                  -0.13867505  1.00000000 -0.26516504  0.01453172
    bar                    0.42375093 -0.26516504  1.00000000 -0.59340892
    pluribus              -0.22469338  0.01453172 -0.59340892  1.00000000
    sugarpercent           0.06994969  0.09180975  0.09998516  0.04552282
    pricepercent           0.32826539 -0.24436534  0.51840654 -0.22079363
    winpercent             0.32467965 -0.31038158  0.42992933 -0.24744787
                     sugarpercent pricepercent winpercent
    chocolate          0.10416906    0.5046754  0.6365167
    fruity            -0.03439296   -0.4309685 -0.3809381
    caramel            0.22193335    0.2543271  0.2134163
    peanutyalmondy     0.08788927    0.3091532  0.4061922
    nougat             0.12308135    0.1531964  0.1993753
    crispedricewafer   0.06994969    0.3282654  0.3246797
    hard               0.09180975   -0.2443653 -0.3103816
    bar                0.09998516    0.5184065  0.4299293
    pluribus           0.04552282   -0.2207936 -0.2474479
    sugarpercent       1.00000000    0.3297064  0.2291507
    pricepercent       0.32970639    1.0000000  0.3453254
    winpercent         0.22915066    0.3453254  1.0000000

``` r
corrplot(cij)
```

![](class10_files/figure-commonmark/unnamed-chunk-28-1.png)

A few things to notice about this correlation matrix plot.

- First, the diagonal is always perfectly blue (correlation = 1.0) —
  every variable is perfectly correlated with itself.
- Second, the matrix is symmetric: the correlation between `chocolate`
  and `bar` is the same as between `bar` and `chocolate`, so the upper
  and lower triangles are mirror images.
- Most importantly, this matrix is exactly what PCA will decompose
  mathematically. When we run `prcomp()` on scaled data, it is
  performing an eigen-decomposition of this correlation matrix — finding
  the directions (eigen-vectors) that explain the most variance
  (eigen-values). The loading values you will see shortly are those
  eigen-vectors, and the proportion of variance explained by each PC
  corresponds to its eigen-value. The corrplot is therefore not just an
  exploratory tool, it is the structure that PCA will summarize.

> Q22. Examining this plot what two variables are anti-correlated
> (i.e. have minus values)?

Chocolate and fruity.

> Q23. Use your corrplot result to make a prediction: which variables do
> you expect will have the largest contributions (i.e. loadings) to PC1
> (i.e., drive the most separation between candies along the first
> principal component)?

My prediction is that chocolate, fruity, bar, and pricepercent will
contribute strongly to PC1 because they show relatively strong
correlations with other variables in the dataset.

## 7. Principal Component Analysis

We need to scale because remember that `winpercent` was on a different
scale!

``` r
pca <- prcomp(candy,scale=TRUE)
summary(pca)
```

    Importance of components:
                              PC1    PC2    PC3     PC4    PC5     PC6     PC7
    Standard deviation     2.0788 1.1378 1.1092 1.07533 0.9518 0.81923 0.81530
    Proportion of Variance 0.3601 0.1079 0.1025 0.09636 0.0755 0.05593 0.05539
    Cumulative Proportion  0.3601 0.4680 0.5705 0.66688 0.7424 0.79830 0.85369
                               PC8     PC9    PC10    PC11    PC12
    Standard deviation     0.74530 0.67824 0.62349 0.43974 0.39760
    Proportion of Variance 0.04629 0.03833 0.03239 0.01611 0.01317
    Cumulative Proportion  0.89998 0.93832 0.97071 0.98683 1.00000

Now we make a scorep lot of my PCA results using the `pca$x`.

``` r
ggplot(pca$x) +
  aes(PC1,PC2,labels=row.names(pca$x)) +
  geom_point(col=my_cols) + # the color vector I set before
  geom_text_repel(col=my_cols, size=2)
```

![](class10_files/figure-commonmark/unnamed-chunk-30-1.png)

We can make a much nicer plot by adding extra annotation data (like
candy names and winpercent values for example) but it is important to
note that ggplot works best when you supply an input data.frame that
includes a separate column for each of the aesthetics you would like
displayed in your final plot.

To accomplish this we can make a new data.frame here that contains our
PCA results with all the rest of our candy data. We will then use this
for making our plots below

``` r
# Make a new data-frame with our PCA results and candy data
my_data <- cbind(candy, pca$x)
head(my_data)
```

                 chocolate fruity caramel peanutyalmondy nougat crispedricewafer
    100 Grand            1      0       1              0      0                1
    3 Musketeers         1      0       0              0      1                0
    One dime             0      0       0              0      0                0
    One quarter          0      0       0              0      0                0
    Air Heads            0      1       0              0      0                0
    Almond Joy           1      0       0              1      0                0
                 hard bar pluribus sugarpercent pricepercent winpercent        PC1
    100 Grand       0   1        0        0.732        0.860   66.97173 -3.8198617
    3 Musketeers    0   1        0        0.604        0.511   67.60294 -2.7960236
    One dime        0   0        0        0.011        0.116   32.26109  1.2025836
    One quarter     0   0        0        0.011        0.511   46.11650  0.4486538
    Air Heads       0   0        0        0.906        0.511   52.34146  0.7028992
    Almond Joy      0   1        0        0.465        0.767   50.34755 -2.4683383
                        PC2        PC3        PC4         PC5         PC6
    100 Grand    -0.5935788 -2.1863087 -2.3715957 -0.66236243 -0.54521840
    3 Musketeers -1.5196062  1.4121986  0.6994387 -0.16006665  0.38258842
    One dime      0.1718121  2.0607712 -1.2006782 -0.26977985  0.09495053
    One quarter   0.4519736  1.4764928 -1.0017714 -0.05093737  0.42835404
    Air Heads    -0.5731343 -0.9293893  0.4124566  0.33108524  0.18879160
    Almond Joy    0.7035501  0.8581089  0.5724974  1.43200435  1.02227348
                        PC7        PC8        PC9        PC10       PC11
    100 Grand    -0.1434056  0.5772242  0.3791482 -0.15409954  0.1419038
    3 Musketeers  2.0215553 -1.5025750  0.0238327 -0.15523907 -0.5179272
    One dime     -0.7722007  0.1556221 -0.4539890 -0.94378362 -0.5158708
    One quarter  -0.5908920  0.3591344 -0.6388898  0.09557965 -0.9867194
    Air Heads     0.9680808  1.0123933 -1.3830122 -0.57372349 -0.5144537
    Almond Joy   -0.6660460  0.6082613 -0.1390599 -0.31277870  1.0611487
                        PC12
    100 Grand     0.06469883
    3 Musketeers -0.18394717
    One dime     -0.51074779
    One quarter  -0.95827191
    Air Heads     0.04429924
    Almond Joy    0.18893471

``` r
p <- ggplot(my_data) + 
  aes(x=PC1, y=PC2, 
      size=winpercent/100,  
      text=rownames(my_data),
      label=rownames(my_data)) +
  geom_point(col=my_cols)

p
```

![](class10_files/figure-commonmark/unnamed-chunk-32-1.png)

> Q24. Complete the code to generate the “Halloween Candy PCA Space Map”
> above. Be sure to have legable labels along with a plot title and
> subtitle:

``` r
# max.overlaps allow more overlappings labels
p + geom_text_repel(size=3.3, col=my_cols, max.overlaps = 7)  + 
  theme(legend.position = "none") +
  labs(title="Halloween Candy PCA Space",
       subtitle="Colored by type: chocolate bar (dark brown), chocolate other (light brown), fruity (red), other (black)",
       caption="Data from 538"
       )
```

![](class10_files/figure-commonmark/unnamed-chunk-33-1.png)

If you want to see more candy labels you can change the `max.overlaps`
value to allow more overlapping labels or pass the ggplot object `p` to
**plotly** like so to generate an interactive plot that you can mouse
over to see all the labels.

Now let’s make an **“interative plot”!**~

``` r
library(plotly)
```

    Attaching package: 'plotly'

    The following object is masked from 'package:ggplot2':

        last_plot

    The following object is masked from 'package:stats':

        filter

    The following object is masked from 'package:graphics':

        layout

``` r
ggplotly(p)
```

![](class10_files/figure-commonmark/unnamed-chunk-34-1.png)

Let’s take a look at the PCA loadings.Notice the opposite effects of
`chocolate` and `fruity` and the similar effects of `chocolate` and
`bar` (i.e. we already know they are correlated).

Using `reorder()` so that variables are sorted by their PC1 loading
values.

``` r
ggplot(pca$rotation) +
  aes(PC1, reorder(rownames(pca$rotation),PC1)) +
  geom_col()
```

![](class10_files/figure-commonmark/unnamed-chunk-35-1.png)

> Q25. Complete the code to generate the loadings plot above. What
> original variables are picked up strongly by PC1 in the positive
> direction? Do these make sense to you? Where did you see this
> relationship highlighted previously?

“fruity”, “pluribus”, and “hard” have strong positive loadings on PC1.
This makes sense because fruity candies are often hard candies. The
opposite relationship between fruity and chocolate was also observed in
the correlation plot in Q22 before.

> Q26. Based on your exploratory analysis, correlation findings, and PCA
> results, what combination of characteristics appears to make a
> “winning” candy? How do these different analyses (visualization,
> correlation, PCA) support or complement each other in reaching this
> conclusion?

A winning candy tend to have “chocolate” and are often “bar” candies.
They also tend to be relatively expensive. The exploratory analysis
shows that chocolate candies have higher average win percentages, the
correlation analysis reveals positive relationships between these
characteristics and popularity, and PCA identifies patterns that
distinguish chocolate candies from fruity candies.

## 8. PCA from Scratch on a mystery dataset

Let’s read the mystery dataset.

``` r
m <- read.csv("mystery.csv")
head(m)
```

         x    y    z
    1 40.6 28.3 -1.1
    2 40.1 30.4 -1.1
    3 40.7 31.1 -1.1
    4 42.0 30.4 -1.1
    5 43.5 28.3 -1.1
    6 37.5 28.3 14.5

Visualize the data as a scatter plot in 3D:

``` r
library(scatterplot3d)
scatterplot3d(m)
```

![](class10_files/figure-commonmark/unnamed-chunk-37-1.png)

> Q27. Hmm… can you tell what the mystery dataset represents from this
> 3D plot? Hint: It is something that goes well with chocolate in
> Barry’s opnion.

I can’t really tell what this is at this point.

So we need tp perform PCA to make this clearer.

Recall from our candy analysis that PCA operates on the **covariance**
structure of the data. Our first step is therefore to compute the
covariance matrix with the `cov()` function:

``` r
# Step 1: Compute the covariance matrix
cij <- cov(m)
cij
```

                 x           y           z
    x 2036.5727580 134.9131571  -0.2923907
    y  134.9131571 761.6970573   0.0343026
    z   -0.2923907   0.0343026 553.4070615

``` r
# Step 2: Eigen decomposition of the covariance matrix
ans <- eigen(cij)

eigenval <- ans$values   # variance captured by each PC
eigenvec <- ans$vectors  # the new axes (principal components)

# How much variance does each PC capture?
round(cumsum(eigenval) / sum(eigenval) * 100, 2)
```

    [1]  61.18  83.49 100.00

> Q28. What percentage of the total variance is captured by the first
> two principal components together? Does this seem like enough to get a
> meaningful 2D representation of a 3D object?

The first two principal components capture **83.49%** of the total
variance. This should be sufficient to produce a meaningful 2D
representation of the 3D object, although some information is lost.

As we have a large amount of variance captured in our first few PCs we
can get a useful lower dimensional representation (e.g. a 2D
representation with a PC1 vs PC2 plot) by “projecting” our original data
onto the first two eigenvectors or PCs.

This projection is simply a matrix multiplication — we are asking “where
does each data point land (or”score”) when we look at the data from the
direction of maximum variance?“:

``` r
# Step 3: Project data onto the top 2 eigenvectors
scores <- as.matrix(m) %*% eigenvec[, 1:2]

# Set some colnames for easier plotting
colnames(scores) <- c("PC1", "PC2")
```

``` r
ggplot(as.data.frame(scores)) +
  aes(PC1, PC2) +
  geom_point()
```

![](class10_files/figure-commonmark/unnamed-chunk-41-1.png)

``` r
cumsum(eigenval) / sum(eigenval) * 100
```

    [1]  61.18411  83.48865 100.00000

> Q29. What is the mystery dataset? Does it make sense that PCA was able
> to recover a recognizable 2D view from 3D data? What has been “lost”
> in the reduction from 3D to 2D?

It’s a teapot! PCA projects the 3D data into a more recognizable 2D
shape by preserving the directions with the greatest variance. The first
two PCs retain 83.49% of the variance, while 16.51% is lost along PC3,
including some depth information.

Finally, let’s verify our “by-hand” calculation against prcomp() and
plot these results with ggplot:

``` r
# Verify with prcomp() - note no scaling needed here
p <- prcomp(m)
summary(p)
```

    Importance of components:
                               PC1     PC2     PC3
    Standard deviation     45.2846 27.3418 23.5246
    Proportion of Variance  0.6118  0.2230  0.1651
    Cumulative Proportion   0.6118  0.8349  1.0000

``` r
ggplot(p$x) +
  aes(PC1, PC2) +
  geom_point(size=2, col="steelblue", alpha=0.5) +
  labs(title="Mystery dataset: PCA projection",
       subtitle="3D structure recovered in 2D") +
  theme_bw()
```

![](class10_files/figure-commonmark/unnamed-chunk-44-1.png)

> Q30. Do the results from prcomp() match your manual eigen
> decomposition? The scores may differ in sign (direction) — this is
> normal and does not affect interpretation. Why do you think this is?

Yes, both methods produce the same variance explained by each PC. The
scores may differ in sign because eigenvectors can point in opposite
directions without changing the PCA results. Also, `prcomp()` centers
the data, while our manual projection did not, which can shift the
scores.

``` r
plot <- prcomp(m)

summary(plot)
```

    Importance of components:
                               PC1     PC2     PC3
    Standard deviation     45.2846 27.3418 23.5246
    Proportion of Variance  0.6118  0.2230  0.1651
    Cumulative Proportion   0.6118  0.8349  1.0000

``` r
eigenval
```

    [1] 2050.6935  747.5764  553.4070

``` r
plot$sdev^2
```

    [1] 2050.6935  747.5764  553.4070

## 9. Summary

``` r
losers = candy[which(candy$winpercent < 50),]
winners = candy[which(candy$winpercent >= 50),]

mean(winners$pricepercent)
```

    [1] 0.580359

``` r
mean(losers$pricepercent)
```

    [1] 0.3743696

``` r
t.test(winners$pricepercent, losers$pricepercent)
```

        Welch Two Sample t-test

    data:  winners$pricepercent and losers$pricepercent
    t = 3.5653, df = 82.798, p-value = 0.0006068
    alternative hypothesis: true difference in means is not equal to 0
    95 percent confidence interval:
     0.09107157 0.32090727
    sample estimates:
    mean of x mean of y 
    0.5803590 0.3743696 

> Q31. Are popular candies more expensive? In other words: is price
> significantly different between “winners” and “losers”? List both
> average values and a P-value along with your answer.

Yes, popular candies tend to be more expensive. The difference is
statistically significant (p = 0.0006068).

``` r
mean(winners$sugarpercent)
```

    [1] 0.5343077

``` r
mean(losers$sugarpercent)
```

    [1] 0.4314565

``` r
t.test(winners$sugarpercent, losers$sugarpercent)
```

        Welch Two Sample t-test

    data:  winners$sugarpercent and losers$sugarpercent
    t = 1.6958, df = 81.799, p-value = 0.09373
    alternative hypothesis: true difference in means is not equal to 0
    95 percent confidence interval:
     -0.01780701  0.22350935
    sample estimates:
    mean of x mean of y 
    0.5343077 0.4314565 

> Q32. Are candies with more sugar more likely to be popular? What is
> your interpretation of the means and P-value in this case?

Popular candies tend to have higher sugar content rankings, but the
difference is not statistically significant (p \> 0.05).
