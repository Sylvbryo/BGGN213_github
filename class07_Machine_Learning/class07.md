# Class07
Sylvia Chen

## Background

Today we will explore some unsupervised machine learning methods that
are very popular in bioinformatics, including clustering and
dimensionality reduction methods.

## K-means clusteirng

The main function in “base R” for K-means is called `kmeans()`.

Before going too deep, let’s make up some data to cluster where we know
what the answer should be. For this we can use the `rnormm()` function.

``` r
rnorm(10)
```

     [1]  0.05671173 -0.50671254 -0.38946586  0.75076920 -0.16016956  0.31969381
     [7]  0.15224130  0.43520204  0.13273301  1.06411969

``` r
hist(rnorm(10000))
```

![](class07_files/figure-commonmark/unnamed-chunk-2-1.png)

> Q. Return 30 numbers centered at +3 and another 30 centered at -3.

``` r
x <- c(rnorm(30, mean=3), rnorm(30, mean=-3))
x
```

     [1]  2.037819  2.712145  1.613176  2.480686  4.613753  2.000868  2.921203
     [8]  1.617878  4.936620  3.730853  2.570396  3.486533  4.692673  3.525104
    [15]  3.271038  2.933053  2.978691  1.689360  3.844102  2.630434  1.722367
    [22]  2.752346  1.100688  1.342716  3.343604  2.519322  3.908457  1.545689
    [29]  2.867012  4.179419 -1.231225 -2.439639 -3.968594 -2.930013 -3.086201
    [36] -1.820890 -2.373706 -2.382099 -3.911766 -2.363470 -3.941855 -3.714265
    [43] -3.738415 -3.526074 -3.814782 -3.169814 -3.873219 -4.045326 -2.242773
    [50] -3.996973 -1.922970 -3.310043 -3.684890 -3.126641 -2.969137 -2.338393
    [57] -2.683731 -2.664454 -3.316923 -2.500230

``` r
# rev function reverse any vector you input
rev(letters)
```

     [1] "z" "y" "x" "w" "v" "u" "t" "s" "r" "q" "p" "o" "n" "m" "l" "k" "j" "i" "h"
    [20] "g" "f" "e" "d" "c" "b" "a"

``` r
# cbind: take a sequence of vector, combine them my columns (cbind) or rows (rbind)
z <- cbind(x=x, y=rev(x))
z
```

                  x         y
     [1,]  2.037819 -2.500230
     [2,]  2.712145 -3.316923
     [3,]  1.613176 -2.664454
     [4,]  2.480686 -2.683731
     [5,]  4.613753 -2.338393
     [6,]  2.000868 -2.969137
     [7,]  2.921203 -3.126641
     [8,]  1.617878 -3.684890
     [9,]  4.936620 -3.310043
    [10,]  3.730853 -1.922970
    [11,]  2.570396 -3.996973
    [12,]  3.486533 -2.242773
    [13,]  4.692673 -4.045326
    [14,]  3.525104 -3.873219
    [15,]  3.271038 -3.169814
    [16,]  2.933053 -3.814782
    [17,]  2.978691 -3.526074
    [18,]  1.689360 -3.738415
    [19,]  3.844102 -3.714265
    [20,]  2.630434 -3.941855
    [21,]  1.722367 -2.363470
    [22,]  2.752346 -3.911766
    [23,]  1.100688 -2.382099
    [24,]  1.342716 -2.373706
    [25,]  3.343604 -1.820890
    [26,]  2.519322 -3.086201
    [27,]  3.908457 -2.930013
    [28,]  1.545689 -3.968594
    [29,]  2.867012 -2.439639
    [30,]  4.179419 -1.231225
    [31,] -1.231225  4.179419
    [32,] -2.439639  2.867012
    [33,] -3.968594  1.545689
    [34,] -2.930013  3.908457
    [35,] -3.086201  2.519322
    [36,] -1.820890  3.343604
    [37,] -2.373706  1.342716
    [38,] -2.382099  1.100688
    [39,] -3.911766  2.752346
    [40,] -2.363470  1.722367
    [41,] -3.941855  2.630434
    [42,] -3.714265  3.844102
    [43,] -3.738415  1.689360
    [44,] -3.526074  2.978691
    [45,] -3.814782  2.933053
    [46,] -3.169814  3.271038
    [47,] -3.873219  3.525104
    [48,] -4.045326  4.692673
    [49,] -2.242773  3.486533
    [50,] -3.996973  2.570396
    [51,] -1.922970  3.730853
    [52,] -3.310043  4.936620
    [53,] -3.684890  1.617878
    [54,] -3.126641  2.921203
    [55,] -2.969137  2.000868
    [56,] -2.338393  4.613753
    [57,] -2.683731  2.480686
    [58,] -2.664454  1.613176
    [59,] -3.316923  2.712145
    [60,] -2.500230  2.037819

