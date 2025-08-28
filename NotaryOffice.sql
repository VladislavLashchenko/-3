-------------------------------------------------------------
-- ПРАКТИЧНА РОБОТА №3
-- Варіант 14: Нотаріальна контора
-- Мета: створення бази даних, таблиць, внесення тестових даних 
--       та виконання 12 запитів різної складності у MS SQL Server
-------------------------------------------------------------

-------------------------------------------------------------
-- 1. Створення бази даних
-------------------------------------------------------------
CREATE DATABASE NotaryOffice;  -- створюємо нову БД з назвою "NotaryOffice"
GO

-- Переходимо в цю базу для подальшої роботи
USE NotaryOffice;
GO

-------------------------------------------------------------
-- 2. Створення таблиць
-------------------------------------------------------------

-- Таблиця "Клієнти"
CREATE TABLE Clients (
    ClientId INT PRIMARY KEY IDENTITY(1,1), -- унікальний ID клієнта (PK, автоінкремент)
    Name NVARCHAR(100) NOT NULL,            -- назва компанії або ім’я ФОП
    ActivityType NVARCHAR(100),             -- вид діяльності клієнта
    Address NVARCHAR(200),                  -- адреса
    Phone NVARCHAR(20)                      -- телефон
);

-- Таблиця "Послуги"
CREATE TABLE Services (
    ServiceId INT PRIMARY KEY IDENTITY(1,1), -- унікальний ID послуги (PK)
    Title NVARCHAR(100) NOT NULL,            -- назва послуги
    Description NVARCHAR(300)                -- опис послуги
);

-- Таблиця "Угоди"
CREATE TABLE Deals (
    DealId INT PRIMARY KEY IDENTITY(1,1),    -- унікальний номер угоди (PK)
    ClientId INT NOT NULL,                   -- ID клієнта (FK → Clients.ClientId)
    ServiceId INT NOT NULL,                  -- ID послуги (FK → Services.ServiceId)
    Amount DECIMAL(12,2) NOT NULL,           -- сума угоди
    Commission DECIMAL(12,2) NOT NULL,       -- комісія (дохід контори)
    DealDescription NVARCHAR(300),           -- опис угоди
    FOREIGN KEY (ClientId) REFERENCES Clients(ClientId),
    FOREIGN KEY (ServiceId) REFERENCES Services(ServiceId)
);

-------------------------------------------------------------
-- 3. Наповнення таблиць тестовими даними
-------------------------------------------------------------

-- Додаємо клієнтів
INSERT INTO Clients (Name, ActivityType, Address, Phone) VALUES
(N'ТОВ Альфа', N'Будівництво', N'м. Київ, вул. Хрещатик, 12', N'380501112233'),
(N'ФОП Бондаренко', N'Роздрібна торгівля', N'м. Дніпро, вул. Гагаріна, 25', N'380931234567'),
(N'ТОВ Юрконсалт', N'Юридичні послуги', N'м. Харків, вул. Сумська, 80', N'380671234999');

-- Додаємо послуги
INSERT INTO Services (Title, Description) VALUES
(N'Оформлення довіреності', N'Нотаріальне завірення довіреності'),
(N'Посвідчення договору', N'Юридичне оформлення договорів'),
(N'Спадкові справи', N'Консультація та ведення спадкових справ');

-- Додаємо угоди
INSERT INTO Deals (ClientId, ServiceId, Amount, Commission, DealDescription) VALUES
(1, 1, 5000.00, 500.00, N'Довіреність на представництво'),
(2, 2, 20000.00, 1500.00, N'Договір купівлі-продажу'),
(3, 3, 10000.00, 1000.00, N'Ведення спадкової справи'),
(1, 2, 15000.00, 1200.00, N'Посвідчення договору оренди');

-------------------------------------------------------------
-- 4. Запити (12 прикладів від простих до складних)
-------------------------------------------------------------

-- 1. Вивести всіх клієнтів
SELECT * 
FROM Clients;
-- Показуємо повну таблицю Clients

-- 2. Вивести всі послуги
SELECT Title, Description 
FROM Services;
-- Список всіх послуг нотаріальної контори

-- 3. Вивести всі угоди з деталями клієнтів і послуг
SELECT D.DealId, C.Name AS ClientName, S.Title AS ServiceTitle, 
       D.Amount, D.Commission
FROM Deals D
JOIN Clients C ON D.ClientId = C.ClientId
JOIN Services S ON D.ServiceId = S.ServiceId;
-- Отримуємо повний звіт: клієнт, послуга, сума, комісія

-- 4. Угоди клієнта "ТОВ Альфа"
SELECT * 
FROM Deals
WHERE ClientId = 1;
-- Фільтруємо всі угоди лише для клієнта з ID=1

-- 5. Кількість угод по кожному клієнту
SELECT C.Name, COUNT(D.DealId) AS DealCount
FROM Clients C
JOIN Deals D ON C.ClientId = D.ClientId
GROUP BY C.Name;
-- Підрахунок кількості угод на кожного клієнта

-- 6. Середня сума угод
SELECT AVG(Amount) AS AvgAmount 
FROM Deals;
-- Середнє значення всіх сум угод

-- 7. Найбільша угода та клієнт, який її уклав
SELECT TOP 1 C.Name, D.Amount
FROM Deals D
JOIN Clients C ON D.ClientId = C.ClientId
ORDER BY D.Amount DESC;
-- Вибираємо угоду з найбільшою сумою

-- 8. Угоди із сумою понад 10000
SELECT * 
FROM Deals
WHERE Amount > 10000;
-- Фільтр по сумі угоди

-- 9. Вивести клієнтів у алфавітному порядку
SELECT * 
FROM Clients 
ORDER BY Name ASC;
-- Сортуємо клієнтів за назвою

-- 10. Загальний дохід контори (сума всіх комісійних)
SELECT SUM(Commission) AS TotalIncome 
FROM Deals;
-- Підраховуємо скільки всього заробила контора

-- 11. Клієнти з більш ніж однією угодою
SELECT C.Name, COUNT(D.DealId) AS DealsCount
FROM Clients C
JOIN Deals D ON C.ClientId = D.ClientId
GROUP BY C.Name
HAVING COUNT(D.DealId) > 1;
-- Вибираємо лише тих клієнтів, які мають більше ніж одну угоду

-- 12. Найчастіше замовлювана послуга
SELECT TOP 1 S.Title, COUNT(*) AS UsageCount
FROM Deals D
JOIN Services S ON D.ServiceId = S.ServiceId
GROUP BY S.Title
ORDER BY UsageCount DESC;
-- Знаходимо послугу, яка найчастіше використовується у договорах
