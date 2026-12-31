#!/bin/bash
# Replay one recorded plan run with a pack's plan stage: the same item, decisions and policies,
# against the commit the recorded run planned on.
#
#   plan-replay.sh <archon.db> <plan run id> <project checkout> <pack dir> <out dir> [archon workflow try flags]
#
# It reads the database read-only. The plan runs in a scratch clone under the out dir that holds
# only that commit, with an origin of its own, and in a scratch ARCHON_HOME that takes the config
# and plugins beside the database. Give paths in the flags in full. The result is <out dir>/result.json,
# the plan the stage returned; <out dir>/recorded.json is the plan the recorded run returned.
# The plan runs on a scratch item, replay-<run id prefix>, in the scratch home.
set -euo pipefail
[ $# -ge 5 ] || { sed -n '2,10p' "$0"; exit 2; }
DB=$1; FROM=$(cd "$(dirname "$1")" && pwd); RUN=$2; mkdir -p "$5"; OUT=$(cd "$5" && pwd); PROJECT=$(cd "$3" && pwd); PACK=$(cd "$4" && pwd); shift 5
[ -e "$OUT/repo" ] && { echo "$OUT already holds a replay; give an empty directory"; exit 2; }
python3 -I - "$DB" "$RUN" "$OUT" <<'PY'
import json, sqlite3, sys
db, run, out = sys.argv[1:4]
con = sqlite3.connect(f"file:{db}?mode=ro", uri=True)
row = con.execute("select id, metadata, checkout_baseline from remote_agent_workflow_runs where id = ? or id like ?", (run, run + "%")).fetchall()
if len(row) != 1: sys.exit(f"run {run} names {len(row)} runs")
rid, meta, baseline = row[0]
m = json.loads(meta); inputs = m.get("inputs_values") or m.get("inputs") or {}
for name in ("item", "judgment", "split", "answers", "link", "earlier", "sent_back", "complexity", "ordered"):
    v = inputs.get(name)
    if v is None or v == "" or v == "null": continue
    open(f"{out}/{name}.md", "w").write(v if isinstance(v, str) else json.dumps(v))
policies = {k: inputs.get(k) or "" for k in ("plan_policy", "test_policy")}
recorded = None
for (data,) in con.execute("select data from remote_agent_workflow_events where workflow_run_id = ? and event_type = 'workflow_completed'", (rid,)):
    recorded = ((json.loads(data).get("terminal_record") or {}).get("returns") or {}).get("value")
json.dump(recorded, open(f"{out}/recorded.json", "w"), indent=1)
json.dump({"run": rid, "commit": json.loads(baseline or "{}").get("commit", ""), "policies": policies}, open(f"{out}/meta.json", "w"), indent=1)
PY
meta() { python3 -I -c 'import json,sys; m=json.load(open(sys.argv[1])); print(m.get(sys.argv[2]) or m["policies"].get(sys.argv[2]) or "")' "$OUT/meta.json" "$1"; }
COMMIT=$(meta commit)
[ -n "$COMMIT" ] || { echo "run $RUN recorded no commit it planned on"; exit 1; }
fetch() { git -C "$1" fetch -q --no-tags --upload-pack='git -c uploadpack.allowAnySHA1InWant=true upload-pack' "$PROJECT" "$2"; }
git init -q --bare "$OUT/origin.git"; fetch "$OUT/origin.git" "$COMMIT:refs/heads/base"
git init -q "$OUT/repo"; git -C "$OUT/repo" remote add origin "$OUT/origin.git"; git -C "$OUT/repo" fetch -q origin
git -C "$OUT/repo" checkout -q --detach "$COMMIT"
cd "$OUT/repo"; [ -z "${SETUP:-}" ] || bash -c "$SETUP"
export ARCHON_HOME=$OUT/home; mkdir -p "$ARCHON_HOME"
[ ! -f "$FROM/config.yaml" ] || cp "$FROM/config.yaml" "$ARCHON_HOME/"; [ ! -d "$FROM/plugins" ] || ln -s "$FROM/plugins" "$ARCHON_HOME/plugins"
args=()
for p in plan_policy test_policy; do v=$(meta $p); [ -z "$v" ] || args+=(--input "$p=$v"); done
for f in item judgment split answers link earlier sent_back complexity ordered; do [ ! -s "$OUT/$f.md" ] || args+=(--input-file "$f=$OUT/$f.md"); done
PROJECT_ID=$(archon project add --path "$OUT/repo" --json 2>> "$OUT/run.log" | python3 -I -c 'import json,sys; print(json.load(sys.stdin)["project"]["id"])')
archon workflow try --workflow plan --source "$PACK" --project "$PROJECT_ID" --no-worktree --item "replay-${RUN:0:8}" "${args[@]}" "$@" --json </dev/null > "$OUT/run.out" 2>> "$OUT/run.log" || { tail -n 5 "$OUT/run.log" "$OUT/run.out"; exit 1; }
ID=$(python3 -I -c 'import json,sys; print(json.load(open(sys.argv[1]))["runId"] or "")' "$OUT/run.out")
[ -n "$ID" ] || { echo "the start was not admitted"; cat "$OUT/run.out"; exit 1; }
archon workflow wait "$ID" --json </dev/null >> "$OUT/run.out" 2>> "$OUT/run.log"
archon workflow result "$ID" --project-of "$ID" --json | python3 -I -c '
import json,sys
r = json.load(sys.stdin)
if r["status"] != "completed": sys.exit("run %s ended %s; its log is in %s/home/logs" % (r["id"], r["status"], sys.argv[1]))
json.dump(r["result"]["value"], sys.stdout, indent=1)' "$OUT" > "$OUT/result.json"
echo "$OUT/result.json"
