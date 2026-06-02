CREATE DATABASE salon;
USE salon;

CREATE TABLE Roles (
    Id INT PRIMARY KEY IDENTITY,
    Name NVARCHAR(50) NOT NULL
);

CREATE TABLE Users (
    Id INT PRIMARY KEY IDENTITY,
    FirstName NVARCHAR(100) NOT NULL,
    LastName NVARCHAR(100) NOT NULL,
    Email NVARCHAR(150) NOT NULL UNIQUE,
    PasswordHash NVARCHAR(255) NOT NULL,
    PhoneNumber NVARCHAR(20) NULL,
    RoleId INT NOT NULL FOREIGN KEY REFERENCES Roles(Id),
    IsEmailVerified BIT DEFAULT 0,
    TwoFactorCode NVARCHAR(10) NULL,
    TwoFactorExpiry DATETIME NULL,
    CreatedAt DATETIME DEFAULT GETDATE()
);

CREATE TABLE Staff (
    Id INT PRIMARY KEY IDENTITY,
    FirstName NVARCHAR(100) NOT NULL,
    LastName NVARCHAR(100) NOT NULL,
    Email NVARCHAR(150) NULL,
    PhoneNumber NVARCHAR(20) NULL,
    Bio NVARCHAR(500) NULL,
    IsActive BIT DEFAULT 1,
    CreatedAt DATETIME DEFAULT GETDATE()
);

CREATE TABLE Services (
    Id INT PRIMARY KEY IDENTITY,
    Name NVARCHAR(100) NOT NULL,
    Description NVARCHAR(255) NULL,
    DurationMinutes INT NOT NULL,
    Price DECIMAL(10,2) NOT NULL,
    IsActive BIT DEFAULT 1
);

CREATE TABLE StaffServices (
    Id INT PRIMARY KEY IDENTITY,
    StaffId INT NOT NULL FOREIGN KEY REFERENCES Staff(Id),
    ServiceId INT NOT NULL FOREIGN KEY REFERENCES Services(Id)
);

CREATE TABLE WorkingHours (
    Id INT PRIMARY KEY IDENTITY,
    StaffId INT NOT NULL FOREIGN KEY REFERENCES Staff(Id),
    DayOfWeek INT NOT NULL,
    StartTime TIME NOT NULL,
    EndTime TIME NOT NULL,
    IsWorkingDay BIT DEFAULT 1
);

CREATE TABLE Appointments (
    Id INT PRIMARY KEY IDENTITY,
    UserId INT NOT NULL FOREIGN KEY REFERENCES Users(Id),
    StaffId INT NOT NULL FOREIGN KEY REFERENCES Staff(Id),
    ServiceId INT NOT NULL FOREIGN KEY REFERENCES Services(Id),
    AppointmentDate DATETIME NOT NULL,
    Status NVARCHAR(50) DEFAULT 'Pending',
    Notes NVARCHAR(500) NULL,
    CreatedAt DATETIME DEFAULT GETDATE()
);

CREATE TABLE Payments (
    Id INT PRIMARY KEY IDENTITY,
    AppointmentId INT NOT NULL FOREIGN KEY REFERENCES Appointments(Id),
    Amount DECIMAL(10,2) NOT NULL,
    PaymentDate DATETIME DEFAULT GETDATE(),
    PaymentMethod NVARCHAR(50) NOT NULL,
    Status NVARCHAR(50) DEFAULT 'Pending'
);

CREATE TABLE Reviews (
    Id INT PRIMARY KEY IDENTITY,
    UserId INT NOT NULL FOREIGN KEY REFERENCES Users(Id),
    StaffId INT NOT NULL FOREIGN KEY REFERENCES Staff(Id),
    AppointmentId INT NOT NULL FOREIGN KEY REFERENCES Appointments(Id),
    Rating INT NOT NULL CHECK (Rating BETWEEN 1 AND 5),
    Comment NVARCHAR(500) NULL,
    CreatedAt DATETIME DEFAULT GETDATE()
);

CREATE TABLE Notifications (
    Id INT PRIMARY KEY IDENTITY,
    UserId INT NOT NULL FOREIGN KEY REFERENCES Users(Id),
    Title NVARCHAR(150) NOT NULL,
    Message NVARCHAR(500) NOT NULL,
    IsRead BIT DEFAULT 0,
    CreatedAt DATETIME DEFAULT GETDATE()
);

INSERT INTO Roles (Name) VALUES ('Admin'), ('User');

INSERT INTO Services (Name, Description, DurationMinutes, Price) VALUES
('Sisanje', 'Klasicno sisanje', 30, 15.00),
('Brijanje', 'Klasicno brijanje', 20, 10.00),
('Sisanje + Brijanje', 'Kombinovano', 45, 22.00),
('Farbanje', 'Farbanje kose', 90, 50.00),
('Tretman kose', 'Njega i tretman', 60, 35.00);