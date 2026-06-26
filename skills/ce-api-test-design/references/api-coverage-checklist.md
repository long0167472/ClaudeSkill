# API Coverage Checklist (self-contained)

## Per-endpoint scenarios
### Authentication
- [ ] Valid credentials/token → success
- [ ] Expired/invalid token → 401
- [ ] Missing auth → 401
- [ ] Wrong permission level → 403

### Request validation
- [ ] Valid request → 200/201
- [ ] Missing required field → 400
- [ ] Invalid field type → 400
- [ ] Boundary values (length/range)

### Response validation
- [ ] Correct status code
- [ ] Response schema matches spec
- [ ] All expected fields present + correct type
- [ ] No unexpected/sensitive fields

### Error handling
- [ ] 400 includes a clear message
- [ ] 404 for missing resource
- [ ] 500 does not leak sensitive data / stack traces
- [ ] Timeout handled gracefully

### Data integrity (chain)
- [ ] Create returns correct data
- [ ] Read returns the same data
- [ ] Update changes data correctly
- [ ] Delete removes data (+ cascade where expected)

### Variant (if applicable)
- [ ] Same endpoint across regions/configs
- [ ] Variant-specific response/validation differences

### Integration
- [ ] One endpoint's output feeds another's input
- [ ] Consistency across endpoints
- [ ] State changes propagate

## Collection verification (before writing)
- [ ] All P0 endpoints: happy + error cases
- [ ] All P1 endpoints: validation tests
- [ ] Request + response schema validation present
- [ ] Auth/authz tests included
- [ ] Data-integrity chain present
- [ ] Pre/post scripts chain variables correctly
- [ ] Environment variables/files configured
- [ ] JSON valid; imports without manual fixes
- [ ] Runs without manual setup beyond env values
