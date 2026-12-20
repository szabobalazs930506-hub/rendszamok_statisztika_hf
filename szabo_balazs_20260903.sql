-- ============================================================================
-- File: szabo_balazs_20260903.sql
-- Author: Szabó Balázs
-- Copyright: 2026, Szabó Balázs
-- Group: 2026/27 SZOFT II/E
-- Date: 2026-12-20
-- Github: https://github.com
-- ============================================================================

USE `parkolohaz`;

-- ----------------------------------------------------------------------------
-- 1. LEKÉRDEZÉS: A rendszamok táblában szereplő rendszámfajták darabszáma,
--    tényleges százalékos aránya és összevetése a statisztika táblával
-- ----------------------------------------------------------------------------
SELECT 
    s.id,
    s.megnevezes AS rendszam_tipus,
    s.arany AS elvart_arany_szazalek,
    COALESCE(r_stat.tenyleges_db, 0) AS tenyleges_db,
    ROUND(
        COALESCE(r_stat.tenyleges_db, 0) * 100.0 / 
        NULLIF((SELECT COUNT(*) FROM rendszamok), 0), 
        2
    ) AS tenyleges_arany_szazalek,
    ROUND(
        (COALESCE(r_stat.tenyleges_db, 0) * 100.0 / 
        NULLIF((SELECT COUNT(*) FROM rendszamok), 0)) - s.arany, 
        2
    ) AS elteres_szazalekpont
FROM statisztika AS s
LEFT JOIN (
    SELECT 
        CASE 
            WHEN LENGTH(rendszam) = 7 AND SUBSTR(rendszam, 4, 1) >= 'A' THEN 'Új'
            WHEN LENGTH(rendszam) = 6 AND SUBSTR(rendszam, 3, 1) >= 'A' THEN 'Közepes'
            ELSE 'Régi'
        END AS tipus,
        COUNT(*) AS tenyleges_db
    FROM rendszamok
    GROUP BY tipus
) AS r_stat ON s.megnevezes = r_stat.tipus
ORDER BY s.id;

-- ----------------------------------------------------------------------------
-- 2. LEKÉRDEZÉS: Gyors ellenőrző összesítés (darabszámok és össz-darabszám)
-- ----------------------------------------------------------------------------
SELECT 
    CASE 
        WHEN LENGTH(rendszam) = 7 THEN 'Új (AAAA000)'
        WHEN SUBSTR(rendszam, 3, 1) BETWEEN 'A' AND 'Z' THEN 'Közepes (AAA000)'
        ELSE 'Régi (AA0000)'
    END AS kategoria,
    COUNT(*) AS darabszam
FROM rendszamok
GROUP BY kategoria
WITH ROLLUP;

-- ============================================================================
-- KÖVETKEZTETÉS (INFORMÁCIÓ):
-- A lekérdezés igazolja, hogy a rendszamok tárolt eljárásban alkalmazott
-- "SELECT megnevezes FROM statisztika ORDER BY RAND() LIMIT 1" egyenletes
-- valószínűséggel (~33,3%-kal) választ a 3 kategória közül, így nem veszi
-- figyelembe a statisztika tábla 'arany' oszlopát (17%, 49%, 34%).
-- ============================================================================