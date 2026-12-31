/********************************************
Program growth_pattern2.sas
Date: 05.30.2019
Author: L Ngo
Purpose: Analysis of growth pattern data for Alex Bankier -- looking specifically at rate of growth

Input:
Output:
Modification: 

Our questions to the data are as follows:
1) Is the growth of these cancers linear or exponential? Or are there subgroups that are better fitted by either a linear or an exponential model?
2) Does any of the following factors determine or influence the growth pattern?
    a) Age
    b) Sex
    c) Smoking status
    d) History of previous lung cancer
    e) Duration of follow-up
    f) Volume on first CT exam
    g) Volume on last CT exam
    h) CT morphology on first CT exam
    i) CT morphology on last CT exam
    j) Relative growth
    k) Histology
    l) Presence of solid or micropapillary component
    m) Presence of STAS
3) Is the growth of the solid component, if present, linear or exponential? Is there any impact on growth of this solid components of factors a) to m)?
4) Is the goodness of fit of the models related to the number of CT examinations or the duration of follow-up, i.e., do longer follow-up periods or more 
observations provide a more robust model?


ID								Identification number
AGE								Age in years
SEX								Sex; 1: man, 2: woman
SMOKING_STATUS					Smoking status; 0: never smoker, 1: former or current smoker
HX_LUNG_CANCER					History of previous lung cancer; 0: no, 1: yes
NB_OF_CTS						total number of CT examinations that are available per patient 
OVERALL_FOLLOWUP_TIME			overall follow-up time in days from the first to the last available CT examination
TIME_DAYS						time elapsed (in days) since the first CT for each individuable volume 
OVERALL_VOLUME_ON_CT			overall nodule volume (mm3) for the corresponding time
SOLID_COMPONENT_VOLUME_ON_CT	volume of the nodule's solid component (mm3) for the corresponding time
CT_MORPHOLOGY_FIRST_CT	CT 		morphology on first CT examination (1: ground glass nodule, 2: part solid nodule). This and the next column are necessary 
								because some nodules change in CT morphology from ground glass nodules to part solid solid nodules between examinations
CT_MORPHOLOGY_LAST_CT	CT 		morphology on last CT examination (1: ground glass nodule, 2: part solid nodule). This and the next column are necessary 
								because some nodules change in CT morphology from ground glass nodules to part solid solid nodules between examinations
OVERALL_VOLUME_ON_FIRST_CT		overall nodule volume (mm3) on the first CT examination
OVERALL_VOLUME_ON_LAST_CT		overall nodule volume (mm3) on the last CT examination
RELATIVE_GROWTH					relative growth of the overall nodule (percentage) from the first to the last available CT examination, expressed as percentage
HISTOLOGY						final histology; 1: adenocarcinoma (ACA) in situ, 2: lepedic predominant ACA , 3: minimally invasive ACA, 4: Invasive mucinous ACA, 5: invasive ACA
SOLID_OR_MICROPAPILLARY_COMP	Solid or micropapillary component on histology; 0: no, 1: yes
STAS							Histological tumor spread through airspaces; 0: no, 1: yes
	

--

Here are the additional analyses we talked about

1.	Use a logarithmic function to express the volume (as done in Mets and al, the paper we sent you)

2.	Study the effect of different parameters on growth rate for both the 
overall volume and the solid component volume (the later only for the 34 nodules with at least 3 solid 
component volumes that were included in the second analysis that you performed)
a.	Gender
b.	Age
c.	Smoking status
d.	History of lung cancer
e.	CT morphology on first CT
f.	Overall follow-up time
g.	Overall volume on first CT
h.	Overall volume on last CT
i.	Volume of the solid component on first CT (only for nodules with a solid component volume ? 0)
j.	Histology (for this analysis it makes sense to group 2,4 and 5 together as the invasive group,  1 being the in-situ group and 3 the minimally invasive group).
k.	Presence of STAS
l.	Presence of a solid or micropapillary component


I have also 2 additional question about our model

From my understanding, we have defined a quadratic function (that could be also called parabolic) to obtain the volume at a given time t that could be expressed like this

f(t) = intercept + at - bt2

Where t is time, a the estimate for the linear contribution, and b the estimate for the nonlinear contribution.

1.	This formula means that at a certain point, when bt2 becomes superior to at, the volume decreases. 
However, it is not what we see when examining the growth curves, and the decrease is unlikely from a clinical point of view. 
Is it due to the fact that the observation period is different for each nodule and that smaller nodules tend to have a longer observation time? 

2.	These data are not similar with what was found by Mets et al.  
They state in the article that they fitted linear, quadratic and exponential models to their longitudinal
data and they finally conclude that the growth pattern was best explained by an exponential model like this I suppose

f(t) = et

For me, it is indeed nonlinear (as our model) but it is still different from a quadratic model like the one we found.

Exponential versus quadratic makes a difference here because in clinical practice we use a parameter 
called volume doubling time to assess the probability of malignancy of a given nodule. 
The formula used to obtain the volume doubling time assumes the exponential growth of the nodule. 
The initial aim of the study was to figure out whether this assumption of an exponential growth was true in our cohort.



Age: 3 categories (based on the distribution)
	<65
	65 to 75
	>75
Number of CTs: 2 categories (based on the distribution)
	3 or 4
	5, 6 or 7 
Follow-up duration: 2 categories (based on the distribution)
	<20 months (605 days)
	20 to 40 months ( 605 to 1210 days)
	=40 months (1210 days)
Volume on 1st CT: 2 categories (based on the distribution and clinical recommendations)
	<500 mm3
	=500 mm3
Volume of the solid component on 1st CT (based on the threshold for invasiveness in pathology: 5mm, corresponding to a volume of 65mm3)
	<65 mm3
	=65 mm3



*********************************************/


