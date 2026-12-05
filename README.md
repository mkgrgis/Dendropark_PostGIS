# Dendropark PostGIS
Скрипты PostGIS для оценки качества данных [OSM](https://osm.org), [WikiMap](https://commons.wikimedia.org/wiki/Category:Biryulyovskiy_Arboretum), [PastVu](https://pastvu.com/ps?f=r!7395), [Википедии](https://ru.wikipedia.org/wiki/Бирюлёвский_дендрарий) по [Бирюлёвскому дендропарку](https://www.openstreetmap.org/relation/5851116).

**Данный программный продукт не предназначен для Windows или WSL и полностью не работоспособен в этой группе ОС**.

## Подготовка базы данных
1. Установите любую версию PostgreSQL 16+ и преобразователь данных [osmium](https://github.com/joto/osmium). Например, из пакетов deb используя программу `apt`. Типичные названия пакетов `postgresql-19` и `osmium-tool` соотвественно.

Полный список зависимостей компиляции
`apt install -y git make gcc pkg-config libzip-dev libxml2-dev pkg-config postgresql-server-dev-19 libpq-dev`

- `git` - для копирования репозитоия `git clone https://github.com/mkgrgis/Dendropark_PostGIS.git; cd Dendropark_PostGIS` и инициализации подмодулей `git submodule init`
- `make` - для сборки раширений для PostgreSQL, запрашивающих данных из ods файла и Википедии
- `gcc` - для компиляции на языке Си раширений для PostgreSQL, запрашивающих данных из ods файла и Википедии
- `pkg-config` - диспетчер пакетов языка Си для определения положения существующих библиотек
- `libzip-dev` - библиотека алгоритмов архивного формата zip - для раширения, запрашивающего данные из ods файла
- `libxml2-dev` - библиотека XML - для раширения, запрашивающего данные из ods файла
- `postgresql-server-dev-19` - серверная библиотека PostgreSQL для любых расширений
- `libpq-dev` - клиентская библиотека PostgreSQL для любых расширений

Полный список пакетных зависимостей для PostgreSQL
`apt install -y  postgresql-19 postgresql-client-19 postgresql-19-http postgresql-19-mysql-fdw postgresql-19-postgis3 postgresql-19-semver postgresql-contrib-19 osmium-tool`
- `osmium-tool` - программа преобразования OpenStreetMap XML в формат данных PostGIS

2. Создайте пользователя и базу данных для размещения геоданных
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

3. Создайте расширение PostGIS и другие
Убедитесь что расширение http доступно. Оно содержится в пакете ОС с названием вроде `postgresql-**-contrib` или `posrtgresql-**-http` для Вашей версии PostgreSQL.
```bash
psql -d "Геоинформационная система"
```
Скачайте, скомпилируйте и установите себе в PostgreSQL нужной версии
1.  https://github.com/mkgrgis/bytea_unzip
2.  https://github.com/mkgrgis/pg_wget

Выполните SQL от администратора всех БД
```
CREATE EXTENSION postgis;       -- Работа с географическими объектами
CREATE EXTENSION http;          -- Скачка из интернета
CREATE EXTENSION semver;        -- Семантическая версия, так выражен № в паспорте ОКН
CREATE EXTENSION bytea_unzip;   -- Распаковка zip архивов в PostgreSQL и разбор ячеек ODS листов
CREATE EXTENSION pg_wget;       -- Скачка исходного кода разметки статьи Википедии
```

4. Проверьте доступность пространственных типов данных и функций
```sql
select postgis_version();
```
5. Выйдите из терминала БД и административного режима

## Подготовка объектов пространственной аналитики и работа с ними

6. Войдите терминале ОС в каталог данного репозитория
```bash
cd Dendropark-PostGIS
```
7. Создайте таблицы и представления пространственной аналитики, указав нужного Вам пользователя и название БД для геофинормационных работ
```bash
cat 0\ Создание\ базовых\ структур.sql | psql -d "Геоинформационная система" -U "Геоинформатик";
```
8. Выберите активный каталог для ведения архива первичных данных. Оттуда будут вызываться программы. Программы всегда откладывают архивы в активном каталоге на момент из вызова.

9. Настройте своё название БД и имя пользователя в файле текстовом *postgres.url* в выбранном каталоге. Правила написания строки доступа к БД см. в [официальной документации](https://postgrespro.ru/docs/postgresql/18/libpq-connect#LIBPQ-CONNSTRING).

10. Вызовите скрипт для первичного заполнения данных `OSM Дендропарк.sh`. В активном каталоге будут откладываться архивы первичных файлов-документов OSM XML, Wikimedia JOSN и PastVuJSON.

11. Осматривайте представления и создавайте новые!

12. Обновляйте данные таким же вызовом скриптов как в п.10.

### Параметры вызова в скрипте `OSM Дендропарк.sh`

1. Граница скачивания bbox
2. Название схемы для объектов Бирюлёвского дендропарка, всегда `'Бирюлёвский дендропарк'`