``` r
plot(z)
```

![](class07_files/figure-commonmark/unnamed-chunk-6-1.png)

``` r
k <- kmeans(z, centers=2)
k
```

    K-means clustering with 2 clusters of sizes 30, 30

    Cluster means:
              x         y
    1 -3.036284  2.852267
    2  2.852267 -3.036284

    Clustering vector:
     [1] 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 1 1 1 1 1 1 1 1
    [39] 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1

    Within cluster sum of squares by cluster:
    [1] 48.13536 48.13536
     (between_SS / total_SS =  91.5 %)

    Available components:

    [1] "cluster"      "centers"      "totss"        "withinss"     "tot.withinss"
    [6] "betweenss"    "size"         "iter"         "ifault"      

> Q. How do you get at the main clustering result (i.e. the “clustering
> vecotr” a.k.a “membership vector” or “cluster”)?

``` r
# Access the component in the list using the $.
k$size
```

    [1] 30 30

``` r
k$cluster
```

     [1] 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 1 1 1 1 1 1 1 1
    [39] 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1

``` r
k$centers
```

              x         y
    1 -3.036284  2.852267
    2  2.852267 -3.036284

> Q. Make a result figure showing our data colored by cluster membership
> and bonus points add the cluster centers in a different color.

``` r
# This will be recylcing! You're recycling the colors..
plot(z, col=c(1,2)) # 1 is black, 2 is red
```

![](class07_files/figure-commonmark/unnamed-chunk-9-1.png)

``` r
# Need to run these two together
plot(z, col=k$cluster)
points(k$centers, col="blue",pch=19, cex=2)
```

![](class07_files/figure-commonmark/unnamed-chunk-10-1.png)

> Q. Run K-means again and cluster into 4 groups and show the results
> figure as above.

``` r
z <- cbind(x=x, y=rev(x))
k2 <- kmeans(z, centers=4)
plot(z, col=c("cyan","pink","black","purple")[k2$cluster],pch=1,cex=1.3) # assign colors to clusters
points(k2$centers, col="blue",pch=17, cex=1.6)
```

![](class07_files/figure-commonmark/unnamed-chunk-11-1.png)

> Q. Run k means with different values of `centers` between 1 and 10 and

``` r
# place holder, later when we run the loop we will apprehend the results here
ans <- NULL
# Using a for loop!
for (i in 1:10){
  k3 <- kmeans(z, centers= i)
  ans <- c(ans,k3$tot.withinss) # tot.withinss measures how close the data points are to their assigned cluster centers in K-means clustering
  cat(i,"\n") # new line character
  #print(ans)
}
```

    1 
    2 
    3 
    4 
    5 
    6 
    7 
    8 
    9 
    10 

``` r
ans
```

     [1] 1136.52156   96.27071   73.93017   66.41191   44.57506   56.48564
     [7]   34.39781   23.54952   22.55247   16.95328

``` r
plot(ans, typ="o") # scree plot. Scree point: where you get the max benefit from minimal PC.
```

![](class07_files/figure-commonmark/unnamed-chunk-13-1.png)

## Hierarchical Clustering

The main functino for Hierarchical Clusterin in base R is called
`hclust()`. In put `d` is a dissimilarity structure as produced by
`dist`.

This function does not take our “raw” data directly for clustering,
rather you must provide it with a “distance matrix”/“dissimilarity
matrix” computed from your data.

``` r
d <- dist(z)
hc <- hclust(d)
hc
```

    Call:
    hclust(d = d)

    Cluster method   : complete 
    Distance         : euclidean 
    Number of objects: 60 

There is a specific plot method for hclust.

``` r
plot(hc)
abline(h=8,col="blue")
```

![](class07_files/figure-commonmark/unnamed-chunk-15-1.png)

