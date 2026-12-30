-- Question:   What do enacted AI measures cover, and do they carry penalties?
-- Approach:   Join measures to their themes, then count measures per theme and per penalty type.
-- Result:      67% of tagged NDAA measures and 54% in other packages involve a government study or report, not application.
-- 				None of the 180 tagged measures passed inside a larger law carry penalties, against 17% of defunct bills 
--				(a pattern -> maybe penalties increase bill chance to fail.)
-- Limitation: 1. Measures with no themes are left out.
--             2. Some themes are sub-types of others, so one measure can count towards both.
--             3. Passed measures are mostly single sections and failed bills are often whole bills,
--                so part of the gap may come from length.

-- Part 1 Top 10 themes: NDAA
SELECT t.tag_name,
	count(*) AS measures,
	ROUND(COUNT(*) * 100.0 / 143, 1) AS share_pct
FROM core.federal_measures AS f
JOIN core.document_tags AS dt ON f.agora_id = dt.agora_id
JOIN core.tags AS t ON dt.tag_id = t.tag_id
WHERE route = 'NDAA'
GROUP BY t.tag_name
ORDER BY measures DESC
LIMIT 10;

-- Part 2 Top 10 themes: Other packages
SELECT t.tag_name,
	count(*) AS measures,
	ROUND(COUNT(*) * 100.0 / 37, 1) AS share_pct
FROM core.federal_measures AS f
JOIN core.document_tags AS dt ON f.agora_id = dt.agora_id
JOIN core.tags AS t ON dt.tag_id = t.tag_id
WHERE route = 'Other package'
GROUP BY t.tag_name
ORDER BY measures DESC
LIMIT 10;

-- Part 3 Measures with penalties, by routes and status
SELECT f.route,
       f.status,
       COUNT(DISTINCT f.agora_id) AS tagged_measures,
       COUNT(DISTINCT f.agora_id) FILTER (
           WHERE t.tag_name IN (
               'Incentives: Civil liability',
               'Incentives: Criminal liability',
               'Incentives: Fines',
               'Incentives: Imprisonment'
           )
       ) AS with_penalties
FROM core.federal_measures AS f
JOIN core.document_tags AS dt ON f.agora_id = dt.agora_id
JOIN core.tags AS t ON dt.tag_id = t.tag_id
GROUP BY f.route, f.status
ORDER BY tagged_measures DESC;
