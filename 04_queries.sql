USE MusicCollection;
GO

-- 1. Lista wszystkich albumów wraz z nazwą wykonawcy i gatunkiem
SELECT 
    A.Tytuł_albumu, 
    W.Nazwa_wykonawcy, 
    G.Nazwa_gatunku, 
    A.Rok_wydania
FROM Album A
JOIN Wykonawca W ON A.ID_Wykonawcy = W.ID_wykonawcy
JOIN Gatunek G ON A.ID_Gatunku = G.ID_gatunku
ORDER BY A.Rok_wydania DESC;

-- 2. Ranking wykonawców według liczby posiadanych albumów
SELECT 
    W.Nazwa_wykonawcy, 
    COUNT(A.ID_albumu) AS Liczba_Albumow
FROM Wykonawca W
LEFT JOIN Album A ON W.ID_wykonawcy = A.ID_Wykonawcy
GROUP BY W.Nazwa_wykonawcy
HAVING COUNT(A.ID_albumu) > 0
ORDER BY Liczba_Albumow DESC;

-- 3. Utwory trwające dłużej niż średnia długość wszystkich utworów
SELECT 
    u.Tytuł_utworu, 
    u.Czas_trwania, 
    a.Tytuł_albumu
FROM Utwór u
JOIN Album a ON u.ID_albumu = a.ID_albumu
WHERE CAST(u.Czas_trwania AS FLOAT) > (SELECT AVG(CAST(Czas_trwania AS FLOAT)) FROM Utwór)
ORDER BY u.Czas_trwania DESC;

-- 4. Użytkownicy, którzy nie ocenili jeszcze żadnego albumu
SELECT 
    U.Login, 
    U.Email
FROM Użytkownik U
LEFT JOIN Ocena_albumu O ON U.ID_użytkownika = O.ID_użytkownika
WHERE O.ID_oceny IS NULL;

-- 5. Wyświetlenie 3 najlepiej ocenianych albumów
SELECT TOP 3 
    A.Tytuł_albumu, 
    AVG(CAST(O.Ocena AS FLOAT)) AS Srednia_Ocena
FROM Album A
JOIN Ocena_albumu O ON A.ID_albumu = O.ID_albumu
GROUP BY A.ID_albumu, A.Tytuł_albumu
ORDER BY Srednia_Ocena DESC;