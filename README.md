# Dendropark PostGIS
Скрипты PostGIS для оценки качества данных [OSM](https://osm.org), [WikiMap](https://commons.wikimedia.org/wiki/Category:Biryulyovskiy_Arboretum), [PastVu](https://pastvu.com/ps?f=r!7395), [Википедии](https://ru.wikipedia.org/wiki/Бирюлёвский_дендрарий) по [Бирюлёвскому дендропарку](https://www.openstreetmap.org/relation/5851116).

**Данный программный продукт не предназначен для Windows или WSL и полностью не работоспособен в этой группе ОС**.

## Подготовка базы данных
1. Установите любую версию PostgreSQL 16+ и преобразователь данных [osmium](https://github.com/joto/osmium). Например, из пакетов deb, используя программу `apt`. Типичные названия пакетов `postgresql-19` и `osmium-tool` соотвественно. Вместо 19 везде используейте свою версию 18, 17 или 16 если у Вас другая.

Полный список зависимостей компиляции
`apt install -y git make gcc pkg-config libzip-dev libxml2-dev pkg-config postgresql-server-dev-19 libpq-dev`

- `git` - для копирования репозитория `git clone https://github.com/mkgrgis/Dendropark_PostGIS.git; cd Dendropark_PostGIS` и инициализации подмодулей `git submodule init`
- `make` - для сборки расширений для PostgreSQL, запрашивающих данные из ods файла и Википедии
- `gcc` - для компиляции на языке Си расширений для PostgreSQL, запрашивающих данные из ods файла и Википедии
- `pkg-config` - диспетчер пакетов языка Си для определения положения существующих библиотек
- `libzip-dev` - библиотека алгоритмов архивного формата zip - для расширения, запрашивающего данные из ods файла
- `libxml2-dev` - библиотека XML - для расширения, запрашивающего данные из ods файла
- `postgresql-server-dev-19` - серверная библиотека PostgreSQL для любых расширений
- `libpq-dev` - клиентская библиотека PostgreSQL для любых расширений

Полный список пакетных зависимостей для PostgreSQL
`apt install -y  postgresql-19 postgresql-client-19 postgresql-19-http postgresql-19-mysql-fdw postgresql-19-postgis3 postgresql-19-semver postgresql-contrib-19 osmium-tool`

Для более ранних версий используйте название пакета `postgresql-18-postgis` или соответствующий для более ранней версии: `postgresql-17-postgis` и `postgresql-16-postgis`.

- `osmium-tool` - программа преобразования OpenStreetMap XML в формат данных PostGIS

2. Скачайте репозиторий и получите актуальные версии подмодулей
```sh
git clone https://github.com/mkgrgis/Dendropark_PostGIS.git;
cd Dendropark_PostGIS;
git submodule init;
git submodule update --init;
```

Скачайте, скомпилируйте и установите себе в PostgreSQL нужной версии

2.1.  https://github.com/mkgrgis/bytea_unzip
```sh
cd bytea_unzip;
make USE_PGXS=1;
sudo make install USE_PGXS=1;
make clean USE_PGXS=1;
cd ..;
```
2.2.  https://github.com/mkgrgis/pg_wget
```sh
cd pg_wget;
make USE_PGXS=1;
sudo make install USE_PGXS=1;
make clean USE_PGXS=1;
cd ..;
```

3. Создайте пользователя и базу данных для размещения геоданных
```bash
sudo -u postgres bash;
psql
```
Вы можете выбрать любые имена, например:
```sql
CREATE USER "Геоинформатик" LOGIN PASSWORD 'password';
CREATE DATABASE "Геоинформационная система" OWNER "Геоинформатик";
\q
```

4. Создайте все нужные расширения для PostgreSQL
```bash
sudo -u postgres psql -d "Геоинформационная система";
```
Выполните SQL от администратора всех БД
```
CREATE EXTENSION postgis;       -- Работа с географическими объектами
select postgis_version();       -- Проверьте доступность пространственных типов данных и функций

CREATE EXTENSION http;          -- Скачка из интернета

ALTER DATABASE "Геоинформационная система" SET http.timeout_msec = 30000; -- Разрешить долгие закачки в БД
-- ALTER SYSTEM SET http.timeout_msec = 30000; -- Разрешить долгие закачки, но во всей системе БД
-- SELECT pg_reload_conf();

CREATE EXTENSION semver;        -- Семантическая версия, так выражен № в паспорте ОКН
CREATE EXTENSION bytea_unzip;   -- Распаковка zip архивов в PostgreSQL и разбор ячеек ODS листов
CREATE EXTENSION pg_wget;       -- Скачка исходного кода разметки статьи Википедии
```

Выйдите из терминала БД и административного режима

## Подготовка объектов пространственной аналитики и работа с ними

5. Загрузите и осматривайте объекты пространственной аналитики

- Перейдите в каталог репозитория,
- установите переменные для подключения к БД по своему вкусу используя образец,
- загрузите данные себе,
- осматрвиайте представления и таблицы,
- придумывайте свои запросы

```bash
cd Dendropark-PostGIS;
export PGUSER="Геоинформатик" PGDATABASE='Геоинформационная система' PGHOST='127.0.0.1' PGPORT=5432;
PGPASSWORD='password';

# Неизменяемые данные из документов
SQL/1941+1965+1997+паспортОКН→БД.sh;

# Свежая версия данных ОСМ
SQL/OSM→БД.sh;

# Данные PastVu, Wikidata, Wikicommons, фотосайта Московские парки
# и объединяющие всех их валидаторы
SQL/PastVu+ВикиДанные+ВикиСклад+МосковскиеПарки+валидаторы→БД.sh;
```

6. При загрузке данных из ОСМ активный каталог будет использоваться для ведения архива первичных данных. Скрипт для обновления данных `bash/OSM Дендропарк.sh`. В активном каталоге будут откладываться архивы первичных файлов-документов OSM XML.

### Параметры вызова в скрипте `OSM Дендропарк.sh`

1. Граница скачивания bbox
2. Название схемы для объектов Бирюлёвского дендропарка, всегда `'Бирюлёвский дендропарк'`
