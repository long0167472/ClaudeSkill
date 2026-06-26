# API Collection Template & Patterns (self-contained)

Postman Collection v2.1.0 compatible. Two request styles are supported — pick per endpoint.

## Collection skeleton
```json
{
  "info": {
    "_postman_id": "<domain>-apis-<year>",
    "name": "<Domain> APIs",
    "description": "API test collection — <count> endpoints",
    "schema": "https://schema.getpostman.com/json/collection/v2.1.0/collection.json"
  },
  "item": [
    { "name": "Setup & Authentication", "item": [ /* login → store token */ ] },
    { "name": "<Resource> Endpoints", "item": [ /* requests */ ] }
  ],
  "variable": [
    { "key": "base_url", "value": "http://localhost:8069", "type": "string" },
    { "key": "auth_token", "value": "", "type": "string" }
  ]
}
```

## Folder structure
```
Collection
├── Setup & Authentication   (login, store token)
├── <Resource> Endpoints
│   ├── POST   Create
│   ├── GET    Retrieve (valid / 404 / 401)
│   ├── PUT    Update (valid / immutable-field / consistency)
│   └── DELETE Delete (valid / cascade)
├── Error Handling           (400/401/403/404/500)
└── Data Integrity           (create→read→update→delete chain)
```

## REST request
```json
{
  "name": "Create <Resource>",
  "request": {
    "method": "POST",
    "header": [
      { "key": "Content-Type", "value": "application/json" },
      { "key": "Authorization", "value": "Bearer {{auth_token}}" }
    ],
    "body": { "mode": "raw", "raw": "{\n  \"name\": \"Example\"\n}" },
    "url": { "raw": "{{base_url}}/resource", "host": ["{{base_url}}"], "path": ["resource"] }
  }
}
```

## JSON-RPC request (for JSON-RPC style backends)
Body is always `{ "id", "jsonrpc": "2.0", "method": "call", "params": { ... } }`.
Auth often cookie-based: header `Cookie: session_id={{session_id}}`.

## Path variables
Use `:name` (not `{name}` or `{{name}}`), and define in `url.variable`:
```json
"url": { "raw": "{{base_url}}/resource/:id", "path": ["resource", ":id"],
         "variable": [ { "key": "id", "value": "1" } ] }
```

## Post-request assertions
```javascript
pm.test("status 200", () => pm.response.to.have.status(200));
pm.test("has required fields", () => {
  const d = pm.response.json();
  pm.expect(d).to.have.property("id");
  pm.expect(typeof d.id).to.equal("number");
});
pm.test("no sensitive data leaked", () => {
  const t = pm.response.text();
  pm.expect(t).to.not.include("password");
  pm.expect(t).to.not.include("token");
});
// chain for later requests:
pm.collectionVariables.set("createdId", pm.response.json().id);
```

## Environment file
```json
{
  "name": "<env/variant>",
  "values": [
    { "key": "base_url", "value": "https://api.example.com", "enabled": true },
    { "key": "auth_token", "value": "", "enabled": true }
  ]
}
```

## Naming
- Folders: resource/domain (`<Resource> Endpoints`).
- Requests: action-based (`Create <Resource>`, `Get <Resource> by ID`) — describe the function, not the raw path.

## Validate before writing
`python3 -m json.tool <file>.json > /dev/null` (or any JSON validator) — must parse before declaring done.
