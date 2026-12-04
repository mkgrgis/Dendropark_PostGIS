CREATE TABLE `Водоёмы сводка` (
    `geom` text,
    `площадь` double,
    `название` text,
    `название доп` text,
    `WikidataQ` text,
    `Построено` text,
    `тип` text,
    `тип водотока` text,
    `Объект Q` varchar(64),
    `Объект` text,
    `№ в ОКН` text,
    `Объект URL` text,
    `Картинка` text,
    `Категория` text,
    `Класс объекта` text
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `ДТС данные` (
    `Q` varchar(64),
    `Назв Викиданные` text,
    `Назв ОСМ от Дм` text,
    `Назв. ОСМ` text,
    `Объект URL` text,
    `OSM элемент ДТС` text,
    `OSM обсадки` text,
    `№ строки Дм` bigint,
    `Годы посадок` text,
    `Группа` text,
    `Длина аллеи, м., до 10м` text,
    `Количество по ведом. 1965 г.` text,
    `Наличие комп. пос. 2018 г.` text,
    `Примечание` text,
    `Формирующий вид` text,
    `Кустарник-бордюр` text,
    `Название из пр. устр. 1964-1965 гг.` text,
    `Дата основания` text,
    `Основатель` text,
    `wkt` text,
    `тип` text,
    `Категория` text,
    `Картинка` text
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `ДТС сводка` (
    `Q` varchar(64),
    `Назв Викиданные` text,
    `Дм` text,
    `OSM алл` text,
    `OSM обс` text
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `Кл. аллеи длины` (
    `Q` varchar(64),
    `№ в ОКН` text,
    `Назв Викиданные` text,
    `Длина 1997` smallint,
    `Длина Дм` text,
    `Длина Викип` text,
    `Длина OSM` int,
    `qu 1997` text,
    `qu Дм` smallint
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `Кл. аллеи другое` (
    `Q` varchar(64),
    `№ в ОКН` text,
    `Назв Викиданные` text,
    `Аллея` text,
    `Обсадки и бордюры` text,
    `№ строки Дм` bigint,
    `Группа Дм` text,
    `Форм вид Дм` text,
    `Форм вид Викип` text,
    `Вид или род wiki` text,
    `годы Дм` text,
    `Наличие комп. пос. 2018 г.` text,
    `Кустарник-бордюр` text,
    `Примеч Дм` text,
    `Примеч Викип` text,
    `Участки` json,
    `Шаг посадки` float,
    `Ширина` float,
    `№` smallint,
    `Пункт в ОКН` text,
    `URL` text,
    `Категория` text,
    `Картинка` text
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `Кл. аллеи названия` (
    `Q` varchar(64),
    `№ в ОКН` text,
    `Назв Викиданные` text,
    `Назв. Дм` text,
    `ОСМ название` text,
    `Назв 1997` varchar(64),
    `Назв Викип` text,
    `Назв 1964` text
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `Кл. аллеи сводка` (
    `Q` varchar(64),
    `№ в ОКН` text,
    `Назв Викиданные` text,
    `Дм` text,
    `OSM алл` text,
    `OSM обс` text,
    `1997` text,
    `Википедия` text
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `Неполные флористические таблички` (
    `OSM назв` text,
    `Викисклад` text,
    `Википедия` text,
    `wp назв` text,
    `на OSM как табличка` text,
    `title` text,
    `Файл` text,
    `OSM файл` text,
    `Указание на аллею` text,
    `Дата установки` text,
    `Демонтирована` text,
    `От фото до ОСМ точки` decimal(65,30),
    `От фотографа до ОСМ точки` decimal(65,30),
    `OSM URL` text,
    `ВикиСклад URL` text,
    `Адрес` text,
    `φλ OSM` text,
    `φλ₁` text,
    `φλ₀` text
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `Полные флористические таблички` (
    `OSM` text,
    `Викисклад` text,
    `Википедия` text,
    `флора площадки` text,
    `OSM URL eq` text,
    `Название eq` text,
    `род eq` text,
    `систематика` text,
    `wp назв` text,
    `OSM назв` text,
    `Демонтирована` text,
    `От фото до ОСМ точки` decimal(65,30),
    `От фотографа до ОСМ точки` decimal(65,30),
    `OSM URL` text,
    `ВикиСклад URL` text,
    `Адрес` text,
    `Уч.` smallint,
    `φλ OSM` text,
    `φλ₁` text,
    `φλ₀` text
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `Участки сводка №№` (
    `Уч.` smallint,
    `Описание` text,
    `Контур границ` text,
    `OSM URL` text,
    `Старые номера` json,
    `ОСМ` text,
    `ОКН` text,
    `каталог Дмитрия` text,
    `wiki` text,
    `проект 1965` text,
    `проект 1996 П1` text,
    `проект 1996 П2` text,
    `проект 1996 П3` text,
    `таблички ОСМ` text,
    `таблички Википедия` text
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `Ценные видовые раскрытия eq` (
    `№` smallint,
    `Назв eq` text,
    `α eq` text,
    `диапазон eq` text,
    `OSM URL eq` text,
    `OSM URL` text,
    `азимут` float,
    `α₀` double,
    `назв Википедия` text,
    `назв OSM` text,
    `OSM α` text,
    `ВП α` text
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `№№ пл. сводка адресов` (
    `Адрес` text,
    `wiki` text,
    `Уч. w` smallint,
    `№ w` text,
    `ОКН` text,
    `Уч. ОКН` smallint,
    `№ ОКН` text,
    `ОСМ` text,
    `Уч. ОСМ` smallint,
    `ref OSM` text,
    `№ пОКН` smallint,
    `объектов OSM` smallint,
    `URL` text,
    `каталог Дмитрия` text,
    `Уч. Дм` smallint,
    `№₀` smallint,
    `№_ Дм` text,
    `каталог табличек` text,
    `Уч. т` smallint,
    `№ т` text,
    `№_ т` smallint
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `№№ пл. сводка №№` (
    `Адрес` text,
    `Уч.` smallint,
    `каталог Дмитрия` text,
    `№ Дм` text,
    `№стр Дм` bigint,
    `ОКН` text,
    `№ ОКН` varchar(8),
    `Адрес в ОКН` text,
    `ОСМ` text,
    `№ OSM` text,
    `Адрес в ОКН OSM` text,
    `URL` text,
    `wiki` text,
    `№ вп` text,
    `Адрес в ОКН вп` text,
    `проект 1965` text,
    `№ 1965` text,
    `проект 1996 П1` text,
    `№ 1996 П1` smallint,
    `проект 1996 П2` text,
    `№ 1996 П2` smallint,
    `проект 1996 П3` text,
    `№ 1996 П3` smallint,
    `eqОКН` text,
    `eq №` text
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;