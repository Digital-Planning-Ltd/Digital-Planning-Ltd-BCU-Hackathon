# Neo4j Setup Guide for Healthcare Data

This guide will help you import your healthcare data into Neo4j and start querying it.

## 📋 Prerequisites

1. **Install Neo4j Desktop** (recommended for beginners)
   - Download from: https://neo4j.com/download/
   - OR use Neo4j Aura (cloud): https://neo4j.com/cloud/aura/

2. **Install Python dependencies**
   ```bash
   pip install -r requirements.txt
   ```

## 🚀 Quick Start

### Option 1: Neo4j Desktop (Local)

1. **Install and Launch Neo4j Desktop**
   - Create a new project
   - Create a new database (DBMS)
   - Set a password (remember this!)
   - Start the database

2. **Get Connection Details**
   - Default URI: `bolt://localhost:7687`
   - Default username: `neo4j`
   - Password: (the one you set)

3. **Update Import Script**
   Edit `neo4j_import.py` and update these lines:
   ```python
   NEO4J_URI = "bolt://localhost:7687"
   NEO4J_USER = "neo4j"
   NEO4J_PASSWORD = "your_password_here"  # CHANGE THIS!
   ```

4. **Run Import**
   ```bash
   python neo4j_import.py
   ```

### Option 2: Neo4j Aura (Cloud)

1. **Create Free Instance**
   - Go to https://neo4j.com/cloud/aura/
   - Sign up and create a free instance
   - Download the credentials file

2. **Update Import Script**
   ```python
   NEO4J_URI = "neo4j+s://xxxxx.databases.neo4j.io"  # From credentials
   NEO4J_USER = "neo4j"
   NEO4J_PASSWORD = "your_generated_password"  # From credentials
   ```

3. **Run Import**
   ```bash
   python neo4j_import.py
   ```

## 📊 Data Model

The import creates the following graph structure:

### Nodes
- **Patient**: Individual patients with demographics
- **Encounter**: Healthcare encounters/visits
- **Condition**: Medical conditions/diagnoses
- **Procedure**: Medical procedures performed
- **Observation**: Clinical observations (vitals, measurements)

### Relationships
- `(Patient)-[:HAD_ENCOUNTER]->(Encounter)`
- `(Patient)-[:HAS_CONDITION]->(Condition)`
- `(Patient)-[:UNDERWENT]->(Procedure)`
- `(Patient)-[:HAS_OBSERVATION]->(Observation)`
- `(Encounter)-[:DIAGNOSED]->(Condition)`
- `(Encounter)-[:HAD_PROCEDURE]->(Procedure)`
- `(Encounter)-[:RECORDED_OBSERVATION]->(Observation)`

## 🔍 Sample Queries

Once imported, open Neo4j Browser and try these queries:

### View the Graph
```cypher
// View sample of all data
MATCH (n)
RETURN n
LIMIT 100
```

### Patient Journey
```cypher
// See a patient's complete health journey
MATCH path = (p:Patient)-[:HAD_ENCOUNTER]->(e:Encounter)-[:DIAGNOSED]->(c:Condition)
RETURN path
LIMIT 25
```

### Find Common Conditions
```cypher
// Most common conditions
MATCH (p:Patient)-[:HAS_CONDITION]->(c:Condition)
RETURN c.description, count(p) as PatientCount
ORDER BY PatientCount DESC
LIMIT 20
```

### Analyze Observations
```cypher
// All vital signs
MATCH (e:Encounter)-[r:RECORDED_OBSERVATION]->(o:Observation)
WHERE o.category = 'vital-signs'
RETURN o.description, r.value, r.units
LIMIT 50
```

See `neo4j_queries.cypher` for 30+ more example queries!

## 🎨 Visualization Tips

In Neo4j Browser:
1. Click the database icon (top left) to see node counts
2. Use the settings icon to customize node colors and sizes
3. Click nodes to see properties
4. Use the graph visualization controls to zoom and pan

### Recommended Color Scheme
- **Patient**: Red (#FF6B6B)
- **Encounter**: Teal (#4ECDC4)
- **Condition**: Yellow (#FFE66D)
- **Procedure**: Green (#95E1D3)
- **Observation**: Purple (#A78BFA)

## ⚡ Performance Tips

1. **Indexes**: The script automatically creates indexes for better performance
2. **Constraints**: Uniqueness constraints prevent duplicates
3. **Batch Size**: For very large datasets, modify the script to use batching
4. **Memory**: Increase Neo4j heap size in settings if needed

## 🔧 Troubleshooting

### Connection Refused
- Make sure Neo4j database is running
- Check the URI and port (default: 7687)
- Verify firewall settings

### Authentication Failed
- Double-check username and password
- Default username is `neo4j`
- Reset password in Neo4j Desktop if needed

### Out of Memory
- Increase Neo4j heap size in configuration
- Import data in smaller batches
- Close other applications

### Import Errors
- Check CSV file paths are correct
- Ensure all CSV files are in the `data/` folder
- Verify CSV files are not corrupted

## 📚 Next Steps

1. **Explore the data** using Neo4j Browser
2. **Try the sample queries** in `neo4j_queries.cypher`
3. **Build dashboards** using Neo4j Bloom (if available)
4. **Create custom queries** for your analysis needs
5. **Export results** as CSV or JSON for further analysis

## 🔗 Resources

- Neo4j Documentation: https://neo4j.com/docs/
- Cypher Query Language: https://neo4j.com/docs/cypher-manual/
- Neo4j Python Driver: https://neo4j.com/docs/python-manual/
- Community Forum: https://community.neo4j.com/

## 📝 Notes

- The import script uses `MERGE` to avoid duplicates
- Re-running the script will update existing data
- To start fresh, uncomment `importer.clear_database()` in the script
- Large datasets may take several minutes to import
