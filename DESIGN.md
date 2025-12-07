# Design Document

By Liam O'Brien

Video overview: <https://youtu.be/IHayA_V-RAE>

## Scope

The purpose of the database is to store data relating to the sport football. It is designed to make it easy to retrieve statistics and information.

The scope of the database includes:
* Clubs – Football clubs
* Players – Individual football players with including personal details
* Competitions – Football competitions of various types
* Seasons – Football seasons defined by start and end years.
* Club Participation – Which clubs take part in which competitions in which seasons.
* Contracts – Player to club relationships representing which players play for which clubs and when.
* Matches – Football matches, including clubs involved, goals scored, and match date.
* Goals – Goals scored in matches, including scorer and minute scored.
* Cards – Yelllow and red cards issued to players during matches.

Out of the scope are data relating to managers, referees, stadiums and financial information such as salaries and transfer fees.

## Functional Requirements

A user should be able to:
* Store and retrieve information on clubs and players.
* Track which players play for which clubs during time periods.
* Store and retrieve match results and the events in the match such as goals and cards.
* Query common statistics such as top goal scorers, number of yellow/red cards for a player, nu mber of wins in a season

The system will not support:
* Storing information about managers, referees or stadiums.
* Storing financial information such as salaries or transfer fees.
* Retrieving informatioon on tactics or formations used.
* Track live match data such as possession, shots taken or number of corners.
* Accessing more advanced statistics such as expected goals (xG)
* Automatically compute league standings.

## Representation

### Entities

The database includes the following entities:

#### Clubs

The `clubs` table includes:

* `id`, which specifies the unique ID for a club as an `INTEGER`. This column has the `PRIMARY KEY` constraint applied.
* `name`, which specifies the name of the football club as TEXT. The name is UNIQUE since two clubs should not have the same full name in the database.
* `country`, which specifies the country the club is from as TEXT.
* `founded`, which specifies the year the club was founded as an INTEGER. INTEGER was choses since calculations with the years may be performed.

Clubs are fundamental in football, so are represented as standalone entities. Basic details are stored. Club names and countries are required so these columns have the `NOT NULL` constraint.

#### Players

The `players` table includes:
* `id`, which specifies the unique ID for a player, `INTEGER`, `PRIMARY KEY`.
* `first_name`, which specifies the players first name as TEXT.
* `last_name`, which specifies the players last name as TEXT.
* `date_of_birth`, which specifies the players date of birth as TEXT. TEXT was chosen for dates throughout since SQLite doesn't have a data type, and TEXT can be stored in the standard format YYYY-MM-DD. Operators such as > and < can be used on dates.
* `position`, which specifies the players position as TEXT
* `nationality`, which specifies the players nationality as TEXT.

Players are another primary entity essential to the database.

#### Competitions

The `competitions` table includes:
* `id`, which specifies the unique ID for a competition, `INTEGER`, `PRIMARY KEY`.
* `name`, which specifies the name of the competition as TEXT.
* `type`, which specifies the type of competition as TEXT with a CHECK constraint to ensure it is one of 'League', 'Cup', 'International', or 'Friendly'. This check will allow easier querying since the user will know it can only be one of these options.

Competitions are included as a core entity because matches and club participation are tied to specific competitions. The NOT NULL constraint ensures that each competition has a valid name and type.

#### Seasons

The `seasons` table includes:

* `id`, which specifies the unique ID for a season as INTEGER, with the PRIMARY KEY constraint.
* `start_year`, which specifies the starting year of the season as INTEGER.
* `end_year`, which specifies the ending year of the season as INTEGER.

Seasons are a key entity to track when clubs participate in competitions and when matches occur. Years are stored as INTEGER to allow comparisons and calculations.

#### Club competitions

The `club_competitions` table includes:
* `id`, which specifies the unique ID for each club competition season entry as INTEGER, PRIMARY KEY.
* `club_id`, which references a club participating in the competition (FOREIGN KEY to clubs.id).
* `season_id`, which references the season in which the club participates (FOREIGN KEY to seasons.id).
* `competition_id`, which references the competition the club participates in (FOREIGN KEY to competitions.id).

This table models the relationship between a single club, taking place in a competition in a season. It allows queries such as which clubs played in a competition during a particular season.

#### Matches

The `matches` table includes:

