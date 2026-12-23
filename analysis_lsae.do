*******************************************************************************
* Analysis code for the published article:
* Sbalchiero, E., Balzaretti, F., Fedeli, E., & Triventi, M. (2026).
* Track placement, school environments, and achievement gaps: identifying the
* drivers of the academic track advantage in Italy.
* Large-scale Assessments in Education, 14, 58.
* DOI: https://doi.org/10.1186/s40536-026-00329-3
*
* Analysis code for the published article; no data files are included.
* Restricted data and data-linkage scripts are not included.
* Original software: StataNow 19.5.
*******************************************************************************

clear all
set more off

* Set this to a local folder that contains authorised analysis inputs.
global project_root "C:/path/to/LSAE-replication"
global wdata "$project_root/working"
cap mkdir "$project_root/working"
cap mkdir "$project_root/output"
// dataset

u "$wdata/analysis_panel_main.dta", clear

* --------------------

global review_02 "$project_root/output"
log using "$review_02/analysis_results_part_1.log", replace

********************************************************************************

* --------------------

// We have four analytical samples, depending on the treatment that could be 
// used in the analysis, and four estimated EB weights.

fre miss_*
sum w_eb_* // EB weights for "Lyceum vs Vocational" sample too skewed?
sum w_eb_*, de

* --------------------

// ANALYSIS 1.1

* OLS REGRESSION, different model specifications

* Treatment: Lyceum vs Technical

* [ITA]
reg Zita_g10 i.track_lt if miss_lt==0, vce(cluster codice_scuola)
estimates store M0_read
estimates restore M0_read
scalar b0 = _b[1.track_lt]
reg Zita_g10 i.track_lt if miss_lt==0 [pw=w_eb_tracklt], vce(cluster codice_scuola)
estimates store M1_read
estimates restore M1_read
scalar b1 = _b[1.track_lt]

* [MATH]
reg Zmat_g10 i.track_lt if miss_lt==0, vce(cluster codice_scuola)
estimates store M0_math
estimates restore M0_math
scalar b0 = _b[1.track_lt]
reg Zmat_g10 i.track_lt if miss_lt==0 [pw=w_eb_tracklt], vce(cluster codice_scuola)
estimates store M1_math
estimates restore M1_math
scalar b1 = _b[1.track_lt]

dis b0 - b1
// absolute difference among coefficients (selection effect)
// 0.486 (ita); 0.397 (math)
dis ((b0 - b1) / b0) * 100
// % due to selection: 67.74% (ita); 54.69% (math)
dis (b1 / b0) * 100
// % remaining after selection: 32.25% (ita); 45.30% (math)

********************************************************************************

* ANALYSIS 1.2: including mediators in the models

* --------------------

* GLOBAL of MEDIATORS for analysis section

// 1.1 Peer Composition: classroom average ESCS and ability
global composition_read "escs_Cl all_share_Zita_g8"
global composition_math "escs_Cl all_share_Zmat_g8"

// 1.2 School Climate: school-level (or aggregated) variables
global climate "Z_behaveclim Z_disclima"

// 2. Teachers Support, Instructional Quality, and Pedagogy: school-level (or aggregated) variables
global pedagogy "Z_teachsup Z_clsman Z_adaptivity Z_studrel Z_instenjoy unresp"

// 3. School Resources and Organizational Policies: school variables
// AGGIUNTO CLSIZE
global resources "Z_matres clsize Z_quality Z_cultact Z_abilitygroup Z_extrahours"

* --------------------

* treatment "Lyceum vs Technical", i.track_lt

* M0, not accounting for selection [ITA]
reg Zita_g10 i.track_lt if miss_lt==0, vce(cluster codice_scuola)
estimates store M0_read
* M1, accounting for selection & including additional controls [ITA]
reg Zita_g10 i.track_lt escs i.female i.mig4 Zita_g8 if miss_lt==0 [pw=w_eb_tracklt], vce(cluster codice_scuola)
estimates store M1_read
* M2, including mediators [ITA]
reg Zita_g10 i.track_lt $composition_read $climate $pedagogy $resources escs i.female i.mig4 Zita_g8 if miss_lt==0 [pw=w_eb_tracklt], vce(cluster codice_scuola)
estimates store M2_read

coefplot M0_read M1_read M2_read, ///
    keep(1.track_lt) vertical ///
    yline(0, lpattern(dash) lcolor(gs8)) ///
    scheme(s1mono) ///
    title("Language") name(coef_read)

* --------------------

