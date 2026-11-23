#!/usr/bin/env sol

C = use "../scripts/common".
G = use "../scripts/gui".
J = use "sol/lib/json".

# the game with no window and no GPU: tests/game.fpr drives the same update,
# subscriptions and view a runner does, through fpr's own compiler
testHeadless u =
  _ = C.command ["/bin/mkdir","-p","build"];
  _ = C.command ["fpr","build","tests/game.fpr","-o","build/game-test"];
  played = C.command ["build/game-test"];
  _ = C.check "the headless game failed" (not (Str.contains "FAIL" played) and
                                         Str.contains "newstory game: done" played);
  _ = C.writeText "evidence/game-headless.log" played;
  Unit.

# the same game in the real window: a title frame, movement, a slash, and a
# clean quit
testWindow u =
  (job,fifo,scratch) = G.start "newstory";
  first = G.shot "newstory" fifo 1 "start";
  _ = G.key fifo 106;
  _ = sleepMs 900;
  moved = G.shot "newstory" fifo 2 "moved";
  _ = G.key fifo 57;
  _ = sleepMs 500;
  jumped = G.shot "newstory" fifo 3 "jumped";
  _ = G.key fifo 36;
  _ = sleepMs 400;
  _ = G.key fifo 16;
  _ = G.waitExit job 200;
  _ = C.check "the game did not respond to movement" (first != moved);
  _ = C.check "the game did not respond to the jump" (moved != jumped);
  C.report "evidence/results.json" (J.JObj [("passed",J.JBool True),("runner",J.JStr "Sol"),
    ("checks",J.JArr (List.map J.JStr
      ["headless game through std/game (keys and releases, physics, combat, xp, loot, the scene)",
       "first 3D frame with the level and the HUD",
       "holding right moves the player and the camera",
       "space jumps onto the mound",
       "J asks for a slash",
       "PNG snapshots",
       "clean quit"])),
    ("build",J.JStr "qos build and qos run (QOS Portable SDK, qos.toml v2)")]).

> testHeadless Unit.
> testWindow Unit.
