#!/bin/bash
# $1 - файл с экспортируемыми данными
# $2 - название схемы, хранящей загруженные данные
# $3 - название основного материализованого представления, хранящего фильтрованные данные

# Обновление данных в PostGIS по блоку скачиваемых данных
[ -z "$PGPASSWORD" ] && echo "✘ реквизиты БД, пароль" && exit 34;
[ -z "$1" ] && exit 33; # Без имени файла не работаем
[ -z "$2" ] && exit 32; # Без схемы не работаем
r=$(echo "select '+';" | psql -A -t -q); # С непригодными реквизитами подключения не работаем
[ "$r" != "+" ] && echo "$r" && echo "✘ PostgreSQL не ответил ???" && exit 31;

if [ ! -s "$1" ]; then
  echo " OSM Overpass - 0 xml";
  rm "$1";
  exit 10;
else
  osmium export --no-progress --config="$(dirname "$0")/osmium.conf" -f pg "$1" -o "$1.pg" && echo "osmium ✔";
  echo -n "PostGIS geom: "$(wc -l "$1.pg")" ";
  echo "truncate table \"$2\".\"∀ osmium\";" | psql -e;
  echo "\\copy \"$2\".\"∀ osmium\" FROM '$1.pg';" | psql -e;
  r=$?;
  if [ ! -z "$3" ]; then
    echo " refresh materialized view \"$2\".\"$3\";" | psql -e;
    if [ $r == 0 ]; then
      echo "✔ PostGIS";
      xz -z -9 "$1";
      [ -f "$1" ] && rm -v "$1";
      rm -v "$1.pg";
      echo "osm.xz ✔";
    fi;
  fi;
fi;
