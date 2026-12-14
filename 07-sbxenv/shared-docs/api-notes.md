# API notes (read-only reference)

The workshop demo service is https://httpbin.org:

| Endpoint | Use |
| --- | --- |
| `GET /get` | Echoes the request; 200 means the network policy let it through |
| `GET /headers` | Echoes request headers; shows what the proxy injected |
| `GET /bearer` | 401 without `Authorization: Bearer ...`, 200 with one |
