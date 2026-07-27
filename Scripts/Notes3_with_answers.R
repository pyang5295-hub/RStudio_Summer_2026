# Lecture Notes 3
# Ping Yang
# Date: 7/6/2026
# R Coding Summer 2026, GA Tech
#
# Topics: Matrices · Logical Tests & Coercion · Comparison & Logical Operators
#         Data Frames · Manipulating Data I · Merging
#
# NOTE: Histograms and scatterplots are the opening of Lecture 4.
#       They are included at the bottom as a time-permitting preview.
# ─────────────────────────────────────────────────────────────────────────────


# QUICK RECAP FROM LECTURE 2 ──────────────────────────────────────────────────
# R is case-sensitive?
  my_var   <- 10
  MY_VAR   <- 10
  my_var == MY_VAR
  TRUE
  FALSE
  True
# ─────────────────────────────────────────────────────────────────────────────


# A. Matrices ─────────────────────────────────────────────────────────────────

# A Matrix is a multidimensional collection of vectors.
# Key rule: ALL elements must be the same data type (like vectors).
# Think of it as a spreadsheet table — but only one data type allowed.

?matrix
  
# Create a 4x4 matrix from 1:16, filled by COLUMN (default)
matrix1 <- matrix(1:16, nrow = 4)
matrix1

# Create the same matrix filled by ROW instead
matrix2 <- matrix(1:16, nrow = 4, byrow = TRUE)
matrix2

matrix(1:9, nrow = 3)

# Arrays: multidimensional matrices (like a stack of matrices)
?array
# dim = c(rows, columns, number of matrices)
array1 <- array(1:16, dim = c(2, 4, 2))
array1
# Think of this as two 2x4 matrices stacked together.
# Arrays are less common in economics research; matrices are more typical.


# Frequently used matrix functions ────────────────────────────────────────────

# Define row and column names
rownames(matrix1) <- c("A", "B", "C", "D")
colnames(matrix1) <- c("w", "x", "y", "z")
matrix1
# Access the value in row B, column x
matrix1["B", "x"]

# Transpose: flip rows and columns
matrix2_transpose <- t(matrix2)
matrix2_transpose

# The dimensions of matrix
dim(matrix2)           
dim(matrix2_transpose)

# Extract diagonal elements into a new variable
matrix2_diag <- diag(matrix2)
matrix2_diag

# In econometrics: the diagonal of a variance-covariance matrix gives you variances!

# Matrix addition
matrix3 <- matrix(c(2, 0, 1, 1), nrow = 2)
matrix4 <- matrix(c(1, 1, 0, 2), nrow = 2)
matrix3
matrix4
matrix3 + matrix4     # element-by-element addition

matrix3 - matrix4

# Element-by-element multiplication (NOT the same as matrix multiplication!)
matrix3 * matrix4

# Dot product (true matrix multiplication — the kind from linear algebra)
matrix3 %*% matrix4


# B. Functions II: Logical Tests & Coercion ───────────────────────────────────

# is.[datatype]() — ask R what type something is
is.numeric(matrix1) 
is.character(matrix1)

# We saw class() before — is.numeric() returns TRUE/FALSE instead of the name
x <- 42
class(x)
is.numeric(x)
is.character(x)

# Predict each output before running  ──────────────────────────────────────────────────────
is.numeric("hello")    
is.character("hello")
is.logical(TRUE)        
is.numeric(TRUE)
class(TRUE)
is.logical(FALSE)

TRUE + 1
FALSE + 1




# as.[datatype]() — coerce (convert) from one type to another
my_number <- 42
my_text   <- as.character(my_number)
my_text
class(my_text)

# converting back
as.numeric("3.14")
as.numeric("hello")


# What will as.numeric(TRUE) give us?
as.numeric(TRUE)
as.numeric(FALSE)

responses <- c(TRUE, FALSE, TRUE, FALSE)
sum(responses)
mean(responses)


# C. Comparison Operators ─────────────────────────────────────────────────────

# All comparison operators return TRUE or FALSE

10 > 12    
10 < 12    
10 >= 10  
10 <= 9
10 == 10
10 != 10

# See the difference
x <- 3
x = 5    
x == 5     
x == 3
# Note: use <- for assignment, == for comparison. Never mix them up.


# Comparing vectors (vectorized — applies to every element)
grades <- c(55, 72, 88, 91, 63)
grades >= 70
sum(grades >= 70)


