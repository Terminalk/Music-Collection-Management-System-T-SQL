USE master;
GO

-- Jeśli baza już istnieje, usuwamy ją, aby móc stworzyć czystą wersję
IF DB_ID('MusicCollection') IS NOT NULL
BEGIN
    ALTER DATABASE MusicCollection SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE MusicCollection;
END
GO

CREATE DATABASE MusicCollection;
GO

USE MusicCollection;
GO

-- 1. Tabela Gatunek
CREATE TABLE Gatunek (
    ID_gatunku INT PRIMARY KEY IDENTITY(1,1) NOT NULL,
    Nazwa_gatunku NVARCHAR(50) NOT NULL,
    Opis_gatunku NVARCHAR(MAX)
);

-- 2. Tabela Wykonawca
CREATE TABLE Wykonawca (
    ID_wykonawcy INT PRIMARY KEY IDENTITY(1,1) NOT NULL,
    Nazwa_wykonawcy NVARCHAR(100) NOT NULL,
    Kraj_pochodzenia NVARCHAR(50) NOT NULL,
    ID_gatunku INT NOT NULL,
    CONSTRAINT FK_Wykonawca_Gatunek FOREIGN KEY (ID_gatunku) REFERENCES Gatunek(ID_gatunku)
);

-- 3. Tabela Użytkownik
CREATE TABLE Użytkownik (
    ID_użytkownika INT PRIMARY KEY IDENTITY(1,1) NOT NULL,
    Login NVARCHAR(50) NOT NULL UNIQUE,
    Hasło NVARCHAR(100) NOT NULL,
    Imię NVARCHAR(50) NOT NULL,
    Nazwisko NVARCHAR(50) NOT NULL,
    Email NVARCHAR(100) NOT NULL,
    Data_rejestracji DATETIME NOT NULL DEFAULT GETDATE(),
    INDEX idx_Email (Email)
);

-- 4. Tabela Utwór
CREATE TABLE Utwór (
    ID_utworu INT PRIMARY KEY IDENTITY(1,1) NOT NULL,
    Tytuł_utworu NVARCHAR(100) NOT NULL,
    Czas_trwania TIME NOT NULL CHECK (Czas_trwania >= '00:00:00' AND Czas_trwania <= '23:59:59'),
    ID_albumu INT NOT NULL,
    CONSTRAINT FK_Utwor_Album FOREIGN KEY (ID_albumu) REFERENCES Album(ID_albumu)
);

-- 5. Tabela Album
CREATE TABLE Album (
    ID_albumu INT PRIMARY KEY IDENTITY(1,1) NOT NULL,
    Tytuł_albumu NVARCHAR(100) NOT NULL,
    Rok_wydania INT NOT NULL CHECK (Rok_wydania > 1900),
    ID_Wykonawcy INT NOT NULL,
    ID_Gatunku INT NOT NULL,
    CONSTRAINT FK_Album_Wykonawca FOREIGN KEY (ID_Wykonawcy) REFERENCES Wykonawca(ID_wykonawcy),
    CONSTRAINT FK_Album_Gatunek FOREIGN KEY (ID_Gatunku) REFERENCES Gatunek(ID_gatunku)
);

-- 6. Tabela Kolekcja_użytkownika
CREATE TABLE Kolekcja_użytkownika (
    ID_kolekcji INT PRIMARY KEY IDENTITY(1,1) NOT NULL,
    ID_albumu INT NOT NULL,
    ID_użytkownika INT NOT NULL,
    Data_dodania_do_kolekcji DATETIME NOT NULL DEFAULT GETDATE(),
    CONSTRAINT FK_Kolekcja_Album FOREIGN KEY (ID_albumu) REFERENCES Album(ID_albumu),
    CONSTRAINT FK_Kolekcja_Użytkownik FOREIGN KEY (ID_użytkownika) REFERENCES Użytkownik(ID_użytkownika),
    INDEX idx_Kolekcja_użytkownika (ID_użytkownika, ID_albumu)
);

-- 7. Tabela Ocena_albumu
CREATE TABLE Ocena_albumu (
    ID_oceny INT PRIMARY KEY IDENTITY(1,1) NOT NULL,
    ID_użytkownika INT NOT NULL,
    ID_albumu INT NOT NULL,
    Ocena INT NOT NULL CHECK (Ocena >= 1 AND Ocena <= 5),
    Komentarz NVARCHAR(MAX),
    CONSTRAINT FK_Ocena_Użytkownik FOREIGN KEY (ID_użytkownika) REFERENCES Użytkownik(ID_użytkownika),
    CONSTRAINT FK_Ocena_Album FOREIGN KEY (ID_albumu) REFERENCES Album(ID_albumu),
    INDEX idx_Ocena_albumu (ID_użytkownika, ID_albumu)
);