# Publishing notes

Reminders only. The real docs (DuckDB 2.0.1+; the feature is still a work in progress):

- https://duckdb.org/docs/2.0/extensions/publishing_extension_repositories
- https://duckdb.org/docs/2.0/extensions/extension_repositories

## How it works

- `extensions/` is the repository root (the "prefix"), served by GitHub Pages at
  `https://marhar.github.io/signed-ducks-example/extensions`.
- `extensions/.well-known/duckdb-extension-repo.json` lists our public keys. DuckDB
  reads it once, at `CREATE EXTENSION REPOSITORY`, and pins those keys.
- Every extension file is signed with our private key. DuckDB checks the signature on
  every install and every load.
- Users register by prefix rather than by host, because we don't control the root of
  `marhar.github.io`. That is why they need `allow_extension_repositories = 'allowed'`.

## Layout

```
.nojekyll                                   # needed, or Pages drops .well-known
extensions/
  .well-known/duckdb-extension-repo.json
  v2.0.1/
    osx_arm64/gsheets.duckdb_extension.gz
    linux_amd64/gsheets.duckdb_extension.gz
```

The folder is `v<duckdb version>/<platform>`. Every DuckDB upgrade needs a new folder with
fresh builds.

## One-time setup

1. Create a signing key and a spare. **Never commit the `.pem` files.**
   ```bash
   openssl genrsa -out signing_key.pem 2048 && openssl rsa -in signing_key.pem -pubout -out signing_key.pub
   openssl genrsa -out spare_key.pem 2048   && openssl rsa -in spare_key.pem -pubout -out spare_key.pub
   openssl pkey -pubin -in signing_key.pub -outform DER | openssl dgst -sha256   # fingerprint -> README
   ```
2. Write `extensions/.well-known/duckdb-extension-repo.json` with **both** public keys, so
   a later rotation needs no action from users:
   ```json
   {
     "version": 1,
     "repository_url": "https://marhar.github.io/signed-ducks-example/extensions",
     "signature_keys": ["<signing_key.pub PEM>", "<spare_key.pub PEM>"]
   }
   ```
3. `touch .nojekyll`
4. GitHub: Settings → Pages → Deploy from branch `main`, folder `/`.
5. Check: `curl https://marhar.github.io/signed-ducks-example/extensions/.well-known/duckdb-extension-repo.json`

## Adding an extension (by hand)

Build it for each platform. For gsheets, the `duckdb-stable-build` CI job produces
artifacts for every platform; download them with `gh run download`. Then for each file:

```bash
EXT=gsheets PLAT=osx_arm64 DV=v2.0.1
size=$(wc -c < $EXT.duckdb_extension)
head -c $((size - 256)) $EXT.duckdb_extension > $EXT.unsigned       # last 256 bytes = signature slot
<duckdb-src>/scripts/compute-extension-hash.sh $EXT.unsigned > $EXT.hash
openssl pkeyutl -sign -in $EXT.hash -inkey signing_key.pem -pkeyopt digest:sha256 -out $EXT.sig
mkdir -p extensions/$DV/$PLAT
cat $EXT.unsigned $EXT.sig | gzip > extensions/$DV/$PLAT/$EXT.duckdb_extension.gz
```

- To check a signed file, run `<duckdb-src>/scripts/verify-extension-signing.sh` on the
  uncompressed copy.
- `<duckdb-src>` is any DuckDB checkout, e.g. the `duckdb/` submodule in an extension repo.
- Any extension built for the right DuckDB version can be signed this way. Only the
  last 256 bytes change, so no rebuild is needed.
- Commit and push. Pages republishes the site.

## Gotchas

- `INSTALL x FROM 'https://...'` (a URL instead of the repository name) checks against
  DuckDB's own keys, so it rejects our extensions. Always use `FROM signed_ducks`.
- Plain `LOAD x` won't find these extensions, they are never autoloaded, and
  `UPDATE EXTENSIONS` skips them. Use `LOAD x FROM signed_ducks` and
  `FORCE INSTALL x FROM signed_ducks` instead.
- Anyone who can write to `.well-known/duckdb-extension-repo.json` chooses which keys
  users trust. Protect `main`.
- There is no revocation. If a key leaks, users must re-pin with
  `CREATE OR REPLACE EXTENSION REPOSITORY`.
- Binaries in git grow the repo forever. GitHub Pages has a soft limit of about 1 GB per
  site.
