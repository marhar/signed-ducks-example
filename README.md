# signed-ducks-example

DuckDB signed extension repositories -- example and HOWTO. Extensions here are signed with our own key and served as a DuckDB 2.0 custom extension repository.

- Repository prefix: `https://marhar.github.io/signed-ducks-example/extensions`
- Signing key fingerprints (SHA-256):
  - `sha256:bc902131ade1a1abb00c405d5f47b1f1cd0a1336133135ecd9fb89aeb92cf937` (current)
  - `sha256:a3b14491611542d134e71e169137ff8c9d6512566be573460c51d84d2c25fa6e` (spare)

## Using it

Once per machine (DuckDB 2.0.1+):

```sql
SET allow_extension_repositories = 'allowed';
CREATE EXTENSION REPOSITORY signed_ducks
    WITH PREFIX 'https://marhar.github.io/signed-ducks-example/extensions';
-- compare the returned key_fingerprints against the ones above
INSTALL AND LOAD gsheets FROM signed_ducks;
```

Later sessions: `LOAD gsheets FROM signed_ducks;`
Upgrade: `FORCE INSTALL gsheets FROM signed_ducks;`

## Extensions

- [gsheets](gsheets.md)

Maintainers: see [PUBLISHING.md](PUBLISHING.md).