*libname ab 'S:\General Medicine\common\Ngo & Quaden\Radiology Authorship'; 
*libname ab 'H:\alex_bankier'; 
libname ab '.';  /* was H:\Constance DeMargerie */ 
options ls=80 ps=2000 nodate;


%macro conv(file,var1,var2); *file excel, sheet name, sas dataset name;
proc import
datafile="H:\alex_bankier\&file"
out=ab.&var2
dbms=xlsx    /*make sure this is same as excel file extension*/
replace;
sheet="&var1";
*DATAROW=2;
getnames=yes;
run;
%mend;
/* sample rows stand in for growth_pattern.xlsx (24 mock nodules x 4 CTs) */
data ab.growth_pattern;
   infile datalines;
   input ID AGE SEX SMOKING_STATUS HX_LUNG_CANCER NB_OF_CTS OVERALL_FOLLOWUP_TIME TIME_DAYS
         OVERALL_VOLUME_ON_CT SOLID_COMPONENT_VOLUME_ON_CT CT_MORPHOLOGY_FIRST_CT CT_MORPHOLOGY_LAST_CT
         OVERALL_VOLUME_ON_FIRST_CT OVERALL_VOLUME_ON_LAST_CT RELATIVE_GROWTH HISTOLOGY
         SOLID_OR_MICROPAPILLARY_COMP STAS;
