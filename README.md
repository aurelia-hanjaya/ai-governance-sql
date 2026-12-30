# How does AI regulation get through the U.S. Congress?
PostgreSQL project analysing 1,252 AI laws, policies and standards from the AGORA dataset, with a focus on careful data checking.

## Headline finding
**Of 196 enacted U.S. federal AI measures in AGORA, 189 (96%) passed inside a larger law.** Only 7 were in bills of their own.
| Route into law | Measures | Share |
|---|---|---|
| National Defense Authorization Act (NDAA) | 151 | 77% |
| Another large package | 38 | 19% |
| Its own bill | 7 | 4% |

## Second finding
**None of the 180 themed measures that passed inside a larger law carry penalties, against 17% (54 of 312) of defunct bills.** Penalties here means civil liability, criminal liability, fines or imprisonment.
What passes tends to study and support instead: 67% of themed NDAA measures involve a government study or report.
Both findings hold after checking for unreviewed machine output. This is a pattern, not proof that penalties cause bills to fail.

**Why it matters:** anyone tracking only standalone AI bills would miss most of the federal AI rules that take effect. The annual defence bill is the main one to watch.
## Status
- [x] Schema design, cleaning, loading and quality checks
- [x] Classification of federal measures by route
- [x] Theme and sensitivity analysis

## How to run it
1. Create a PostgreSQL database.
2. Run `sql/01_staging.sql`.
3. Download AGORA v1.36.0 from the link below, and import its four CSV files into the `staging` tables. Use UTF-8 and keep blanks as empty text.
4. Run scripts `02` to `09` in order.

| Script | Purpose |
|---|---|
| `01_staging.sql` | Tables for the raw data |
| `02_schema.sql` | Clean, linked tables with keys and rules |
| `03_clean_load.sql` | Cleans the data and loads it into `core` |
| `04_quality_checks.sql` | Tests the load and counts known data issues |
| `05_federal_measures.sql` | Classifies federal measures by route into law |
| `06_coverage.sql` | Counts documents by jurisdiction and status |
| `07_routes.sql` | Shows how federal measures become law |
| `08_themes.sql` | Compares themes and penalties by route |
| `09_sensitivity.sql` | Tests the findings without flagged records |

## Database design
The four source files become eight linked tables. Tags and collections were stored as lists inside single cells, so each has its own linking table.
- **Main tables:** `authorities`, `collections`, `tags`, `documents`, `segments`
- **Linking tables:** `document_collections`, `document_tags`, `segment_tags`

## Data cleaning log
### Changes made
| Issue | Rows affected | Decision |
|---|---|---|
| Blank values stored as empty text | Not counted | Converted to NULL |
| Dates stored as text | All documents | Converted to date type |
| Several tags or collections in one cell | Tags and Collections columns | Split on semicolons into linking tables |
| Segments whose parent document is missing from the source file | 110 of 11,092 (1.0%) | Left out of `core`, because their law, status and date are unknown |
| NDAA provisions not labelled as U.S. federal laws | 23 of 148 | Treated as federal |
| NDAA provisions missing the NDAA label | 3 (IDs 14, 25, 150) | Reclassified as NDAA after checking their parent law |
| Enacted federal measures outside the NDAA | 45 | Classified by hand as own bill (7) or part of a larger package (38) |

### Known issues in the source data
| Issue | Documents affected | Decision |
|---|---|---|
| Activity date before proposed date | 11 (0.9%) | Kept, but not suitable for time-based analysis |
| No proposed date | 151 (12.1%) | Kept, but not suitable for time-based analysis |
| No thematic tags | 294 (23.5%) | Kept, but not suitable for theme analysis |
| May include unreviewed machine output | 258 (20.6%) | Kept and flagged |

### Load checks
| Check | Result |
|---|---|
| Authorities, collections and documents loaded | All rows (105, 15 and 1,252) |
| Segments loaded | 10,982 of 11,092; the other 110 are explained above |
| Spot check: Privacy tag compared with the source's true/false column | Both counts match |

### Measures that passed as their own bill
| AGORA ID | Law | Public law |
|---|---|---|
| 26 | Federal permitting for computer-related projects | 117-173 |
| 27 | AI Training Act | 117-207 |
| 28 | Countering Human Trafficking Act of 2021 (Section 4) | 117-322 |
| 34 | FLOODS Act (Section 14) | 117-316 |
| 60 | IOGAN Act | 116-258 |
| 70 | IT Modernization Centers of Excellence Program Act | 116-194 |
| 1988 | TAKE IT DOWN Act | 119-12 |

## Limitations
- **Measures are not laws.** AGORA often lists sections of one law separately, so the 151 NDAA measures come from a small number of annual defence acts.
- **No success rate is reported.** A bill can fail on its own and still become law inside a package, so comparing passed sections with failed bills would mislead.
- **Coverage is uneven.** AGORA is most complete for U.S. federal documents since 2020. Other jurisdictions are collected less systematically.
- **Missing tags are not random.** 46.7% of Proposed documents have no themes, against 15.4% of Enacted ones.
- **Some classification was manual.** The document IDs are listed in `05_federal_measures.sql` so that others can check them.
- **Length may explain part of the penalties gap.** Passed measures are mostly single sections, while failed bills are often whole bills, so penalties may sit in sections AGORA did not list.
- **AI assistance.** I used Claude to help draft and review the SQL, especially the cleaning and quality checks.

## Data source and licence
- **Dataset:** AGORA (AI GOvernance and Regulatory Archive), v1.36.0, published 24 December 2026
- **Creators:** Center for Security and Emerging Technology; Purdue University System
- **Project:** Emerging Technology Observatory
- **DOI:** https://doi.org/10.5281/zenodo.25601676
- **Licence:** [CC BY-NC 4.0](https://creativecommons.org/licenses/by-nc/4.0/)

The raw data is not included in this repository, it was cleaned, split into linked tables. 
This is an independent, non-commercial project and is not endorsed by dataset's creators.
