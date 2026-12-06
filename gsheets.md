# gsheets

Read and write Google Sheets from DuckDB. Built from
https://github.com/evidence-dev/duckdb_gsheets (commit `5c65e50f11`) for DuckDB 2.0.1.

Platforms: `osx_arm64`

## Install

Register the repository once (see the [README](README.md)), then:

```sql
INSTALL AND LOAD gsheets FROM signed_ducks;
```

## Try it

Get access to your Google Sheets. Google only allows one-hour access with simple user
tokens. A web page with the access token will pop up: copy and paste it into the terminal
window when prompted. Then select from a well-known test sheet:

https://docs.google.com/spreadsheets/d/1aSA_3z1Twkq51R4_2E1CWF1eiSdIvpJJpebTFrP_kh4

```sql
CREATE SECRET (TYPE gsheet);

SELECT * FROM read_gsheet('1aSA_3z1Twkq51R4_2E1CWF1eiSdIvpJJpebTFrP_kh4', header=true);
```

Lots of examples:
- https://duckdb-gsheets.com
- https://github.com/evidence-dev/duckdb_gsheets
