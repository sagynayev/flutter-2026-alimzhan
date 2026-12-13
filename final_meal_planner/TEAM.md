# Team

| Area | Owner | Reviewer |
|---|---|---|
| Recipes, search, catalogue cache and recipe tests | Sagynayev Alimzhan | Kanalbek Nurdos |
| Planner, shopping, their tests and the mock CRUD backend | Kanalbek Nurdos | Sagynayev Alimzhan |
| Profile, auth, settings, camera flow and their tests | Sagynayev Alimzhan | Kanalbek Nurdos |
| Core API, environment, dependency wiring and transport tests | Sagynayev Alimzhan | Kanalbek Nurdos |
| Core storage, shared UI and Android release | Kanalbek Nurdos | Sagynayev Alimzhan |

## Defence

- **Sagynayev Alimzhan** shows sign-in, recipe search and recipe details. He explains the repository switch, error handling and catalogue cache.
- **Kanalbek Nurdos** shows creating and editing a meal, the shopping list, and the About screen on Android. He explains the plan repository, the recipe ID join and signing.

## API URLs

- Catalogue: https://www.themealdb.com/api/json/v1/1/
- Collection: http://localhost:3010/plans (local json-server). Android emulator: http://10.0.2.2:3010/plans. The hosted HTTPS URL for the real phone demonstration is pending.

## Workflow

Create a branch per change (for example, `feature/recipe-search`). The other partner reviews each pull request and leaves a comment before the author or reviewer merges it. Each partner demos their area and explains one decision from the other area.

## Contributions

The table assigns ownership for maintenance, review and the defence. Commit authorship is recorded by Git. Before submission, add `git shortlog -sn HEAD` and links to the reviewed pull requests. The requirement is 35% or more for each partner.

## Decisions

See [decisions](docs/decisions.md).