* `id`, the unique ID for a match as INTEGER, PRIMARY KEY.
* `season_id`, which references the season the match takes place in (FOREIGN KEY to seasons.id).
* `home_club_id` and `away_club_id`, which reference the clubs playing the match (FOREIGN KEY to clubs.id).
* `home_goals` and `away_goals`, which specify the goals scored by each club as INTEGER.
* `date`, which specifies the match date as TEXT in YYYY-MM-DD format.

Matches are an entity representing individual games. Goals are stored as integers, and dates are TEXT to support comparisons and calculations. From this table a user could obtain the result of the match.

#### Contracts

The `contracts` table includes:

* `id`, the unique ID for each contract as INTEGER, PRIMARY KEY.
* `player_id`, which references the player under contract (FOREIGN KEY to players.id).
* `club_id`, which references the club employing the player (FOREIGN KEY to clubs.id).
* `start_date` and `end_date`, which specify the duration of the contract as TEXT.

Contracts model player-club relationships over time, enabling queries about squad composition in a season, which club a player has played for, or which players have played for a club.

#### Goals

The `goals` table includes:

* `id`, the unique ID for a goal as INTEGER, PRIMARY KEY.
* `match_id`, which references the match in which the goal was scored (FOREIGN KEY to matches.id).
* `scorer_id`, which references the player who scored the goal (FOREIGN KEY to players.id).
* `minute`, which specifies the minute the goal was scored as INTEGER.

Goals are stored as a separate entity because multiple goals can be scored in a single match, and each goal is associated with a specific player and match. By storing goals in their own table, the database can easily track who scored each goal, when it occurred, and support queries such as total goals per player, goals in a particular match, or goals in a season.

#### Cards

The cards table includes:

* `id`, the unique ID for a card as INTEGER, PRIMARY KEY.
* `match_id`, which references the match in which the card was given (FOREIGN KEY to matches.id).
* `player_id`, which references the player receiving the card (FOREIGN KEY to players.id).
* `card_type`, which specifies whether the card is 'yellow' or 'red' (TEXT with CHECK).
* `minute`, which specifies the minute the card was issued as INTEGER.

Cards are a separate entity to track player discipline and enable aggregate queries per player or match.

### Relationships

The below entity relationship diagram describes the relationships among the entities in the database.

![ER Diagram](Football_database_er_diagram.png)

* A player can have 0 to many contracts. 0 if the player is currently a free agent, many if they have had contracts with multiple clubs over time. A contract is associated with only one player.

* A contract is associated with one and only one club. At the same time, a club can have 0 to many contracts. 0 if it currently has no players under contract, and many if it employs multiple players.

* A match is associated with one and only one season. At the same time, a season can have 0 to many matches: 0 if no matches have yet been played in that season, and many if the season contains multiple matches.

* A match involves two clubs: one home and one away. Each club can play 0 to many matches - 0 if the club hasn’t played yet, and many if it participates in multiple matches.

* A goal is associated with one and only one match and one and only one player (the scorer). At the same time, a match can have 0 to many goals, and a player can score 0 to many goals.

* A card is associated with one and only one match and one and only one player (the recipient). At the same time, a match can have 0 to many cards, and a player can receive 0 to many cards across matches.

A club can participate in 0 to many competitions in a season, and a competition in a season can include 0 to many clubs. Each club-competition-season association is represented by one row in the club_competitions table.


## Optimizations

An index was created on the `club_id` and `competition_id` columns in the `club_competitions` table to speed up queries filtering by clubs in specific competitions.

For the `matches` table indexes were created on `season_id`, `home_club_id` and `away_club_id`. This is to speed up common queries such as find matches for a club, or find matches in a season.

Indexes were created on `player_id` and `club_id` in the `contracts` table since queries to find what club a player plays for or what players play for a club will be common.

Queries to access number of goals a player has scored or matches they scored in will be common so indexes were created on `match_id` and `scorer_id` in the `goals` table. There will be similar queries for cards so indexes were created on these same columns in the `cards` table.

The view `club_current_squad` was created to quickly access the players that currently play for a club.
The view `match_results` provides a view of match outcomes by combining data from `matches`, `seasons` and `clubs`.
The `player_goal_totals` view aggregates goal data to show how many goals each player has scored in all matches. It uses a LEFT JOIN so that players with zero goals are included in the results.
The `player_card_totals_by_type` view aggregates the number of yellow and red cards for each player, allowing qick access to disciplinary records. Again we us JOIN LEFT so that players with no cards are included.

## Limitations

The schema does not account for mid-match events except for goals and cards, so tracking more detailed events such as assists, substitutions, or VAR decisions—would require extending the design by adding more tables.


