# Intent: bake the game's art: each CoScad model in models/art becomes a mesh, and QOS's mkmesh
# writes them all into models/art/art.fpr. It replaces scripts/bake-art.sh. The models are
# built in a scratch folder, so a failed model leaves the old art.fpr as it was.
# Run it from the repository root:
#   sol scripts/bake-art.sol
# QOS_SRC names the QOS checkout (default ../qos), COSCAD the CoScad command, SOL the Sol that
# runs mkmesh.
B = use "build".

names = ["courier-coat", "courier-cap", "ram-armor", "ram-horn", "ember-leaf", "wind-cloud", "blade-trail", "effect-spark",
  "bellroot-trunk", "iona-helmet", "cloud-tower", "cloud-stream", "cutaway-vein", "cutaway-chip", "pipe-section",
  "thorncap-crown", "thorncap-pod"].

# mkmesh names a mesh as an identifier: the file's name with `_` for `-`
mesh name = "{String.replace "-" "_" name}={name}.stl".

# One command in a folder, unless an earlier one failed. The scratch folder is removed after
# a failure too, so a step answers whether it went and nothing here stops the script.
step dir went argv = went and unwrap (Proc.streamNow (ProcessSpec argv dir [] "" 0)) == 0.

bake root qos scratch =
  coscad = B.setting "COSCAD" "coscad";
  copied = step "" True ["sh", "-c", "cp \"$1\"/models/art/*.coscad \"$2\"/", "sh", root, scratch];
  built = List.fold (fn went name -> step scratch went [coscad, "stl", "{name}.coscad", "-o", "{name}.stl"]) copied names;
  meshed = step scratch built ([B.setting "SOL" "sol", "{qos}/tools/mkmesh.sol", "art.fpr"] + List.map mesh names);
  step "" meshed ["install", "-m", "644", "{scratch}/art.fpr", "{root}/models/art/art.fpr"].

>! root = B.query ["pwd", "-P"];
  qos = B.query ["sh", "-c", "cd \"$1\" && pwd -P", "sh", B.setting "QOS_SRC" "../qos"];
  scratch = B.query ["mktemp", "-d"];
  went = bake root qos scratch;
  _ = B.command ["rm", "-rf", scratch];
  if went then Unit else Script.exit 1.
