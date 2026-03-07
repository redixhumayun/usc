## Intro

- **Data vs information**: data = raw facts; information = processed/meaningful data.
- **Why DBMS over file systems**:
  - reduced redundancy
  - reduced structural dependence
  - better consistency/integrity
  - shared, controlled multi-user access
- **File-system drawbacks**:
  - data redundancy
  - update anomalies/inconsistency
- **Structural dep/indep**: with dependence, changes to file/record structure force program changes; with independence, structure can change without breaking application access.
- **Data dep/indep**: with dependence, data access changes when storage characteristics change; with independence, storage can change without breaking program access.
- **DB categories (broadly)**:
  - by data model (relational, hierarchical, network, NoSQL)
  - by architecture/use (centralized, distributed, client-server, cloud, OLTP/transactional, OLAP/analytical)

## Data Modeling

- **Modeling goal**: represent reality for storage/querying; models are abstractions.
- **Business (domain) rules**: main source for entities, relationships, and constraints.
- **Relationship types (cardinality/connectivity)**: `1:1`, `1:M`, `M:N`.
- **Hierarchical model**: tree structure; naturally supports `1:M`; weak for `M:N`.
- **Network model**: graph-like links; supports `M:N`.
- **Relational model**: data as relations (tables), set-based querying.
- **ER model**: conceptual design model (entities/attributes/relationships).
- **Layered data abstraction**:
  - **External**: user/stakeholder views
  - **Conceptual**: global logical view (designer/ER)
  - **Internal**: DBMS logical storage view (programmer/system)
  - **Physical**: files/indexes/storage implementation

## ER

- **ERD basics**: entities + attributes + relationships capture conceptual schema.
- **Attribute types**:
  - **Simple**: cannot be subdivided
  - **Composite/compound**: can be decomposed (e.g., address)
  - **Single-valued**: one value per entity instance
  - **Multi-valued**: multiple values per instance
  - **Derived**: computed from other attributes (not necessarily stored)
- **Participants**: entities involved in a relationship.
- **Connectivity**: describes relationship classification.
- **Cardinality**: minimum and maximum number of related entity occurrences.
- **Relationship strength**:
  - **Strong (identifying)**: child key includes parent key
  - **Weak (non-identifying)**: child key does not include parent key
- **Weak entity conditions**:
  - existence-dependent on parent
  - PK partially/totally derived from parent (strong relationship with parent)
- **Participation constraints**:
  - **Optional**: participation not required
  - **Mandatory**: participation required
- **Relationship degree**:
  - **Unary**: entity relates to itself (recursive)
  - **Binary**: two entities
  - **Ternary**: three entities
- **Bridge (associative) entity**: resolves `M:N` relationship into two `1:M` relationships.

## EER

- **EER**: ER + advanced semantics (subtypes/supertypes, specialization/generalization).
- **Subtype/supertype constraints**:
  - **Disjoint**: instance can belong to only one subtype
  - **Overlapping**: instance can belong to multiple subtypes
- **Completeness constraint**:
  - **Total**: every supertype instance must be in a subtype
  - **Partial**: some supertype instances may be in no subtype
- **Union type (category)**: subtype whose instances come from multiple supertypes.
- **Lattice**: multiple inheritance structure across supertypes/subtypes.
- **Cluster (grouping)**: higher-level grouping abstraction for related entities/relationships.

## Relational Model

- **Relation**: table (set of tuples/rows over attributes/columns).
- **Key idea**: determinant attributes functionally determine dependent attributes.
- **Functional dependency (FD)**: `X -> Y` means each `X` value maps to exactly one `Y`.
- **Entity integrity**: primary key must be unique and not `NULL`.
- **Referential integrity**: foreign key must match referenced primary key (or be `NULL`, if allowed).
- **Key categories**:
  - **Superkey**: uniquely identifies row
  - **Candidate key**: minimal superkey
  - **Primary key (PK)**: chosen candidate key
  - **Alternate key**: candidate key not chosen as PK
  - **Foreign key (FK)**: references PK/candidate key in another relation
  - **Secondary key**: attribute(s) used strictly for data retrieval (not unique row identification).
  - **Composite key**: key with multiple attributes
- **Nulls**: unknown/missing/not applicable; avoid excessive `NULL`s when possible.
- **Relational algebra (closure: table in, table out)**:
  - **SELECT**: filter rows
  - **PROJECT**: choose columns
  - **UNION**: combine compatible rows
  - **INTERSECT**: common rows
  - **DIFFERENCE**: rows in `A` not in `B`
  - **PRODUCT**: Cartesian product
  - **JOIN**: combine related rows by condition
  - **DIVIDE**: "for all" style matching
- **Join variants**:
  - **Theta join**: join using a general condition (`=`, `<>`, `<`, `>`, `<=`, `>=`) between attributes.
  - **Natural join**: joins on same-name compatible attributes
  - **Left/Right/Full outer join**: preserve unmatched rows from one/both sides
- **Data dictionary**: metadata (schemas, constraints, definitions).

## Normalization

- **Goal**: reduce redundancy and update anomalies while preserving correctness.
- **Anomalies**:
  - **Insert anomaly**: cannot add a fact about one entity unless an unrelated fact also exists.
  - **Update anomaly**: same fact stored in multiple rows must be changed in all rows to stay consistent.
  - **Delete anomaly**: deleting one fact unintentionally removes another needed fact.
