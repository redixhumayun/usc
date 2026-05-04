# Final Exam Cheat Sheet

## Business Intelligence (BI)

- **BI**: integrated tools/processes that capture, collect, integrate, store, and analyze data to support business decision making.
- **Goal**: allow business to transform data -> information -> knowledge -> wisdom.
- **Business**: improved decision making, common UI for reporting & analysis, common data version fosters single version of data
- **ETL**: extract, transform, load. schema-on-write.
- **Operational/transactional data (OLTP)**: detailed, current, update-heavy, supports daily operations.
- **Decision-support/analytical data**: historical, aggregated/summarized, query-heavy, supports analysis.
- **Key contrasts**:
  - operational = atomic detail, narrow queries, fast updates, highly normalized
  - analytical = summarized + multi-level aggregation, broad/complex queries, periodic loads, often multidimensional
- **Granularity**:
  - **Drill-down**: decompose to lower level / more detail
  - **Roll-up**: aggregate to higher level / less detail
- **DW**: centralized repository for decision-support data.
- **DW characteristics**: integrated, subject-oriented, time-variant, nonvolatile.
- **Star schema**: warehouse design with one central **fact table** and surrounding denormalized **dimension tables**.
- **Snowflake schema**: variant of star schema where dimension tables are normalized into hierarchy chains.
- **Data mart**: small, single-subject subset of a data warehouse for a smaller user group.
- **Benefit of data marts**: lower cost and shorter implementation time.
- **Data lake**: stores raw/semi-structured/unstructured data first using ELT (schema-on-read)
- **Lakehouse**: combines data-lake style storage with warehouse-style analytics.
- **ROLAP vs MOLAP**
  - ROLAP is OLAP with relational databases and star schema. Good with small data set and supports ad-hoc requests
  - MOLAP is OLAP with multidimensional DBMS/storage in arrays/cubes. Requires cube pre-computations and fast because of this.
- **Drill-down**: move to more detail.
- **Roll-up**: move to more aggregate levels.
