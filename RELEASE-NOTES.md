# Updater progress and diagnostics

The updater now shows file-check and apply progress with counts and the current path, reports downloads separately, and keeps a bounded local update log plus the previous run. Network connections and stalled downloads have time limits so failures can be reported and retried. Verified downloads and already-applied file changes are reused on retry.

Tested under Windows PowerShell with temporary installations: downloads, copy/delete, edited-file backups, retries after partial application, network failure, invalid paths, concurrent updater locking and corrupt cached indexes. A quiet updater on another PC was reported; its exact cause is not yet established.

# December 5 packaging and stability update

- Replaced identical costume animations, models and textures with ARCropolis sharing while preserving their resource paths. Removed more than 42,000 duplicate or unused files, totaling roughly 4 GB of physical assets before configuration overhead. Loading-time improvement has not been measured.
- Fixed King Mario's loading crash by disabling his custom effect bank. His model and cape physics remain active, using Mario's normal effects.
- Made detailed companion-plugin diagnostics opt-in and added Waluigi match-exit state cleanup.
- Removed conflicting Waluigi alternate-costume up-tilt sharing entries and unused Knuckles/Potemkin packaging leftovers.

The Lab received sampled costume/special tests, including Conker alternate costumes and the King Mario effect-bank isolation. The user approved publication after further testing; this is not an exhaustive test of every move, costume, item or matchup. Existing installations receive file removals through Update Ultimate+. Saves, controller settings and game paths are preserved. Elephant Mario development remains Lab-only.

# ARCropolis 4.1.3

Packaged the complete official 4.1.3 release, which fixes configuration creation for a new user. The launcher retains the general per-account mod-loading repair and now seeds settings with version 4.1.3. Existing mod selections are preserved. Lab boot and the full unlocked/custom character roster were confirmed with 4.1.3.

# Mod loading on fresh profiles

Play now checks this PC's Eden account IDs and prepares missing ARCropolis settings before launch. Empty mod selections use the same all-mods discovery mode as the packaged Ultimate+ profile. Existing nonempty selections and account/save files are preserved. Offline profile fixtures passed; confirmation on the affected PC is pending.

# ARCropolis 4.1.2

Packaged the official ARCropolis 4.1.2 release and matching menu resources. Existing mod settings are preserved. File verification passed; in-game confirmation is pending.

# December 3 build update

- Added Potemkin in place of Commander Lucas / Masked Man, with 17 costumes.
- Added the shared Cuphead/Potemkin HUD so both custom meters can coexist.
- Both X and Y now use the native Echo-switch input on the character-select screen. Battle controls are unchanged.

These changes were tested in the Lab. Elephant Mario, his transformations, custom animations and hurtboxes remain Lab-only while development continues.
