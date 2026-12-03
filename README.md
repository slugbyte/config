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
other/    */install.sh                                         app installers run by link.sh
archive/  plan/ recap/ old plans and session recaps, never linked
```

`./link.sh` previews, `./link.sh --plz` links `common/` plus the dir for the
current os. A name in both `common/` and the os dir is an error.
`SKIP_INSTALL="claude rex" ./link.sh --plz` skips installers in `other/`.

Shell env and aliases live in `common/config/fish/config.fish`, with a
`switch` for the per-os bits. Machine-local secrets go in the gitignored
`common/config/fish/secrets.fish`.
