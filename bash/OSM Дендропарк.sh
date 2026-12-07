#!/bin/bash
# https://nominatim.openstreetmap.org/lookup?osm_ids=R5851116&format=json

# $1 - URL точки OSM Overpass API

bbox='55.5878667,37.6696677,55.6067487,37.6859570';
sch='Бирюлёвский дендропарк: OSM';

s=$(date '+%s');
f="$sch $s.osm";

if [ -z "$1" ]; then # Без точки доступа к OSM OverpassAPI пробуем закачку с адреса основного загрузчика
  IFS=',' read -r minLat minLon maxLat maxLon <<< "$bbox";
  bbox2="$minLon,$minLat,$maxLon,$maxLat";
  wget "https://www.openstreetmap.org/api/0.6/map?bbox=$bbox2" -O "$f";
else
  wget "$1[out:xml];(++node($bbox);<;);(._;>;);out+meta;" -O "$f";
fi
pref=$(dirname "$0");
"$pref/import_osm_xml.sh" "$f" "$sch" '∀';
