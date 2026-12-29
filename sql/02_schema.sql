DROP SCHEMA IF EXISTS core CASCADE;
CREATE SCHEMA core;

--1. Who issued each document
CREATE TABLE core.authorities(
	authority_name text PRIMARY KEY,
	jurisdiction text,
	parent_authority text REFERENCES core.authorities(authority_name)
);
	
--2. Curated groups of documents
CREATE TABLE core.collections(
	collections_name text PRIMARY KEY,
	collections_description text
);

--3. Master list of themes
CREATE TABLE core.tags(
	tag_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
	tag_name text NOT NULL UNIQUE 
);

--4. One row per law, policy or standard
CREATE TABLE core.documents( 
	agora_id integer PRIMARY KEY,
	official_name text NOT NULL,
	casual_name text,
	link text,
	document_authority text REFERENCES core.authorities(authority_name),
	status text CHECK(status IN('Proposed','Enacted','Defunct')),
	activity_date date,
	proposed_date date,
	short_summary text,
	is_annotated boolean,
	is_validated boolean,
	has_unreviewed_output boolean
);	

--5. One row per section of a document
CREATE TABLE core.segments( 
	agora_id integer REFERENCES core.documents(agora_id),
	segment_position integer,
	segment_summary text,
	is_non_operative boolean,
	is_not_ai_related boolean,
	is_annotated boolean,
	is_validated boolean,
	has_unreviewed_output boolean,
	PRIMARY KEY (agora_id,segment_position)
);

--6. Which document is in which collection
CREATE TABLE core.document_collections(
	agora_id integer REFERENCES core.documents(agora_id),
	collections_name text REFERENCES core.collections(collections_name),
	PRIMARY KEY (agora_id,collections_name)
);

--7. Which document has which theme
CREATE TABLE core.document_tags(
	agora_id integer REFERENCES core.documents(agora_id),
	tag_id integer REFERENCES core.tags(tag_id),
	PRIMARY KEY (agora_id,tag_id)
);

--8. Which section has which theme
CREATE TABLE core.segment_tags(
	agora_id integer,
	segment_position integer,
	tag_id integer REFERENCES core.tags(tag_id),
	PRIMARY KEY (agora_id,segment_position,tag_id),
	FOREIGN KEY (agora_id,segment_position)
		REFERENCES core.segments(agora_id,segment_position)
);
