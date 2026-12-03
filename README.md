# tarx-helper

POSIX shell helpers around tar. `bin/tarx` creates and extracts archives with safe member paths.

./bin/tarx create backup.tar ./src
./bin/tarx extract backup.tar ./restore

Requires bash, tar, and standard POSIX tools.