datalines;
1 55 1 0 1 4 700 0 1009.3 286.6 2 2 1009.3 1909.2 89.2 5 0 0
1 55 1 0 1 4 700 462 1751.1 307.3 2 2 1009.3 1909.2 89.2 5 0 0
1 55 1 0 1 4 700 501 1606.6 442.3 2 2 1009.3 1909.2 89.2 5 0 0
1 55 1 0 1 4 700 700 1909.2 511.2 2 2 1009.3 1909.2 89.2 5 0 0
2 75 2 1 1 4 1300 0 150.6 41.2 1 1 150.6 350.5 132.7 2 0 0
2 75 2 1 1 4 1300 339 232.6 58.0 1 1 150.6 350.5 132.7 2 0 0
2 75 2 1 1 4 1300 1104 370.4 86.5 1 1 150.6 350.5 132.7 2 0 0
2 75 2 1 1 4 1300 1300 350.5 97.0 1 1 150.6 350.5 132.7 2 0 0
3 75 2 1 1 4 700 0 339.8 0 2 2 339.8 938.4 176.2 5 0 1
3 75 2 1 1 4 700 572 635.4 0 2 2 339.8 938.4 176.2 5 0 1
3 75 2 1 1 4 700 587 794.9 0 2 2 339.8 938.4 176.2 5 0 1
3 75 2 1 1 4 700 700 938.4 0 2 2 339.8 938.4 176.2 5 0 1
4 81 2 1 1 4 700 0 302.1 30.8 2 2 302.1 463.6 53.5 5 1 1
4 81 2 1 1 4 700 576 485.5 86.4 2 2 302.1 463.6 53.5 5 1 1
4 81 2 1 1 4 700 635 494.8 140.3 2 2 302.1 463.6 53.5 5 1 1
4 81 2 1 1 4 700 700 463.6 95.4 2 2 302.1 463.6 53.5 5 1 1
5 56 2 0 0 4 400 0 1016.9 243.9 1 1 1016.9 1300.1 27.8 3 0 0
5 56 2 0 0 4 400 185 1173.2 75.3 1 1 1016.9 1300.1 27.8 3 0 0
5 56 2 0 0 4 400 196 826.2 115.7 1 1 1016.9 1300.1 27.8 3 0 0
5 56 2 0 0 4 400 400 1300.1 146.1 1 1 1016.9 1300.1 27.8 3 0 0
6 53 1 0 0 4 400 0 143.1 0 1 1 143.1 209.3 46.3 3 1 0
6 53 1 0 0 4 400 60 131.8 0 1 1 143.1 209.3 46.3 3 1 0
6 53 1 0 0 4 400 327 266.3 0 1 1 143.1 209.3 46.3 3 1 0
6 53 1 0 0 4 400 400 209.3 0 1 1 143.1 209.3 46.3 3 1 0
7 54 1 1 0 4 1000 0 1044.7 175.7 2 2 1044.7 3374.2 223.0 1 1 1
7 54 1 1 0 4 1000 106 1131.7 120.4 2 2 1044.7 3374.2 223.0 1 1 1
7 54 1 1 0 4 1000 817 2844.0 612.0 2 2 1044.7 3374.2 223.0 1 1 1
7 54 1 1 0 4 1000 1000 3374.2 435.5 2 2 1044.7 3374.2 223.0 1 1 1
8 58 1 1 0 4 1300 0 323.9 26.9 2 2 323.9 1081.9 234.0 2 1 1
8 58 1 1 0 4 1300 96 393.4 36.5 2 2 323.9 1081.9 234.0 2 1 1
8 58 1 1 0 4 1300 919 854.1 139.5 2 2 323.9 1081.9 234.0 2 1 1
8 58 1 1 0 4 1300 1300 1081.9 116.8 2 2 323.9 1081.9 234.0 2 1 1
9 54 1 0 1 4 400 0 330.1 0 2 2 330.1 411.1 24.5 5 0 1
9 54 1 0 1 4 400 202 325.8 0 2 2 330.1 411.1 24.5 5 0 1
9 54 1 0 1 4 400 329 418.2 0 2 2 330.1 411.1 24.5 5 0 1
9 54 1 0 1 4 400 400 411.1 0 2 2 330.1 411.1 24.5 5 0 1
10 84 1 0 0 4 400 0 73.9 21.5 1 1 73.9 137.3 85.8 2 0 0
10 84 1 0 0 4 400 292 112.3 26.1 1 1 73.9 137.3 85.8 2 0 0
10 84 1 0 0 4 400 297 94.5 15.0 1 1 73.9 137.3 85.8 2 0 0
10 84 1 0 0 4 400 400 137.3 24.4 1 1 73.9 137.3 85.8 2 0 0
11 55 2 0 0 4 1300 0 242.3 63.0 2 2 242.3 1249.2 415.6 5 0 1
11 55 2 0 0 4 1300 691 718.0 156.6 2 2 242.3 1249.2 415.6 5 0 1
11 55 2 0 0 4 1300 822 654.0 35.3 2 2 242.3 1249.2 415.6 5 0 1
11 55 2 0 0 4 1300 1300 1249.2 203.4 2 2 242.3 1249.2 415.6 5 0 1
12 78 2 1 0 4 400 0 67.7 0 1 2 67.7 88.5 30.7 1 1 1
12 78 2 1 0 4 400 158 84.0 0 1 2 67.7 88.5 30.7 1 1 1
12 78 2 1 0 4 400 311 106.1 0 1 2 67.7 88.5 30.7 1 1 1
12 78 2 1 0 4 400 400 88.5 0 1 2 67.7 88.5 30.7 1 1 1
13 74 2 0 1 4 400 0 159.5 22.2 1 1 159.5 238.6 49.6 5 1 1
13 74 2 0 1 4 400 72 181.2 29.8 1 1 159.5 238.6 49.6 5 1 1
13 74 2 0 1 4 400 376 252.9 63.1 1 1 159.5 238.6 49.6 5 1 1
13 74 2 0 1 4 400 400 238.6 28.0 1 1 159.5 238.6 49.6 5 1 1
14 82 2 1 1 4 1300 0 66.3 18.2 1 1 66.3 349.1 426.5 4 1 1
14 82 2 1 1 4 1300 256 91.0 22.7 1 1 66.3 349.1 426.5 4 1 1
14 82 2 1 1 4 1300 1239 297.1 82.5 1 1 66.3 349.1 426.5 4 1 1
14 82 2 1 1 4 1300 1300 349.1 76.9 1 1 66.3 349.1 426.5 4 1 1
15 54 1 1 1 4 700 0 139.7 0 2 2 139.7 261.2 87.0 2 1 0
15 54 1 1 1 4 700 158 157.9 0 2 2 139.7 261.2 87.0 2 1 0
15 54 1 1 1 4 700 493 246.4 0 2 2 139.7 261.2 87.0 2 1 0
15 54 1 1 1 4 700 700 261.2 0 2 2 139.7 261.2 87.0 2 1 0
16 62 2 0 1 4 1000 0 136.4 28.9 1 2 136.4 332.6 143.8 4 0 1
16 62 2 0 1 4 1000 114 148.7 20.8 1 2 136.4 332.6 143.8 4 0 1
16 62 2 0 1 4 1000 554 259.9 48.6 1 2 136.4 332.6 143.8 4 0 1
16 62 2 0 1 4 1000 1000 332.6 75.9 1 2 136.4 332.6 143.8 4 0 1
17 57 1 0 1 4 1300 0 83.4 21.2 1 2 83.4 115.9 39.0 4 1 0
17 57 1 0 1 4 1300 503 114.8 27.8 1 2 83.4 115.9 39.0 4 1 0
17 57 1 0 1 4 1300 1225 154.2 15.4 1 2 83.4 115.9 39.0 4 1 0
17 57 1 0 1 4 1300 1300 115.9 27.4 1 2 83.4 115.9 39.0 4 1 0
18 64 2 0 0 4 1300 0 120.2 0 2 2 120.2 1077.7 796.6 5 0 1
18 64 2 0 0 4 1300 209 202.7 0 2 2 120.2 1077.7 796.6 5 0 1
18 64 2 0 0 4 1300 777 533.3 0 2 2 120.2 1077.7 796.6 5 0 1
18 64 2 0 0 4 1300 1300 1077.7 0 2 2 120.2 1077.7 796.6 5 0 1
19 83 2 1 1 4 1300 0 519.0 27.3 1 1 519.0 1334.6 157.1 5 1 0
19 83 2 1 1 4 1300 170 641.7 121.5 1 1 519.0 1334.6 157.1 5 1 0
19 83 2 1 1 4 1300 336 743.6 216.9 1 1 519.0 1334.6 157.1 5 1 0
19 83 2 1 1 4 1300 1300 1334.6 189.0 1 1 519.0 1334.6 157.1 5 1 0
20 76 2 0 1 4 1300 0 317.6 82.6 1 2 317.6 1570.1 394.4 5 1 0
20 76 2 0 1 4 1300 682 818.0 59.9 1 2 317.6 1570.1 394.4 5 1 0
20 76 2 0 1 4 1300 743 840.8 175.2 1 2 317.6 1570.1 394.4 5 1 0
20 76 2 0 1 4 1300 1300 1570.1 232.0 1 2 317.6 1570.1 394.4 5 1 0
21 61 1 1 0 4 700 0 70.8 0 2 2 70.8 109.0 54.0 5 1 0
21 61 1 1 0 4 700 433 94.6 0 2 2 70.8 109.0 54.0 5 1 0
21 61 1 1 0 4 700 448 94.4 0 2 2 70.8 109.0 54.0 5 1 0
21 61 1 1 0 4 700 700 109.0 0 2 2 70.8 109.0 54.0 5 1 0
22 83 2 1 1 4 700 0 88.1 7.4 2 2 88.1 179.5 103.7 3 1 0
22 83 2 1 1 4 700 254 129.2 15.1 2 2 88.1 179.5 103.7 3 1 0
22 83 2 1 1 4 700 540 147.1 27.6 2 2 88.1 179.5 103.7 3 1 0
22 83 2 1 1 4 700 700 179.5 25.9 2 2 88.1 179.5 103.7 3 1 0
23 73 2 1 1 4 1000 0 146.4 21.2 1 2 146.4 275.2 88.0 3 1 1
23 73 2 1 1 4 1000 422 167.2 48.8 1 2 146.4 275.2 88.0 3 1 1
23 73 2 1 1 4 1000 982 343.3 26.1 1 2 146.4 275.2 88.0 3 1 1
23 73 2 1 1 4 1000 1000 275.2 25.3 1 2 146.4 275.2 88.0 3 1 1
24 56 2 0 1 4 700 0 356.5 0 2 2 356.5 397.3 11.4 4 0 1
24 56 2 0 1 4 700 157 368.4 0 2 2 356.5 397.3 11.4 4 0 1
24 56 2 0 1 4 700 570 398.9 0 2 2 356.5 397.3 11.4 4 0 1
24 56 2 0 1 4 700 700 397.3 0 2 2 356.5 397.3 11.4 4 0 1
;
run;

