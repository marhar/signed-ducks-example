SET allow_extension_repositories = 'allowed';

CREATE EXTENSION REPOSITORY IF NOT EXISTS signed_ducks
    WITH PREFIX 'https://marhar.github.io/signed-ducks-example/extensions';

INSTALL gsheets FROM signed_ducks;
LOAD gsheets FROM signed_ducks;

-- Confirm it loaded from our repository and was signed with our key.
SELECT extension_name, loaded, installed_from, extension_version, signature_key_fingerprint
FROM duckdb_extensions()
WHERE extension_name = 'gsheets';

CREATE SECRET (TYPE gsheet);

-- Read the test sheet (log in with CREATE SECRET above first):
--    https://docs.google.com/spreadsheets/d/15uKB2H6KhTrL97b78Z5qaBtJaNaMhFVB0nRa1hKMvY0
SELECT *
FROM read_gsheet('15uKB2H6KhTrL97b78Z5qaBtJaNaMhFVB0nRa1hKMvY0', header = true);