- **Normalization process**: decompose relations using dependencies.
- **Functional dependency (FD)**: `X -> Y` means `X` uniquely determines `Y`.
- **Fully functional dependency**: a non-key attribute depends on the whole composite key, not any subset.
- **Partial dependency**: a non-key attribute depends on only part of a composite PK.
- **Transitive dependency**: a non-key attribute depends on another non-key attribute.
- **0NF -> 1NF**: remove repeating groups; enforce atomic values; PK identified.
- **1NF -> 2NF**: remove partial dependencies on part of composite key.
- **2NF -> 3NF**: remove transitive dependencies (non-key -> non-key).
- **Dependency diagram**: visual aid for determinants/dependents during decomposition.
- **Good decomposition properties**:
  - lossless join
  - dependency preservation (as much as possible)
- **Denormalization**: intentional redundancy for performance/read optimization.

## SQL

- **SQL categories**:
  - **DDL**: `CREATE`, `ALTER`, `DROP`
  - **DML**: `INSERT`, `UPDATE`, `DELETE`
  - **DQL**: `SELECT`
- **Core querying**:
  - `SELECT ... FROM ...`
  - `WHERE` for row-level conditional filtering (before grouping)
  - `ORDER BY` for sorting
  - `DISTINCT` for duplicate removal
- **Predicates/operators**:
  - comparison: `=`, `<>`, `<`, `>`, `<=`, `>=`
  - boolean: `AND`, `OR`, `NOT`
  - special: `BETWEEN`, `LIKE`, `IN`, `EXISTS`, `IS NULL`
  - **`EXISTS`**: `TRUE` if subquery returns at least one row.
  - **`NOT EXISTS`**: `TRUE` if subquery returns no rows.
- **Aggregation**:
  - functions: `COUNT`, `SUM`, `AVG`, `MIN`, `MAX`
  - `GROUP BY` groups rows
  - `HAVING` filters groups (after grouping)
- **Joins in SQL**:
  - `INNER JOIN`
  - `LEFT/RIGHT/FULL OUTER JOIN`
  - `SELF JOIN` for recursive/hierarchical relationships
- **FK actions**:
  - `ON UPDATE CASCADE`
  - `ON DELETE CASCADE`

## More SQL

- **JOIN condition styles**:
  - explicit `JOIN ... ON ...`
- **Subqueries**:
  - in `SELECT`, `WHERE`, `FROM`
  - `SELECT` subquery: shapes output columns (incl. computed/aggregate values).
  - `FROM` subquery: creates a derived/virtual table for outer query.
  - `WHERE` subquery: filters rows (`IN`/`EXISTS`/`ANY`/`ALL`).
  - single-row, multi-row, correlated
  - **Correlated subquery**: inner query references outer query column(s).
  - **Effect**: re-evaluated once per outer-row candidate.
- **Subquery operators**:
  - `IN`/`NOT IN`: checks whether value appears in subquery result.
  - `ANY`/`ALL` (inequality comparisons): ALL == AND, ANY == OR; `ALL` uses comparison ops other than `=`.
  - `= ANY(v1,v2,...)` == `IN(v1,v2,...)` == `(x=v1 OR x=v2 OR ...)`.
  - `EXISTS`/`NOT EXISTS`
- **Set operations in SQL**:
  - `UNION`: distinct rows from both queries.
  - `UNION ALL`: all rows from both queries (includes duplicates).
  - `INTERSECT`: rows common to both queries.
  - `EXCEPT`/`MINUS`: rows in first query not in second (dialect-dependent).
- **VIEW**: stored query result definition (virtual table abstraction).
- **Sequence**: object that generates incremental numeric values (often for IDs).
  - `NEXTVAL` ~ `C++` (post-increment).
  - `CURRVAL` ~ `C` (no increment).
- **PL/SQL (or procedural SQL dialects)**: blocks, control flow, variables/exceptions.
- **Triggers**: automatic actions fired on table events (`INSERT`/`UPDATE`/`DELETE`).
- **Stored procedure**: named executable routine (may not return value directly).
- **Stored function**: routine that returns a value and can be used in expressions. Called from within stored proced/triggers

## Transaction Management

- **Transaction**: logical unit of work; all-or-nothing execution.
- **ACID**:
  - **Atomicity**: all changes happen or none
  - **Consistency**: constraints preserved
  - **Isolation**: concurrent transactions behave safely
  - **Durability**: committed changes persist after failures
- **Concurrency issue examples**:
  - **Lost update**
  - **Dirty read** (read uncommitted data)
  - **Unrepeatable/inconsistent read** (premature/improper retrieval)
- **Serial schedule**: transactions execute one after another; avoids concurrency anomalies.
- **Serializable schedule**: concurrent schedule equivalent to some serial order.
- **Locking basics**:
  - granularity: database/table/page/row
  - lock modes: read/shared vs write/exclusive
- **2PL (Two-Phase Locking)**:
  - growing phase: acquire locks
  - shrinking phase: release locks
  - ensures conflict-serializability
- **Deadlock**: cycle of transactions waiting on each other's locks.
- **Deadlock handling**:
  - prevention/avoidance (ordering, timeouts, wait-die/wound-wait)
  - detection + recovery (abort/restart one transaction)
