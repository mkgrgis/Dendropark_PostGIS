#!/bin/bash
cd "$(dirname "$0")";
rm pg_htmltable/pg_htmltable; # компилируемый файл
find . -type f -name *.sql -name *.js -name *.c -exec sed -i 's/[[:blank:]]\+$//' {} +;
git add . && git commit && git push;
./pg_htmltable/compile.sh; # восстановим компилируемый
