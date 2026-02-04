# Music Collection Management System (T-SQL)

## O projekcie
Projekt przedstawia kompletną strukturę relacyjnej bazy danych do zarządzania kolekcją płyt muzycznych. System pozwala na przechowywanie informacji o gatunkach, wykonawcach, albumach oraz utworach, a także umożliwia użytkownikom budowanie własnych kolekcji i ocenianie wydawnictw.

## Wykorzystane technologie
* **Silnik bazy danych:** Microsoft SQL Server (MS SQL)
* **Język programowania:** T-SQL
* **Narzędzia:** SQL Server Management Studio (SSMS)

## Architektura i funkcjonalności
Baza składa się z 7 powiązanych relacjami tabel:
* **Zarządzanie katalogiem:** Obsługa hierarchii Gatunek -> Wykonawca -> Album -> Utwór.
* **Interakcje użytkowników:** System rejestracji, tworzenie prywatnych kolekcji oraz ocenianie albumów w skali 1-5.
* **Integralność danych:** Wykorzystanie kluczy obcych (`FOREIGN KEY`) oraz ograniczeń `CHECK`.

## Zaawansowane rozwiązania T-SQL
W projekcie zaimplementowano obiekty podnoszące wydajność i bezpieczeństwo danych:
* **Procedury składowane (`Stored Procedures`):**
    * `sp_DodajOcene` – bezpieczne dodawanie ocen z walidacją istnienia użytkownika.
    * `sp_UsunAlbumKompletny` – atomowe usuwanie albumu wraz z utworami przy użyciu **transakcji** (`BEGIN TRANSACTION`).
* **Wyzwalacze (`Triggers`):**
    * `TR_Album_CheckFutureYear` – blokuje ustawienie daty wydania z przyszłości.
    * `TR_Gatunek_PreventDelete` – trigger typu `INSTEAD OF` chroniący przed usunięciem gatunku posiadającego przypisanych wykonawców.
    * `TR_Użytkownik_ValidateEmail` – walidacja formatu adresu e-mail za pomocą operatora `LIKE`.
* **Optymalizacja i Raportowanie:**
    * **Indeksy:** Nałożone na kolumny często filtrowane i łączone, m.in. na `Email`, `Tytuł_albumu` oraz `ID_albumu`.
    * **Widoki:** `v_PelneInformacjeOAlbumach` – agreguje dane o liczbie utworów i średniej ocenie dla każdego albumu.

## Przykładowe zapytania (Raporty)
W projekcie zawarto gotowe skrypty analityczne:
* Ranking wykonawców według liczby posiadanych albumów.
* Wyłonienie utworów trwających dłużej niż średnia długość w całej bazie.
* Zestawienie 3 najlepiej ocenianych albumów.
* Identyfikacja użytkowników, którzy nie ocenili jeszcze żadnego albumu.

## Struktura plików
* `01_schema.sql` – Definicja tabel, kluczy i podstawowych więzów spójności.
* `02_triggers.sql` – Rozbudowana logika walidacyjna i bezpieczeństwo danych.
* `03_advanced_objects.sql` – Procedury składowane, widoki oraz indeksy optymalizacyjne.
* `04_queries.sql` – Zapytania raportowe i testowe scenariusze analityczne.
