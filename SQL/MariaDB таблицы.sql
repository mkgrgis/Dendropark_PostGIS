create view "Укоз"."MariaDB DDL" as
WITH view_cols AS (
    SELECT
        t.table_name,
        c.column_name,
        c.ordinal_position,
        c.is_nullable,
        CASE
            -- integers
            WHEN c.data_type = 'smallint'                    THEN 'smallint'
            WHEN c.data_type = 'integer'                     THEN 'int'
            WHEN c.data_type = 'bigint'                      THEN 'bigint'
            -- exact numerics
            WHEN c.data_type = 'numeric'
                 AND c.numeric_precision IS NOT NULL         THEN 'decimal('
                        || c.numeric_precision || ',' || COALESCE(c.numeric_scale, 0) || ')'
            WHEN c.data_type = 'numeric'                     THEN 'decimal(65,30)'
            WHEN c.data_type = 'money'                       THEN 'decimal(19,2)'
            -- approximate numerics
            WHEN c.data_type = 'real'                        THEN 'float'
            WHEN c.data_type = 'double precision'            THEN 'double'
            -- strings
            WHEN c.data_type = 'character varying'           THEN
                    COALESCE('varchar(' || c.character_maximum_length || ')', 'text')
            WHEN c.data_type = 'character'                   THEN
                    'char(' || COALESCE(c.character_maximum_length, 1) || ')'
            WHEN c.data_type = 'text'                        THEN 'text'
            WHEN c.data_type = 'uuid'                        THEN 'char(36)'
            WHEN c.data_type IN ('json', 'jsonb')            THEN 'json'
            WHEN c.data_type = 'ARRAY'                       THEN 'json'   -- PG arrays -> JSON
            WHEN c.data_type = 'USER-DEFINED'                THEN 'text'   -- enums/domains fallback
            -- date / time
            WHEN c.data_type = 'date'                        THEN 'date'
            WHEN c.data_type = 'timestamp without time zone' THEN 'datetime'
            WHEN c.data_type = 'timestamp with time zone'    THEN 'datetime'  -- TZ info is lost
            WHEN c.data_type = 'time without time zone'      THEN 'time'
            WHEN c.data_type = 'time with time zone'         THEN 'time'      -- TZ info is lost
            WHEN c.data_type = 'interval'                    THEN 'text'
            -- binary / network / xml
            WHEN c.data_type = 'bytea'                       THEN 'blob'
            WHEN c.data_type IN ('inet','cidr','macaddr')    THEN 'varchar(45)'
            WHEN c.data_type = 'xml'                         THEN 'text'
            ELSE 'text'
        END AS mysql_type
    FROM information_schema.tables t
    JOIN information_schema.columns c
         ON  c.table_schema = t.table_schema
         AND c.table_name   = t.table_name
    WHERE t.table_schema = 'Бирюлёвский дендропарк'
      AND t.table_type   = 'VIEW'
),
col_lines AS (
    SELECT
        table_name,
        ordinal_position,
           '    `'
        || replace(column_name, '`', '``') || '` '
        || mysql_type
        || CASE WHEN is_nullable = 'NO' THEN ' NOT NULL' ELSE '' END
        AS line
    FROM view_cols
)
SELECT
       'CREATE TABLE `'
    || replace(table_name, '`', '``') || '` (' || E'\n'
    || string_agg(line, E',\n' ORDER BY ordinal_position)
    || E'\n) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;'
    AS create_table_stmt
FROM col_lines
GROUP BY table_name
ORDER BY table_name;

select string_agg(m.create_table_stmt, E'\n\n') ddl from "Укоз"."MariaDB DDL" m


SELECT s.srvname, fdw.fdwname, s.srvoptions
FROM pg_foreign_server s
JOIN pg_foreign_data_wrapper fdw ON fdw.oid = s.srvfdw
WHERE s.srvname = 'Сайтовая БД';

IMPORT FOREIGN SCHEMA u214026336_maindb FROM SERVER "Сайтовая БД" INTO "Укоз";

