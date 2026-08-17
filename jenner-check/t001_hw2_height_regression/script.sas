/****************************************************************************
*
* Project : BIOS 645 Course
*
* Program name : Homework 1
*
*
* Date created : 2021-02-01
*
* jenner-check adaptation: the original PROC IMPORT read a hardcoded local
* path (Chinese_health_&_family_life_study.txt); replaced with an inline
* DATALINES step carrying mock rows in the same R_height/A_height shape.
* ODS RTF output removed since the runner captures the LISTING, not RTF.
*
****************************************************************************/

/* Mock data standing in for the original tab-delimited import: paired
   respondent (R_height) / partner (A_height) heights in cm. */
data chinese;
  input R_height A_height;
  datalines;
162.3 175.1
158.9 170.4
165.1 178.9
160.4 172.0
155.8 168.3
170.2 180.5
159.6 171.8
163.7 176.2
157.4 169.6
168.9 179.4
161.5 173.7
154.2 167.1
166.8 177.9
159.1 170.9
164.4 175.6
158.3 169.8
171.6 181.2
160.9 172.4
156.7 168.9
167.3 178.5
162.8 174.9
153.6 166.4
169.4 179.9
160.1 171.3
165.9 176.8
;
run;

/* 1: Univariate descriptives for the A_height and R_height variables. Since these are continuous variables, proc means and
proc sgplot will be used. */
title1'Simple Descriptive Statistics for the height of the Responding Women';
PROC MEANS DATA=chinese N MIN MEDIAN MAX MEAN STD SKEW KURT MAXDEC=3;
	* MAXDEC= limits decimal places printed;
	VAR R_height;
RUN;

title1"Simple Descriptive Statistics for the height of the Responding Women's partner";
PROC MEANS DATA=chinese N MIN MEDIAN MAX MEAN STD SKEW KURT MAXDEC=3;
	* MAXDEC= limits decimal places printed;
	VAR A_height;
RUN;

*Clears out previous titles;
title;

/* 2: Regress A on R and R on A  and show that these processes do not give the same result. */
PROC REG DATA=chinese PLOTS=NONE;
	MODEL A_height = R_height;
PROC REG DATA=chinese PLOTS=NONE;
	MODEL R_height = A_height;
RUN;

/* 3: Correlate A and R,  turn them into z-scores, and regress z(A) onto z(R). Show that the slope value is equivalent to the correlation.    */
* turn raw data into z-scores;
*This standardizes the data;
PROC STANDARD DATA=chinese MEAN=0 STD=1 OUT=chinese_two;
RUN;
* I won't use NOSIMPLE to check standardization;
PROC CORR DATA=chinese_two;
	VAR R_height A_height;
PROC REG DATA=chinese_two PLOTS=NONE;
	MODEL A_height=R_height;
RUN;

/* 4: Regress A onto R and suppress the intercept. Then show that without the intercept, the line is biased. */

*Regresses without intercept;
PROC REG DATA=chinese PLOTS=NONE;
	MODEL A_height=R_height /NOINT;
RUN;

/* 5: Regress A onto R */
PROC REG DATA=chinese PLOTS=NONE;
	MODEL A_height = R_height;
run;

* 95% CI & ANOVA table ;
PROC REG DATA=chinese;
	MODEL A_height=R_height /CLB;
RUN;
