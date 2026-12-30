-- Question:   What does the dataset cover, by jurisdiction and status?
-- Approach:   Join documents to authorities, count each status and total.
-- Result:     92% of the documents are from the United States, so the data can't be used to compare countries' results.
-- Limitation: 1. This shows what AGORA collected, not how much AI law each country has.
--             2. 29 documents come from companies or other bodies with no single jurisdiction.
SELECT CASE
        WHEN GROUPING(a.jurisdiction) = 1 THEN 'All documents'
        ELSE COALESCE(a.jurisdiction, 'No single jurisdiction')
    END AS jurisdiction,
	count(*) AS total,
	count(*) FILTER (WHERE status='Enacted') AS status_enacted,
	count(*) FILTER (WHERE status='Defunct') AS status_defunct,
	count(*) FILTER (WHERE status='Proposed') AS status_proposed
FROM core.documents AS d
JOIN core.authorities AS a ON d.document_authority = a.authority_name
GROUP BY CUBE (a.jurisdiction)
ORDER BY total DESC;
