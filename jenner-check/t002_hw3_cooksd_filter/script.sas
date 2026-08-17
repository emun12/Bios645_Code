/****************************************************************************
*
* Project : BIOS 645 Course
*
* Program name : Homework 3
*
*
* Date created : 2021-02-14
*
* jenner-check adaptation: the original PROC IMPORT read a hardcoded local
* path (Smoke_&_cancer.txt); replaced with an inline DATALINES step carrying
* mock state-level rows in the same cig/blad/lung/kid/leuk shape.
* ODS RTF output removed since the runner captures the LISTING, not RTF.
*
****************************************************************************/

/* Mock state-level rates standing in for the original tab-delimited
   smoking/cancer import. */
data smoke;
  input state $ cig blad lung kid leuk;
  datalines;
AL 24.1 3.1 61.2 2.4 6.9
AK 22.0 2.6 50.4 2.1 6.4
AZ 20.5 2.4 45.1 2.0 6.1
AR 25.3 3.3 63.8 2.6 7.0
CA 18.9 2.5 42.7 1.9 5.9
CO 21.2 2.3 44.0 2.0 6.0
CT 23.8 3.0 58.7 2.3 6.8
DE 24.6 3.2 60.5 2.5 6.9
FL 22.9 2.9 55.3 2.2 6.5
GA 24.9 3.1 62.0 2.5 7.0
HI 19.7 2.2 40.6 1.8 5.7
ID 20.1 2.3 42.9 1.9 5.9
IL 23.4 2.9 57.6 2.3 6.7
IN 25.0 3.2 63.1 2.5 7.0
IA 22.6 2.7 53.9 2.1 6.3
KS 21.8 2.6 51.0 2.1 6.2
KY 27.2 3.5 68.4 2.8 7.4
LA 26.5 3.4 66.9 2.7 7.3
ME 22.3 2.7 52.4 2.1 6.3
MD 22.7 2.8 54.1 2.2 6.4
;
run;

/* First, look and explore the dataset.
   Note that variables lung and cig have a high mean, median, max, and min.
   The rest of the variables have smaller numbers for mean, median, max, and min. */
PROC MEANS DATA=smoke N MIN MEDIAN MAX MEAN STD SKEW KURT MAXDEC=3;
	* MAXDEC= limits decimal places printed;
	VAR cig blad lung kid leuk;
RUN;

/* Find a regression model for cancer rates onto cigarette sales. */
PROC REG DATA=smoke PLOTS=NONE;
	MODEL lung = cig;
run;

*Regression model that gives 95% CI and ANOVA table;
PROC REG DATA=smoke ;
	MODEL lung = cig / CLB;
run;

PROC REG DATA=smoke NOPRINT;
	MODEL lung=cig;
	* this output statement will save;
	* a new dataset w/ Cook's Ds listed;
	OUTPUT OUT=model_CooksD COOKD=cd;
	* note I'm saving this in the WORK directory;
RUN;

*potential problem becase high CD for data point 25=NE & another point at so refit model to leave out this point;

PROC REG DATA=model_CooksD;
	MODEL lung=cig / CLB;
	WHERE cd < .06;
RUN;
