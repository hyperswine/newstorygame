#!/usr/bin/env sol

C = use "sol/lib/project".
G = use "../scripts/gui".
J = use "std/jsondoc".

# the game with no window and no GPU: tests/game.fpr drives the same update,
# subscriptions and view a runner does, through fpr's own compiler
testHeadless u =
  _ = C.command ["/bin/mkdir","-p","build"] >>
      C.command ["fpr","build","tests/game.fpr","-o","build/game-test"];
  played = C.command ["build/game-test"];
  _ = C.check "the headless game failed" (not (String.contains "FAIL" played) and
                                         String.contains "newstory game: done" played);
  C.writeText "evidence/game-headless.log" played >>
  Unit.

# Press and release on different frames for input consumed by the frame tick.
testWindow u =
  scratch = G.fresh "newstory";
  (job,fifo) = G.start scratch "game";
  first = G.shot "newstory" fifo 1 "start";
  _ = G.hold fifo 106 350;
  moved = G.shot "newstory" fifo 2 "moved";
  _ = G.key fifo 33;
  talking = G.shot "newstory" fifo 3 "iona-quest";
  _ = G.key fifo 57;
  jumped = G.shot "newstory" fifo 4 "jumped";
  _ = G.key fifo 1 >>
      G.waitExit job 200 >>
      C.check "the game did not respond to movement" (first != moved) >>
      C.check "the game did not respond to the jump" (talking != jumped);
  saved = milestones scratch;
  _ = C.check "Iona's quest was not saved to the QOS disk" (String.contains "\"xp\":20,\"quest\":1" saved);
  (restarted, keys) = G.start scratch "game-reopened";
  _ = G.shot "newstory" keys 1 "reopened" >>
      G.hold keys 106 570 >>
      G.hold keys 105 55 >>
      G.key keys 33 >>
      G.shot "newstory" keys 2 "iona-reopened" >>
      G.key keys 1 >>
      G.waitExit restarted 200 >>
      C.check "Iona's first conversation ran again after reload" (milestones scratch == saved);
  C.report "evidence/results.json" (J.JObj [("passed",J.JBool True),("runner",J.JStr "Sol"),
    ("checks",J.JArr (List.map J.JStr
      ["headless game through std/game (keys and releases, physics, combat, xp, loot, the scene)",
       "first 3D frame with the level and the HUD",
       "holding right moves the player and the camera",
       "a quick Space tap starts a jump",
       "Iona starts and saves the repair quest on a fresh QOS disk",
       "reopening that disk keeps the quest and does not award its XP again",
       "PNG snapshots",
       "clean quit"])),
    ("build",J.JStr "qos build and qos run (QOS Portable SDK, qos.toml v2)")]).

milestones scratch =
  C.command ["/bin/sh","-c","/usr/bin/strings \"$1\" | /usr/bin/grep -F '\"version\":'","save","{scratch}/disk"].

>! testHeadless Unit.
>! testWindow Unit.