We can “cut” our tree (dendrogram) at a given height to yield groupings
(i.e. clusters). In R we do this with the `cutree()` function.

``` r
cutree(hc, h=8) # our memberhsip/cluster vector!
```

     [1] 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 2 2 2 2 2 2 2 2
    [39] 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2

We can also run `cutree` with `k=2` instead of a given `h=8` height
value.

``` r
groups <- cutree(hc,k=2)
groups
```

     [1] 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 2 2 2 2 2 2 2 2
    [39] 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2

> Q. Make a results figure of our data `z` colored by our Hierarchical
> Clustering results:

``` r
groups <- cutree(hc, k = 2)
plot(z, col = c("cyan", "pink")[groups], pch = 19)
```

![](class07_files/figure-commonmark/unnamed-chunk-18-1.png)

## Principal Component Analysis (PCA)

Here we play with some silly data on the unhealthy eating habits of
folks from the UK.

### Data import

``` r
url <- "https://tinyurl.com/UK-foods"
x <- read.csv(url)
dim(x)
```

    [1] 17  5

``` r
# set the column to be the row name
rownames(x) <- x[,1]
# remove the first row
x <- x[,-1]
x
```

                        England Wales Scotland N.Ireland
    Cheese                  105   103      103        66
    Carcass_meat            245   227      242       267
    Other_meat              685   803      750       586
    Fish                    147   160      122        93
    Fats_and_oils           193   235      184       209
    Sugars                  156   175      147       139
    Fresh_potatoes          720   874      566      1033
    Fresh_Veg               253   265      171       143
    Other_Veg               488   570      418       355
    Processed_potatoes      198   203      220       187
    Processed_Veg           360   365      337       334
    Fresh_fruit            1102  1137      957       674
    Cereals                1472  1582     1462      1494
    Beverages                57    73       53        47
    Soft_drinks            1374  1256     1572      1506
    Alcoholic_drinks        375   475      458       135
    Confectionery            54    64       62        41

The problem above is that you’re overwriting your data using
`x <- [,-1]`. Instead of changing them later, it’s better to modified
this when inputting the data:

``` r
url <- "https://tinyurl.com/UK-foods"
x <- read.csv(url,row.names=1) # set our first col to be our row name
x
```

                        England Wales Scotland N.Ireland
    Cheese                  105   103      103        66
    Carcass_meat            245   227      242       267
    Other_meat              685   803      750       586
    Fish                    147   160      122        93
    Fats_and_oils           193   235      184       209
    Sugars                  156   175      147       139
    Fresh_potatoes          720   874      566      1033
    Fresh_Veg               253   265      171       143
    Other_Veg               488   570      418       355
    Processed_potatoes      198   203      220       187
    Processed_Veg           360   365      337       334
    Fresh_fruit            1102  1137      957       674
    Cereals                1472  1582     1462      1494
    Beverages                57    73       53        47
    Soft_drinks            1374  1256     1572      1506
    Alcoholic_drinks        375   475      458       135
    Confectionery            54    64       62        41

Not very useful…

``` r
# Using base R
barplot(as.matrix(x), beside=T, col=rainbow(nrow(x)))
```

![](class07_files/figure-commonmark/unnamed-chunk-22-1.png)

``` r
barplot(as.matrix(x), beside=F, col=rainbow(nrow(x)))
axis(4, at=c(100,1000))
```

![](class07_files/figure-commonmark/unnamed-chunk-22-2.png)

A plot that is somewhat useful is a pairs plot (it’s possible here
because because we have only 4 counties). This plot tells you something,
but still hard to read.

``` r
pairs(x, col=rainbow(nrow(x)), pch=16)
```

![](class07_files/figure-commonmark/unnamed-chunk-23-1.png)

Install “pretty heatmap”: `install.packages("pheatmap")`.

``` r
library(pheatmap)
pheatmap(x)
```

![](class07_files/figure-commonmark/unnamed-chunk-24-1.png)

## PCA to the rescue

The main function in “base R” for PCA is called `prcomp()`.

For this function, we will want to take the transpose of our data so we
analyze the foods.

