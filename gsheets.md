# gsheets
Plugins for DuckDB

## gsheets for DuckDB 2.0.1

(Note: soon the official build will be installable. Til then, here's how to do it.)

In shell, first grab the extension into /tmp. Then run duckdb
with the -unsigned option.

```sh
cd /tmp && git clone https://github.com/marhar/signed-ducks-example.git
duckdb -unsigned
```

In DuckDB, load that file we just downloaded, and then get access to your
Google Sheets.  Google only allows one-hour access with simple user tokens.
A web page with the access token will pop up... copy and paste into the
terminal window as prompted.  Finally, you can select from a well-known
test sheet.

https://docs.google.com/spreadsheets/d/1aSA_3z1Twkq51R4_2E1CWF1eiSdIvpJJpebTFrP_kh4

```sql
LOAD '/tmp/signed-ducks-example/extensions/v2.0.1/osx_arm64/gsheets.duckdb_extension';
CREATE SECRET (TYPE gsheet);

SELECT * FROM read_gsheet('1aSA_3z1Twkq51R4_2E1CWF1eiSdIvpJJpebTFrP_kh4', header=true);
```

Lots of examples:
- https://duckdb-gsheets.com
- https://github.com/evidence-dev/duckdb_gsheets
