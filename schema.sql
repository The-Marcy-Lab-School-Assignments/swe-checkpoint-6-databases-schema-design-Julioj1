-- schema.sql
-- Checkpoint: Schema Design
--
-- Scenario: A cooking platform where chefs publish recipes.
--   - Chefs have a name, hometown, and specialty cuisine.
--   - Each chef can author many recipes.
--   - Each recipe has a title, description, and cook time in minutes.
--   - Recipes use ingredients. An ingredient has a name and a unit (e.g. 'cups', 'grams').
--   - A single recipe uses many ingredients, and the same ingredient can appear
--     in many different recipes. The association also stores the quantity used.
--
-- Your task:
--   Part 1 — Design the schema. Write DROP, CREATE, and INSERT statements below.
--   Part 2 — Write SQL queries to answer the 5 questions at the bottom of this file.
--
-- Run your file to verify it works without errors:
--   Mac:     psql -f schema.sql
--   Windows: sudo -u postgres psql -f schema.sql
--
-- Run it a second time to confirm it still works cleanly.

-- ============================================================
-- Step 1: Create the database and connect to it
-- ============================================================

DROP DATABASE IF EXISTS cooking_db;
CREATE DATABASE cooking_db;
\c cooking_db

-- ============================================================
-- Step 2: Drop tables in reverse dependency order
-- (most dependent first, so foreign key constraints aren't violated)
-- ============================================================
DROP TABLE IF EXISTS recipe_ingredients;
DROP TABLE IF EXISTS ingredients;
DROP TABLE IF EXISTS recipes;
DROP TABLE IF EXISTS chefs;

-- ============================================================
-- Step 3: Create tables in dependency order
-- (parent tables first, then tables that reference them)
CREATE TABLE chefs (
    chef_id             SERIAL  PRIMARY KEY,
    name                TEXT    NOT NULL,
    hometown            TEXT    NOT NULL,
    specialty_cuisine   TEXT    NOT NULL
);
--  recipies
CREATE TABLE recipes (
    recipes_id    SERIAL PRIMARY KEY,
    title         TEXT      NOT NULL UNIQUE,
    description   TEXT      NOT NULL,
    cook_time     INTEGER   NOT NULL,
    chef_id       INTEGER   REFERENCES chefs(chef_id) ON DELETE CASCADE
);
--  ingredients
CREATE TABLE ingredients (
    ingredients_id   SERIAL PRIMARY KEY,
    name             TEXT     NOT NULL UNIQUE,
    unit             TEXT     NOT NULL
);
-- recipe_ingredients
CREATE TABLE recipe_ingredients(
    recipe_ingredients_id      SERIAL PRIMARY KEY,
    recipe_id                  INTEGER REFERENCES recipes(recipes_id) ON DELETE CASCADE,
    ingredient_id              INTEGER REFERENCES ingredients(ingredient_id) ON DELETE CASCADE,
    quantity                   INTEGER NOT NULL,
    UNIQUE (recipe_id, ingredient_id)
);
-- Requirements:
--   [ ] Every table has a SERIAL PRIMARY KEY named after the table (e.g. chef_id)
--   [ ] All columns have appropriate data types
--   [ ] Foreign key columns use REFERENCES other_table(other_table_id)
--   [ ] The association table has UNIQUE (col1, col2) on its two foreign key columns
--   [ ] At least two columns across the schema have NOT NULL constraints
-- ============================================================



-- ============================================================
-- Step 4: Seed each table with at least 3 rows of realistic data
-- ============================================================
INSERT INTO chefs (name, hometown, specialty_cuisine) 
VALUES ('Sofia Marchetti', 'Bologna, Italy', 'Italian'),
('Kenji Nakamura', 'Osaka, Japan', 'Japanese'),
('Amara Diallo', 'Dakar, Senegal', 'West African');

INSERT INTO recipes (title, description, cook_time, chef_id) 
VALUES ('Spaghetti Carbonara', 'A classic Roman pasta with eggs, cheese, and pancetta.', 25, 1),
('Mushroom Risotto', 'Creamy Arborio rice with wild mushrooms and parmesan.', 40, 1),
('Tonkatsu Ramen', 'Rich pork bone broth with noodles, soft egg, and nori.', 180, 2),
('Chicken Teriyaki', 'Grilled chicken glazed with a sweet soy sauce.', 30, 2),
('Jollof Rice', 'Smoky tomato-based rice dish with spiced chicken.', 60, 3),
('Thieboudienne', 'Senegalese fish and rice cooked in tomato sauce.', 90, 3);

INSERT INTO ingredients (name, unit) 
VALUES ('spaghetti', 'grams'),
('eggs', 'whole'),
('pancetta', 'grams'),
('parmesan', 'grams'),
('arborio rice', 'grams'),
('wild mushrooms', 'grams'),
('pork bones', 'kg'),
('ramen noodles', 'grams'),
('chicken thighs', 'whole'),
('soy sauce', 'ml'),
('long grain rice', 'grams'),
('tomatoes', 'whole'),
('white fish fillet', 'grams');

INSERT INTO recipe_ingredients (recipe_id, ingredient_id, quantity) 
VALUES
-- Spaghetti Carbonara
(1, 1, 400),   -- 400g spaghetti
(1, 2, 4),     -- 4 eggs
(1, 3, 150),   -- 150g pancetta
(1, 4, 100),   -- 100g parmesan

-- Mushroom Risotto
(2, 5, 300),   -- 300g arborio rice
(2, 6, 200),   -- 200g wild mushrooms
(2, 4, 80),    -- 80g parmesan

-- Tonkatsu Ramen
(3, 7, 2),     -- 2kg pork bones
(3, 8, 200),   -- 200g ramen noodles

-- Chicken Teriyaki
(4, 9, 4),     -- 4 chicken thighs
(4, 10, 60),   -- 60ml soy sauce

-- Jollof Rice
(5, 11, 400),  -- 400g long grain rice
(5, 12, 4),    -- 4 tomatoes
(5, 9, 3),     -- 3 chicken thighs

-- Thieboudienne
(6, 13, 500),  -- 500g white fish fillet
(6, 11, 350),  -- 350g long grain rice
(6, 12, 3);    -- 3 tomatoes
-- ============================================================
-- Step 5: Write queries to answer each question below
-- ============================================================

-- Question 1:
-- What recipes has the chef named 'Marcus Samuelsson' authored?
-- Show the recipe title and cook time in minutes.
SELECT recipes.title, recipes.cook_time
FROM recipes
INNER JOIN chefs ON recipes.chef_id = chefs.chef_id
WHERE chefs.name = 'Sofia Marchetti';

-- Question 2:
-- What ingredients does the recipe titled 'Jollof Rice' use?
-- Show the ingredient name, unit, and quantity.
SELECT ingredients.name, ingredients.unit, recipe_ingredients.quantity
FROM ingredients
INNER JOIN recipe_ingredients ON ingredients.ingredient_id = recipe_ingredients.ingredient_id
INNER JOIN recipes ON recipe_ingredients.recipe_id = recipes.recipe_id
WHERE recipes.title = 'Tonkatsu Ramen';

-- Question 3:
-- How many recipes has each chef authored?
-- Show the chef's name and their recipe count.
-- Order by recipe count from highest to lowest.
SELECT chefs.name, COUNT(recipes.recipe_id) AS recipe_count
FROM chefs
LEFT JOIN recipes ON chefs.chef_id = recipes.chef_id
GROUP BY chefs.chef_id
ORDER BY recipe_count DESC;

-- Question 4:
-- Which ingredients are used in more than 3 recipes?
-- Show the ingredient name and the number of recipes it appears in.
SELECT ingredients.name, COUNT(recipe_ingredients.recipe_id) AS recipe_count
FROM ingredients
INNER JOIN recipe_ingredients ON ingredients.ingredient_id = recipe_ingredients.ingredient_id
GROUP BY ingredients.ingredient_id
HAVING COUNT(recipe_ingredients.recipe_id) > 3;