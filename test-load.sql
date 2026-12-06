SET allow_extension_repositories = 'allowed';

CREATE EXTENSION REPOSITORY IF NOT EXISTS signed_ducks
    WITH PREFIX 'https://marhar.github.io/signed-ducks-example/extensions';

INSTALL gsheets FROM signed_ducks;
LOAD gsheets FROM signed_ducks;

