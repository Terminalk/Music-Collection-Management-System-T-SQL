USE MusicCollection;
GO

-- 1. INDEKSY
-- Indeks na tytuł albumu
CREATE INDEX idx_Album_Tytul ON Album(Tytuł_albumu);

-- Przyspiesza łączenie utworów z albumami (i tym samym z wykonawcami).
CREATE INDEX idx_Utwor_ID_albumu ON Utwór(ID_albumu); 
GO


-- 2. WIDOKI (Abstrakcja i raportowanie)
CREATE VIEW v_PelneInformacjeOAlbumach AS
SELECT 
    a.Tytuł_albumu,
    w.Nazwa_wykonawcy,
    g.Nazwa_gatunku,
    a.Rok_wydania,
    (SELECT COUNT(*) FROM Utwór u WHERE u.ID_albumu = a.ID_albumu) AS Liczba_utworów,
    ISNULL(AVG(CAST(o.Ocena AS FLOAT)), 0) AS Srednia_Ocena
FROM Album a
JOIN Wykonawca w ON a.ID_Wykonawcy = w.ID_wykonawcy
JOIN Gatunek g ON a.ID_Gatunku = g.ID_gatunku
LEFT JOIN Ocena_albumu o ON a.ID_albumu = o.ID_albumu
GROUP BY a.ID_albumu, a.Tytuł_albumu, w.Nazwa_wykonawcy, g.Nazwa_gatunku, a.Rok_wydania;
GO


-- 3. PROCEDURY (Logika biznesowa)
-- Procedura dodająca nową ocenę (z walidacją i obsługą błędów)
CREATE PROCEDURE sp_DodajOcene
    @UzytkownikID INT,
    @AlbumID INT,
    @Ocena INT,
    @Komentarz NVARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Użytkownik WHERE ID_użytkownika = @UzytkownikID)
            THROW 50001, 'Użytkownik nie istnieje.', 1;

        INSERT INTO Ocena_albumu (ID_użytkownika, ID_albumu, Ocena, Komentarz)
        VALUES (@UzytkownikID, @AlbumID, @Ocena, @Komentarz);
        
        PRINT 'Ocena została dodana pomyślnie.';
    END TRY
    BEGIN CATCH
        PRINT 'Wystąpił błąd: ' + ERROR_MESSAGE();
    END CATCH
END;
GO


-- 4. TRANSAKCJE (Spójność danych)
-- Procedura usuwająca album wraz ze wszystkimi jego utworami (atomowość operacji)
CREATE PROCEDURE sp_UsunAlbumKompletny
    @AlbumID INT
AS
BEGIN
    BEGIN TRANSACTION; 
    BEGIN TRY
        DELETE FROM Utwór WHERE ID_albumu = @AlbumID;
        
        DELETE FROM Album WHERE ID_albumu = @AlbumID;

        COMMIT TRANSACTION;
        PRINT 'Album i powiązane utwory zostały usunięte.';
    END TRY
    BEGIN CATCH
        ROLLBACK TRANSACTION;
        PRINT 'Błąd! Transakcja wycofana: ' + ERROR_MESSAGE();
    END CATCH
END;
GO