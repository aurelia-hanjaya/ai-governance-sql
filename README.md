# ai-governance-sql
Data source
- **Dataset:** AGORA (AI GOvernance and Regulatory Archive)
- **Creators:** Center for Security and Emerging Technology; Purdue University System
- **Project:** Emerging Technology Observatory
- **Version:** 1.36.0 (published 24 December 2026)
- **DOI:** https://doi.org/10.5281/zenodo.25601676
- **Downloaded:** 29 December 2026
- **Licence:** CC BY-NC 4.0 (https://creativecommons.org/licenses/by-nc/4.0/)

Raw data is not included in this repository. Download `agora.zip` from DOI link above.
**Changes made:** data cleaned, multi-value fields split into separate tables, and loaded into PostgreSQL.
This is an independent, non-commercial project, not endorsed by the dataset's creators.

## Data cleaning log
Source: AGORA v1.36.0, containing 1,252 documents and 11,092 segments.
### Changes made during loading
| Issue | Rows affected | Decision |
|---|---|---|
| Blank values stored as empty text | Not counted | Converted to NULL |
| Dates stored as text | All documents | Converted to date type |
| Several tags or collections in one cell | Tags and Collections columns | Split on semicolons into linking tables |
| Segments whose parent document is missing from the source file | 110 of 11,092 (1.0%) | Left out of `core`, because their law, status and date are unknown |

### Known issues in the source data
| Issue | Rows affected | Decision |
|---|---|---|
| Activity date before proposed date | 11 documents (0.9%) | Kept, but excluded from time-to-enactment |
| No proposed date | 151 documents (12.1%) | Kept, but excluded from time-to-enactment |
| No thematic tags | 294 documents (23.5%) | Kept, but excluded from theme analysis |
| May include unreviewed machine output | 258 documents (20.6%) | Kept; key results tested with and without them |
| NDAA provisions not labelled as U.S. federal laws | 23 of 148 | Treated as federal, because the NDAA is a federal law |
| Documents listed in more than one collection | 1,576 links for 1,252 documents | Each document counted once in the analysis |

Untagged documents are not random: 46.7% of Proposed documents have no themes, against 15.4% of Enacted ones. Enactment rates therefore compare only Enacted and Defunct documents.

### Load check
| Check | Result |
|---|---|
| Authorities, collections and documents loaded | All rows (105, 15 and 1,252) |
| Segments loaded | 10,982 of 11,092; the other 110 are explained above |
| Split tags compared with the source's true/false columns | 17,266 matches, 0 mismatches |
