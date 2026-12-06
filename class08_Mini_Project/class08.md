# class08
Sylvia Chen

- [Background](#background)
- [Data Import](#data-import)
- [Exploratory Analysis](#exploratory-analysis)
- [Principal Component Analysis](#principal-component-analysis)
- [Interpreting PCA results](#interpreting-pca-results)
- [Clustering](#clustering)
- [Combining methods](#combining-methods)
- [Sensitivity/Specificity](#sensitivityspecificity)
- [Prediction](#prediction)

## Background

The goal of this mini-project is for you to explore a complete analysis
using the unsupervised learning methods covered in class.

Today we will analyze a biopsy data-set from fine needle aspiration
(FNA) of breast mass.

## Data Import

This data is made available as a CSV file for download. We can read it
with `read.csv()`:

``` r
wisc.df <- read.csv("WisconsinCancer.csv", row.names=1) # set the first column as row.name
View(wisc.df)
```

Remove the first column `diagnosis` from the data that we will actually
analyze, here we store it as a wee vector for later.

``` r
wisc.data <- wisc.df[,-1]
diagnosis <- wisc.df$diagnosis
```

## Exploratory Analysis

> Q1. How many observations are in this dataset?

> Answer: 569

``` r
nrow(wisc.data)
```

    [1] 569

> Q2. How many of the observations have a malignant diagnosis?

> Answer: 212

``` r
# Method 1
sum(diagnosis == "M")
```

    [1] 212

``` r
# Method 2 is easier
table(wisc.df$diagnosis)
```

      B   M 
    357 212 

> Q3. How many variables/features i the data are suffixed with \_mean?

> Answer: 10

``` r
# grep - pattern matching. value=TRUE here can return whatever matches my required pattern.
length(grep("_mean",colnames(wisc.data), value=TRUE))
```

    [1] 10

## Principal Component Analysis

Check the mean and standard deviation of the data to see if the data
should be scaled.

``` r
round(colMeans(wisc.data),2)
```

                radius_mean            texture_mean          perimeter_mean 
                      14.13                   19.29                   91.97 
                  area_mean         smoothness_mean        compactness_mean 
                     654.89                    0.10                    0.10 
             concavity_mean     concave.points_mean           symmetry_mean 
                       0.09                    0.05                    0.18 
     fractal_dimension_mean               radius_se              texture_se 
                       0.06                    0.41                    1.22 
               perimeter_se                 area_se           smoothness_se 
                       2.87                   40.34                    0.01 
             compactness_se            concavity_se       concave.points_se 
                       0.03                    0.03                    0.01 
                symmetry_se    fractal_dimension_se            radius_worst 
                       0.02                    0.00                   16.27 
              texture_worst         perimeter_worst              area_worst 
                      25.68                  107.26                  880.58 
           smoothness_worst       compactness_worst         concavity_worst 
                       0.13                    0.25                    0.27 
       concave.points_worst          symmetry_worst fractal_dimension_worst 
                       0.11                    0.29                    0.08 

``` r
round(apply(wisc.data, 2, sd),2)
```

                radius_mean            texture_mean          perimeter_mean 
                       3.52                    4.30                   24.30 
                  area_mean         smoothness_mean        compactness_mean 
                     351.91                    0.01                    0.05 
             concavity_mean     concave.points_mean           symmetry_mean 
                       0.08                    0.04                    0.03 
     fractal_dimension_mean               radius_se              texture_se 
                       0.01                    0.28                    0.55 
               perimeter_se                 area_se           smoothness_se 
                       2.02                   45.49                    0.00 
             compactness_se            concavity_se       concave.points_se 
                       0.02                    0.03                    0.01 
                symmetry_se    fractal_dimension_se            radius_worst 
                       0.01                    0.00                    4.83 
              texture_worst         perimeter_worst              area_worst 
                       6.15                   33.60                  569.36 
           smoothness_worst       compactness_worst         concavity_worst 
                       0.02                    0.16                    0.21 
       concave.points_worst          symmetry_worst fractal_dimension_worst 
                       0.07                    0.06                    0.02 

The main function for PCA in base R is called `prcomp()`. We need to
scale our data before PCA and we can do this by setting the `scale=True`
input arguments:

``` r
wisc.pr <- prcomp(wisc.data, scale=T)
# Summary of results of the variance capture by the PC, returning a list
summary(wisc.pr)
```

    Importance of components:
                              PC1    PC2     PC3     PC4     PC5     PC6     PC7
    Standard deviation     3.6444 2.3857 1.67867 1.40735 1.28403 1.09880 0.82172
    Proportion of Variance 0.4427 0.1897 0.09393 0.06602 0.05496 0.04025 0.02251
    Cumulative Proportion  0.4427 0.6324 0.72636 0.79239 0.84734 0.88759 0.91010
                               PC8    PC9    PC10   PC11    PC12    PC13    PC14
    Standard deviation     0.69037 0.6457 0.59219 0.5421 0.51104 0.49128 0.39624
    Proportion of Variance 0.01589 0.0139 0.01169 0.0098 0.00871 0.00805 0.00523
    Cumulative Proportion  0.92598 0.9399 0.95157 0.9614 0.97007 0.97812 0.98335
                              PC15    PC16    PC17    PC18    PC19    PC20   PC21
    Standard deviation     0.30681 0.28260 0.24372 0.22939 0.22244 0.17652 0.1731
    Proportion of Variance 0.00314 0.00266 0.00198 0.00175 0.00165 0.00104 0.0010
    Cumulative Proportion  0.98649 0.98915 0.99113 0.99288 0.99453 0.99557 0.9966
                              PC22    PC23   PC24    PC25    PC26    PC27    PC28
    Standard deviation     0.16565 0.15602 0.1344 0.12442 0.09043 0.08307 0.03987
    Proportion of Variance 0.00091 0.00081 0.0006 0.00052 0.00027 0.00023 0.00005
    Cumulative Proportion  0.99749 0.99830 0.9989 0.99942 0.99969 0.99992 0.99997
                              PC29    PC30
    Standard deviation     0.02736 0.01153
    Proportion of Variance 0.00002 0.00000
    Cumulative Proportion  1.00000 1.00000

> Q4. From your results, what proportion of the original vatiance is
> captured by the first principal components (PC1)?

> Answer: 44.272%

``` r
names(summary(wisc.pr))
```

    [1] "sdev"       "rotation"   "center"     "scale"      "x"         
    [6] "importance"

``` r
summary(wisc.pr)$importance["Proportion of Variance", "PC1"]
```

    [1] 0.44272

> Q5. How manny principal components (PCs) are requried to describe at
> least 70% of the original variance in the data?

> Answer: 3 PCs

``` r
which(summary(wisc.pr)$importance["Cumulative Proportion", ] >= 0.7)[1]
```

    PC3 
      3 

> Q6. How many principal components (PCs) are required to describe at
> least 90% of the original variance in the data?

> Answer: 7 PCs

``` r
which(summary(wisc.pr)$importance["Cumulative Proportion", ] >= 0.9)[1]
```

    PC7 
      7 

## Interpreting PCA results

First try creating a biplot.

``` r
biplot(wisc.pr)
```

![](class08_files/figure-commonmark/unnamed-chunk-11-1.png)

> Q7. What stands out to you about this plot? Is it easy or difficult to
> understand? Why?

> Answer: The plot is very difficult to interpret because the labels and
> arrows overlap with each other. It’s very hard to identify patterns or
> relationships between variables.

**Using just plot** Let’s generate a more standard scatter plot of each
observation along PC1 and PC2 (e.t. a plot of PC1 vs PC2 as the first
two columns of `wisc.pr$x`) and color the points by the `diagnosis`.

``` r
# Scatter plot observations by components 1 and 2
# Note that here i did factor(diagnosis) because plot doesn't recognize them as categorical values
plot(wisc.pr$x[,1:2], col=factor(diagnosis),
     xlab="PC1",ylab="PC2")
```

![](class08_files/figure-commonmark/unnamed-chunk-12-1.png)

**Using ggplot**

``` r
library(ggplot2)
```

PC1 and PC2

``` r
ggplot(wisc.pr$x) + aes(PC1, PC2, col=diagnosis) + geom_point()
```

![](class08_files/figure-commonmark/unnamed-chunk-14-1.png)

> Q8. Generate a similar plot for principal components 1 and 3. What do
> you notice about these plots?

> Answer: We can see that the clusters are clearer in the first plot
> (PC1 vs PC2) comparing to the second plot (PC1 vs PC3). This is
> because PC2 explains more variance in the original data than PC3.

PC1 and PC3

``` r
ggplot(wisc.pr$x) + aes(PC1, PC3, col=diagnosis) + geom_point()
```

![](class08_files/figure-commonmark/unnamed-chunk-15-1.png)

> Q9. For the first principal component, what is the component of the
> loading vector (i.e. wisc.pr\$rotation\[,1\]) for the feature
> concave.points_mean? This tells us how much this original feature
> contributes to the first PC.

> Answer: The loading of concave.points_mean on PC1 is -0.2608538.

``` r
wisc.pr$rotation["concave.points_mean",1]
```

    [1] -0.2608538

``` r
sort(wisc.pr$rotation[,1])
```

        concave.points_mean          concavity_mean    concave.points_worst 
                -0.26085376             -0.25840048             -0.25088597 
           compactness_mean         perimeter_worst         concavity_worst 
                -0.23928535             -0.23663968             -0.22876753 
               radius_worst          perimeter_mean              area_worst 
                -0.22799663             -0.22753729             -0.22487053 
                  area_mean             radius_mean            perimeter_se 
                -0.22099499             -0.21890244             -0.21132592 
          compactness_worst               radius_se                 area_se 
                -0.21009588             -0.20597878             -0.20286964 
          concave.points_se          compactness_se            concavity_se 
                -0.18341740             -0.17039345             -0.15358979 
            smoothness_mean           symmetry_mean fractal_dimension_worst 
                -0.14258969             -0.13816696             -0.13178394 
           smoothness_worst          symmetry_worst           texture_worst 
                -0.12795256             -0.12290456             -0.10446933 
               texture_mean    fractal_dimension_se  fractal_dimension_mean 
                -0.10372458             -0.10256832             -0.06436335 
                symmetry_se              texture_se           smoothness_se 
                -0.04249842             -0.01742803             -0.01453145 

## Clustering

Regular clustering.

``` r
# scale the data and calculate the Euclidean distances
d <- dist(scale(wisc.data))
wisc.hc <- hclust(d)
```

> Q10. Using the `plot()` and `abline()` functions, what is the height
> at which the clustering model has 4 clusters?

> Answer: At height about 19, we have 4 clusters.

``` r
plot(wisc.hc)
abline(h=19, col="red", lty=2)
```

![](class08_files/figure-commonmark/unnamed-chunk-18-1.png)

> Q11 Optional. Q12 skipped based on prof.

## Combining methods

So far we have tried PCA and hierarchical clustering separately. Now
let’s combine them: cluster on the PC scores instead of the original 30
features.

Why might this help? PCA focuses on the directions of greatest
variance-potentially giving the clustering algorithm a cleaner signal to
work with.

``` r
d <- dist(wisc.pr$x[,1:2]) # just include the first 2 PCS, use this as input to clusters
wisc.pr.hclust <- hclust(d,method="ward.D2")
plot(wisc.pr.hclust, labels=F)
```

![](class08_files/figure-commonmark/unnamed-chunk-19-1.png)

``` r
grps <- cutree(wisc.pr.hclust, k=2)
```

How many do I have in each cluster?

``` r
table(grps)
```

    grps
      1   2 
    195 374 

``` r
table(diagnosis)
```

    diagnosis
      B   M 
    357 212 

We can get a “cross-table” by asking table to look at both vectors:

``` r
table(grps, diagnosis)
```

        diagnosis
    grps   B   M
       1  18 177
       2 339  35

> Q13. How well does the newly created model with four clusters separate
> out the two diagnoses?

> Answer: Clustering with PCA performs much better, separating benign
> and malignant samples into two relatively distinct clusters. Without
> PCA, almost all samples are assigned to one cluster, indicating poor
> separation.

``` r
grps2 <- cutree(wisc.hc,k=2)
table(diagnosis,grps2)
```

             grps2
    diagnosis   1   2
            B 357   0
            M 210   2

> Q14. How well do the hierarchical clustering models you created in
> previous sections (i.e. before PCA) do in terms of separating the
> diagnoses? Again, use the table() function to compare the output of
> each model (wisc.km\$cluster and wisc.hclust.clusters) with the vector
> containing the actual diagnoses.

> Answer: Hierarchical clustering before PCA separates the diagnoses
> reasonably well, with some clusters containing mostly benign or
> malignant samples. But here is still overlap between the diagnoses,
> and the PCA-based clustering produces two clearer groups.

``` r
wisc.hclust.clusters <- cutree(wisc.hc, k=4)
table(wisc.hclust.clusters, diagnosis)
```

                        diagnosis
    wisc.hclust.clusters   B   M
                       1  12 165
                       2   2   5
                       3 343  40
                       4   0   2

## Sensitivity/Specificity

True positive (TP): 177 False positive (FP) (the ones i missclassified):
18 True negative (TN): 339 False negative (FN) (should group with all
other but three pathologist say no they are Malignant): 35

Sensitivity: TP/(TP+FN) Specificity: TN/(TN+FP)

> Q15 Optional.

## Prediction

``` r
#url <- "new_samples.csv"
url <- "https://tinyurl.com/new-samples-CSV"
new <- read.csv(url)
npc <- predict(wisc.pr, newdata=new)
npc
```

               PC1       PC2        PC3        PC4       PC5        PC6        PC7
    [1,]  2.576616 -3.135913  1.3990492 -0.7631950  2.781648 -0.8150185 -0.3959098
    [2,] -4.754928 -3.009033 -0.1660946 -0.6052952 -1.140698 -1.2189945  0.8193031
                PC8       PC9       PC10      PC11      PC12      PC13     PC14
    [1,] -0.2307350 0.1029569 -0.9272861 0.3411457  0.375921 0.1610764 1.187882
    [2,] -0.3307423 0.5281896 -0.4855301 0.7173233 -1.185917 0.5893856 0.303029
              PC15       PC16        PC17        PC18        PC19       PC20
    [1,] 0.3216974 -0.1743616 -0.07875393 -0.11207028 -0.08802955 -0.2495216
    [2,] 0.1299153  0.1448061 -0.40509706  0.06565549  0.25591230 -0.4289500
               PC21       PC22       PC23       PC24        PC25         PC26
    [1,]  0.1228233 0.09358453 0.08347651  0.1223396  0.02124121  0.078884581
    [2,] -0.1224776 0.01732146 0.06316631 -0.2338618 -0.20755948 -0.009833238
                 PC27        PC28         PC29         PC30
    [1,]  0.220199544 -0.02946023 -0.015620933  0.005269029
    [2,] -0.001134152  0.09638361  0.002795349 -0.019015820

``` r
plot(wisc.pr$x[,1:2], col=grps)
points(npc[,1], npc[,2], col="blue", pch=16, cex=3)
text(npc[,1], npc[,2], c(1,2), col="white")
```

![](class08_files/figure-commonmark/unnamed-chunk-27-1.png)

> Q16. Which of these new patients should we prioritize for follow up
> based on your results?

> Answer: Patient 2 should be prioritized for follow-up because his/her
> PCA coordinates fall within the cluster associated with malignant
> tumors, while Patient 1 is closer to the benign cluster.
