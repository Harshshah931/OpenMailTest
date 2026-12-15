# Local data and recovery

The actual data directory is shown in Settings. On Windows it is normally inside `%APPDATA%\OpenMailTest` (Electron determines the actual path). The installation directory is separate. Never set a workspace database path inside the installed application folder.

- `workspace.sqlite`: local SQLite DB; `-wal` / `-shm` may exist while active.
- `backups/`: SQLite snapshots made with `VACUUM INTO` before native restore/update or on demand.
- **Export entire workspace**: portable versioned JSON including source, images embedded in source, notes, reports, captured PNGs, revisions and view preferences. The JSON limit is 100 MiB; very large workspaces can use the native SQLite snapshot.
- **Restore workspace backup**: selects portable JSON, validates the data, confirms full replacement, makes a SQLite safety snapshot, then replaces records in a single transaction. It does not merge projects.

### Recover a SQLite snapshot manually

1. Close all OpenMailTest processes. Verify they are stopped; do not copy the database while it is live.
2. Copy the *entire* data directory to a safe location outside the installation directory.
3. Copy the chosen snapshot to `workspace.sqlite` in the original data directory; remove the old `workspace.sqlite-wal` and `workspace.sqlite-shm` only after the full safety copy exists and all app processes are stopped.
4. Launch the same compatible app version and verify titles, revisions, notes, captures and reports. If recovery fails, close and restore the full safety copy.

Updates do not intentionally touch user data and uninstaller config preserves app data. This is not a guarantee against disk loss, OS failure, manual deletions or future migration bugs. Make independent backups. SQLite and exports are unencrypted; protect your laptop and backups. Deleting a project does not securely erase bytes from old backups or all disk remnants.
