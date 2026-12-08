```
                                                               ()
                                                              ()
                                                             () ()
                    /\                                      ()  ()
                   /  \                /\                  ()  ()
                  /    \      /\      /  \                () ()
                 /      \    /  \    /    \              ()()
                /    ____\  /    \  /      \    /\      ()()
               /    /    \ /      \/        \  /  \    ()()
              /    / ^  ^ \                  \/    \   ()
       _     /    |  (oo)  |                  \     \ ()
      / \   /___   \  <>  /___                 \     ()
     /   \    /   \ \____/                      \    ()
    /  ^  \  /  ^  \  ||                         \  ()
   |  (o)(o)|  (o)(o) ||                          \()
    \   <>  /\   <>  /||                          ()_____\__________
     \____/  \____/  ||                          ()
       ||      ||  __||____                     ()
       ||      || /        \                   ()
   ^^^^||^^^^^^||/  $$$$$   \^^^^^^^^^^^^^^^^^()^^^^^^^^^^^^^^^^^^^^
      /  \    /  \ $$$$$$$  |                ()
     / /\ \  / /\ \$$$$$$$$$|               ()
    ( (  ) )( (  ) )$$$$$$$$|              ()
     \ \/ /  \ \/ / |$$$$$$ |             ()
      \  /    \  /  | $$$$$ |            ()  /\
       \/      \/    \ $$$ /            () _/  \_
                      \   /            () / /\ \ \
                       \_/      o     ()==|_||_|==|
                       /\       |    ()  /   ||   \
      v         v     /$$\          () /__________\
    vv         v     |$$$$|        ()  |  []  []  |       o   vvv
                     |$$$$|       ()   |    __    | o     |  v
                     ^^^^^^      ()    |   |  |   | |
  @  *  @      *         @    *        |___|__|___|    *       @
 /|\(|)/|\   (|)  @    (|)  /|\   @                  (|)  @  (|)
/|||\_/||\\_//|\_(|)__/||\_//|\_/|\__,__,___,_______/||__(|)_/|\_,_

        ____      (..)_(o).o.)
       /.\\\\   (...).()..)o         ________________
      /...\\\\                      |                |
     /oooooooo\      o              |   slugbyte     |
     i... .....i     |        o     |________________|
 v   i../  /...i  vvvvv     vv|            |||
 |   i..|  |...i  vvvv  vvvv vvvvv   v     |||
vv   vvvvvvvvvvvvvvv     vvvvvvv     |     |||  v v v v
```

## layout

```
common/   config/ -> ~/.config   home/ -> ~   bin/ (on PATH)   shared by every os
linux/    config/ home/ bin/ system/                           linux (omarchy/hyprland) only
mac/      config/ home/ bin/                                   macos only
install/  */install.sh                                         per-app link scripts run by link.sh
note/     <topic>/<topic>-<kind>.md                            work-in-progress notes, never linked
archive/                                                       archived notes, never linked
```

`./link.sh` previews, `./link.sh --plz` links `common/` plus the dir for the
current os. A name in both `common/` and the os dir is an error.
`SKIP_INSTALL="claude rex" ./link.sh --plz` skips installers in `install/`.
`install/brew` (Brewfile casks) and `install/macos` (`defaults` tweaks, login
items) are mac only and skip themselves elsewhere.

Shell env and aliases live in `common/config/fish/config.fish`, with a
`switch` for the per-os bits. Machine-local secrets go in the gitignored
`common/config/fish/secrets.fish`.
