# Decisions

1. **Alimzhan:** Search TheMealDB by one ingredient using debounce. Multiple ingredients would require a premium endpoint or merging several searches.
2. **Alimzhan:** Look up details by ID when opened. Fetching full details for every hit would create unnecessary requests.
3. **Alimzhan:** Convert numbered ingredient fields into nested objects. Keeping the wire fields in widgets would tie the UI to TheMealDB's schema.
4. **Alimzhan:** Save the last successful catalogue result with its query. Showing a cached result for a different ingredient would misrepresent it.
5. **Teammate (proposed):** Store a recipe snapshot in the plan. Storing just the ID would leave the collection unreadable when recipe details cannot load.
6. **Teammate (proposed):** Resolve a planned recipe against the loaded catalogue by ID in `PlannerModel`. Widgets would otherwise duplicate the join.
7. **Teammate (proposed):** Preserve the source measures in shopping. Adding unlike units or multiplying unknown recipe yields would mislead shoppers.
8. **Teammate (proposed):** Use json-server for plan CRUD. Browser storage alone would omit the collection API.
9. **Alimzhan:** Send the demo token only to the collection backend. The public catalogue does not require the app session.
10. **Alimzhan:** Store themes and the default ingredient in preferences. The secure store is reserved for the session token.
11. **Teammate (proposed):** Store checked shopping state in memory per visible week. Synced shopping state would require another resource.
12. **Teammate (proposed):** Keep camera access local and request it on tap. Uploading photos would introduce a separate backend and privacy surface.
