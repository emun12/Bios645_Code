/****************************************************************************
*
* Project : BIOS 645 Course
*
* Program name : Homework 4
*
*
* Date created : 2021-03-2
*
* jenner-check adaptation: the original PROC IMPORT read a hardcoded local
* path (Women's_steroid_levels.txt); replaced with an inline DATALINES step
* carrying synthetic mock rows in the same steroid/age shape.
* ODS RTF output removed since the runner captures the LISTING, not RTF.
*
****************************************************************************/

/* Synthetic mock data standing in for the original tab-delimited import. */
data steroid;
  input age steroid;
  datalines;
14 5.1
15 8.3
16 12.7
17 15.2
18 18.9
19 21.4
20 23.8
21 22.6
22 24.1
23 25.9
24 26.3
25 27.8
26 26.9
27 28.4
28 27.1
29 26.5
30 25.2
31 24.8
32 23.6
33 22.9
34 22.1
35 21.5
36 20.8
37 20.2
38 19.6
;
run;

/* First, look and explore the dataset. */
* Look at the simple statistics to see the overview of what the data looks like;
PROC MEANS DATA=steroid N MIN MEDIAN MAX MEAN STD SKEW KURT MAXDEC=3;
	* MAXDEC= limits decimal places printed;
	VAR steroid age;
RUN;

* Correlation for relationship;
PROC CORR DATA=steroid;
	VAR steroid age;
RUN;
* .78 so positive relationship. so as their age increases, people have higher steroid levels. ;

/* Run a simple linear regression model of steroid on age */
* CLB option 95% includes confidence intervals ;
* Also added lack of fit test;
PROC REG DATA=steroid
         PLOTS=(RESIDUALS(SMOOTH));
	MODEL steroid = age /LACKFIT CLB;
RUN;

/*  Try adding another term */
/*
this code will create a new dataset that also has squared
terms
*/
DATA steroid2;       * the new dataset is made by;
	SET steroid;    * reading in the original;
	age2 = age**2; * then adding 1new vars by;
	   * squaring the original ones;
RUN;

/*
Here I re-fit these models with both the original X variable,
and the squared term
*/

PROC REG DATA=steroid2 PLOTS=(RESIDUALS(SMOOTH));
	MODEL steroid= age age2 /LACKFIT;
run;

/*
this code will create a new dataset that also has x^3 term.
*/
DATA steroid3;       * the new dataset is made by;
	SET steroid2;    * reading in the original;
	age3 = age**3; * then adding 1new vars by;
	   * squaring the original ones;
RUN;

/*
Here I re-fit these models with both the original X, X^2, and X^3 variables.

*/

PROC REG DATA=steroid3 PLOTS=(RESIDUALS(SMOOTH));
	MODEL steroid= age age2 age3 /LACKFIT CLB;
run;