# D. Logical Operators ────────────────────────────────────────────────────────

# & (AND): ALL conditions must be TRUE
# | (OR):  AT LEAST ONE condition must be TRUE
# ! (NOT): flips TRUE to FALSE and vice versa

# Simple if-else demo
message <- "Should I pack an umbrella?"
print(message)

weather           <- "cloudy"
high_chance_of_rain <- TRUE

if (weather == "cloudy" & high_chance_of_rain) {
  message <- "Pack umbrella!"
} else {
  message <- "No need for umbrella!"
}
print(message)

# What changes if I set high_chance_of_rain <- FALSE?
high_chance_of_rain <- FALSE
if (weather == "cloudy" & high_chance_of_rain) {
  message <- "Pack umbrella!"
} else {
  message <- "No need for umbrella!"
}
print(message)

# Now try OR instead of AND - only one needs to be TRUE
if (weather == "cloudy" | high_chance_of_rain) {
  message <- "Maybe bring one just in case."
} else {
  message <- "No need for umbrella!"
}
print(message)   

# The NOT operator (!)
is.numeric(42)
!is.numeric(42)

# Practical use: filter rows where something is NOT missing
data_vec <- c(1, NA, 3, NA, 5)
data_vec[!is.na(data_vec)]

# Economics application — A student passes if their grade >= 60 AND they attended >= 80% of classes.
#  Write the condition
grade      <- 75
attendance <- 0.85
if (grade >= 60 & attendance >= 0.8) {
  print("Pass")
} else {
  print("Fail")
}



# E. Data Frames ──────────────────────────────────────────────────────────────

# A data frame is like an Excel table: rectangular, each column can be a
# different data type (unlike matrices which must all be the same type).

# Step 1: Define column vectors
first_name  <- c("Mario", "Janet", "Rakim", "Joshua", "Mariama")
last_name   <- c("Zapata", "Washington", "Leito", "Ginsberg", "Sonko")
points      <- c(92, 100, 100, 97, 81)
city        <- c("Miami", "Atlanta", "Chicago", "San Francisco", "London")
age         <- c(20, 19, 21, 21, 20)
birth_month <- c("June", "Jan", "May", "Oct", "Aug")
year        <- c("Junior", "Sophomore", "Senior", "Grad", "Junior")

# Step 2: Combine into a data frame

new_df <- data.frame(first_name, last_name, age, city,
                     grade = points, birth_month, year)
new_df

# Number of rows and columns → nrow(), ncol()
nrow(new_df)
ncol(new_df)
# Column names
names(new_df)
# Data type
class(new_df$grade)    
class(new_df$city)

# Rename columns ──────────────────────────────────────────────────────────────
# birth_month to month
# Method 1: by column position number
names(new_df)[6] <- "month"
names(new_df)

# Method 2: by name using which() — safer for large data frames
which(names(new_df) == "first_name")
names(new_df)[which(names(new_df) == "first_name")] <- "firstName"
names(new_df)
# Change "last_name" into "lastName"
names(new_df)[2] <- "lastName"
names(new_df)[which(names(new_df) == "last_name")] <- "lastName"
new_df

# Append a suffix to ALL column names (useful for versioning)
# Create a copy of new_df
new_df_copy <- new_df
names(new_df_copy) <- paste(names(new_df_copy), "_2026", sep = "")
# Compare the old and new variable names
data.frame(original = names(new_df), renamed = names(new_df_copy))

# Delete columns ──────────────────────────────────────────────────────────────

# Method 1: by name using which() + negative index
new_df_copy <- new_df_copy[ , -which(names(new_df_copy)
                                    %in% c("grade_2026", "year_2026"))]
names(new_df_copy)

# Method 2: set column to NULL
new_df_copy$age_2026 <- NULL
names(new_df_copy)

# Clean up, delete a data frame
rm(new_df_copy)


# Append data frames ──────────────────────────────────────────────────────────

# rbind() = add more ROWS (stack vertically)
new_student <- data.frame(firstName = "Amara",
                          lastName  = "Diallo",
                          age        = 22,
                          city       = "Dakar",
                          grade      = 95,
                          month      = "Mar",
                          year       = "Senior")
new_student
new_df_rows <- rbind(new_df, new_student)
new_df_rows
nrow(new_df_rows)

