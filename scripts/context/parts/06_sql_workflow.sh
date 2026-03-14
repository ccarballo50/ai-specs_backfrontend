#!/usr/bin/env bash

echo "## SQL WORKFLOW (CORE PLATFORM)"
echo ""

cat << 'EOF'

The CORE platform does NOT interact with PostgreSQL directly.
All SQL operations are executed from the host using Docker.

Database container:

core_pg

Main database:

postgres

All commands must be executed through docker exec.

----------------------------------------
CONNECT TO DATABASE
----------------------------------------

docker exec -it core_pg psql -U core_user -d core


----------------------------------------
LIST TABLES
----------------------------------------

docker exec core_pg psql -U core_user -d core -c "\dt"


----------------------------------------
DESCRIBE TABLE
----------------------------------------

docker exec core_pg psql -U core_user -d core -c "\d table_name"


----------------------------------------
RUN QUERY
----------------------------------------

docker exec core_pg psql -U core_user -d core -c "SELECT * FROM message LIMIT 10;"


----------------------------------------
RUN SQL FILE
----------------------------------------

docker exec -i core_pg psql -U core_user -d core < file.sql


----------------------------------------
EXPORT QUERY
----------------------------------------

docker exec core_pg psql -U core_user -d core -c "COPY (SELECT * FROM message) TO STDOUT WITH CSV HEADER" > output.csv


----------------------------------------
IMPORTANT RULE

Never connect directly to PostgreSQL from the host system.
Always use the container interface.

EOF

echo ""
echo "---"
echo ""
