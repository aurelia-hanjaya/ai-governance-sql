-- check 1 did every row arrive?
SELECT 'authorities' AS table_name,
       (SELECT COUNT(*) FROM staging.authorities) AS staging_rows,
       (SELECT COUNT(*) FROM core.authorities) AS core_rows
UNION ALL
SELECT 'collections',
       (SELECT COUNT(*) FROM staging.collections),
       (SELECT COUNT(*) FROM core.collections)
UNION ALL
SELECT 'documents',
       (SELECT COUNT(*) FROM staging.documents),
       (SELECT COUNT(*) FROM core.documents)
UNION ALL
SELECT 'segments',
       (SELECT COUNT(*) FROM staging.segments),
       (SELECT COUNT(*) FROM core.segments);

--check 2 what's odd in the source data?
SELECT 'activity date before proposed date' AS issue, COUNT(*) AS documents
FROM core.documents WHERE activity_date < proposed_date
UNION ALL
SELECT 'no proposed date', COUNT(*)
FROM core.documents WHERE proposed_date IS NULL
UNION ALL
SELECT 'no activity date', COUNT(*)
FROM core.documents WHERE activity_date IS NULL
UNION ALL
SELECT 'no status', COUNT(*)
FROM core.documents WHERE status IS NULL
UNION ALL
SELECT 'no authority', COUNT(*)
FROM core.documents WHERE document_authority IS NULL
UNION ALL
SELECT 'no tags at all', COUNT(*)
FROM core.documents AS d
WHERE NOT EXISTS (SELECT 1 FROM core.document_tags AS dt
                  WHERE dt.agora_id = d.agora_id)
UNION ALL
SELECT 'includes unreviewed machine output', COUNT(*)
FROM core.documents WHERE has_unreviewed_output;

--check 3 did the tags split correctly?
SELECT
    (SELECT COUNT(*)
     FROM staging.segments AS s
     JOIN core.documents AS d ON d.agora_id = s."Document ID"
     WHERE s."Risk factors: Privacy" = true) AS from_source_column,
    (SELECT COUNT(*)
     FROM core.segment_tags AS st
     JOIN core.tags AS t ON t.tag_id = st.tag_id
     WHERE t.tag_name = 'Risk factors: Privacy') AS from_split_tags;
