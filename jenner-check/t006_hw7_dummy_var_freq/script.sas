/****************************************************************************
*
* Project : BIOS 645 Course
*
* Program name : Homework 7
*
* Date created : 2021-03-30
*
* jenner-check adaptation: the original PROC IMPORT read a hardcoded local
* path (Tooth_growth.txt); replaced with an inline DATALINES step carrying
* synthetic mock rows in the same type/dose/length shape.
* ODS RTF output removed since the runner captures the LISTING, not RTF.
*
****************************************************************************/

/* Synthetic mock data standing in for the original tab-delimited import. */
data tooth;
  input type $ dose length;
  datalines;
VC 0.5 4.2
VC 0.5 11.5
VC 0.5 7.3
VC 1.0 16.5
VC 1.0 19.7
VC 1.0 13.6
VC 2.0 25.5
VC 2.0 26.4
VC 2.0 22.4
OJ 0.5 15.2
OJ 0.5 21.5
OJ 0.5 17.6
OJ 1.0 19.7
OJ 1.0 23.3
OJ 1.0 23.6
OJ 2.0 25.5
OJ 2.0 26.4
OJ 2.0 33.9
VC 0.5 5.2
VC 1.0 10.0
OJ 0.5 14.5
OJ 1.0 27.3
VC 2.0 24.5
OJ 2.0 29.4
;
run;

/* I created a new datatset with the dummy variable that has the numeric variables for the type variable.
	I created an interaction term between type and dose. */
data tooth_new;
	set tooth;
		IF type='VC' THEN typeNum = 1;
		ELSE typeNum = 0;
		*Created dummy variable to convert vc = 1 and OJ = 0 for type;

	interaction = typeNum * dose;
	*Creates an interaction term between type and dose;
Run;

*I checked if the dummy variable, typeNum, matched the original type variable and it does. ;
PROC FREQ DATA=tooth_new;
	TABLES typeNum*type /NOROW NOCOL NOPERCENT;
RUN;

PROC MEANS DATA=tooth_new N MIN MEDIAN MAX  MEAN STD SKEW KURT MAXDEC=3;
	VAR dose length typeNum;
PROC MEANS DATA=tooth_new N MIN MEDIAN MAX  MEAN STD SKEW KURT MAXDEC=3;
	VAR   dose;
	CLASS typeNum;
PROC MEANS DATA=tooth_new N MIN MEDIAN MAX  MEAN STD SKEW KURT MAXDEC=3;
	VAR   length;
	CLASS typeNum;
RUN;

/* I will regress length onto typeNum and dose without the interaction variable and then I will regress length
	onto both variables and include the interaction variable. */
PROC REG DATA=tooth_new PLOTS=(RESIDUALS);
		 * notice here I need to use the numeric ;
	MODEL length = typeNum dose /VIF;
RUN;

PROC REG DATA=tooth_new PLOTS=(RESIDUALS(SMOOTH));
	MODEL length=typeNum dose interaction /VIF;
RUN;
