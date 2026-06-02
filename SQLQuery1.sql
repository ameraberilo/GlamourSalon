USE salon;
ALTER TABLE Users ALTER COLUMN PasswordHash NVARCHAR(500) NOT NULL;
ALTER TABLE Users ALTER COLUMN TwoFactorCode NVARCHAR(500) NULL;

USE salon;
DELETE FROM Users WHERE Email = 'aameraberilo1@gmail.com';

USE salon;
INSERT INTO Services (Name, Description, DurationMinutes, Price) VALUES
('Musko sisanje', 'Klasicno musko sisanje sa stilizovanjem', 30, 15.00),
('Zensko sisanje', 'Pranje, sisanje i susenje', 60, 35.00),
('Brijanje brade', 'Klasicno brijanje brade britvom', 20, 10.00),
('Farbanje pune kose', 'Farbanje cijele kose po zelji', 120, 60.00),
('Pramenovi', 'Klasicni ili moderni pramenovi', 90, 50.00),
('Tretman keratinom', 'Izravnavanje i njega kose keratinom', 120, 80.00),
('Djecije sisanje', 'Sisanje za djecu do 12 godina', 20, 10.00),
('Feniranje', 'Pranje i feniranje kose', 40, 20.00),
('Ombre boja', 'Gradijent boja po zelji', 150, 75.00),
('Manikir', 'Njegovanje i lakiranje noktiju', 45, 25.00);

USE salon;
ALTER TABLE Services ADD Category NVARCHAR(100) NULL;

UPDATE Services SET Category = 'Frizura' WHERE Name IN ('Musko sisanje', 'Zensko sisanje', 'Djecije sisanje', 'Feniranje');
UPDATE Services SET Category = 'Bojanje' WHERE Name IN ('Farbanje pune kose', 'Pramenovi', 'Ombre boja');
UPDATE Services SET Category = 'Manikura' WHERE Name IN ('Manikir');
UPDATE Services SET Category = 'Tretmani' WHERE Name IN ('Tretman keratinom', 'Brijanje brade');
UPDATE Services SET Category = 'Sisanje' WHERE Name IN ('Sisanje', 'Brijanje');

USE salon;


INSERT INTO Staff (FirstName, LastName, Email, PhoneNumber, Bio, IsActive) VALUES
('Amra', 'Hodzic', 'amra@salonglamour.ba', '+387 61 111 111', 'Strucnjak za frizure i bojanje sa 10 godina iskustva.', 1),
('Lejla', 'Mujic', 'lejla@salonglamour.ba', '+387 61 222 222', 'Specijalist za manikuru, pedikuru i njegu noktiju.', 1),
('Merima', 'Begic', 'merima@salonglamour.ba', '+387 61 333 333', 'Ekspert za tretmane lica i masazu.', 1),
('Selma', 'Kovac', 'selma@salonglamour.ba', '+387 61 444 444', 'Frizерка specijalizovana za vjencanе frizure.', 1),
('Ajna', 'Smajic', 'ajna@salonglamour.ba', '+387 61 555 555', 'Strucnjak za bojanje i moderne tehnike farbanja.', 1);


INSERT INTO Services (Name, Description, DurationMinutes, Price, IsActive, Category) VALUES
('Pedikura klasicna', 'Klasicna pedikura sa lakiranjem', 60, 30.00, 1, 'Pedikura'),
('Pedikura spa', 'Opustajuca spa pedikura', 75, 40.00, 1, 'Pedikura'),
('Masaza ledja', 'Opustajuca masaza ledja', 60, 45.00, 1, 'Masaza'),
('Masaza cijelog tijela', 'Relaksirajuca masaza cijelog tijela', 90, 70.00, 1, 'Masaza'),
USE salon;
UPDATE Staff SET Bio = 'Frizerka specijalizovana za vjencane frizure.' 
WHERE FirstName = 'Selma';


('Tretman lica basic', 'Osnovno ciscenje i njega lica', 45, 35.00, 1, 'Tretmani lica'),
('Anti-age tretman', 'Tretman protiv starenja koze', 60, 55.00, 1, 'Tretmani lica');