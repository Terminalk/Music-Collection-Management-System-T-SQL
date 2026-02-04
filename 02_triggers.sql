USE MusicCollection;
GO

-- 1. Zapobieganie ustawianiu daty wydania albumu w przyszłości
CREATE TRIGGER TR_Album_CheckFutureYear
ON Album
AFTER INSERT, UPDATE
AS
BEGIN
    IF EXISTS (SELECT 1 FROM inserted WHERE Rok_wydania > YEAR(GETDATE()))
    BEGIN
        RAISERROR ('Błąd: Rok wydania albumu nie może być z przyszłości.', 16, 1);
        ROLLBACK TRANSACTION;
    END
END;
GO

-- 2. Walidacja oceny albumu (zakres 1-5)
CREATE TRIGGER TR_Ocena_ValidateRange
ON Ocena_albumu
AFTER INSERT, UPDATE
AS
BEGIN
    IF EXISTS (SELECT 1 FROM inserted WHERE Ocena < 1 OR Ocena > 5)
    BEGIN
        RAISERROR ('Błąd: Ocena musi mieścić się w przedziale od 1 do 5.', 16, 1);
        ROLLBACK TRANSACTION;
    END
END;
GO

-- 3. Automatyczne ustawianie daty rejestracji użytkownika (jeśli nie podano)
CREATE TRIGGER TR_Użytkownik_DefaultDate
ON Użytkownik
AFTER INSERT
AS
BEGIN
    UPDATE Użytkownik
    SET Data_rejestracji = GETDATE()
    FROM Użytkownik
    INNER JOIN inserted ON Użytkownik.ID_użytkownika = inserted.ID_użytkownika
    WHERE inserted.Data_rejestracji IS NULL;
END;
GO

-- 4. Zabezpieczenie przed usunięciem gatunku, który ma przypisanych wykonawców
CREATE TRIGGER TR_Gatunek_PreventDelete
ON Gatunek
INSTEAD OF DELETE
AS
BEGIN
    IF EXISTS (
        SELECT 1 FROM Wykonawca 
        WHERE ID_gatunku IN (SELECT ID_gatunku FROM deleted)
    )
    BEGIN
        RAISERROR ('Nie można usunąć gatunku, do którego są przypisani wykonawcy.', 16, 1);
    END
    ELSE
    BEGIN
        DELETE FROM Gatunek WHERE ID_gatunku IN (SELECT ID_gatunku FROM deleted);
    END
END;
GO

-- 5. Zapobieganie dublowaniu się utworów na tym samym albumie
CREATE TRIGGER TR_Utwor_PreventDuplicateOnAlbum
ON Utwór
AFTER INSERT, UPDATE
AS
BEGIN
    IF EXISTS (
        SELECT 1 
        FROM Utwór u
        INNER JOIN inserted i ON u.Tytuł_utworu = i.Tytuł_utworu 
            AND u.ID_albumu = i.ID_albumu
            AND u.ID_utworu <> i.ID_utworu
    )
    BEGIN
        RAISERROR ('Błąd: Ten utwór jest już przypisany do tego albumu.', 16, 1);
        ROLLBACK TRANSACTION;
    END
END;
GO

-- 6. Walidacja formatu adresu Email
CREATE TRIGGER TR_Użytkownik_ValidateEmail
ON Użytkownik
AFTER INSERT, UPDATE
AS
BEGIN
    IF EXISTS (SELECT 1 FROM inserted WHERE Email NOT LIKE '%@%._%')
    BEGIN
        RAISERROR ('Błąd: Niepoprawny format adresu e-mail.', 16, 1);
        ROLLBACK TRANSACTION;
    END
END;
GO