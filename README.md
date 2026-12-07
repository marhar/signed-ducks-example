# signed-ducks-example

This repo shows how to create signed DuckDB extensions and publish them
in a DuckDB extension repository.  This allows DuckDB users to install
and access your extensions from your site, rather than submitting your
extension to the (e.g.) Community Repository.

I'm using Github Pages to publish this demo repository so that (a) you
can see and reproduce exactly what I'm doing, and (b) I don't have to
run a web server to keep this example alive.

You will probably want to host your repository yourself;
all the instructions here apply.  Details on signing and publishing
are in [PUBLISHING.md](PUBLISHING.md).

## Example Usage (gsheets)

I used [gsheets](gsheets.md) as an example in the publishing
document, and published versions for linux and mac arm64, and
linux amd64. Here's how to use them from this Signed Ducks repo.

```sql
-- Installation: Create the signed_ducks repo and install. Do this once.

SET allow_extension_repositories = 'allowed';
CREATE EXTENSION REPOSITORY signed_ducks
    WITH PREFIX 'https://marhar.github.io/signed-ducks-example/extensions';

-- Loading: Do this in each SQL session you use gsheets.
-- The gsheet specified is a table of DuckDB releases.

INSTALL AND LOAD gsheets FROM signed_ducks;
CREATE TEMPORARY SECRET (TYPE gsheet);
FROM read_gsheet('1K6s8yQUqopU3WU3YgtFRDtKHwMUfJgJiQ6w7cD9cbI4');


-- Upgrading: whenever a new version of gsheets is published.

FORCE INSTALL gsheets FROM signed_ducks;
```