/*
proc contents data=ab.growth_pattern position;
run;

ID                          
AGE                         
SEX                         
SMOKING_STATUS              
HX_LUNG_CANCER              
NB_OF_CTS                   
OVERALL_FOLLOWUP_TIME       
TIME_DAYS                   
OVERALL_VOLUME_ON_CT        
SOLID_COMPONENT_VOLUME_ON_CT
CT_MORPHOLOGY_FIRST_CT      
CT_MORPHOLOGY_LAST_CT       
OVERALL_VOLUME_ON_FIRST_CT  
OVERALL_VOLUME_ON_LAST_CT   
RELATIVE_GROWTH             
HISTOLOGY                   
SOLID_OR_MICROPAPILLARY_COMP
STAS                        
*/

data a1;
   set ab.growth_pattern;
   *recode histology; 
   /*
   Histology (for this analysis it makes sense to group 2,4 and 5 together as the invasive group,  
   1 being the in-situ group and 3 the minimally invasive group).
   */

   /*
   if histology in (1)      then histology_group=1; else
   if histology in (3)      then histology_group=2; else
   if histology in (2,4,5)  then histology_group=3; 
   */

   if histology in (1,3)      then histology_group=1; else
   if histology in (2,4,5)  then histology_group=2; 


   label histology_group ='HISTOLOGY 1:In Situ/Min Inv 2: Invasive'; 

   *age;
   if . < age <= 65    then age_group=1; else
   if 65 < age <= 75   then age_group=2; else
   if 75 < age         then age_group=3; 

   label age_group='1:Age<65, 2:65-75, 3:<75';

   if NB_OF_CTS in (3,4)   then number_ct=1; else
   if NB_OF_CTS in (5,6,7) then number_ct=2; 

   label number_ct = '1:#CTs 3-4 2:#CTs 5-7'; 

   if . < OVERALL_FOLLOWUP_TIME <= 605     then total_followup_time=1; else
   if 605 < OVERALL_FOLLOWUP_TIME <= 1210  then total_followup_time=2; else
   if 1210 < OVERALL_FOLLOWUP_TIME        then total_followup_time=3;

   label total_followup_time='1:Time<=605 days 2:605-1210 3:>1210';


   if . < OVERALL_VOLUME_ON_FIRST_CT < 500 then vol_firstct=1; else
   if 500 <= OVERALL_VOLUME_ON_FIRST_CT    then vol_firstct=2; 

   label vol_firstct='1:Vol 1st CT <500 2:>=500'; 

   if . < age <= 70    then age70_group=1; else
   if 70 < age    then age70_group=2;

