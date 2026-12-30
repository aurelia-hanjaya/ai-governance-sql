-- Question:   Do the main findings hold without records that may include unreviewed machine output?
-- Approach:   Repeat the route and penalty counts, leaving out the flagged records.
-- Result:     The NDAA share barely moves, from 77.0% to 76.7%.
--             The penalties result is unchanged, because none of the flagged federal records have themes.
-- Limitation: The flag covers summaries and tags, so it tests the penalties finding more than the routes.

-- Part 1 Routes into law, without flagged records
SELECT route,
	count (*) AS measures,
	round((count(*)*100.0/189),1) AS share_pct
FROM core.federal_measures AS f
JOIN core.documents AS d ON f.agora_id = d.agora_id
WHERE route != 'Not enacted' 
	AND d.has_unreviewed_output = false
GROUP BY route
ORDER BY measures DESC;

-- Part 2 Does flagged records have themes?
SELECT COUNT(DISTINCT f.agora_id) AS flagged_with_themes
FROM core.federal_measures AS f
JOIN core.documents AS d ON f.agora_id = d.agora_id
JOIN core.document_tags AS dt ON f.agora_id = dt.agora_id -- join which document has which theme, as ID numbers
WHERE d.has_unreviewed_output = true;