* M0, not accounting for selection [MATH]
reg Zmat_g10 i.track_lt if miss_lt==0, vce(cluster codice_scuola)
estimates store M0_math
* M1, accounting for selection & including additional controls [MATH]
reg Zmat_g10 i.track_lt escs i.female i.mig4 Zmat_g8 if miss_lt==0 [pw=w_eb_tracklt], vce(cluster codice_scuola)
estimates store M1_math
* M2.2, including mediators [MATH]
reg Zmat_g10 i.track_lt $composition_math $climate $pedagogy $resources escs i.female i.mig4 Zmat_g8 if miss_lt==0 [pw=w_eb_tracklt], vce(cluster codice_scuola)
estimates store M2_math

coefplot M0_math M1_math M2_math, ///
    keep(1.track_lt) vertical ///
	yline(0, lpattern(dash) lcolor(gs8)) ///
    scheme(s1mono) ///
    title("Mathematics") name(coef_math)

***

grc1leg2 coef_read coef_math, ///
    cols(2) ///
    legendfrom(coef_read)

* --------------------

* summary of models with statistical significance

esttab M0_read M1_read M2_read, ///
    b(%9.3f) se(%9.3f) ///
    star(* 0.10 ** 0.05 *** 0.01) ///
    stats(N, labels("N")) ///
    label

esttab M0_math M1_math M2_math, ///
    b(%9.3f) se(%9.3f) ///
    star(* 0.10 ** 0.05 *** 0.01) ///
    stats(N, labels("N")) ///
    label

***
log close
***

* ------------------------------------------------------------------------------

* M2, standardized coefficients of mediators [ITA]
reg Zita_g10 i.track_lt $composition_ita $climate $pedagogy $resources if miss_lt==0 [pw=w_eb_tracklt], robust beta
estimates store ZM2_read
* M2, standardized coefficients of mediators [MATH]
reg Zmat_g10 i.track_lt $composition_math $climate $pedagogy $resources if miss_lt==0 [pw=w_eb_tracklt], robust beta
estimates store ZM2_math

* --------------------

* summary of models without statistical significance

est table ZM2_read ZM2_math, b(%9.3f)

* ------------------------------------------------------------------------------

* measuring the degree of unbalance

balanceplot $composition_ita $composition_math $climate $pedagogy $resources, group(track_lt) table

********************************************************************************

tabstat ///
    Zita_g10 ///
    Zmat_g10 ///
    Zita_g5 ///
    Zmat_g5 ///
    Zita_g8 ///
    Zmat_g8 ///
    escs ///
    siblings_g5 ///
    italike_g5 Zmatlike_g5 ///
	dilig_g5 ///
	extmot_g5 ///
	anxiety_g5 ///
    if miss_lt==0, ///
    stat(mean sd n)
	
tabstat ///
    Zita_g10 ///
    Zmat_g10 ///
    Zita_g5 ///
    Zmat_g5 ///
    Zita_g8 ///
    Zmat_g8 ///
    escs ///
    siblings_g5 ///
    italike_g5 Zmatlike_g5 ///
	dilig_g5 ///
	extmot_g5 ///
	anxiety_g5 ///
    if miss_lt==0, ///
    by(track_lt) ///
    stat(mean sd n)
	
tab female track_lt if miss_lt==0, col
tab mig4 track_lt if miss_lt==0, col
tab area5_g5 track_lt if miss_lt==0, col
tab area5_g8 track_lt if miss_lt==0, col
tab status_g8 track_lt if miss_lt==0, col

***

tabstat ///
    behaveclim ///
    disclima ///
    teachsup ///
    clsman ///
    adaptivity ///
    studrel ///
    instenjoy ///
    unresp ///
    matres ///
    clsize ///
    quality ///
    cultact ///
    abilitygroup ///
    extrahours ///
    escs_Sc ///
    escs_Cl ///
	all_share_Zita_g8 all_share_Zmat_g8 ///
    if miss_lt==0, ///
    statistics(mean sd n) ///
    columns(statistics)
	
tabstat ///
    behaveclim ///
    disclima ///
    teachsup ///
    clsman ///
    adaptivity ///
    studrel ///
    instenjoy ///
    unresp ///
    matres ///
    clsize ///
    quality ///
    cultact ///
    abilitygroup ///
    extrahours ///
    escs_Sc ///
    escs_Cl ///
	all_share_Zita_g8 all_share_Zmat_g8 ///
    if miss_lt==0, ///
    statistics(mean sd n) ///
    columns(statistics) ///
    by(track_lt)
	
* °°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°

tempfile descriptives
tempname handle

postfile `handle' ///
    str30 variable ///
    mean_technical sd_technical n_technical ///
    mean_lyceum sd_lyceum n_lyceum ///
    smd tstat pvalue ///
    using `descriptives', replace

local vars ///
    behaveclim disclima teachsup clsman ///
    adaptivity studrel instenjoy unresp ///
    matres clsize quality cultact abilitygroup extrahours ///
    escs_Sc escs_Cl ///
    all_share_Zita_g8 all_share_Zmat_g8

