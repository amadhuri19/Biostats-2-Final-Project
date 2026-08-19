/* Adapted from Project1-AdhoraMadhuri (1).sas for the Jenner compatibility bundle.
   This bundle covers two of the PROC LOGISTIC models from the original
   analysis: Model 1 (complication regressed on operating hour + the
   demographic covariates) and Model 2 (the same, with day-of-week added
   as a CLASS variable against a Monday reference level). Both keep the
   author's CL option for confidence limits on the odds ratios. The
   remaining six models in the original (season, moon phase, and the
   Hosmer-Lemeshow LACKFIT variants of all four) are the same PROC LOGISTIC
   pattern against the same covariates and are not repeated here to keep
   this bundle's total runtime well inside the API's execution limit.

   The only adaptation is the data source: the runner sends only SAS source
   text (no data files), so the original PROC IMPORT from an absolute SAS
   Studio path ("/home/u63569870/Biostats 2 Projects/Project 1/Surgery
   Timing.csv") is replaced below with an inline DATALINES step building
   the same columns (month, gender, race, age, bmi, hour, dow, moonphase,
   complication) from 25 sample rows. Both PROC LOGISTIC calls are
   unmodified from the author's original. */

data surgerytiming;
input month gender race age bmi hour dow moonphase complication;
datalines;
1 1 1 54 27.3 8 1 1 0
2 0 2 63 31.2 10 2 2 1
3 1 1 45 24.8 7 3 3 0
4 0 3 71 29.5 13 4 4 1
5 1 2 38 22.1 9 5 1 0
6 0 1 60 33.4 15 1 2 0
7 1 1 49 26.7 11 2 3 1
8 0 2 55 28.9 14 3 4 0
9 1 3 67 30.2 16 4 1 1
10 0 1 42 23.6 8 5 2 0
11 1 2 58 27.8 12 1 3 0
12 0 1 73 32.5 17 2 4 1
1 1 3 36 21.9 9 3 1 0
2 0 2 64 29.1 10 4 2 1
3 1 1 50 25.4 7 5 3 0
4 0 1 47 26.3 13 1 4 0
5 1 2 62 31.7 15 2 1 1
6 0 3 39 22.8 8 3 2 0
7 1 1 56 28.2 11 4 3 0
8 0 2 69 30.9 16 5 4 1
9 1 1 44 24.1 9 1 1 0
10 0 3 53 27.6 12 2 2 1
11 1 2 61 29.8 14 3 3 0
12 0 1 48 25.9 10 4 4 0
6 1 1 40 23.3 8 5 1 1
;
run;

data surgerytiming1; /*recoding month variable*/
set surgerytiming;
if month in (1, 2, 3) then season = "Winter";
else if month in (4, 5, 6) then season = "Spring";
else if month in (7, 8, 9) then season = "Summer";
else if month in (10, 11, 12) then season = "Fall";
run;

/*logistic regression analysis*/

proc logistic data=surgerytiming1; /*Model 1*/
model complication(event='1') = hour gender race age/ cl;
run;

proc logistic data=surgerytiming1; /*Model 2*/
CLASS dow(ref="1")/ param=ref;
model complication(event='1') = dow gender race age / cl;
run;
