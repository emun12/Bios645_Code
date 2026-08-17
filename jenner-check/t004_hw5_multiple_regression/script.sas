/****************************************************************************
*
* Project : BIOS 645 Course
*
* Program name : Homework 5
*
*
* Date created : 2021-03-09
*
* jenner-check adaptation: the original PROC IMPORT read a hardcoded local
* path (Pima_fasting_glucose.txt); replaced with an inline DATALINES step
* carrying synthetic mock rows in the same column shape.
* ODS RTF output removed since the runner captures the LISTING, not RTF.
*
****************************************************************************/

/* Synthetic mock data standing in for the original tab-delimited import. */
data pima;
  input glucose pregnancies dia_bp skin_fold bmi age;
  datalines;
89 1 66 29 26.6 24
137 0 40 35 43.1 33
78 3 50 32 31.0 26
197 1 70 45 30.5 53
189 2 70 23 28.1 33
166 0 68 25 25.8 25
118 2 84 47 45.8 31
103 6 82 39 22.2 41
115 8 64 26 27.9 46
126 1 66 30 26.2 28
99 3 76 31 32.9 22
196 5 92 36 39.2 41
143 2 76 29 26.9 26
125 2 96 34 34.5 39
159 4 72 33 29.6 31
112 0 74 20 20.4 27
143 1 60 15 21.0 22
92 4 76 20 23.5 27
150 6 90 28 31.6 44
158 5 88 24 34.2 40
124 2 68 22 24.1 30
120 1 72 22 22.5 26
147 3 86 30 33.7 34
122 5 74 26 26.7 41
;
run;

/*
First, look through univariate and bivariate descriptives. ALso, look at
simple statistics for each variable.
*/
* Creates a table of simple statistics for each variable;
PROC MEANS DATA=pima N MIN MEDIAN MAX MEAN STD SKEW KURT MAXDEC=3;
	VAR glucose pregnancies dia_bp skin_fold bmi age;
RUN;

/*Now, conduct a multiple regression model.
Look at the residual plots to determine if this is a good model and if anything needs to be changed.
*/

PROC REG DATA=pima PLOTS=(RESIDUALS(SMOOTH));
	MODEL glucose = pregnancies dia_bp skin_fold bmi age;
RUN;

*Next, I will refit the model and add residuals to the dataset;

PROC REG DATA=pima NOPRINT;
	MODEL glucose = pregnancies dia_bp skin_fold bmi age;
	OUTPUT OUT=work.pima_resid RESIDUAL=resids;
RUN;

*This step gives bigger qq-plots and lets you see which observations are extreme observations;
PROC UNIVARIATE DATA=pima_resid;
	VAR resids;
	QQPLOT resids;  * added a larger qq-plot for good measure;
RUN;

/* Creates a table to just see the extreme observation */
DATA pima_resid2;
	SET pima_resid;
	id = _N_;    * this adds a row number I can use;
	IF id = 8 THEN
		OUTPUT;  * i.e., I'm dropping all other rows;
RUN;

/*
I will refit the model with the extreme observation deleted.
*/
PROC REG DATA=pima_resid PLOTS=(RESIDUALS(SMOOTH));
	MODEL glucose = pregnancies dia_bp skin_fold bmi age;
	WHERE resids BETWEEN -80 AND 80;
RUN;
