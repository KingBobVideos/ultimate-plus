# Ultimate+

**[Download Ultimate+ for Windows](https://github.com/KingBobVideos/ultimate-plus/archive/refs/heads/main.zip)**

Extract the full ZIP once. Double-click **Play Ultimate+.cmd**. It remembers your base game, asks for missing prod.keys and the Smash 13.0.5 update, and offers to locate missing fighter DLC. Select your own NSP files and keep them in place: Play registers their folders with portable Eden. You may skip missing fighter DLC. For firmware or other emulator settings, open **Data → Eden → eden.exe**.

Play checks for updates before launch and asks whether to update now or play the installed version. Without an internet connection, it continues with the installed version. You can also double-click **Update Ultimate+.cmd** in the extracted folder. It checks the public GitHub build, closes running Eden instances when an update is available, and downloads changed files. Your emulator setup and saves stay in your portable folder. Git is optional.

**Already using the unpacked playtest?** Copy [Update Ultimate+.cmd](https://raw.githubusercontent.com/KingBobVideos/ultimate-plus/main/Update%20Ultimate%2B.cmd) into your existing Ultimate+ folder and [Update.ps1](https://raw.githubusercontent.com/KingBobVideos/ultimate-plus/main/Data/Update.ps1) into its Data folder, then run the command. GitHub Desktop clones can keep using Pull origin.

To start fresh, run **Reset Eden.cmd**. It confirms first and backs up ALL bundled Eden user data under **.ultimate-plus-reset-backups**, including saves, profiles, settings, shaders, remembered paths, keys, firmware and installed updates/DLC. The modpack, mod enable/disable choices, load patches and external game/save folders are kept. Required portable mod paths are rebuilt; Play also repairs these paths on launch. Run Play again afterward to provide keys and locate game content as on a fresh setup.

On first launch, choose Desktop, Start menu and/or Taskbar in the shortcut dialog. Taskbar opens the shortcut for Windows' **Pin to taskbar** step. Run **Shortcut Options.cmd** to reopen these choices. Skipping keeps the shortcut inside the Ultimate+ folder.
