# Changelog

## 0.1.1

- `LICENSE-EXCEPTION.md` now names the published package, `mdb_reader`, as
  the work that the app-store distribution permission covers. No code changes.

## 0.1.0

- Initial release: a read-only port of mdb-reader (commit `4e08263`).
- Reads Jet 3, Jet 4 and ACE 12–17 databases: table and column listing, and
  rows of every column type mdb-reader supports.
- Encrypted databases throw `MdbEncryptedException`.
- `package:mdb_reader/io.dart` adds file loaders for platforms with `dart:io`.