# cbind() = add more COLUMNS (stack horizontally)
gpa <- c(3.5, 4.0, 3.8, 3.9, 3.2)
new_df_cols <- cbind(new_df[1:5,], gpa)
names(new_df_cols)
new_df_cols


# ═══════════════════════════════════════════════════════════════════════════════
# RESEARCH APPLICATION & CLASS EXERCISE
# "Building an Economics Classroom Dataset"
#
# Scenario: You are a TA collecting data on students in an economics course.
# You have information on their study hours, exam scores, year, and major.
# Let's build, manipulate, and query this dataset using what we learned today.
#
# ═══════════════════════════════════════════════════════════════════════════════


# STEP 1: Build the data frame ────────────────────────────────────────────────

# Given data 
student_id   <- c(1, 2, 3, 4, 5, 6)
name         <- c("Alice", "Bruno", "Chloe", "David", "Elan", "Fatima")
major        <- c("Econ", "Math", "Econ", "CS", "Econ", "Math")
year         <- c("Junior", "Senior", "Sophomore", "Junior", "Senior", "Sophomore")
study_hours  <- c(8, 5, 10, 3, 7, 9)
midterm      <- c(85, 70, 92, 55, 78, 88)
final_exam   <- c(88, 68, 95, 50, 80, 91)

# Create a data frame called course_df using all vectors above
# ??? your code here
course_df <- data.frame(student_id, name, major, year, study_hours, midterm, final_exam)
course_df


# STEP 2: Explore the data frame ──────────────────────────────────────────────

# How many students are in this dataset?
# ??? your code here
nrow(course_df)

# What are the column names?
# ??? your code here
names(course_df)

# What data type is the 'major' column?
# ??? your code here
class(course_df$major)

# What data type is 'study_hours'?
# ??? your code here
class(course_df$study_hours)


# STEP 3: Rename and clean ────────────────────────────────────────────────────

# Rename 'final_exam' to 'final' using the which() method
# ??? your code here
names(course_df)[which(names(course_df) == "final_exam")] <- "final"
names(course_df)


# Add a new column called 'avg_score' 
# that is the average of midterm and final for each student
# ??? your code here
course_df$avg_score <- (course_df$midterm + course_df$final)/2
names(course_df)

# STEP 4: Logical tests & comparison operators

# Check whether avg_score is numeric
# ??? your code here
is.numeric(course_df$avg_score)

# Which students scored above 80 on average?
# ??? your code here
course_df$name[course_df$avg_score > 80]

# Which students are Economics majors AND scored above 80?
# ??? your code here
course_df[course_df$major == "Econ" & course_df$avg_score >80, ]

# Which students study fewer than 5 hours OR scored below 60?
# (flagging at-risk students)
# ??? your code here
course_df[course_df$study_hours <5 | course_df$avg_score < 60, ]


# STEP 5: Create a pass/fail variable using ifelse() ──────────────────────────

# Create a new column 'result' 
#             "Pass" if avg_score >= 70, "Fail" otherwise
# ??? your code here
course_df$result <- ifelse(course_df$avg_score >= 70, "Pass", "Fail")

# How many students passed?
sum(course_df$result == "Pass")
# What proportion passed?
mean(course_df$result == "Pass")


# STEP 6: Add a new student using rbind() ─────────────────────────────────────

# A new student joins late. Add them to the data frame.
new_student <- data.frame(
  student_id  = 7,
  name        = "George",
  major       = "Econ",
  year        = "Junior",
  study_hours = 6,
  midterm     = 74,
  final       = 79,
  avg_score   = (74 + 79) / 2,
  result      = "Pass"
)

# ??? your code here — use rbind() to add new_student to course_df
course_df <- rbind(course_df, new_student)


# STEP 7: Matrix view of scores ───────────────────────────────────────────────

# Create a matrix of just the numeric scores
#             (midterm and final only, all 7 students)
score_matrix <- matrix(c(course_df$midterm, course_df$final), nrow = 7, ncol = 2)
colnames(score_matrix) <- c("Midterm", "Final")
rownames(score_matrix) <- course_df$name
score_matrix

# Calculate the mean of each column (each exam)
colMeans(score_matrix)

# Find the student with the highest avg_score using which()?
course_df$name[which(course_df$avg_score == max(course_df$avg_score))]


# STEP 8: Clean up ────────────────────────────────────────────────────────────

# Remove helper vectors we no longer need
rm(student_id, name, major, year, study_hours, midterm, final_exam, new_student)

# What's left in our environment?
ls()








 