``` r
# transpose, rotate it. We want our observations to be on the rows, and variables on the col, for the prcomp() function!
t(x) 
```

              Cheese Carcass_meat  Other_meat  Fish Fats_and_oils  Sugars
    England      105           245         685  147            193    156
    Wales        103           227         803  160            235    175
    Scotland     103           242         750  122            184    147
    N.Ireland     66           267         586   93            209    139
              Fresh_potatoes  Fresh_Veg  Other_Veg  Processed_potatoes 
    England               720        253        488                 198
    Wales                 874        265        570                 203
    Scotland              566        171        418                 220
    N.Ireland            1033        143        355                 187
              Processed_Veg  Fresh_fruit  Cereals  Beverages Soft_drinks 
    England              360         1102     1472        57         1374
    Wales                365         1137     1582        73         1256
    Scotland             337          957     1462        53         1572
    N.Ireland            334          674     1494        47         1506
              Alcoholic_drinks  Confectionery 
    England                 375             54
    Wales                   475             64
    Scotland                458             62
    N.Ireland               135             41

``` r
pca <- prcomp(t(x))
```

We can see how well our PCs are doing:

``` r
summary(pca)
```

    Importance of components:
                                PC1      PC2      PC3       PC4
    Standard deviation     324.1502 212.7478 73.87622 2.921e-14
    Proportion of Variance   0.6744   0.2905  0.03503 0.000e+00
    Cumulative Proportion    0.6744   0.9650  1.00000 1.000e+00

``` r
library(ggplot2)
```

Let’s make our main PC plot results figure.

``` r
# This is how these values lie on these PCs.
pca$x 
```

                     PC1         PC2        PC3           PC4
    England   -144.99315   -2.532999 105.768945 -9.152022e-15
    Wales     -240.52915 -224.646925 -56.475555  5.560040e-13
    Scotland   -91.86934  286.081786 -44.415495 -6.638419e-13
    N.Ireland  477.39164  -58.901862  -4.877895  1.329771e-13

``` r
ggplot(pca$x, aes(PC1, PC2)) + geom_point(col=c("orange","red","blue","darkgreen"))
```

![](class07_files/figure-commonmark/unnamed-chunk-29-1.png)

``` r
# These two syntax give you the same plots
ggplot(pca$x)+
  aes(PC1,PC2)+
  geom_point(col=c("orange","red","blue","darkgreen"))
```

![](class07_files/figure-commonmark/unnamed-chunk-29-2.png)

Finally, let’s plot the variable “loadings” i.e. how the orginal
variables (in this case 17 kidns of food) contribute to the PC1.

``` r
# This tells you how much each original variable contribute to each new PC axis. High value means they contributes a lot. The ones close to 0 don't contribute much.
pca$rotation 
```

                                 PC1          PC2         PC3          PC4
    Cheese              -0.056955380  0.016012850  0.02394295 -0.409382587
    Carcass_meat         0.047927628  0.013915823  0.06367111  0.729481922
    Other_meat          -0.258916658 -0.015331138 -0.55384854  0.331001134
    Fish                -0.084414983 -0.050754947  0.03906481  0.022375878
    Fats_and_oils       -0.005193623 -0.095388656 -0.12522257  0.034512161
    Sugars              -0.037620983 -0.043021699 -0.03605745  0.024943337
    Fresh_potatoes       0.401402060 -0.715017078 -0.20668248  0.021396007
    Fresh_Veg           -0.151849942 -0.144900268  0.21382237  0.001606882
    Other_Veg           -0.243593729 -0.225450923 -0.05332841  0.031153231
    Processed_potatoes  -0.026886233  0.042850761 -0.07364902 -0.017379680
    Processed_Veg       -0.036488269 -0.045451802  0.05289191  0.021250980
    Fresh_fruit         -0.632640898 -0.177740743  0.40012865  0.227657348
    Cereals             -0.047702858 -0.212599678 -0.35884921  0.100043319
    Beverages           -0.026187756 -0.030560542 -0.04135860 -0.018382072
    Soft_drinks          0.232244140  0.555124311 -0.16942648  0.222319484
    Alcoholic_drinks    -0.463968168  0.113536523 -0.49858320 -0.273126013
    Confectionery       -0.029650201  0.005949921 -0.05232164  0.001890737

``` r
ggplot(pca$rotation) + 
  aes(PC1, row.names(pca$rotation))+
  geom_col()
```

![](class07_files/figure-commonmark/unnamed-chunk-31-1.png)
