-- Question:   How do U.S. federal AI measures become law?
-- Approach:   Count enacted measures by route, then divide by the total of 196.
-- Result:     77% passed inside the annual defence law (NDAA); only 3.6% passed in a bill of their own. 
-- Limitation: Measures are often sections of one law, so 151 NDAA measures are not equal to 151 laws.
SELECT route,
	count (*) AS measures,
	round((count(*)*100.0/196),1) AS share_pct
FROM core.federal_measures
WHERE route != 'Not enacted'
GROUP BY route
ORDER BY measures DESC;
