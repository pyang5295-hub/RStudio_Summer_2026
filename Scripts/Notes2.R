# Lecture Notes 2
# Ping Yang
# Date: 7/1/2026
# R Coding Summer 2026, GA Tech


# RScript -----------------------------------------------------------------


#	RScript and Objects
# A. RScript
#   1. Work in the R console cannot be saved or shared. Open a new text file or script to achieve these actions: 
#      File → New File → R Script. 
#      a)	Save your new file to the scripts subdirectory of your project working directory.

#   2. In the built-in text editor you can execute script line by line,  
#      or in its entirety by selecting all of the code. (Command + Enter for Mac, Ctrl + Enter for Windows)
       # 2 + 2
        1 + 2
        3 * 2

  # 3. Organize your syntax in the text editor with comments! Beginning any line with a hash (#) will create a comment
  #    that is not code. Comments are useful notes or instructions for your own personal use or for that of your collaborators.
  #    (Command + Shift + C for Mac, Ctrl + Shift + C for Windows)
        # Use # to write comments, R ignores everything after #
        
        # Metadata header
        
        # --- Metadata example (good habit for every script!) ---
        # Script: Lecture 2 demo
        # Author: Ping Yang
        # Date: 7/1/2026
        # Purpose: Practice RScript basics
        
        
#   4. Type a comment and then try the examples from Part A. 
#      a)	Place your cursor on the line below and click 'Run' (or Ctrl+Enter / Cmd+Enter)
          5 + 3
#      b) Run many lines of code by highlighting the lines you wish to run and then executing the code.
          x <- 4
          y <- 6
          x + y
          
# B.	Saving and Exporting in R
#   1.	An .R file saves your script or code syntax and should be saved to the scripts directory folder. 
#       the .RData file saves objects (such as variables, vectors, matrices, data frames, etc.) and should be saved to the data directory folder. 
          save(x,y,file="Data/Lecture2_objects.RData")
#   2.	Rather than relying on a USB or an external hard disk, consider network backups using cloud-based services like Dropbox or Google Drive. 
#       These are good options if you are not storing sensitive data and are comfortable with the lengthy privacy policies.


# Variables ---------------------------------------------------------------

          
# C.  Variables
#   1.	Assign a new variable by typing the new variable name followed by an assignment operator( <- ), 
#       then the assigned value of the new variable. 
          R_variable <- "The prefered operator is <-."
          R_variable
          class(R_variable)

         
#   2.	Variable names cannot contain spaces or symbols. Underscores are acceptable. 
          new_number <- 1
          new_number
#       Variable names cannot begin with a number, but numbers are acceptable after the first letter.
          n1ew_var <- 3
          n1ew_var
#   3.	To create a string variable, enclose the assigned value between a pair of quotation marks. 
          # create a string variable
          new_string_var <- "hello world"
          new_string_var
#       To create a numeric variable, the assigned value does not use quotation marks.
          # creating numeric variables
          birthday_1 = 0429
          birthday_1
          one_hundred <- 100
          one_hundred_1 <- 101
         
#   4.	You can also use the equal sign as an assignment operator to create a new variable ( = ). 
#       This is not the preferred assignment operator among R users. Stick to <- in this course.
          nine = 9
          nine
          
          #   ─────────────────────────────────────────────────────────────────────────
          #   PREDICT which of these will work before running:
                 my_var   <- 10     # valid or not?
                 myvar2   <- 10     # valid or not?
                 my_var   <- 10     # valid or not?
                 MY_VAR   <- 10     # valid or not? 
          
                 my_var == MY_VAR   # TRUE because 10 == 10, not because they are the same variable.
                 
                 # R is case-sensitive 
                 
          #   ─────────────────────────────────────────────────────────────────────────
          
#   5.	Once created, objects are viewable in the top right pane under the ‘Environment’ tab. Details (type, length, size and value) of objects are found 
#       after clicking the down arrow on the ‘List’ icon in the same pane and changing to ‘Grid.’ 
#       a)	Objects created in R are saved in an .RData file in the project folder that can be loaded into a future session.
          # Switch from 'List' to 'Grid' view to see type, size, and value details.
         
#   6.	To change the value of an existing object, simply assign a new value to it.
          # reassign the value of an existing variable
          birthday_1 <- "Thursday429"
          birthday_1
          
          #   ─────────────────────────────────────────────────────────────────────────
          #   "What data type is birthday_1? What about new_string_var?"
          #   Have them use class() to find out:
          class(birthday_1)     
          class(new_string_var)
          #   "What happens if I put quotes around a number?"
          quoted_number <- "100"
          class(quoted_number)  
          quoted_number + 1 
          one_hundred + 1
          #   ─────────────────────────────────────────────────────────────────────────
          
#   7.	To remove a variable from the Environment tab, enclose the variable name with the rm( ) syntax.
          # Remove a variable from the Environment
          rm(birthday_1)
          birthday_1
         
