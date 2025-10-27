// Sample Cypher Queries for Healthcare Data in Neo4j

// ============================================
// BASIC QUERIES
// ============================================

// View all patients
MATCH (p:Patient) 
RETURN p 
LIMIT 25;

// View all node types and counts
MATCH (n)
RETURN labels(n) as NodeType, count(*) as Count;

// View all relationship types
MATCH ()-[r]->()
RETURN type(r) as RelationshipType, count(*) as Count;


// ============================================
// PATIENT QUERIES
// ============================================

// Find patients by name
MATCH (p:Patient)
WHERE p.lastName = 'Gibson10'
RETURN p;

// Find patients by gender and race
MATCH (p:Patient)
WHERE p.gender = 'F' AND p.race = 'white'
RETURN p.firstName, p.lastName, p.birthDate, p.city
LIMIT 20;

// Find patients in a specific city
MATCH (p:Patient)
WHERE p.city = 'Boston'
RETURN p.firstName, p.lastName, p.zip
LIMIT 20;


// ============================================
// CONDITION QUERIES
// ============================================

// Find all conditions and their patient counts
MATCH (p:Patient)-[:HAS_CONDITION]->(c:Condition)
RETURN c.description, count(p) as PatientCount
ORDER BY PatientCount DESC
LIMIT 20;

// Find patients with a specific condition
MATCH (p:Patient)-[:HAS_CONDITION]->(c:Condition)
WHERE c.description CONTAINS 'obesity'
RETURN p.firstName, p.lastName, p.birthDate, c.description;

// Find patients with multiple conditions
MATCH (p:Patient)-[:HAS_CONDITION]->(c:Condition)
WITH p, count(c) as ConditionCount
WHERE ConditionCount > 3
RETURN p.firstName, p.lastName, ConditionCount
ORDER BY ConditionCount DESC
LIMIT 20;


// ============================================
// ENCOUNTER QUERIES
// ============================================

// Find all encounters for a specific patient
MATCH (p:Patient {id: '40021a9e-eeb3-4fd0-1d5a-2cd56a0bff73'})-[:HAD_ENCOUNTER]->(e:Encounter)
RETURN e.start, e.description, e.encounterClass, e.totalCost
ORDER BY e.start DESC;

// Find most expensive encounters
MATCH (p:Patient)-[:HAD_ENCOUNTER]->(e:Encounter)
WHERE e.totalCost IS NOT NULL
RETURN p.firstName, p.lastName, e.description, e.totalCost
ORDER BY e.totalCost DESC
LIMIT 20;

// Count encounters by type
MATCH (e:Encounter)
RETURN e.encounterClass, count(*) as Count
ORDER BY Count DESC;


// ============================================
// PROCEDURE QUERIES
// ============================================

// Find most common procedures
MATCH (e:Encounter)-[:HAD_PROCEDURE]->(pr:Procedure)
RETURN pr.description, count(*) as ProcedureCount
ORDER BY ProcedureCount DESC
LIMIT 20;

// Find patients who underwent a specific procedure
MATCH (p:Patient)-[:UNDERWENT]->(pr:Procedure)
WHERE pr.description CONTAINS 'screening'
RETURN p.firstName, p.lastName, pr.description
LIMIT 20;


// ============================================
// OBSERVATION QUERIES
// ============================================

// Find all observation types
MATCH (o:Observation)
RETURN DISTINCT o.description, o.category
ORDER BY o.description;

// Find patients with BMI observations
MATCH (p:Patient)-[:HAS_OBSERVATION]->(o:Observation)
WHERE o.description CONTAINS 'Body mass index'
RETURN p.firstName, p.lastName, o.description
LIMIT 20;

// Find all vital signs observations
MATCH (e:Encounter)-[r:RECORDED_OBSERVATION]->(o:Observation)
WHERE o.category = 'vital-signs'
RETURN e.start, o.description, r.value, r.units
LIMIT 50;


// ============================================
// COMPLEX PATH QUERIES
// ============================================

// Full patient journey: Patient -> Encounter -> Condition
MATCH path = (p:Patient)-[:HAD_ENCOUNTER]->(e:Encounter)-[:DIAGNOSED]->(c:Condition)
RETURN path
LIMIT 25;

// Patient -> Encounter -> Procedure
MATCH path = (p:Patient)-[:HAD_ENCOUNTER]->(e:Encounter)-[:HAD_PROCEDURE]->(pr:Procedure)
RETURN path
LIMIT 25;

// Patient -> Encounter -> Observation
MATCH path = (p:Patient)-[:HAD_ENCOUNTER]->(e:Encounter)-[:RECORDED_OBSERVATION]->(o:Observation)
RETURN path
LIMIT 25;

// Complete patient health record
MATCH (p:Patient {id: '40021a9e-eeb3-4fd0-1d5a-2cd56a0bff73'})
OPTIONAL MATCH (p)-[:HAD_ENCOUNTER]->(e:Encounter)
OPTIONAL MATCH (p)-[:HAS_CONDITION]->(c:Condition)
OPTIONAL MATCH (p)-[:UNDERWENT]->(pr:Procedure)
OPTIONAL MATCH (p)-[:HAS_OBSERVATION]->(o:Observation)
RETURN p, collect(DISTINCT e) as Encounters, 
       collect(DISTINCT c) as Conditions,
       collect(DISTINCT pr) as Procedures,
       collect(DISTINCT o) as Observations;