run;






data solid1;
   set a1 (keep=id time_days SOLID_COMPONENT_VOLUME_ON_CT);
   if time_days=0;
   if SOLID_COMPONENT_VOLUME_ON_CT=0 then SOLID_COMPONENT_VOLUME_ON_CT=.; 
   if 0 < SOLID_COMPONENT_VOLUME_ON_CT < 65 then solid_component_first=1; else
   if SOLID_COMPONENT_VOLUME_ON_CT >=65     then solid_component_first=2;

   label solid_component_first='1:Solid Vol<65 2:>=65'; 
   keep id solid_component_first; 
run;

data a1;
   merge a1
         solid1;
   by id;
run;


data ab.all_tumors1;
   set a1;
   by id;
   retain visit 1;
   if first.id then visit=1; else visit=visit+1;
   time_days2=time_days**2; 
   log_volume = log(OVERALL_VOLUME_ON_CT); 
   label log_volume = 'log(Overall_Volume)'; 
run;


proc freq data=ab.all_tumors1;
   tables histology_group age_group age70_group number_ct total_followup_time vol_firstct solid_component_first;
   where time_days=0; 
title 'Distribution of Grouped Variables';
run;


          



proc means data=ab.all_tumors1 maxdec=2 n mean std median p25 p50 p75;
   var log_volume;