#   8.	New variables can be created from existing objects if the existing objects are numeric.
          # create a new variable 'sum' from two existing objects
          sum_result <- one_hundred + one_hundred_1
          sum_result
          #      Note: avoid naming your variable 'sum' — it overwrites R's built-in sum() function!

# Functions ---------------------------------------------------------------

# D.	Functions I: Vectors
#   1.	A function is an object on a mission! Functions contain a set of instructions to perform a specific task. 
#       Many functions are included in R, but you can also download libraries that add functionality to R by function, 
#       or eventually, write your own functions. 
#       Syntax: functionName(argument1, argument2, ...)
          
#       a)	The c( ) function is short for concatenate and joins a series of values together in a vector.
          # Use the concatenate function to create a variable
          vector1 <- c(2, 4, 6, 8)
          vector1
          class(vector1)
          # mixing a sequence and a single value
          x <- c(0:10, 50)
          x
          
          
#   2.	Vectors are cells, rows or columns of data. A vector of length 1 is akin to a single cell in Excel and is called a scalar. 
#       The objects in a vector must be the same data type (numeric, string, etc). 
          
          #   ─────────────────────────────────────────────────────────────────────────
          #   "What do you think happens if I mix data types in c()?"
          mixed <- c(1, 2, "three")
          mixed          # R coerces everything to character!
          class(mixed)   # "character"
          #   Key point: vectors must all be the same type. R will silently convert
          #   to the most flexible type — this is called "type coercion."
          #   ─────────────────────────────────────────────────────────────────────────
          
#       a)	We can easily calculate the mean, variance, standard deviation, and length of our matrix using the mean ( ), 
#           var( ), sd( ), and length( ) functions, respectively. 
          # calculate the mean of vector1
          mean(vector1)
          # calculate the variance of vector1
          var(vector1)
          # calculate the standard deviation of vector1
          sd(vector1)
          # calculate the length of vector1
          length(vector1)
          # use the mean of vector1 to define a new variable, vector1_mean
          vector1_mean <- mean(vector1)
          vector1_mean
          
#       b)	Creating a sequence of arguments with an increment of 1 between each value using the colon when assigning a variable. 
#           This indicates a range of values, for example, 1:10 is the syntax for a new vector that has arguments 1 through 10. 
#           This works in ascending or descending order. 
          # Sequence with :
          # create a regular sequence from 1 to 10, ascending
          sequence1 <- 1:10
          sequence3 <- seq(from = 1, to = 10)
          sequence3
          sequence1
          # create a descending sequence from 10 to 1
          sequence2 <- 10:1
          sequence2
          # sequence for custom elements
#         ➢	The arguments from=, to= and by= are used to define the limits of a sequence and to specify if the increment is
#           something other than 1. 
          
          # Create a vector called even_numbers containing every even number from 2 to 20
          even_numbers <- seq(from = 2, to = 20, by = 2)

          even_numbers
          # create odd numbers from 1 to 19
          odd_numbers <- seq(from = 1, to = 19, by = 2)
          odd_numbers
          
#       c)	The rep( ) function allows you to repeat values a specified number of times using the times= argument. 
#           The arguments in this function can be either strings or numbers. 
          # example of the replicate function to create of vector of five values of 2
          replicate1 <- rep(2, times=10)
          replicate1
          # example of the replicate function with a string argument
          replicate2 <- rep("xyz", times=3)
          replicate2
#         ➢	You can also repeat series of numbers or each element of a series of numbers, using the each= argument for the latter command.
          # example of replicating a series three times
          replicate3 <- rep(1:5, times=3)
          replicate3
          # example of replicating each element in a series three times
          replicate4 <- rep(1:5, each=3)
          replicate4
#         ➢	You can nest functions within functions to build sophisticated commands with a single line of syntax.
          # example of nested functions to replicate each element in a non-sequential series
          replicate5 <-rep(c(4, 3, 2, 9), each=3)
          replicate5
          
          
          # CLASS EXERCISES ---------------------------------------------------------
          
          #   Exercise 1: Vectors and summary stats
          #   Create a vector called test_scores with: 88, 92, 79, 95, 84
          # your code here:
          test_scores <- c(88, 92, 79, 95, 84)
          test_scores
          #   Add one more score (90) to the end using c()
          # your code here:
          test_scores <- c(test_scores, 90)
          test_scores
          #   Calculate: mean, variance, standard deviation, and length
          # your code here:
          mean(test_scores)
          var(test_scores)
          sd(test_scores)
          length(test_scores)
          #   Exercise 2: Sequences
          #   In one line, create a vector repeating 1:5 two times, then find its mean
          # your code here:
          mean(rep(1:5, times = 2))
          #   Exercise 3 (challenge): rep() + c()
          #   Create a vector that looks like this: 1 1 2 2 3 3 1 1 2 2 3 3
          #   Hint: think about which rep() argument gives you "1 1 2 2 3 3" first
          # your code here:
          rep(rep(1:3, each = 2), times = 2)


          
# Getting Help in R -------------------------------------------------------

