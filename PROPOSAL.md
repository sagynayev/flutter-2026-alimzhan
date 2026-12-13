# Meal Week

**User and goal.** A student picks an ingredient already at home, finds a recipe, and plans meals and shopping for the week.

| Feature | Proposed owner | Main flow |
|---|---|---|
| Recipes | Alimzhan Sagynayev | Search by ingredient, open the recipe, add it to the plan |
| Planner and shopping | Teammate, name pending | Add, move or remove a meal, mark it cooked, shop for the week's ingredients |
| Profile and settings | Alimzhan Sagynayev | Sign in, change the theme/default ingredient, take or select a photo |

**Screens.** Login (validation and save), recipe search (four list states and stale data), recipe detail (loading/error/detail), weekly plan (four list states), meal form (validation and submit), planned meal detail (read/edit/delete), shopping list (derived items or empty), profile/settings, photo, About.

**Data.** TheMealDB provides recipe IDs, titles, optional thumbnails and source URLs, instructions and ingredient/measure pairs. The recipe object contains typed ingredients. The mock CRUD resource stores an ID, a nested recipe snapshot, date, meal slot, servings, optional notes and cooked status. The planner matches by recipe ID and falls back to the snapshot.

**Storage and device.** Token in secure storage, theme and default ingredient in preferences, last successful search and camera photos in durable app storage. Browser photo selection uses its file picker.

**Risks.** TheMealDB search takes one English ingredient. Show useful starter queries and use deterministic fakes on the exam machine. The local CRUD server is reachable from the dev machine or emulator. Add a hosted HTTPS endpoint to demonstrate live CRUD on a phone over mobile data.
