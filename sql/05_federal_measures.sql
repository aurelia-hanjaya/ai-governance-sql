CREATE OR REPLACE VIEW core.federal_measures AS
WITH flags AS (
    SELECT d.agora_id,
           d.status,
           BOOL_OR(dc.collections_name = 'U.S. federal laws') AS is_federal,
           BOOL_OR(dc.collections_name = 'NDAA provisions') AS is_ndaa
    FROM core.documents AS d
    JOIN core.document_collections AS dc ON dc.agora_id = d.agora_id
    GROUP BY d.agora_id, d.status
)
SELECT agora_id,
       status,
       CASE
           -- 14, 25 and 150 are NDAA provisions missing the NDAA label
           WHEN is_ndaa OR agora_id IN (14, 25, 150) THEN 'NDAA'
           WHEN status <> 'Enacted' THEN 'Not enacted'
           WHEN agora_id IN (26, 27, 28, 34, 60, 70, 1988) THEN 'Own bill'
           ELSE 'Other package'
       END AS route -- important for future scripts
FROM flags
WHERE is_federal OR is_ndaa;