# E.	Getting help in R
#   1.	To get information on any function use the help( ) syntax or alternatively, ? typed directly before the name of the function, 
#       e.g. ?mean will open the help file for the mean function in the bottom right pane, under the ‘Help’ tab.
          # When you know the function name
          help(mean)
          ?mean
#       a)	The first line of the help document contains information about the name of the function and the package where it can be found. 
#           In our example, the mean function is a part of the base package in R.
#       b)	Description gives a brief summary of what the function does.
#       c)	Usage gives the name of arguments associated with the function any default values.
#       d)	Arguments provide definitions of argument listed under ‘Usage.’
          
#       e)	Details is an optional section that gives more information on the function not already covered above.
#       f)	Value is an optional section that explains the data type and structure of the object returned by the function.
#       g)	References gives a citation of the help file information.
#       h)	See Also leads the user to related functions or content.
#       i)	Examples gives the user simulations of the function. 
          example("mean")   # runs the examples automatically
          
#   2.	If you cannot remember the name of the function you can search R’s system using the help.search(“function”)  syntax 
#          or alternatively, ?? typed directly before the name of the function, e.g., ??mean will display a list of probably help pages 
#          by the library then the function name, separated by two colons.
          # When you don't know the function name:
          ??mean               # searches all help pages
          help.search("mean") 
#   3.	The apropos( ) function can be used to list all functions containing a specific character string. 
#          E.g., to find all the functions with mean in their name.
          # Find functions by keyword
          apropos("mean")    # all functions with "mean" in the name
          apropos("sort")

#   4.	str( ) will show you the structure of a function’s syntax.
          # look at the structure of the mean() function
          str(mean)
          str(vector1)

#   5.	There are a few other sources of help that may prove useful:
#       a)	R-project is a site of user-contributed documentation
#       b)	The R Journal is a peer-reviewed, open-access scientific journal published by the R Foundation. 
#           It features articles (up to 20 pages) covering topics of interest to R users and developers.
#       c)	The Swirl R package for students is a package that teaches you R from within R.
#       d)	RStudio’s Printable Cheatsheets
#       e)	Rseek is a “Google-esque” search engine across R-related sites.

         

# Applied Example: Manual OLS Regression ----------------------------------

# Research question: Does studying more hours improve exam scores?
# Simple model: score = β0 + β1 * hours + ε
          
# Step 1: Create data using c() ───────────────────────────────────────────────
          
          hours <- c(1, 2, 3, 4, 5, 6, 7, 8)
          score <- c(50, 55, 57, 64, 68, 72, 78, 85)
          # "Before we run anything — just looking at the numbers, do you think more hours leads to higher scores? By how much roughly?"
# Step 2: Calculate means using mean() ───────────────────────────────────────
          
          mean_hours <- mean(hours)
          mean_score <- mean(score)
          
          mean_hours   
          mean_score
          
# Step 3: Calculate β1 (slope) manually ──────────────────────────────────────
          # Formula: β1 = Σ(xi - x̄)(yi - ȳ) / Σ(xi - x̄)²
          # Note: R is vectorized! subtracting a scalar from a vector
          # applies the operation to every element automatically
          
          numerator   <- sum((hours - mean_hours) * (score - mean_score)) 
          # R automatically subtracts the mean from every single element of the vector, you don't need a loop.
          # This is one of R's most powerful features and completely different from Excel where you'd drag a formula down.
          denominator <- sum((hours - mean_hours)^2)
          
          beta1 <- numerator / denominator
          beta1   # slope: how much score increases per extra hour of study
          
          
# Step 4: Calculate β0 (intercept) manually ──────────────────────────────────
          # Formula: β0 = ȳ - β1 * x̄
          
          beta0 <- mean_score - beta1 * mean_hours
          beta0   # intercept: predicted score when hours = 0
          
          
# Step 5: Use rep() to build the constant vector
          # In matrix OLS notation, the constant term is literally a column of 1s
          # This is exactly what rep() is for!
          constant <- rep(1, times = length(hours))
          constant
       
          #   "Why do we need a vector of 1s?"
          #    Matrix form X = [1 | hours]

# Step 6: Compare with R's built-in lm() function
          # lm() = "linear model" — from the stats package (base R, always loaded)
          # We'll cover this properly in Lecture 8. For now, just check our math!
          
          model <- lm(score ~ hours)
          summary(model)
          
          # β0 → look for "(Intercept)" in the output
          # β1 → look for "hours" in the output
          # Do they match what we calculated by hand?
          
# Step 7: Confirm they are identical
          round(beta0, 6) == round(model$coefficients[1], 6)   # TRUE
          round(beta1, 6) == round(model$coefficients[2], 6)   # TRUE
          
          #   ── WRAP UP MESSAGE ──────────────────────────────────────────────────────
          #   "Everything we used today — c(), mean(), rep(), sum() —
          #    just ran a real OLS regression from scratch. By Lecture 8,
          #    you'll do this in one line with lm(). But now you know what's
          #    happening inside that one line."
          #   ─────────────────────────────────────────────────────────────────────────
          