#!/bin/bash

if [[ $# -eq 0 ]]; then
  echo "Please provide an element as an argument."
  exit 0
fi

# Query the database - try to find the element by atomic_number, symbol, or name
RESULT=$(psql --username=freecodecamp --dbname=periodic_table -t -A -F '|' -c "
SELECT e.atomic_number, e.name, e.symbol, t.type, p.atomic_mass, p.melting_point_celsius, p.boiling_point_celsius
FROM elements e
JOIN properties p ON e.atomic_number = p.atomic_number
JOIN types t ON p.type_id = t.type_id
WHERE e.atomic_number::text = '$1' OR e.symbol = '$1' OR e.name = '$1';
")

if [[ -z "$RESULT" ]]; then
  echo "I could not find that element in the database."
else
  IFS='|' read -r atomic_number name symbol type atomic_mass melting boiling <<< "$RESULT"
  echo "The element with atomic number $atomic_number is $name ($symbol). It's a $type, with a mass of $atomic_mass amu. $name has a melting point of $melting celsius and a boiling point of $boiling celsius."
fi