run;

proc univariate normal plot data=ab.all_tumors1;
   var log_volume;
run;



%macro s0;
%do i=1 %to 74;
symbol&i v=circle c=black i=j l=1;
%end;
%mend;
%s0;

axis1 value=(h=1.5) label=(h=1.5 a=90 "Log OVERALL VOLUME (mm3)") minor=none;
axis2 value=(h=1.5) label=(h=1.5 a=0 "TIME (days)") minor=none;
proc gplot data=ab.all_tumors1;
  plot (log_volume) * TIME_DAYS = ID  / vaxis=axis1 haxis=axis2 nolegend;
  *where &mindays <= OVERALL_VOLUME_ON_CT <= &maxdays; 
  title1 h=1.5 "Log Growth Curves";
run;


*exponential model; 

proc mixed data=ab.all_tumors1;
   class id;
   model log_volume = TIME_DAYS / solution;
   random int / subject=id;
   title 'Model 1: Exponential Model with random intercept'; 
run;

*linear model; 

proc mixed data=ab.all_tumors1;
   class id;
   model OVERALL_VOLUME_ON_CT = TIME_DAYS / solution;
   random int / subject=id;
   title 'Model 2: Linear Model with random intercept'; 
run;

*quadratic model; 

proc mixed data=ab.all_tumors1;
   class id;
   model OVERALL_VOLUME_ON_CT = TIME_DAYS TIME_DAYS2/ solution;
   random int / subject=id;
   title 'Model 3: Quadratic Model with random intercept'; 
run;


