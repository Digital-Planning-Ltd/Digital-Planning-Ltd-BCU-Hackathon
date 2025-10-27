# Neo4j Healthcare Graph Schema

## Overview
This document describes the complete graph schema for the healthcare data imported into Neo4j.

---

## Node Types (5 total)

### 1. Patient
**Properties:**
- `id` (unique identifier)
- `firstName`, `lastName`
- `birthDate`, `deathDate`
- `gender`, `race`, `ethnicity`
- `marital` (marital status)
- `city`, `state`, `county`, `zip`
- `income`

**Count:** 109 nodes

---

### 2. Encounter
**Properties:**
- `id` (unique identifier)
- `start`, `stop` (datetime)
- `encounterClass` (type: wellness, ambulatory, emergency, etc.)
- `code`, `description`
- `baseCost`, `totalCost`
- `reasonCode`, `reasonDescription`

**Count:** 6,414 nodes

---

### 3. Condition
**Properties:**
- `code` (unique identifier - SNOMED code)
- `description` (condition name)
- `system` (coding system, e.g., http://snomed.info/sct)

**Count:** 185 nodes

---

### 4. Procedure
**Properties:**
- `code` (unique identifier - SNOMED code)
- `description` (procedure name)
- `system` (coding system)

**Count:** 234 nodes

---

### 5. Observation
**Properties:**
- `code` (unique identifier - LOINC code)
- `description` (observation name)
- `category` (e.g., vital-signs, laboratory, etc.)

**Count:** 236 nodes

---

## Relationship Types (7 total)

### 1. HAD_ENCOUNTER
**Pattern:** `(Patient)-[:HAD_ENCOUNTER]->(Encounter)`

**Description:** Links a patient to their healthcare encounters/visits

**Properties on Relationship:** None

**Count:** 6,414 relationships

**Example Query:**
```cypher
MATCH (p:Patient)-[:HAD_ENCOUNTER]->(e:Encounter)
WHERE p.lastName = 'Gibson10'
RETURN p, e
```

---

### 2. HAS_CONDITION
**Pattern:** `(Patient)-[:HAS_CONDITION]->(Condition)`

**Description:** Links a patient to their diagnosed conditions

**Properties on Relationship:**
- `start` (when condition started)
- `stop` (when condition ended, if applicable)

**Count:** 2,141 relationships

**Example Query:**
```cypher
MATCH (p:Patient)-[r:HAS_CONDITION]->(c:Condition)
WHERE c.description CONTAINS 'Diabetes'
RETURN p.firstName, p.lastName, r.start, c.description
```

---

### 3. DIAGNOSED
**Pattern:** `(Encounter)-[:DIAGNOSED]->(Condition)`

**Description:** Links an encounter to conditions diagnosed during that visit

**Properties on Relationship:** None

**Count:** 4,294 relationships

**Example Query:**
```cypher
MATCH (e:Encounter)-[:DIAGNOSED]->(c:Condition)
RETURN e.description AS EncounterType, 
       c.description AS Condition, 
       COUNT(*) AS Frequency
ORDER BY Frequency DESC
LIMIT 10
```

---

### 4. UNDERWENT
**Pattern:** `(Patient)-[:UNDERWENT]->(Procedure)`

**Description:** Links a patient to procedures they have undergone

**Properties on Relationship:** None

**Count:** 3,616 relationships

**Example Query:**
```cypher
MATCH (p:Patient)-[:UNDERWENT]->(pr:Procedure)
WHERE p.id = 'specific-patient-id'
RETURN pr.description, COUNT(*) AS Times
```

---

### 5. HAD_PROCEDURE
**Pattern:** `(Encounter)-[:HAD_PROCEDURE]->(Procedure)`

**Description:** Links an encounter to procedures performed during that visit

**Properties on Relationship:**
- `start` (procedure start time)
- `stop` (procedure end time)
- `baseCost` (cost of procedure)
- `reasonCode`, `reasonDescription` (why procedure was performed)

**Count:** 16,954 relationships

**Example Query:**
```cypher
MATCH (e:Encounter)-[r:HAD_PROCEDURE]->(pr:Procedure)
RETURN pr.description, 
       AVG(r.baseCost) AS AvgCost,
       COUNT(*) AS Frequency
ORDER BY Frequency DESC
LIMIT 10
```

---

### 6. HAS_OBSERVATION
**Pattern:** `(Patient)-[:HAS_OBSERVATION]->(Observation)`

**Description:** Links a patient to types of observations recorded for them

**Properties on Relationship:** None

**Count:** 6,780 relationships

**Example Query:**
```cypher
MATCH (p:Patient)-[:HAS_OBSERVATION]->(o:Observation)
WHERE o.category = 'vital-signs'
RETURN p.firstName, p.lastName, o.description
LIMIT 20
```

---

### 7. RECORDED_OBSERVATION
**Pattern:** `(Encounter)-[:RECORDED_OBSERVATION]->(Observation)`

**Description:** Links an encounter to observations recorded during that visit

**Properties on Relationship:**
- `date` (when observation was recorded)
- `value` (observation value)
- `units` (measurement units)
- `type` (data type: numeric, text, etc.)

**Count:** 93,882 relationships (largest relationship type!)

**Example Query:**
```cypher
MATCH (e:Encounter)-[r:RECORDED_OBSERVATION]->(o:Observation)
WHERE o.description = 'Body Height'
RETURN AVG(toFloat(r.value)) AS AvgHeight, r.units
```

---

## Complete Graph Statistics

**Total Nodes:** 7,178
**Total Relationships:** 134,081

---

## Common Query Patterns

### 1. Patient Journey (Full Timeline)
```cypher
MATCH (p:Patient {id: $patient_id})-[:HAD_ENCOUNTER]->(e:Encounter)
OPTIONAL MATCH (e)-[:DIAGNOSED]->(c:Condition)
OPTIONAL MATCH (e)-[:HAD_PROCEDURE]->(pr:Procedure)
OPTIONAL MATCH (e)-[:RECORDED_OBSERVATION]->(o:Observation)
RETURN e.start AS Date,
       e.description AS Encounter,
       COLLECT(DISTINCT c.description) AS Conditions,
       COLLECT(DISTINCT pr.description) AS Procedures,
       COUNT(DISTINCT o) AS ObservationCount
ORDER BY e.start
```

### 2. Find Co-occurring Conditions
```cypher
MATCH (p:Patient)-[:HAS_CONDITION]->(c1:Condition)
MATCH (p)-[:HAS_CONDITION]->(c2:Condition)
WHERE c1.code < c2.code
RETURN c1.description, c2.description, COUNT(p) AS PatientCount
ORDER BY PatientCount DESC
LIMIT 20
```

### 3. Condition → Procedure Patterns
```cypher
MATCH (e:Encounter)-[:DIAGNOSED]->(c:Condition)
MATCH (e)-[:HAD_PROCEDURE]->(pr:Procedure)
RETURN c.description AS Condition,
       pr.description AS Procedure,
       COUNT(*) AS Frequency
ORDER BY Frequency DESC
```

### 4. High-Risk Patients (Multiple Conditions)
```cypher
MATCH (p:Patient)-[:HAS_CONDITION]->(c:Condition)
WITH p, COUNT(c) AS conditionCount
WHERE conditionCount >= 3
RETURN p.firstName, p.lastName, conditionCount
ORDER BY conditionCount DESC
```

### 5. Healthcare Utilization Analysis
```cypher
MATCH (p:Patient)-[:HAD_ENCOUNTER]->(e:Encounter)
WITH p, 
     COUNT(e) AS encounterCount,
     SUM(e.totalCost) AS totalCost
RETURN p.firstName, p.lastName,
       encounterCount,
       ROUND(totalCost, 2) AS TotalCost,
       ROUND(totalCost / encounterCount, 2) AS AvgCostPerVisit
ORDER BY totalCost DESC
LIMIT 20
```

---

## Data Linkage Verification

All data is properly linked! Here's how to verify:

```cypher
// Check all relationship patterns exist
MATCH (a)-[r]->(b)
RETURN DISTINCT labels(a)[0] AS From, 
       type(r) AS Relationship, 
       labels(b)[0] AS To,
       COUNT(*) AS Count
ORDER BY From, Relationship
```

Expected output should show all 7 relationship patterns connecting the 5 node types.

---

## Visualization Tips

When visualizing in Neo4j Browser:

1. **Limit results** to avoid overwhelming the browser:
   ```cypher
   MATCH (n) RETURN n LIMIT 100
   ```

2. **Focus on specific patterns**:
   ```cypher
   MATCH path = (p:Patient)-[:HAD_ENCOUNTER]->(e:Encounter)-[:DIAGNOSED]->(c:Condition)
   RETURN path LIMIT 25
   ```

3. **Adjust display settings** in Neo4j Browser to increase node/relationship limits

4. **Use colors** to distinguish node types:
   - Patient: Red
   - Encounter: Teal
   - Condition: Yellow
   - Procedure: Green
   - Observation: Purple

---

## Files in This Project

- `neo4j_import.ipynb` - Import CSV data into Neo4j
- `neo4j_verification_and_analysis.ipynb` - Verify data and run analysis queries
- `neo4j_queries.cypher` - Collection of example Cypher queries
- `GRAPH_SCHEMA.md` - This file (complete schema documentation)
- `data/` - Source CSV files
  - `patients.csv`
  - `encounters.csv`
  - `conditions.csv`
  - `procedures.csv`
  - `observations.csv`
