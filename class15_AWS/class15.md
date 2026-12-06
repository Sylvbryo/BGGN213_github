# class15
Sylvia Chen

    KEY=bggn213_sylvia.pem
    SERVER=ubuntu@ec2-35-95-87-64.us-west-2.compute.amazonaws.com

    ssh -i $KEY $SERVER
    scp -i $KEY $SERVER:/home/ubuntu/work/results.txt .

nano: a very basic text editor pwd: print working dir ls: list files and
dirs cd: change dir rm: remove files (i.e. delete) copy: copy files or
directories ‘cp SOURCE \> DESTINATION’ mv: move files or directories ‘mv
SOURCE \> DESTINATION’ (rename) less: view files (scrollable), q
(quit/exist)

> Q1. What does the star character accomplish in gunzip \*.faa.gz
> command here?

The star command means “everything”, so gunzip \*.faa.gz will unzip all
files in the current directory that have the .faa.gz extension. It acts
as a wildcard to match any file name that ends with .faa.gz

> Q2. How many sequences are in this mouse.1.protein.faa file?

`grep -c ">" mouse.1.protein.faa`: 57055

> Q3. What happens if you run the above head command without the \>
> mm-first.fa part?

You will see the first 2 sequences printed to the terminal, but they
will not be saved to a new file. The `>` symbol is used to redirect the
output of the command to a file, so without it, the output will just be
displayed on the screen instead of being saved to mm-first.fa.

> Q4. What happens if you were to use two ‘\>’ symbols (i.e. \>\>
> mm-first.fa)?

What happens is that the output of the command will be appended to the
existing mm-first.fa file instead of overwriting it. This means that if
mm-first.fa already contains data, the new sequences will be added to
the end of the file rather than replacing its contents.

> Q5. How would you determine how many sequences are in the mm-second.fa
> file?

`grep -c ">" mm-second.fa`: 95

Now we have transferred the results back to our local computer. We will
now analyze the result in R.

``` r
res <- read.delim("results.txt", header=FALSE)

# Set the colnames
colnames(res) <- c("qseqid", "sseqid", "pident",
                   "length", "mismatch", "gapopen",
                   "qstart", "qend", "sstart",
                   "send", "evalue", "bitscore")
```

> Q6. From reading your results into R how many alignments did we
> generate statistics for in total?

From reading the results into R, we can determine the total number of
alignments by checking the number of rows in the `res` data frame. Each
row represents an alignment, so the total number of alignments is equal
to the number of rows, which is 52447.

``` r
nrow(res)
```

    [1] 52447

> Q7. Using the ggplot2 package make a histogram of the bitscore values.
> What do you notice here? Recall that larger bitscores are better. What
> are the 6 number summary statistics of these bitscore values?

``` r
library(ggplot2)
ggplot(res, aes(x=bitscore)) +
  geom_histogram(binwidth=10, fill="grey", color="black") +
  labs(title="Histogram of Bitscore Values", x="Bitscore", y="Frequency") +
  theme_minimal()
```

![](class15_files/figure-commonmark/unnamed-chunk-3-1.png)

The histogram shows that most bitscores are concentrated between 150 and
300, with a peak around 220–240. The distribution has a long right tail,
indicating that a small number of alignments have much higher bitscores.
The six summary statistics are:

``` r
summary(res$bitscore)
```

       Min. 1st Qu.  Median    Mean 3rd Qu.    Max. 
       26.2   184.0   225.0   223.3   266.0   897.0 

> Q8. From a new plot determine if there is a straightforward
> relationship between percent identity (pident) and bitscore (bitscore)
> for the alignments we generated (i.e. a plot of pident vs bitscore)?

``` r
ggplot(res, aes(x=pident, y=bitscore)) +
  geom_point(alpha=0.2, color="black") +
  labs(title="Percent Identity vs Bitscore", x="Percent Identity", y="Bitscore") +
  theme_minimal()
```

![](class15_files/figure-commonmark/unnamed-chunk-5-1.png)

There is no straightforward relationship between percent identity and
bitscore. Bitscore is only somewhat related to percent identity because
it also depends on the length of the alignment. Therefore, higher
percent identity does not necessarily result in a higher bitscore.

> Q9. Finally, generate the following plot with associated trend line?

``` r
ggplot(res, aes(x=pident * length, y=bitscore)) +
  geom_point(alpha=0.1, color="black") +
  geom_smooth(method="lm", se=FALSE, color="red") +
  labs(title="Bitscore vs Percent Identity × Alignment Length",
       x="Percent Identity × Alignment Length",
       y="Bitscore") +
  theme_minimal()
```

    `geom_smooth()` using formula = 'y ~ x'

![](class15_files/figure-commonmark/unnamed-chunk-6-1.png)

The plot shows a strong positive relationship between percent identity
multiplied by alignment length and bitscore. As percent identity ×
alignment length increases, bitscore also increases. This relationship
is much clearer than the relationship between percent identity alone and
bitscore in Q8.

> Q10. Can you generate a similar plot with -log(evalue) on the y-axis?
> Why do we typically work with -log values in this case? Note that an
> E-value of exactly 0 gives Inf here, so those points will be dropped
> from your plot.

``` r
ggplot(res, aes(x=pident * length, y=-log(evalue))) +
  geom_point(alpha=0.1, color="black") +
  geom_smooth(method="lm", se=FALSE, color="red") +
  labs(title="-log(E-value) vs Percent Identity × Alignment Length",
       x="Percent Identity × Alignment Length",
       y="-log(E-value)") +
  theme_minimal()
```

    `geom_smooth()` using formula = 'y ~ x'

    Warning: Removed 284 rows containing non-finite outside the scale range
    (`stat_smooth()`).

![](class15_files/figure-commonmark/unnamed-chunk-7-1.png)

The plot shows a strong positive relationship between percent identity
multiplied by alignment length and -log(E-value). We typically use
-log(E-value) because E-values can be extremely small and span many
orders of magnitude, making them difficult to visualize directly. Taking
the negative logarithm converts smaller E-values into larger positive
values, allowing us to better visualize and compare the statistical
significance of alignments. The 284 rows with non-finite values were
excluded from the plot.