foreach v of local vars {

    quietly summarize `v' if track_lt==0 & miss_lt==0
    local m0  = r(mean)
    local sd0 = r(sd)
    local n0  = r(N)

    quietly summarize `v' if track_lt==1 & miss_lt==0
    local m1  = r(mean)
    local sd1 = r(sd)
    local n1  = r(N)

    * Pooled SD
    local sdpool = sqrt( ///
        ((`n0'-1)*`sd0'^2 + (`n1'-1)*`sd1'^2) / ///
        (`n0'+`n1'-2) )

    * SMD: Lyceum - Technical
    local smd = (`m1'-`m0') / `sdpool'

    * Welch's t-test
    quietly ttest `v' if miss_lt==0, ///
        by(track_lt) unequal

    local tstat = -r(t)
    local pvalue = r(p)

    post `handle' ///
        ("`v'") ///
        (`m0') (`sd0') (`n0') ///
        (`m1') (`sd1') (`n1') ///
        (`smd') (`tstat') (`pvalue')
}

postclose `handle'

preserve
use `descriptives', clear

format mean_technical sd_technical ///
       mean_lyceum sd_lyceum smd tstat %9.3f

format pvalue %9.4f

list, noobs clean

restore

********************************************************************************
********************************************************************************

**# 1

***
u "$wdata/analysis_panel_main.dta", clear
gen track_oax = 1 - track_lt
label define track_oax 0 "Lyceum" 1 "Technical", replace
label values track_oax track_oax
***

* INCLUDING AVERAGE CLASSROOM ESCS (you can change it by substituting it with escs_Sc - average school ESCS)

* ------------------------------------------------------------------------------
* KOB DECOMPOSITION [READING + MATHEMATICS]
* SCHOOL LEVEL CONSTRUCTS BY BLOCKS
* Stacked dataset + twoway by(outcome)
* ------------------------------------------------------------------------------

* --------------------
* READING
* --------------------

oaxaca Zita_g10 ///
    (composition: escs_Cl) ///
    (climate: Z_behaveclim ///
        Z_disclima) ///
    (pedagogy: Z_teachsup ///
        Z_clsman ///
        Z_adaptivity ///
        Z_studrel ///
        Z_instenjoy ///
        unresp) ///
    (resources: Z_matres ///
        clsize ///
        Z_quality ///
        Z_cultact ///
        Z_abilitygroup ///
        Z_extrahours) ///
    [pw=w_eb_tracklt] if miss_lt==0, by(track_oax) pooled

est store oax_read_blocks

global LIST "composition climate pedagogy resources"

foreach X in $LIST {
    est restore oax_read_blocks

    nlcom _b[explained:`X'] / _b[overall:difference] * 100, post

    parmest, saving("$wdata/oax_read_block_`X'.dta", replace)
}

use "$wdata/oax_read_block_composition.dta", clear

append using "$wdata/oax_read_block_climate.dta"
append using "$wdata/oax_read_block_pedagogy.dta"
append using "$wdata/oax_read_block_resources.dta"

gen x = _n
gen outcome = 1

save "$wdata/oax_read_blocks.dta", replace

***
u "$wdata/analysis_panel_robustness.dta", clear
gen track_oax = 1 - track_lt
label define track_oax 0 "Lyceum" 1 "Technical", replace
label values track_oax track_oax
***

* --------------------
* MATHEMATICS
* --------------------

oaxaca Zmat_g10 ///
    (composition: escs_Cl) ///
    (climate: Z_behaveclim ///
        Z_disclima) ///
    (pedagogy: Z_teachsup ///
        Z_clsman ///
        Z_adaptivity ///
        Z_studrel ///
        Z_instenjoy ///
        unresp) ///
    (resources: Z_matres ///
        clsize ///
        Z_quality ///
        Z_cultact ///
        Z_abilitygroup ///
        Z_extrahours) ///
    [pw=w_eb_tracklt] if miss_lt==0, by(track_oax) pooled

est store oax_mat_blocks

global LIST "composition climate pedagogy resources"

foreach X in $LIST {
    est restore oax_mat_blocks

    nlcom _b[explained:`X'] / _b[overall:difference] * 100, post

    parmest, saving("$wdata/oax_mat_block_`X'.dta", replace)
}

use "$wdata/oax_mat_block_composition.dta", clear

append using "$wdata/oax_mat_block_climate.dta"
append using "$wdata/oax_mat_block_pedagogy.dta"
append using "$wdata/oax_mat_block_resources.dta"

gen x = _n
gen outcome = 2

save "$wdata/oax_mat_blocks.dta", replace

* --------------------
* STACK READING + MATHEMATICS
* --------------------

use "$wdata/oax_read_blocks.dta", clear
append using "$wdata/oax_mat_blocks.dta"

lab def x ///
    1 "School composition" ///
    2 "School climate" ///
    3 "School pedagogy" ///
    4 "School resources", replace

lab val x x

lab def outcome ///
    1 "Language" ///
    2 "Mathematics", replace

lab val outcome outcome

gen double estimate2 = estimate
replace estimate2 = round(estimate2, 0.01)
format estimate2 %9.2f

gen scval = _n
labmask scval, val(estimate2)

save "$wdata/oax_blocks_stacked.dta", replace

* --------------------
* GRAPH
* --------------------

use "$wdata/oax_blocks_stacked.dta", clear

twoway ///
    (rspike min95 max95 x, horizontal lc(gs5)) ///
    (scatter x estimate, ///
        msize(large) ///
        mfc(gs5) ///
        mlc(gs5) ///
        msymbol(o)), ///
    by(outcome, ///
        cols(2) ///
        note("") ///
        legend(off)) ///
    ylab(1(1)4, valuelab angle(0)) ///
    ytitle("") ///
    xtitle("% explained") ///
    xlab(0(25)100, grid glpattern(dash)) ///
    xscale(range(-25 100)) ///
    xline(0, lcolor(cranberry)) ///
    scheme(s1mono) ///
    legend(off) ///
    scale(1.2) ///
    name(blocks_by_outcome, replace)

***
u "$wdata/analysis_panel_main.dta", clear
gen track_oax = 1 - track_lt
label define track_oax 0 "Lyceum" 1 "Technical", replace
label values track_oax track_oax
***

* ------------------------------------------------------------------------------
* KOB DECOMPOSITION [READING + MATHEMATICS]
* SCHOOL LEVEL CONSTRUCTS
* Stacked dataset + twoway by(outcome)
* ------------------------------------------------------------------------------

* --------------------
* READING
* --------------------

oaxaca Zita_g10 ///
	escs_Cl ///
    Z_behaveclim ///
    Z_disclima ///
    Z_teachsup ///
    Z_clsman ///
    Z_adaptivity ///
    Z_studrel ///
    Z_instenjoy ///
    unresp ///
    Z_matres ///
    clsize ///
    Z_quality ///
    Z_cultact ///
    Z_abilitygroup ///
    Z_extrahours ///
    [pw=w_eb_tracklt] if miss_lt==0, by(track_oax) pooled

est store oax_read_schoolfull

global LIST "escs_Cl Z_behaveclim Z_disclima Z_teachsup Z_clsman Z_adaptivity Z_studrel Z_instenjoy unresp Z_matres clsize Z_quality Z_cultact Z_abilitygroup Z_extrahours"

foreach X in $LIST {
    est restore oax_read_schoolfull

    nlcom _b[explained:`X'] / _b[overall:difference] * 100, post

    parmest, saving("$wdata/oax_read_`X'.dta", replace)
}

use "$wdata/oax_read_escs_Cl.dta", clear

append using "$wdata/oax_read_Z_behaveclim.dta"
append using "$wdata/oax_read_Z_disclima.dta"
append using "$wdata/oax_read_Z_teachsup.dta"
append using "$wdata/oax_read_Z_clsman.dta"
append using "$wdata/oax_read_Z_adaptivity.dta"
append using "$wdata/oax_read_Z_studrel.dta"
append using "$wdata/oax_read_Z_instenjoy.dta"
append using "$wdata/oax_read_unresp.dta"
append using "$wdata/oax_read_Z_matres.dta"
append using "$wdata/oax_read_clsize.dta"
append using "$wdata/oax_read_Z_quality.dta"
append using "$wdata/oax_read_Z_cultact.dta"
append using "$wdata/oax_read_Z_abilitygroup.dta"
append using "$wdata/oax_read_Z_extrahours.dta"

gen x = _n
gen outcome = 1

save "$wdata/oax_read_schoolfull.dta", replace

***
u "$wdata/analysis_panel_main.dta", clear
gen track_oax = 1 - track_lt
label define track_oax 0 "Lyceum" 1 "Technical", replace
label values track_oax track_oax
***

* --------------------
* MATHEMATICS
* --------------------

oaxaca Zmat_g10 ///
    escs_Cl ///
    Z_behaveclim ///
    Z_disclima ///
    Z_teachsup ///
    Z_clsman ///
    Z_adaptivity ///
    Z_studrel ///
    Z_instenjoy ///
    unresp ///
    Z_matres ///
    clsize ///
    Z_quality ///
    Z_cultact ///
    Z_abilitygroup ///
    Z_extrahours ///
    [pw=w_eb_tracklt] if miss_lt==0, by(track_oax) pooled

est store oax_mat_schoolfull

global LIST "escs_Cl Z_behaveclim Z_disclima Z_teachsup Z_clsman Z_adaptivity Z_studrel Z_instenjoy unresp Z_matres clsize Z_quality Z_cultact Z_abilitygroup Z_extrahours"

foreach X in $LIST {
    est restore oax_mat_schoolfull

    nlcom _b[explained:`X'] / _b[overall:difference] * 100, post

    parmest, saving("$wdata/oax_mat_`X'.dta", replace)
}

use "$wdata/oax_mat_escs_Cl.dta", clear

append using "$wdata/oax_mat_Z_behaveclim.dta"
append using "$wdata/oax_mat_Z_disclima.dta"
append using "$wdata/oax_mat_Z_teachsup.dta"
append using "$wdata/oax_mat_Z_clsman.dta"
append using "$wdata/oax_mat_Z_adaptivity.dta"
append using "$wdata/oax_mat_Z_studrel.dta"
append using "$wdata/oax_mat_Z_instenjoy.dta"
append using "$wdata/oax_mat_unresp.dta"
append using "$wdata/oax_mat_Z_matres.dta"
append using "$wdata/oax_mat_clsize.dta"
append using "$wdata/oax_mat_Z_quality.dta"
append using "$wdata/oax_mat_Z_cultact.dta"
append using "$wdata/oax_mat_Z_abilitygroup.dta"
append using "$wdata/oax_mat_Z_extrahours.dta"

gen x = _n
gen outcome = 2

save "$wdata/oax_mat_schoolfull.dta", replace

* --------------------
* STACK READING + MATHEMATICS
* --------------------

use "$wdata/oax_read_schoolfull.dta", clear
append using "$wdata/oax_mat_schoolfull.dta"

lab def x ///
	1 "Average classroom ESCS" ///
    2 "Challenging behavioural climate" ///
    3 "Positive disciplinary climate" ///
    4 "Low teacher support" ///
    5 "Effective classroom management" ///
    6 "Instructional adaptivity" ///
    7 "Positive student-teacher relations" ///
    8 "Teacher enthusiasm" ///
    9 "Unresponsive teaching" ///
    10 "Material resources" ///
    11 "Class size" ///
    12 "Quality assurance" ///
    13 "Cultural activities" ///
    14 "Ability grouping" ///
    15 "Extra-hours", replace

lab val x x

lab def outcome ///
    1 "Language" ///
    2 "Mathematics", replace

lab val outcome outcome

gen double estimate2 = estimate
replace estimate2 = round(estimate2, 0.01)
format estimate2 %9.2f

gen scval = _n
labmask scval, val(estimate2)

save "$wdata/oax_schoolfull_stacked.dta", replace

* --------------------
* GRAPH
* --------------------

use "$wdata/oax_schoolfull_stacked.dta", clear

twoway ///
    (rspike min95 max95 x, horizontal lc(gs5)) ///
    (scatter x estimate, ///
        msize(large) ///
        mfc(gs5) ///
        mlc(gs5) ///
        msymbol(o)), ///
    by(outcome, ///
        cols(2) ///
        note("") ///
        legend(off)) ///
    ylab(1(1)15, valuelab angle(0) labsize(small)) ///
    ytitle("") ///
    xtitle("% explained") ///
    xlab(0(25)100, grid glpattern(dash)) ///
    xscale(range(-25 100)) ///
    xline(0, lcolor(cranberry)) ///
    scheme(s1mono) ///
    legend(off) ///
    scale(1.2) ///
    name(schoolfull_by_outcome, replace)
	
***
gr drop _all
***

* ------------------------------------------------------------------------------

twoway ///
    (kdensity escs_Cl if track_lt == 1 & miss_lt == 0, ///
        lwidth(medthick)) ///
    (kdensity escs_Cl if track_lt == 0 & miss_lt == 0, ///
        lpattern(dash) lwidth(medthick)), ///
    legend(order(1 "Lyceum" 2 "Technical") ///
           cols(2) ///
           position(12) ///
           ring(0)) ///
    xtitle("Average classroom ESCS") ///
    ytitle("Kernel density") ///
    title("") ///
    graphregion(color(white)) ///
    plotregion(color(white))

tabstat escs_Cl [aw=w_eb_tracklt] if miss_lt == 0, ///
    by(track_lt) ///
    stat(mean sd p25 p50 p75 min max n)
	
* ------------------------------------------------------------------------------

**# 2

global review_03 "$project_root/output"
log using "$review_03/analysis_results_part_2.log"

* CONTROLLING FOR SOCIAL BACKGROUND, GENDER, MIGRATION STATUS, and PRIOR ABILITY | EB weights |

***
u "$wdata/analysis_panel_main.dta", clear
gen track_oax = 1 - track_lt
label define track_oax 0 "Lyceum" 1 "Technical", replace
label values track_oax track_oax

tab mig4, gen(mig_)
fre mig_*
***

* INCLUDING AVERAGE CLASSROOM ESCS and CLASSROOM AVERAGE PRIOR ABILITY

* ------------------------------------------------------------------------------
* KOB DECOMPOSITION [READING + MATHEMATICS]
* OVERALL SHARE ACCOUNTED BY SCHOOL LEVEL MEDIATORS
* ------------------------------------------------------------------------------

* --------------------
* READING
* --------------------

global mediators_read "escs_Cl all_share_Zita_g8 Z_behaveclim Z_disclima Z_teachsup Z_clsman Z_adaptivity Z_studrel Z_instenjoy unresp Z_matres clsize Z_quality Z_cultact Z_abilitygroup Z_extrahours"

oaxaca Zita_g10 $mediators_read ///
		escs ///
		female ///
		mig_2 ///
		mig_3 ///
		mig_4 ///
		Zita_g8 ///
    [pw=w_eb_tracklt] if miss_lt==0, by(track_oax) pooled

est store oax_read

est restore oax_read
nlcom 100*_b[overall:explained] / _b[overall:difference] // 126.178%

* --------------------
* MATHEMATICS
* --------------------

global mediators_math "escs_Cl all_share_Zmat_g8 Z_behaveclim Z_disclima Z_teachsup Z_clsman Z_adaptivity Z_studrel Z_instenjoy unresp Z_matres clsize Z_quality Z_cultact Z_abilitygroup Z_extrahours"

oaxaca Zmat_g10 $mediators_math ///
		escs ///
		female ///
		mig_2 ///
		mig_3 ///
		mig_4 ///
		Zmat_g8 ///
    [pw=w_eb_tracklt] if miss_lt==0, by(track_oax) pooled

est store oax_mat

est restore oax_mat
nlcom 100*_b[overall:explained] / _b[overall:difference] // 111.5912%

* ------------------------------------------------------------------------------
* KOB DECOMPOSITION [READING + MATHEMATICS]
* SCHOOL LEVEL CONSTRUCTS BY BLOCKS OF MEDIATORS
* Stacked dataset + twoway by(outcome)
* ------------------------------------------------------------------------------

* --------------------
* READING
* --------------------

oaxaca Zita_g10 ///
    (composition: escs_Cl all_share_Zita_g8) ///
    (climate: Z_behaveclim ///
        Z_disclima) ///
    (pedagogy: Z_teachsup ///
        Z_clsman ///
        Z_adaptivity ///
        Z_studrel ///
        Z_instenjoy ///
        unresp) ///
    (resources: Z_matres ///
        clsize ///
        Z_quality ///
        Z_cultact ///
        Z_abilitygroup ///
        Z_extrahours) ///
		escs ///
		female ///
		mig_2 ///
		mig_3 ///
		mig_4 ///
		Zita_g8 ///
    [pw=w_eb_tracklt] if miss_lt==0, by(track_oax) pooled

est store oax_read_blocks

global LIST "composition climate pedagogy resources"

foreach X in $LIST {
    est restore oax_read_blocks

    nlcom _b[explained:`X'] / _b[overall:difference] * 100, post

    parmest, saving("$wdata/oax_read_block_`X'.dta", replace)
}

use "$wdata/oax_read_block_composition.dta", clear

append using "$wdata/oax_read_block_climate.dta"
append using "$wdata/oax_read_block_pedagogy.dta"
append using "$wdata/oax_read_block_resources.dta"

gen x = _n
gen outcome = 1

save "$wdata/oax_read_blocks.dta", replace

***
u "$wdata/analysis_panel_main.dta", clear
gen track_oax = 1 - track_lt
label define track_oax 0 "Lyceum" 1 "Technical", replace
label values track_oax track_oax

tab mig4, gen(mig_)
fre mig_*
***

* --------------------
* MATHEMATICS
* --------------------

oaxaca Zmat_g10 ///
    (composition: escs_Cl all_share_Zmat_g8) ///
    (climate: Z_behaveclim ///
        Z_disclima) ///
    (pedagogy: Z_teachsup ///
        Z_clsman ///
        Z_adaptivity ///
        Z_studrel ///
        Z_instenjoy ///
        unresp) ///
    (resources: Z_matres ///
        clsize ///
        Z_quality ///
        Z_cultact ///
        Z_abilitygroup ///
        Z_extrahours) ///
		escs ///
		female ///
		mig_2 ///
		mig_3 ///
		mig_4 ///
		Zmat_g8 ///
    [pw=w_eb_tracklt] if miss_lt==0, by(track_oax) pooled

est store oax_mat_blocks

global LIST "composition climate pedagogy resources"

foreach X in $LIST {
    est restore oax_mat_blocks

    nlcom _b[explained:`X'] / _b[overall:difference] * 100, post

    parmest, saving("$wdata/oax_mat_block_`X'.dta", replace)
}

use "$wdata/oax_mat_block_composition.dta", clear

append using "$wdata/oax_mat_block_climate.dta"
append using "$wdata/oax_mat_block_pedagogy.dta"
append using "$wdata/oax_mat_block_resources.dta"

gen x = _n
gen outcome = 2

save "$wdata/oax_mat_blocks.dta", replace

* --------------------
* STACK READING + MATHEMATICS
* --------------------

use "$wdata/oax_read_blocks.dta", clear
append using "$wdata/oax_mat_blocks.dta"

lab def x ///
    1 "School composition" ///
    2 "School climate" ///
    3 "School pedagogy" ///
    4 "School resources", replace

lab val x x

lab def outcome ///
    1 "Language" ///
    2 "Mathematics", replace

lab val outcome outcome

gen double estimate2 = estimate
replace estimate2 = round(estimate2, 0.01)
format estimate2 %9.2f

gen scval = _n
labmask scval, val(estimate2)

save "$wdata/oax_blocks_stacked.dta", replace

* --------------------
* GRAPH
* --------------------

use "$wdata/oax_blocks_stacked.dta", clear

twoway ///
    (rspike min95 max95 x, horizontal lc(gs5)) ///
    (scatter x estimate, ///
        msize(large) ///
        mfc(gs5) ///
        mlc(gs5) ///
        msymbol(o)), ///
    by(outcome, ///
        cols(2) ///
        note("") ///
        legend(off)) ///
    ylab(1(1)4, valuelab angle(0)) ///
    ytitle("") ///
    xtitle("% explained") ///
    xlab(0(25)100, grid glpattern(dash)) ///
    xscale(range(-25 100)) ///
    xline(0, lcolor(cranberry)) ///
    scheme(s1mono) ///
    legend(off) ///
    scale(1.2) ///
    name(blocks_by_outcome, replace)
	
***
u "$wdata/analysis_panel_main.dta", clear
gen track_oax = 1 - track_lt
label define track_oax 0 "Lyceum" 1 "Technical", replace
label values track_oax track_oax

tab mig4, gen(mig_)
fre mig_*
***

* ------------------------------------------------------------------------------
* KOB DECOMPOSITION [READING + MATHEMATICS]
* SCHOOL LEVEL CONSTRUCTS - DETAILED DECOMPOSITION
* Stacked dataset + twoway by(outcome)
* ------------------------------------------------------------------------------

* --------------------
* READING
* --------------------

oaxaca Zita_g10 ///
    escs_Cl ///
	all_share_Zita_g8 ///
    Z_behaveclim ///
    Z_disclima ///
    Z_teachsup ///
    Z_clsman ///
    Z_adaptivity ///
    Z_studrel ///
    Z_instenjoy ///
    unresp ///
    Z_matres ///
    clsize ///
    Z_quality ///
    Z_cultact ///
    Z_abilitygroup ///
    Z_extrahours ///
	escs ///
    female ///
    mig_2 ///
	mig_3 ///
	mig_4 ///
	Zita_g8 ///
    [pw=w_eb_tracklt] if miss_lt==0, by(track_oax) pooled
	
est store oax_read_schoolfull

global LIST "escs_Cl all_share_Zita_g8 Z_behaveclim Z_disclima Z_teachsup Z_clsman Z_adaptivity Z_studrel Z_instenjoy unresp Z_matres clsize Z_quality Z_cultact Z_abilitygroup Z_extrahours"

foreach X in $LIST {
    est restore oax_read_schoolfull

    nlcom _b[explained:`X'] / _b[overall:difference] * 100, post

    parmest, saving("$wdata/oax_read_`X'.dta", replace)
}

use "$wdata/oax_read_escs_Cl.dta", clear

append using "$wdata/oax_read_all_share_Zita_g8.dta"
append using "$wdata/oax_read_Z_behaveclim.dta"
append using "$wdata/oax_read_Z_disclima.dta"
append using "$wdata/oax_read_Z_teachsup.dta"
append using "$wdata/oax_read_Z_clsman.dta"
append using "$wdata/oax_read_Z_adaptivity.dta"
append using "$wdata/oax_read_Z_studrel.dta"
append using "$wdata/oax_read_Z_instenjoy.dta"
append using "$wdata/oax_read_unresp.dta"
append using "$wdata/oax_read_Z_matres.dta"
append using "$wdata/oax_read_clsize.dta"
append using "$wdata/oax_read_Z_quality.dta"
append using "$wdata/oax_read_Z_cultact.dta"
append using "$wdata/oax_read_Z_abilitygroup.dta"
append using "$wdata/oax_read_Z_extrahours.dta"

gen x = _n
gen outcome = 1

save "$wdata/oax_read_schoolfull.dta", replace

***
u "$wdata/analysis_panel_main.dta", clear
gen track_oax = 1 - track_lt
label define track_oax 0 "Lyceum" 1 "Technical", replace
label values track_oax track_oax

tab mig4, gen(mig_)
fre mig_*
***

* --------------------
* MATHEMATICS
* --------------------

oaxaca Zmat_g10 ///
    escs_Cl ///
	all_share_Zmat_g8 ///
    Z_behaveclim ///
    Z_disclima ///
    Z_teachsup ///
    Z_clsman ///
    Z_adaptivity ///
    Z_studrel ///
    Z_instenjoy ///
    unresp ///
    Z_matres ///
    clsize ///
    Z_quality ///
    Z_cultact ///
    Z_abilitygroup ///
    Z_extrahours ///
	escs ///
    female ///
    mig_2 ///
	mig_3 ///
	mig_4 ///
	Zmat_g8 ///
    [pw=w_eb_tracklt] if miss_lt==0, by(track_oax) pooled

est store oax_mat_schoolfull

global LIST "escs_Cl all_share_Zmat_g8 Z_behaveclim Z_disclima Z_teachsup Z_clsman Z_adaptivity Z_studrel Z_instenjoy unresp Z_matres clsize Z_quality Z_cultact Z_abilitygroup Z_extrahours"

foreach X in $LIST {
    est restore oax_mat_schoolfull

    nlcom _b[explained:`X'] / _b[overall:difference] * 100, post

    parmest, saving("$wdata/oax_mat_`X'.dta", replace)
}

use "$wdata/oax_mat_escs_Cl.dta", clear

append using "$wdata/oax_mat_all_share_Zmat_g8.dta"
append using "$wdata/oax_mat_Z_behaveclim.dta"
append using "$wdata/oax_mat_Z_disclima.dta"
append using "$wdata/oax_mat_Z_teachsup.dta"
append using "$wdata/oax_mat_Z_clsman.dta"
append using "$wdata/oax_mat_Z_adaptivity.dta"
append using "$wdata/oax_mat_Z_studrel.dta"
append using "$wdata/oax_mat_Z_instenjoy.dta"
append using "$wdata/oax_mat_unresp.dta"
append using "$wdata/oax_mat_Z_matres.dta"
append using "$wdata/oax_mat_clsize.dta"
append using "$wdata/oax_mat_Z_quality.dta"
append using "$wdata/oax_mat_Z_cultact.dta"
append using "$wdata/oax_mat_Z_abilitygroup.dta"
append using "$wdata/oax_mat_Z_extrahours.dta"

gen x = _n
gen outcome = 2

save "$wdata/oax_mat_schoolfull.dta", replace

* --------------------
* STACK READING + MATHEMATICS
* --------------------

use "$wdata/oax_read_schoolfull.dta", clear
append using "$wdata/oax_mat_schoolfull.dta"

lab def x ///
	1 "Classroom average ESCS" ///
	2 "Classroom average prior ability" ///
    3 "Challenging behavioural climate" ///
    4 "Positive disciplinary climate" ///
    5 "Low teacher support" ///
    6 "Effective classroom management" ///
    7 "Instructional adaptivity" ///
    8 "Positive student-teacher relations" ///
    9 "Teacher enthusiasm" ///
    10 "Unresponsive teaching" ///
    11 "Material resources" ///
    12 "Class size" ///
    13 "Quality assurance" ///
    14 "Cultural activities" ///
    15 "Ability grouping" ///
    16 "Extra-hours", replace

lab val x x

lab def outcome ///
    1 "Language" ///
    2 "Mathematics", replace

lab val outcome outcome

gen double estimate2 = estimate
replace estimate2 = round(estimate2, 0.01)
format estimate2 %9.2f

gen scval = _n
labmask scval, val(estimate2)

save "$wdata/oax_schoolfull_stacked.dta", replace

* --------------------
* GRAPH
* --------------------

use "$wdata/oax_schoolfull_stacked.dta", clear

twoway ///
    (rspike min95 max95 x, horizontal lc(gs5)) ///
    (scatter x estimate, ///
        msize(large) ///
        mfc(gs5) ///
        mlc(gs5) ///
        msymbol(o)), ///
    by(outcome, ///
        cols(2) ///
        note("") ///
        legend(off)) ///
    ylab(1(1)16, valuelab angle(0) labsize(small)) ///
    ytitle("") ///
    xtitle("% explained") ///
    xlab(0(25)100, grid glpattern(dash)) ///
    xscale(range(-25 100)) ///
    xline(0, lcolor(cranberry)) ///
    scheme(s1mono) ///
    legend(off) ///
    scale(1.2) ///
    name(schoolfull_by_outcome, replace)

***
log close
***
gr drop _all
***

********************************************************************************
********************************************************************************