with b as (
SELECT format('DELETE FROM "Укоз".%I;
INSERT INTO "Укоз".%I (%s)
SELECT %s FROM "Бирюлёвский дендропарк".%I;',
              ft.relname, ft.relname, c.ins, c.sel, v.viewname) ddl
FROM pg_views v
JOIN pg_class ft ON lower(ft.relname) = lower(v.viewname)
JOIN pg_namespace n ON n.oid = ft.relnamespace AND n.nspname = 'Укоз' AND ft.relkind = 'f'
CROSS JOIN LATERAL (
    SELECT string_agg(quote_ident(f.column_name), ', ' ORDER BY c.ordinal_position) AS ins,
           string_agg(quote_ident(c.column_name), ', ' ORDER BY c.ordinal_position) AS sel
    FROM information_schema.columns c
    JOIN information_schema.columns f
         ON f.table_schema = 'Укоз' AND f.table_name = ft.relname
        AND lower(f.column_name) = lower(c.column_name)
    WHERE c.table_schema = 'Бирюлёвский дендропарк' AND c.table_name = v.viewname
) c
WHERE v.schemaname = 'Бирюлёвский дендропарк'
ORDER BY v.viewname
)
select string_agg(ddl, E'\n\n') ddl from b;


DO $$
DECLARE
    srv      text := 'Сайтовая БД';    -- foreign server
    mdb_db   text := 'u214026336_maindb';   -- remote MariaDB database (IMPORT's remote schema)
    f_schema text := 'Укоз';            -- local schema for imported foreign tables
    v_schema text := 'Бирюлёвский дендропарк';             -- PostgreSQL views schema
    rec      record;
    ins_cols text;
    sel_cols text;
    cnt      bigint;
    missing  text;
BEGIN
    ---------------------------------------------------------------
    -- 1. EXPORT: recreate foreign schema, import ALL remote tables
    ---------------------------------------------------------------
    --EXECUTE format('DROP SCHEMA IF EXISTS %I CASCADE', f_schema);
    --EXECUTE format('CREATE SCHEMA %I', f_schema);

    --EXECUTE format(
     --   'IMPORT FOREIGN SCHEMA %I FROM SERVER %I INTO %I',
     --   mdb_db, srv, f_schema);

    ---------------------------------------------------------------
    -- 2. TRUNCATE + FILL: views in "Sc" matching foreign tables
    ---------------------------------------------------------------
    FOR rec IN
        SELECT v.viewname AS view_name,
               ft.relname AS ft_name
        FROM pg_catalog.pg_views v
        JOIN pg_catalog.pg_class ft
             ON lower(ft.relname) = lower(v.viewname)
        JOIN pg_catalog.pg_namespace fns
             ON fns.oid = ft.relnamespace
            AND fns.nspname = f_schema
        WHERE v.schemaname = v_schema
          AND ft.relkind   = 'f'          -- foreign table
        ORDER BY 1
    LOOP
        -- empty the remote table; TRUNCATE if FDW/PG support it, else DELETE
        BEGIN
            EXECUTE format('TRUNCATE FOREIGN TABLE %I.%I', f_schema, rec.ft_name);
        EXCEPTION
            WHEN feature_not_supported OR syntax_error THEN
                EXECUTE format('DELETE FROM %I.%I', f_schema, rec.ft_name);
        END;

        -- columns present in BOTH view and foreign table
        -- (target list uses foreign-table names, source list uses view names)
        SELECT string_agg(quote_ident(f.column_name), ', ' ORDER BY c.ordinal_position),
               string_agg(quote_ident(c.column_name), ', ' ORDER BY c.ordinal_position)
          INTO ins_cols, sel_cols
        FROM information_schema.columns c
        JOIN information_schema.columns f
             ON  f.table_schema = f_schema
             AND f.table_name   = rec.ft_name
             AND lower(f.column_name) = lower(c.column_name)
        WHERE c.table_schema = v_schema
          AND c.table_name   = rec.view_name;

        IF sel_cols IS NULL THEN
            RAISE WARNING '%.%: no columns in common with %.% — skipped',
                v_schema, rec.view_name, f_schema, rec.ft_name;
            CONTINUE;
        END IF;

        EXECUTE format(
            'INSERT INTO %I.%I (%s) SELECT %s FROM %I.%I',
            f_schema, rec.ft_name, ins_cols, sel_cols, v_schema, rec.view_name);

        GET DIAGNOSTICS cnt = ROW_COUNT;
        RAISE NOTICE '%.% <= %.% : % rows',
            f_schema, rec.ft_name, v_schema, rec.view_name, cnt;
    END LOOP;

    -- report views that had no matching MariaDB table
    SELECT string_agg(v.viewname, ', ' ORDER BY v.viewname)
      INTO missing
    FROM pg_catalog.pg_views v
    WHERE v.schemaname = v_schema
      AND NOT EXISTS (SELECT 1
                        FROM pg_catalog.pg_class ft
                        JOIN pg_catalog.pg_namespace fns
                          ON fns.oid = ft.relnamespace
                         AND fns.nspname = f_schema
                       WHERE lower(ft.relname) = lower(v.viewname)
                         AND ft.relkind = 'f');

    IF missing IS NOT NULL THEN
        RAISE WARNING 'No matching MariaDB table for views: %', missing;
    END IF;
END $$;

DELETE FROM "Укоз"."Водоёмы сводка";
INSERT INTO "Укоз"."Водоёмы сводка" (geom, "площадь", "название", "название доп", "Построено", "тип", "тип водотока", "Объект Q", "Объект", "№ в ОКН", "Объект URL", "Картинка", "Категория", "Класс объекта")
SELECT geom, "площадь", "название", "название доп", "Построено", "тип", "тип водотока", "Объект Q", "Объект", "№ в ОКН", "Объект URL", "Картинка", "Категория", "Класс объекта" FROM "Бирюлёвский дендропарк"."Водоёмы сводка";

DELETE FROM "Укоз"."ДТС данные";
INSERT INTO "Укоз"."ДТС данные" ("Q", "Назв Викиданные", "Назв ОСМ от Дм", "Назв. ОСМ", "Объект URL", "OSM элемент ДТС", "OSM обсадки", "№ строки Дм", "Годы посадок", "Группа", "Длина аллеи, м., до 10м", "Количество по ведом. 1965 г.", "Наличие комп. пос. 2018 г.", "Примечание", "Формирующий вид", "Кустарник-бордюр", "Название из пр. устр. 1964-1965 гг.", "Дата основания", "Основатель", wkt, "тип", "Категория", "Картинка")
SELECT "Q", "Назв Викиданные", "Назв ОСМ от Дм", "Назв. ОСМ", "Объект URL", "OSM элемент ДТС", "OSM обсадки", "№ строки Дм", "Годы посадок", "Группа", "Длина аллеи, м., до 10м", "Количество по ведом. 1965 г.", "Наличие комп. пос. 2018 г.", "Примечание", "Формирующий вид", "Кустарник-бордюр", "Название из пр. устр. 1964-1965 гг.", "Дата основания", "Основатель", wkt, "тип", "Категория", "Картинка" FROM "Бирюлёвский дендропарк"."ДТС данные";

DELETE FROM "Укоз"."ДТС сводка";
INSERT INTO "Укоз"."ДТС сводка" ("Q", "Назв Викиданные", "Дм", "OSM алл", "OSM обс")
SELECT "Q", "Назв Викиданные", "Дм", "OSM алл", "OSM обс" FROM "Бирюлёвский дендропарк"."ДТС сводка";

DELETE FROM "Укоз"."Кл. аллеи длины";
INSERT INTO "Укоз"."Кл. аллеи длины" ("Q", "№ в ОКН", "Назв Викиданные", "Длина 1997", "Длина Дм", "Длина Викип", "Длина OSM", "qu 1997", "qu Дм")
SELECT "Q", "№ в ОКН", "Назв Викиданные", "Длина 1997", "Длина Дм", "Длина Викип", "Длина OSM", "qu 1997", "qu Дм" FROM "Бирюлёвский дендропарк"."Кл. аллеи длины";

DELETE FROM "Укоз"."Кл. аллеи другое";
INSERT INTO "Укоз"."Кл. аллеи другое" ("Q", "№ в ОКН", "Назв Викиданные", "Аллея", "Обсадки и бордюры", "№ строки Дм", "Группа Дм", "Форм вид Дм", "Форм вид Викип", "Вид или род wiki", "годы Дм", "Наличие комп. пос. 2018 г.", "Кустарник-бордюр", "Примеч Дм", "Примеч Викип", "Участки", "Шаг посадки", "Ширина", "№", "Пункт в ОКН", "URL", "Категория", "Картинка")
SELECT "Q", "№ в ОКН", "Назв Викиданные", "Аллея", "Обсадки и бордюры", "№ строки Дм", "Группа Дм", "Форм вид Дм", "Форм вид Викип", "Вид или род wiki", "годы Дм", "Наличие комп. пос. 2018 г.", "Кустарник-бордюр", "Примеч Дм", "Примеч Викип", "Участки", "Шаг посадки", "Ширина", "№", "Пункт в ОКН", "URL", "Категория", "Картинка" FROM "Бирюлёвский дендропарк"."Кл. аллеи другое";

DELETE FROM "Укоз"."Кл. аллеи названия";
INSERT INTO "Укоз"."Кл. аллеи названия" ("Q", "№ в ОКН", "Назв Викиданные", "Назв. Дм", "ОСМ название", "Назв 1997", "Назв Викип", "Назв 1964")
SELECT "Q", "№ в ОКН", "Назв Викиданные", "Назв. Дм", "ОСМ название", "Назв 1997", "Назв Викип", "Назв 1964" FROM "Бирюлёвский дендропарк"."Кл. аллеи названия";

DELETE FROM "Укоз"."Кл. аллеи сводка";
INSERT INTO "Укоз"."Кл. аллеи сводка" ("Q", "№ в ОКН", "Назв Викиданные", "Дм", "OSM алл", "OSM обс", "1997", "Википедия")
SELECT "Q", "№ в ОКН", "Назв Викиданные", "Дм", "OSM алл", "OSM обс", "1997", "Википедия" FROM "Бирюлёвский дендропарк"."Кл. аллеи сводка";

DELETE FROM "Укоз"."Неполные флористические таблички";
INSERT INTO "Укоз"."Неполные флористические таблички" ("OSM назв", "Викисклад", "Википедия", "wp назв", "на OSM как табличка", title, "Файл", "OSM файл", "Указание на аллею", "Дата установки", "Демонтирована", "От фото до ОСМ точки", "От фотографа до ОСМ точки", "OSM URL", "ВикиСклад URL", "Адрес", "φλ OSM", "φλ₁", "φλ₀")
SELECT "OSM назв", "Викисклад", "Википедия", "wp назв", "на OSM как табличка", title, "Файл", "OSM файл", "Указание на аллею", "Дата установки", "Демонтирована", "От фото до ОСМ точки", "От фотографа до ОСМ точки", "OSM URL", "ВикиСклад URL", "Адрес", "φλ OSM", "φλ₁", "φλ₀" FROM "Бирюлёвский дендропарк"."Неполные флористические таблички";

DELETE FROM "Укоз"."Полные флористические таблички";
INSERT INTO "Укоз"."Полные флористические таблички" ("OSM", "Викисклад", "Википедия", "флора площадки", "OSM URL eq", "Название eq", "род eq", "систематика", "wp назв", "OSM назв", "Демонтирована", "От фото до ОСМ точки", "От фотографа до ОСМ точки", "OSM URL", "ВикиСклад URL", "Адрес", "Уч.", "φλ OSM", "φλ₁", "φλ₀")
SELECT "OSM", "Викисклад", "Википедия", "флора площадки", "OSM URL eq", "Название eq", "род eq", "систематика", "wp назв", "OSM назв", "Демонтирована", "От фото до ОСМ точки", "От фотографа до ОСМ точки", "OSM URL", "ВикиСклад URL", "Адрес", "Уч.", "φλ OSM", "φλ₁", "φλ₀" FROM "Бирюлёвский дендропарк"."Полные флористические таблички";

DELETE FROM "Укоз"."Участки сводка №№";
INSERT INTO "Укоз"."Участки сводка №№" ("Уч.", "Описание", "Контур границ", "OSM URL", "Старые номера", "ОСМ", "ОКН", "каталог Дмитрия", wiki, "проект 1965", "проект 1996 П1", "проект 1996 П2", "проект 1996 П3", "таблички ОСМ", "таблички Википедия")
SELECT "Уч.", "Описание", "Контур границ", "OSM URL", "Старые номера", "ОСМ", "ОКН", "каталог Дмитрия", wiki, "проект 1965", "проект 1996 П1", "проект 1996 П2", "проект 1996 П3", "таблички ОСМ", "таблички Википедия" FROM "Бирюлёвский дендропарк"."Участки сводка №№";

DELETE FROM "Укоз"."Ценные видовые раскрытия eq";
INSERT INTO "Укоз"."Ценные видовые раскрытия eq" ("№", "Назв eq", "α eq", "диапазон eq", "OSM URL eq", "OSM URL", "азимут", "α₀", "назв Википедия", "назв OSM", "OSM α", "ВП α")
SELECT "№", "Назв eq", "α eq", "диапазон eq", "OSM URL eq", "OSM URL", "азимут", "α₀", "назв Википедия", "назв OSM", "OSM α", "ВП α" FROM "Бирюлёвский дендропарк"."Ценные видовые раскрытия eq";

DELETE FROM "Укоз"."№№ пл. сводка адресов";
INSERT INTO "Укоз"."№№ пл. сводка адресов" ("Адрес", wiki, "Уч. w", "№ w", "ОКН", "Уч. ОКН", "№ ОКН", "ОСМ", "Уч. ОСМ", "ref OSM", "объектов OSM", "URL", "каталог Дмитрия", "Уч. Дм", "№₀", "№_ Дм", "каталог табличек", "Уч. т", "№ т", "№_ т")
SELECT "Адрес", wiki, "Уч. w", "№ w", "ОКН", "Уч. ОКН", "№ ОКН", "ОСМ", "Уч. ОСМ", "ref OSM", "объектов OSM", "URL", "каталог Дмитрия", "Уч. Дм", "№₀", "№_ Дм", "каталог табличек", "Уч. т", "№ т", "№_ т" FROM "Бирюлёвский дендропарк"."№№ пл. сводка адресов";

DELETE FROM "Укоз"."№№ пл. сводка №№";
INSERT INTO "Укоз"."№№ пл. сводка №№" ("Адрес", "Уч.", "каталог Дмитрия", "№ Дм", "№стр Дм", "ОКН", "№ ОКН", "Адрес в ОКН", "ОСМ", "№ OSM", "Адрес в ОКН OSM", "URL", wiki, "№ вп", "Адрес в ОКН вп", "проект 1965", "№ 1965", "проект 1996 П1", "№ 1996 П1", "проект 1996 П2", "№ 1996 П2", "eqОКН", "eq №")
SELECT "Адрес", "Уч.", "каталог Дмитрия", "№ Дм", "№стр Дм", "ОКН", "№ ОКН", "Адрес в ОКН", "ОСМ", "№ OSM", "Адрес в ОКН OSM", "URL", wiki, "№ вп", "Адрес в ОКН вп", "проект 1965", "№ 1965", "проект 1996 П1", "№ 1996 П1", "проект 1996 П2", "№ 1996 П2", "eqОКН", "eq №" FROM "Бирюлёвский дендропарк"."№№ пл. сводка №№";