%macro expoby(var,level1,level2);
proc mixed data=ab.all_tumors1;
   class id &var;
   model log_volume = TIME_DAYS TIME_DAYS*&var / solution;
   random int / subject=id;
   estimate "Rate for &var &level1:" time_days 1 time_days*&var 1 0;
   estimate "Rate for &var &level2:" time_days 1 time_days*&var 0 1;
   estimate "Rate &level1-&level2:" time_days*&var 1 -1; 
   title1 'Model 1: Exponential Model with random intercept'; 
   title2 "Comparing Rate of Change for Volume between &var"; 
run;
%mend; 



%macro expoby3(var,level1,level2,level3);
proc mixed data=ab.all_tumors1;
   class id &var;
   model log_volume = TIME_DAYS TIME_DAYS*&var / solution;
   random int / subject=id;
   estimate "Rate for &var &level1:" time_days 1 time_days*&var 1 0;
   estimate "Rate for &var &level2:" time_days 1 time_days*&var 0 1;
   estimate "Rate for &var &level3:" time_days 1 time_days*&var 0 0 1;
   estimate "Rate &level1-&level2:" time_days*&var 1 -1; 
   estimate "Rate &level1-&level3:" time_days*&var 1 0 -1; 
   estimate "Rate &level2-&level3:" time_days*&var 0 1 -1; 
   title1 'Model 1: Exponential Model with random intercept'; 
   title2 "Comparing Rate of Change for Volume between &var"; 
run;
%mend; 


%macro expobyc(var);
proc mixed data=ab.all_tumors1;
   class id;
   model log_volume = TIME_DAYS TIME_DAYS*&var / solution;
   random int / subject=id;
   estimate "Rate &var increased by 1:" time_days*&var 1; 
   title1 'Model 1: Exponential Model with random intercept'; 
   title2 "Comparing Rate of Change for Volume &var change by 1 unit"; 
run;
%mend; 

%expobyc(AGE);
%expoby(SEX,Male,Female);
%expoby(SMOKING_STATUS,Never,Former_Current);
%expoby(HX_LUNG_CANCER,No,Yes);
%expobyc(NB_OF_CTS);
%expoby(CT_MORPHOLOGY_FIRST_CT,Ground_Glass_Module,Part_Solid_Module);
%expoby(CT_MORPHOLOGY_LAST_CT,Ground_Glass_Module,Part_Solid_Module);
%expobyc(OVERALL_VOLUME_ON_FIRST_CT);
%expobyc(OVERALL_VOLUME_ON_LAST_CT);
%expoby(HISTOLOGY,Not_Invasive,Invasive);
%expoby(SOLID_OR_MICROPAPILLARY_COMP,No,Yes);
%expoby(STAS,No,Yes);


*with continuous variables converted to grouped variables; 

%expoby(HISTOLOGY_GROUP,In_Situ_Min_Invasive,Invasive); 
%expoby3(AGE_GROUP,Less_than_65,Between_65_75,Greater_75); 
%expoby(NUMBER_CT,3_or_4,5_6_7); 
%expoby3(TOTAL_FOLLOWUP_TIME,Less_20_months,Between_20_40_months,Greater_40_months); 
%expoby(VOL_FIRSTCT,Less_500_mm3,Greater_500_mm3); 
%expoby(SOLID_COMPONENT_FIRST,Less_65_mm3,Greater_65_mm3); 



%expoby(AGE70_GROUP,Less_than_70,Greater_70); 

proc freq data=ab.all_tumors1;
   tables CT_MORPHOLOGY_FIRST_CT;
run;





proc mixed data=ab.all_tumors1;
   class id;
   model log_volume = TIME_DAYS age sex/ solution;
   random int / subject=id;  
   where CT_MORPHOLOGY_FIRST_CT=1; 
run;

proc mixed data=ab.all_tumors1;
   class id;
   model log_volume = TIME_DAYS age sex/ solution;
   random int / subject=id;  
   where CT_MORPHOLOGY_FIRST_CT=2; 
run;




