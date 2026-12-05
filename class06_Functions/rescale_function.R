# The file name doesn't need to match the fucntion mame
# We can have multiple functions in this file
# But if you define two functions with the same name in the same R file, the second function will overwrite the first one.

# ***Use source("file_name.R") to call this file!***
# Make sure we are calling in or from the correct direction
# Couple ways to do this if not in the same directory
  # ***Change the current directory to the ones containing the function:
      # setwd("~/Desktop/BGGN213/class06")
  # ***Call the function from that specific directory
      # source("../class06/rescale_function.R")

rescale02 <- function(x, dealwith_NA=TRUE){
  rng <- range(x,  na.rm = dealwith_NA)
  (x - rng[1]) / (rng[2] - rng[1])
}

rescale02 <- function(x, dealwith_NA=TRUE, plot=FALSE){
  rng <- range(x,  na.rm = dealwith_NA)
  ans <- (x - rng[1]) / (rng[2] - rng[1])
  
  # Add plot  
  if(plot){
    plot(ans,typ="b",lwd=4)
  }
  
  # Print out some notes
  print("With the same function name, this new one overwrites the old one when you call this function name")
  
  # Returning the answer
  # return() immediately exits the function, so anything after it will never execute
  return(ans)
}