# Replication code

This repository contains the Stata analysis code for the published article:

Sbalchiero, E., Balzaretti, F., Fedeli, E., & Triventi, M. (2026). *Track placement, school environments, and achievement gaps: identifying the drivers of the academic track advantage in Italy*. *Large-scale Assessments in Education*, 14, 58. https://doi.org/10.1186/s40536-026-00329-3

## Contents

- `analysis_lsae.do` — analysis script for the article.
- `.gitignore` — excludes local datasets, logs, and generated outputs.

## Data

No datasets, student-level records, or data-management and merge scripts are included. The analysis script expects authorised, analysis-ready input files named `analysis_panel_main.dta` and `analysis_panel_robustness.dta` in a local `working` folder. Access to the underlying INVALSI-linked data is restricted and must be obtained separately through the relevant authorisation process.

## Running the analysis

1. Use StataNow 19.5 or later.
2. Create local `working` and `output` folders.
3. Place the authorised input files in `working`.
4. In `analysis_lsae.do`, set `global project_root` to the local project folder.
5. Install the user-written Stata commands used by the script: `balanceplot`, `coefplot`, `esttab`, `fre`, `grc1leg2`, `labmask`, `oaxaca`, and `parmest`.
6. Run the do-file from top to bottom.

The script writes intermediate Stata files to `working` and logs to `output`. Those files are generated locally and are not part of this repository.

## Citation and reuse

Please cite the article above when referring to or using the analysis. No separate code licence is provided in this repository; contact the authors about reuse permissions.
