create table "Бирюлёвский дендропарк: PastVu"."Архив изображений" (
"URL" text not null primary key,
"img" bytea not null,
t timestamp with time zone not null default now()
);

-- Может отвечать долго, хотя обычно в 5 секунд укладывается с запасом
set http.timeout_msec = 200000;

-- Скачка архива по частям в случайном порядке
insert into "Бирюлёвский дендропарк: PastVu"."Архив изображений" ("URL", "img")
with c as (
select *
  from "Бирюлёвский дендропарк: PastVu"."PastVu парк ∀"
 where "imgURL" not in (select "URL" from "Бирюлёвский дендропарк: PastVu"."Архив изображений" )
 order by random()
 limit 10
)
select c."imgURL" || pg_sleep(0.5), text_to_bytea(h.content)
  from c, http_get(c."imgURL") h
returning "URL";