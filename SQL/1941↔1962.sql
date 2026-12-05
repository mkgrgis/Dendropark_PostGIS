create schema if not exists "Бирюлёвский дендропарк";

CREATE TABLE "Бирюлёвский дендропарк"."1941↔1962" (
	"Квартал 1941" smallint NOT NULL,
	"Литера 1941" char(1) NOT NULL,
	"Квартал 1962" smallint NOT NULL,
	"Площадка 1962" varchar(4) NOT NULL,
	"Пересекается" bool DEFAULT 0::bool NOT NULL,
	"Тождественна" bool DEFAULT 0::bool NOT NULL, -- Не более 20% площади разницы
	"Совпадает состав" bool DEFAULT 0::bool NOT NULL, -- Есть совпадение хоть по одному виду
	"Примечание" text NULL
);

-- Column comments

COMMENT ON COLUMN "Бирюлёвский дендропарк"."1941↔1962"."Тождественна" IS 'Не более 20% площади разницы';
COMMENT ON COLUMN "Бирюлёвский дендропарк"."1941↔1962"."Совпадает состав" IS 'Есть совпадение хоть по одному виду';
