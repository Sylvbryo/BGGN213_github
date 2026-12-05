
# Example 1 - add()
add <- function(x,y=1){
  x+y
}

# If doesn't specify y, default y=1
add(x=4)
add(x=4,y=10)
# No need to write x= or y=
add(4,20)
add(4)
# If given a vector as input, x+y returns a vector
add(c(1,2,5,10), 10)


# Example 2 - rescale()
rescale <- function(x){
  rng <- range(x)
  (x - rng[1]) / (rng[2] - rng[1])
}
# Test on a simple example
rescale(1:10)
# rescale(c(1,NA,4,10,20))
#This won't work because when you have NA in range just like this it returns NA NA
# We need to use the na.rm=TRUE argument!
rescale01 <- function(x){
  rng <- range(x,  na.rm=TRUE)
  (x - rng[1]) / (rng[2] - rng[1])
}
rescale01(c(1,NA,4,10,20))





