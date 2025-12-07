-- In this SQL file, write (and comment!) the typical SQL queries users will run on your database

-- Get current squad for a specific club (eg Arsenal)
SELECT * FROM "club_current_squad"
WHERE "club_name" LIKE '%Arsenal%';

-- Get all matches involving a specific club
SELECT * FROM "match_results"
WHERE "home_club" LIKE '%Arsenal%' OR "away_club" LIKE '%Arsenal%';

-- Get a player’s total goals
SELECT * FROM "player_goal_totals"
WHERE "last_name" = 'Saka';

-- Get the top 10 goal scoarers
SELECT * FROM "player_goal_totals"
ORDER BY "goals" DESC LIMIT 10;

-- Get total yellow and red cards for each player
SELECT * FROM "player_card_totals_by_type"
ORDER BY "yellow_cards" DESC, "red_cards" DESC;

-- Find all matches where a specific player scored
SELECT "matches"."id" AS 'match_id', "matches"."date", "goals"."minute"
FROM "goals" JOIN "matches" ON "matches"."id" = "goals"."match_id"
WHERE "goals"."scorer_id" IN (
    SELECT "id" FROM "players" WHERE "last_name" = 'Saka'
);

-- INSERT QUERIES
-- Add a new player
INSERT INTO "players" ("first_name", "last_name", "date_of_birth", "position", "nationality")
VALUES
('Bukayo', 'Saka', '2001-09-05', 'Right Winger', 'England'),
('Erling', 'Haaland', '2000-07-21', 'Striker', 'Norway'),
('Mohamed', 'Salah', '1992-06-15', 'Right Winger', 'Egypt');

-- Add player contracts
INSERT INTO "contracts" ("player_id", "club_id", "start_date", "end_date")
SELECT "id", 1, '2019-07-01', '2027-06-30'
FROM "players" WHERE "last_name" = 'Saka';

INSERT INTO "contracts" ("player_id", "club_id", "start_date", "end_date")
SELECT "id", 2, '2022-07-01', '2034-06-30'
FROM "players" WHERE "last_name" = 'Haaland';

-- Add a new club
INSERT INTO clubs (name, country, founded)
VALUES
('Arsenal F.C.', 'England', 1886),
('Manchester City F.C.', 'England', 1880),
('Liverpool F.C.', 'England', 1892);

-- Insert a season
INSERT INTO "seasons" ("start_year", "end_year")
VALUES (2023, 2024);

-- Insert a competition
INSERT INTO "competitions" ("name", "type")
VALUES ('Premier League', 'League');

-- link clubs to competition
INSERT INTO "club_competitions" ("club_id", "season_id", "competition_id")
VALUES
(1, 1, 1),
(2, 1, 1),
(3, 1, 1);

-- Insert a match result
INSERT INTO "matches" ("season_id", "home_club_id", "away_club_id", "home_goals", "away_goals", "date")
VALUES (1, 1, 2, 1, 0, '2023-10-08');

-- Insert goals
INSERT INTO "goals" ("match_id", "scorer_id", "minute")
SELECT 1, "id", 15 FROM "players" WHERE "last_name" = 'Saka';

--Insert cards
INSERT INTO "cards" ("match_id", "player_id", "card_type", "minute")
SELECT 1, "id", 'red', 80 FROM "players" WHERE "last_name" = 'Haaland';

--UPDATE AND DELETE QUERIES
-- Update a player's contract end date
UPDATE contracts
SET end_date = '2025-06-30'
WHERE player_id = 5 AND club_id = 4;

-- Delete a goal
DELETE FROM "goals" WHERE "match_id" = 1
AND "scorer_id" = (SELECT "id" FROM "players" WHERE "last_name" = 'Saka')
AND minute = 15;


