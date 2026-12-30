TRUNCATE core.authorities, core.collections, core.tags, core.documents,
         core.segments, core.document_collections, core.document_tags,
         core.segment_tags
RESTART IDENTITY;

-- 1. Authorities. Blank parents become NULL (top-level bodies).
INSERT INTO core.authorities (authority_name, jurisdiction, parent_authority)
SELECT TRIM("Name"),
       NULLIF(TRIM("Jurisdiction"), ''),
       NULLIF(TRIM("Parent authority"), '')
FROM staging.authorities;

-- 2. Collections.
INSERT INTO core.collections (collections_name, collections_description)
SELECT TRIM("Name"),
       NULLIF(TRIM("Description"), '')
FROM staging.collections;

-- 3. Documents. Text dates become real dates.
INSERT INTO core.documents (
    agora_id, official_name, casual_name, link, document_authority, status,
    activity_date, proposed_date, short_summary,
    is_annotated, is_validated, has_unreviewed_output
)
SELECT "AGORA ID",
       NULLIF(TRIM("Official name"), ''),
       NULLIF(TRIM("Casual name"), ''),
       NULLIF(TRIM("Link to document"), ''),
       NULLIF(TRIM("Authority"), ''),
       NULLIF(TRIM("Most recent activity"), ''),
       NULLIF(TRIM("Most recent activity date"), '')::date,
       NULLIF(TRIM("Proposed date"), '')::date,
       NULLIF(TRIM("Short summary"), ''),
       NULLIF("Annotated?"::text, '')::boolean,
       NULLIF("Validated?"::text, '')::boolean,
       NULLIF("Summaries and tags may include unreviewed machine output"::text, '')::boolean
FROM staging.documents;

-- 4. Segments. The inner join leaves out segments whose parent document
--    is missing from the source file.
INSERT INTO core.segments (
    agora_id, segment_position, segment_summary, is_non_operative,
    is_not_ai_related, is_annotated, is_validated, has_unreviewed_output
)
SELECT s."Document ID",
       s."Segment position",
       NULLIF(TRIM(s."Summary"), ''),
       NULLIF(s."Non-operative"::text, '')::boolean,
       NULLIF(s."Not AI-related"::text, '')::boolean,
       NULLIF(s."Segment annotated"::text, '')::boolean,
       NULLIF(s."Segment validated"::text, '')::boolean,
       NULLIF(s."Summaries and tags may include unreviewed machine output"::text, '')::boolean
FROM staging.segments AS s
JOIN core.documents AS d ON d.agora_id = s."Document ID";

-- 5. Tags. Split every list on ; and keep each theme once.
--    UNION (not UNION ALL) removes the duplicates.
INSERT INTO core.tags (tag_name)
SELECT TRIM(x.tag)
FROM staging.documents AS d
CROSS JOIN LATERAL string_to_table(d."Tags", ';') AS x(tag)
WHERE TRIM(x.tag) <> ''
UNION
SELECT TRIM(x.tag)
FROM staging.segments AS s
JOIN core.documents AS d ON d.agora_id = s."Document ID"
CROSS JOIN LATERAL string_to_table(s."Tags", ';') AS x(tag)
WHERE TRIM(x.tag) <> ''
ORDER BY 1;

-- 6. Which document is in which collection.
INSERT INTO core.document_collections (agora_id, collections_name)
SELECT DISTINCT d."AGORA ID", TRIM(x.collection)
FROM staging.documents AS d
CROSS JOIN LATERAL string_to_table(d."Collections", ';') AS x(collection)
WHERE TRIM(x.collection) <> '';

-- 7. Which document has which theme.
INSERT INTO core.document_tags (agora_id, tag_id)
SELECT DISTINCT d."AGORA ID", t.tag_id
FROM staging.documents AS d
CROSS JOIN LATERAL string_to_table(d."Tags", ';') AS x(tag)
JOIN core.tags AS t ON t.tag_name = TRIM(x.tag);

-- 8. Which section has which theme (loaded segments only).
INSERT INTO core.segment_tags (agora_id, segment_position, tag_id)
SELECT DISTINCT s."Document ID", s."Segment position", t.tag_id
FROM staging.segments AS s
JOIN core.documents AS d ON d.agora_id = s."Document ID"
CROSS JOIN LATERAL string_to_table(s."Tags", ';') AS x(tag)
JOIN core.tags AS t ON t.tag_name = TRIM(x.tag);
