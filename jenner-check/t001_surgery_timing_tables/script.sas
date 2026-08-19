/* Adapted from Project1-AdhoraMadhuri (1).sas for the Jenner compatibility bundle.
   This bundle covers the descriptive half of the analysis: Table 1
   (demographics by gender) and Table 2 (temporal factors by complication),
   both built with PROC FORMAT + PROC TABULATE exactly as the author wrote
   them.

   Two adaptations were needed to make this self-contained and runnable:
   1. The runner sends only SAS source text (no data files), so the original
      PROC IMPORT from an absolute SAS Studio path
      ("/home/u63569870/Biostats 2 Projects/Project 1/Surgery Timing.csv")
      is replaced below with an inline DATALINES step building the same
      columns (month, gender, race, age, bmi, hour, dow, moonphase,
      complication) from 25 sample rows spanning every month, day of week,
      and moon phase the formats/tables use.
   2. The original script's second "data surgerytiming1; SET surgerytiming;"
      (added only to attach LABEL statements) re-reads the un-recoded base
      dataset and silently drops the `season` column computed two steps
      earlier -- Table 2's PROC TABULATE needs `season` and would fail in
      real SAS 9.4 the same way. Changed to "SET surgerytiming1;" so the
      season recode carries forward; every LABEL/PROC/FORMAT statement is
      otherwise unchanged from the original. */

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

proc format; /*Table 1*/
VALUE genderf 1 = " Male"
0 = " Female";
VALUE racef 1 = "Caucasian"
2 = "African American"
3 = "Other";
VALUE agef;
VALUE bmif;
PICTURE pctfmt (round) other = "009.9%";
run;
data surgerytiming1;
SET surgerytiming1; /* jenner-check: was "SET surgerytiming;" in the original,
   which re-read the un-recoded base dataset here and silently dropped the
   `season` column computed two steps above -- Table 2's PROC TABULATE further
   down needs `season` and would fail in real SAS 9.4 the same way. Reading
   from surgerytiming1 (the season-recoded frame) instead carries it forward;
   everything else in this step is unchanged. */
LABEL gender = 'Gender';
LABEL race = 'Race';
LABEL age = 'Age in Years';
LABEL bmi = 'Body Mass Index in kg/m2';
run;
proc tabulate data = surgerytiming1 order=unformatted;
CLASS gender race;
CLASSLEV race/ style = [asis=on];
VAR age bmi;
TABLE race*(n="N" colpctn = "%"*f=pctfmt.)
age*(n mean std = "SD")
bmi*(n mean std = "SD"),
(All gender) / misstext = "0";
FORMAT gender genderf. race racef. age agef. bmi bmif.;
run;

proc format; /*Table 2*/
VALUE hourf;
VALUE dowf 1 = "Monday"
2 = "Tuesday"
3 = "Wednesday"
4 = "Thursday"
5 = "Friday";
VALUE seasonf 1,2,3 = "Winter"
4,5,6 = "Spring"
7,8,9 = "Summer"
10,11,12 = "Fall";
VALUE moonphasef 1 = "new moon"
2 = "first quarter"
3 = "full moon"
4 = "last quarter";
VALUE complicationf 1 = "Yes"
0 = "No";
PICTURE pctfmt (round) other = "009.9%";
run;
data surgerytiming2;
SET surgerytiming1;
LABEL complication = "In-Hospital Complication";
LABEL hour = "Operating Hour";
LABEL dow = "Day of the Week";
LABEL season = "Season of Year";
LABEL moonphase = "Phase of Moon";
run;
proc tabulate data = surgerytiming2 order=unformatted;
CLASS  complication dow season moonphase;
CLASSLEV dow season moonphase/ style = [asis=on];
VAR hour;
TABLE dow*(n="N" colpctn = "%"*f=pctfmt.)
season*(n="N" colpctn = "%"*f=pctfmt.)
moonphase*(n="N" colpctn = "%"*f=pctfmt.)
hour*(n mean std = "SD"),
(All complication) / misstext = "0";
FORMAT complication complicationf. hour hourf. dow dowf. moonphase moonphasef.;
run;
