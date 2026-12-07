use РедакцияЖурнала
go

drop table if exists Отзыв
go

drop table if exists Реклама
go

drop table if exists СотрудникДляПубликации
go

drop table if exists Публикация
go

drop table if exists Командировка
go

drop table if exists Выпуск
go

drop table if exists Рубрика
go

drop table if exists Сотрудник
go

drop table if exists Страна
go

drop table if exists Должность
go

create table Должность (
  Код int identity primary key,
  Название varchar(100) NOT NULL unique --одинаковых должностей быть не должно
)
go

create table Страна (
  Код int identity primary key,
  Название varchar(100) NOT NULL unique, --название страны не повторяется
  Континент varchar(50) NOT NULL check (Континент in (
    'Европа', 'Азия', 'Африка', 'Северная Америка',
    'Южная Америка', 'Австралия', 'Антарктида'
  )),
  --континент берётся из списка существующих, чтобы в базе не появлялись опечатки
  Валюта varchar(30) NOT NULL
)
go

create table Сотрудник (
  Код int identity primary key,
  ФИО varchar(100) NOT NULL,
  ДатаРождения date NOT NULL, --дата рождения обязательна: по ней отличают сотрудников и знают возраст
  КодДолжности int NOT NULL references Должность(Код)
)
go

create table Рубрика (
  Код int identity primary key,
  Название varchar(100) NOT NULL unique, --название рубрики не должно повторяться
  Описание varchar(200) --дополнительные сведения о рубрике, их может и не быть
)
go

create table Выпуск (
  Код int identity primary key,
  НомерВыпуска int NOT NULL unique check (НомерВыпуска > 0),
  --номер выпуска уникален и не может быть нулевым или отрицательным
  ДатаВыпуска date NOT NULL default getdate(),
  --в базу заносится информация по выпуску в момент его выхода
  Тираж int NOT NULL check (Тираж > 0),
  --тираж не бывает нулевым или отрицательным: печатается хотя бы один экземпляр
  ОбъемСтраниц int NOT NULL check (ОбъемСтраниц > 0),
  --у выпуска должна быть хотя бы одна страница
  Стоимость int NOT NULL check (Стоимость >= 0)
  --отрицательной цены быть не может, но выпуск может раздаваться бесплатно (0)
)
go

create table Командировка (
  Код int identity primary key,
  Цель varchar(200) NOT NULL,
  ДатаНачала date NOT NULL,
  ДатаКонца date NOT NULL,
  КодСотрудника int NOT NULL references Сотрудник(Код),
  КодСтраны int NOT NULL references Страна(Код),
  check (ДатаКонца >= ДатаНачала)
  --командировка не может закончиться раньше, чем началась
)
go

create table Публикация (
  Код int identity primary key,
  Заголовок varchar(200) NOT NULL,
  ДатаПубликации date NOT NULL,
  КодВыпуска int NOT NULL references Выпуск(Код),
  КодРубрики int NOT NULL references Рубрика(Код)
)
go

create table СотрудникДляПубликации (
  Код int identity primary key,
  Роль varchar(100) NOT NULL, --роль в материале: автор, редактор, корректор и т.д.
  КодСотрудника int NOT NULL references Сотрудник(Код),
  КодПубликации int NOT NULL references Публикация(Код),
  unique (КодСотрудника, КодПубликации, Роль)
  --сотрудник не указывается в одной публикации дважды с одной и той же ролью
)
go

create table Реклама (
  Код int identity primary key,
  Название varchar(100) NOT NULL,
  Стоимость int NOT NULL check (Стоимость > 0),
  --реклама всегда платная: нулевая и отрицательная стоимость недопустимы
  КодВыпуска int NOT NULL references Выпуск(Код)
)
go

create table Отзыв (
  Код int identity primary key,
  Оценка int NOT NULL check (Оценка >= 1 and Оценка <= 5),
  --оценка ставится по пятибалльной шкале, меньше 1 и больше 5 быть не может
  ДатаОтзыва date NOT NULL default getdate(),
  --отзыв заносится в базу в момент его написания
  КодВыпуска int NOT NULL references Выпуск(Код)
)
go
