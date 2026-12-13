# tarx-helper

POSIX shell helpers around tar. `bin/tarx` creates archives from a directory and extracts them only when every member path stays inside the target directory. Unsafe member names are rejected before extraction.

./bin/tarx create backup.tar ./src
./bin/tarx extract backup.tar ./restore

Run the test suite with `./tests/run.sh`.

Requires bash, tar, and standard POSIX tools.
