# API evidence

Local verification exercised these requests.

| Source | Request | Verification |
|---|---|---|
| TheMealDB | GET /api/json/v1/1/filter.php?i=chicken_breast | 200, 17 recipes |
| TheMealDB | GET /api/json/v1/1/lookup.php?i={id} | 200, full ingredients and instructions |
| json-server | POST /plans | 201, assigned an ID |
| json-server | GET /plans and GET /plans/{id} | New record returned |
| json-server | PUT /plans/{id} | Returned the same record with four servings |
| json-server | DELETE /plans/{id} then GET /plans | Temporary record removed |

The official catalogue endpoints use the educational key from [TheMealDB API Guide](https://www.themealdb.com/docs_api_guide.php). See [TEAM.md](../TEAM.md) for the backend URLs. Import [the Postman collection](api.postman_collection.json) to capture the required proposal screenshots.
