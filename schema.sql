-- Represent football clubs
CREATE TABLE "clubs" (
    "id" INTEGER,
    "name" TEXT NOT NULL UNIQUE,
    "country" TEXT NOT NULL,
    "founded" INTEGER,
    PRIMARY KEY("id")
);

-- Represent football players
CREATE TABLE "players" (
    "id" INTEGER,
    "first_name" TEXT NOT NULL,
    "last_name" TEXT NOT NULL,
    "date_of_birth" TEXT,
    "position" TEXT,
    "nationality" TEXT,
    PRIMARY KEY("id")
);

-- Represent different football coompetitions
CREATE TABLE "competitions" (
    "id" INTEGER,
    "name" TEXT NOT NULL,
    "type" TEXT NOT NULL CHECK("type" IN ('League', 'Cup', 'International', 'Friendly')),
    PRIMARY KEY("id")
);

-- Represents a football season
CREATE TABLE "seasons" (
    "id" INTEGER,
    "start_year" INTEGER NOT NULL,
    "end_year" INTEGER NOT NULL,
    PRIMARY KEY("id")
);

-- Represents clubs taking part in individual competitions in each season
CREATE TABLE "club_competitions" (
    "id" INTEGER PRIMARY KEY,
    "club_id" INTEGER NOT NULL,
    "season_id" INTEGER NOT NULL,
    "competition_id" INTEGER NOT NULL,
    FOREIGN KEY(club_id) REFERENCES clubs(id),
    FOREIGN KEY(season_id) REFERENCES seasons(id),
    FOREIGN KEY(competition_id) REFERENCES competitions(id)
);

-- Represent matches between two clubs
CREATE TABLE "matches" (
    "id" INTEGER,
    "season_id" INTEGER NOT NULL,
    "home_club_id" INTEGER NOT NULL,
    "away_club_id" INTEGER NOT NULL,
    "home_goals" INTEGER NOT NULL,
    "away_goals" INTEGER NOT NULL,
    "date" TEXT NOT NULL,
    PRIMARY KEY("id"),
    FOREIGN KEY("season_id") REFERENCES "seasons"("id"),
    FOREIGN KEY("home_club_id") REFERENCES "clubs"("id"),
    FOREIGN KEY("away_club_id") REFERENCES "clubs"("id")
);

-- Represent contract between players and clubs
CREATE TABLE "contracts" (
    "id" INTEGER,
    "player_id" INTEGER NOT NULL,
    "club_id" INTEGER NOT NULL,
    "start_date" TEXT,
    "end_date" TEXT,
    PRIMARY KEY("id"),
    FOREIGN KEY("player_id") REFERENCES "players"("id"),
    FOREIGN KEY("club_id") REFERENCES "clubs"("id")

);

-- Represent goals scored
CREATE TABLE "goals" (
    "id" INTEGER,
    "match_id" INTEGER NOT NULL,
    "scorer_id" INTEGER NOT NULL,
    "minute" INTEGER NOT NULL,
    PRIMARY KEY("id"),
    FOREIGN KEY("match_id") REFERENCES "matches"("id"),
    FOREIGN KEY("scorer_id") REFERENCES "players"("id")
);

-- Represent cards given to players
CREATE TABLE "cards" (
    "id" INTEGER,
    "match_id" INTEGER NOT NULL,
    "player_id" INTEGER NOT NULL,
    "card_type" TEXT NOT NULL CHECK("card_type" IN ('yellow', 'red')),
    "minute" INTEGER NOT NULL,
    PRIMARY KEY("id"),
    FOREIGN KEY("match_id") REFERENCES "matches"("id"),
    FOREIGN KEY("player_id") REFERENCES "players"("id")
);

-- Create indexes for common searches
CREATE INDEX "club_competitions_index" ON "club_competitions"("club_id", "competition_id");

CREATE INDEX matches_season_index ON "matches"("season_id");
CREATE INDEX matches_homeclub_index ON "matches"("home_club_id");
CREATE INDEX matches_awayclub_index ON "matches"("away_club_id");

CREATE INDEX contracts_player_index ON "contracts"("player_id");
CREATE INDEX contracts_club_index ON "contracts"("club_id");

CREATE INDEX goals_match_index ON "goals"("match_id");
CREATE INDEX goals_scorer_index ON "goals"("scorer_id");

CREATE INDEX cards_match_index ON "cards"("match_id");
CREATE INDEX cards_player_index ON "cards"("player_id");

-- Create views to simplify queries and aggregate data
CREATE VIEW "club_current_squad" AS
SELECT "contracts"."club_id", "clubs"."name" AS 'club_name', "contracts"."player_id", "players"."first_name", "players"."last_name", "contracts"."start_date", "contracts"."end_date"
FROM "contracts" JOIN "players" ON "players"."id" = "contracts"."player_id"
JOIN "clubs" ON "clubs"."id" = "contracts"."club_id"
WHERE "contracts"."end_date" IS NULL OR "contracts"."end_date" > DATE('now');

CREATE VIEW "match_results" AS
SELECT "matches"."id" AS 'match_id', "matches"."date", "seasons"."start_year" || '/' || "seasons"."end_year" AS 'season', "home"."name" AS 'home_club', "away"."name" AS 'away_club', "matches"."home_goals", "matches"."away_goals"
FROM "matches" JOIN "seasons" ON "seasons"."id" = "matches"."season_id"
JOIN "clubs" "home" ON "home"."id" = "matches"."home_club_id"
JOIN "clubs" "away" ON "away"."id" = "matches"."away_club_id";

CREATE VIEW "player_goal_totals" AS
SELECT
    "players"."id" AS 'player_id',
    "players"."first_name",
    "players"."last_name",
    COUNT("goals"."id") AS 'goals'
FROM "players" LEFT JOIN "goals" ON "goals"."scorer_id" = "players"."id"
GROUP BY "players"."id";

CREATE VIEW "player_card_totals_by_type" AS
SELECT
    "players"."id" AS "player_id",
    "players"."first_name",
    "players"."last_name",
    COUNT(CASE WHEN "cards"."card_type" = 'yellow' THEN 1 END) AS 'yellow_cards',
    COUNT(CASE WHEN "cards"."card_type" = 'red' THEN 1 END) AS 'red_cards'
FROM "players" LEFT JOIN "cards" ON "cards"."player_id" = "players"."id"
GROUP BY "players"."id";
