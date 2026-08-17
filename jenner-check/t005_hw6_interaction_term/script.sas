/****************************************************************************
*
* Project : BIOS 645 Course
*
* Program name : Homework 6
*
* Date created : 2021-03-23
*
* jenner-check adaptation: the original PROC IMPORT read a hardcoded local
* path (Swiss_fertility.txt); replaced with an inline DATALINES step
* carrying synthetic mock rows in the same column shape, including the
* 'infant.mortality'n name-literal variable this homework is built around.
* ODS RTF output removed since the runner captures the LISTING, not RTF.
*
****************************************************************************/

/* Synthetic mock data standing in for the original tab-delimited import.
   Kept the dotted 'infant.mortality'n column name from the source data,
   since the name-literal handling is central to this script. */
data swiss;
  input fertility examination agriculture education catholic 'infant.mortality'n;
  datalines;
80.2 17 15.0 12 9.96 22.2
83.1 15 73.0 6 84.84 22.2
92.5 6 82.5 3 93.40 25.4
85.8 3 89.7 5 98.61 20.0
76.9 13 65.1 9 91.39 21.5
76.1 12 35.5 12 15.14 20.6
83.8 5 73.2 3 92.60 25.4
92.4 4 92.5 5 97.16 24.2
82.4 18 21.3 12 24.20 20.5
77.0 20 22.7 15 5.16 15.7
70.6 17 22.7 15 6.34 22.4
64.8 19 27.4 13 11.22 18.8
70.4 19 66.9 10 41.10 20.4
73.5 22 27.7 20 44.67 21.0
64.9 22 45.6 22 39.65 19.3
54.1 20 51.1 20 12.11 20.2
59.9 28 42.4 6 25.19 21.2
75.9 9 28.5 12 9.00 22.5
92.4 11 39.7 5 87.34 20.0
90.6 12 30.5 5 90.53 20.9
63.5 5 44.7 20 4.52 20.9
;
run;

/* First, get simple descriptive statistics for each variable in the dataset. */
PROC MEANS DATA=swiss N MIN MEDIAN MAX MEAN STD SKEW KURT MAXDEC=3;
	* MAXDEC= limits decimal places printed;
	VAR fertility examination agriculture education catholic 'infant.mortality'n;
RUN;

/* Problem 1: First, regress fertility rates onto all variables except education. */
PROC REG DATA=swiss PLOTS=(RESIDUALS(SMOOTH));
	MODEL fertility = agriculture examination catholic 'infant.mortality'n / CLB;
run;

PROC REG DATA=swiss NOPRINT;
	MODEL fertility = agriculture examination catholic 'infant.mortality'n / CLB;
	OUTPUT OUT=work.swiss_resid RESIDUAL=resids;
RUN;

*This step gives bigger qq-plots and lets you see which observations are extreme observations;
PROC UNIVARIATE DATA=swiss_resid;
	VAR resids;
	QQPLOT resids;  * added a larger qq-plot for good measure;
RUN;

/* Problem 2: I will fit a regression model for fertility rates onto every variable, including education. */
PROC REG DATA=swiss PLOTS=(RESIDUALS(SMOOTH));
	MODEL fertility = education agriculture examination catholic 'infant.mortality'n / CLB;
run;

/* Problem 3: I will create an interaction term between the education and catholic variables.
I created a dataset called swiss_new that has the interaction variable. */
data swiss_new;
	set swiss;

	interact = education*catholic;
run;

/*I will fit a regression model with this interaction term.*/
PROC REG DATA=swiss_new PLOTS=(RESIDUALS(SMOOTH));
	MODEL fertility = education catholic interact / CLB;
RUN;

PROC REG DATA=swiss_new NOPRINT;
	MODEL fertility = education catholic interact / CLB;
	OUTPUT OUT=work.swiss_resid3 RESIDUAL=resids;
RUN;

* Creates a plot that shows how the relationship between education and fertility changes depending on the level of the catholic variable;
PROC SGPLOT DATA=swiss_resid3;
	SCATTER X=education Y=fertility /  LEGENDLABEL="data";
RUN;
