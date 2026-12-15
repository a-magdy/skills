#!/usr/bin/env bash
# Repo consistency checks for own skills. Run locally or in CI; read-only.
#
# Own skills are every plugin/skills/<name>/ folder, so a new skill is covered
# without editing this script.
#
# Usage: ./scripts/validate-skills.sh

set -uo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT" || exit 1

fail=0
err() { echo "FAIL  $*"; fail=1; }

# 1. Every plugin/skills entry is a real folder with a SKILL.md. Symlinks are
#    rejected: a link pointing outside the plugin may not survive being copied
#    into a CLI's plugin cache.
for entry in plugin/skills/*; do
  name="$(basename "$entry")"
  if [ -L "$entry" ]; then err "plugin/skills/$name is a symlink; own skills must be real folders"; continue; fi
  [ -d "$entry" ] || { err "plugin/skills/$name is not a folder"; continue; }
  [ -f "$entry/SKILL.md" ] || err "plugin/skills/$name has no SKILL.md"
done

# 2. No skill folders outside plugin/skills (the old root-level layout).
for stray in */SKILL.md; do
  [ -f "$stray" ] || continue
  err "$(dirname "$stray")/ holds a SKILL.md at the repo root; move it to plugin/skills/"
done

# 3. Frontmatter: name equals folder; description is a plain one-line YAML
#    scalar (no quoting, no folded block) of at most 1024 characters.
python3 - <<'PY' || fail=1
import glob, os, re, sys

bad = 0
def fail(path, msg):
    global bad
    print(f"FAIL  {path}: {msg}"); bad = 1

for path in sorted(glob.glob("plugin/skills/*/SKILL.md")):
    folder = os.path.basename(os.path.dirname(path))
    text = open(path, encoding="utf-8").read()
    m = re.match(r"---\n(.*?)\n---\n", text, re.S)
    if not m:
        fail(path, "no frontmatter"); continue
    lines = m.group(1).split("\n")
    fields = {}
    for line in lines:
        km = re.match(r"^([\w-]+):\s*(.*)$", line)
        if not km:
            fail(path, f"frontmatter line is not 'key: value' on one line: {line[:40]!r}"); continue
        fields[km.group(1)] = km.group(2).strip()
    if fields.get("name") != folder:
        fail(path, f"name must equal folder '{folder}'")
    desc = fields.get("description", "")
    if not desc:
        fail(path, "empty description")
    elif desc[0] in "'\">|":
        fail(path, "description must be a plain one-line value (no quotes, no '>' or '|' block)")
    elif ": " in desc or " #" in desc:
        fail(path, "description contains ': ' or ' #', which breaks plain YAML; rephrase it")
    elif len(desc) > 1024:
        fail(path, f"description is {len(desc)} chars (max 1024)")
sys.exit(bad)
PY

# 4. The generated skill tables in README.md and docs/TRIGGERS.md are current.
./scripts/sync-docs.sh --check || fail=1

# 5. The Claude and Copilot hook configs must stay identical.
cmp -s plugin/hooks/hooks.json plugin/com.github.copilot/hooks/hooks.json \
  || err "plugin/hooks/hooks.json and plugin/com.github.copilot/hooks/hooks.json differ"

# 5b. The two marketplace files must be identical, and the two plugin manifests must
#     agree on name, license and author (their versions are checked by sync-version.sh).
cmp -s marketplace.json .claude-plugin/marketplace.json \
  || err "marketplace.json and .claude-plugin/marketplace.json differ"
python3 - <<'PY' || fail=1
import json, sys
a = json.load(open("plugin/plugin.json"))
b = json.load(open("plugin/.claude-plugin/plugin.json"))
bad = 0
for key in ("name", "license", "author"):
    if a.get(key) != b.get(key):
        print(f"ERROR: plugin/plugin.json and plugin/.claude-plugin/plugin.json disagree on {key}", file=sys.stderr)
        bad = 1
sys.exit(bad)
PY

# 6. Privacy: no real home paths, and session handoffs stay untracked.
#    Placeholders such as /Users/<name> and the fictional /Users/jane are allowed.
if git ls-files -z | xargs -0 grep -nIE '/(Users|home)/[a-z][a-z0-9_-]+' 2>/dev/null \
     | grep -vE '/(Users|home)/(jane|runner)\b' | grep -v '^scripts/validate-skills.sh:'; then
  err "absolute home path in a tracked file (see lines above)"
fi
# 7. Privacy: no credentials or email addresses in tracked files. Documented example
#    values (lines containing EXAMPLE, example.com/org, noreply) are allowed.
secret_re='AKIA[0-9A-Z]{16}|gh[pousr]_[A-Za-z0-9]{30,}|github_pat_[A-Za-z0-9_]{20,}|sk-[A-Za-z0-9]{20,}|xox[baprs]-[A-Za-z0-9-]{10,}|-----BEGIN [A-Z ]*PRIVATE KEY-----'
if git ls-files -z | xargs -0 grep -nIE "$secret_re" 2>/dev/null \
     | grep -v 'EXAMPLE' | grep -v '^scripts/validate-skills.sh:'; then
  err "possible credential in a tracked file (see lines above)"
fi
if git ls-files -z | xargs -0 grep -nIE '[A-Za-z0-9._%+-]+@[A-Za-z0-9-]+(\.[A-Za-z0-9-]+)*\.[A-Za-z]{2,}' 2>/dev/null \
     | grep -vE 'example\.(com|org|net)|noreply|@types/|@anthropic' | grep -v '^scripts/validate-skills.sh:'; then
  err "email address in a tracked file (see lines above)"
fi
if [ -n "$(git ls-files carry-forwards)" ]; then
  err "carry-forwards/ is tracked; it must stay local"
fi

# 8. Hand-written third-party tables must list exactly what apm.yml and plugins.list declare.
python3 - <<'PY' || fail=1
import re, sys

def section(text, start, end=r"^#{1,3} "):
    m = re.search(start, text, re.M)
    if not m:
        return ""
    rest = text[m.end():]
    n = re.search(end, rest, re.M)
    return rest[:n.start()] if n else rest

def table_names(block):
    return set(re.findall(r"^\|\s*`([^`]+)`", block, re.M))

readme = open("README.md").read()
agents = open("AGENTS.md").read()
bad = 0

# apm.yml dependency names (last path segment of each "- owner/repo/..." entry)
apm = set()
in_apm = False
for line in open("apm.yml"):
    if re.match(r"^\s+apm:\s*$", line):
        in_apm = True
        continue
    if in_apm:
        m = re.match(r"^\s+-\s+(\S+)", line)
        if m:
            apm.add(m.group(1).rstrip("/").split("/")[-1])
        elif line.strip() and not line.startswith(" "):
            in_apm = False

readme_apm = table_names(section(readme, r"^### Third-party skills \(APM\)[\s\S]*?^\| Skill \| Source[^\n]*\n", r"\n\s*\n"))
agents_apm = set(re.findall(r"`([a-z0-9-]+)`", section(agents, r"^Currently managed via APM:", r"\n\s*\n")))
for label, found in (("README third-party table", readme_apm), ("AGENTS.md APM list", agents_apm)):
    for name in sorted(apm - found):
        print(f"ERROR: {name} is in apm.yml but missing from the {label}", file=sys.stderr); bad = 1
    for name in sorted(found - apm):
        print(f"ERROR: {name} is in the {label} but not in apm.yml", file=sys.stderr); bad = 1

# plugins.list plugin names (third column)
plugins = set()
for line in open("plugins.list"):
    line = line.strip()
    if line and not line.startswith("#"):
        plugins.add(line.split("|")[2].strip())
readme_plugins = table_names(section(readme, r"^\| Plugin \| Targets", r"\n\s*\n"))
for name in sorted(plugins - readme_plugins):
    print(f"ERROR: plugin {name} is in plugins.list but missing from the README plugin table", file=sys.stderr); bad = 1
for name in sorted(readme_plugins - plugins):
    print(f"ERROR: plugin {name} is in the README plugin table but not in plugins.list", file=sys.stderr); bad = 1
sys.exit(bad)
PY

# 9. Every own skill ships both eval files, with the documented shape.
python3 - <<'PY' || fail=1
import glob, json, os, sys
bad = 0
for d in sorted(glob.glob("plugin/skills/*/")):
    name = os.path.basename(d.rstrip("/"))
    for fn in ("trigger_set.json", "evals.json"):
        path = os.path.join(d, "evals", fn)
        if not os.path.isfile(path):
            print(f"ERROR: {path} is missing", file=sys.stderr); bad = 1; continue
        try:
            data = json.load(open(path))
        except ValueError as e:
            print(f"ERROR: {path} is not valid JSON ({e})", file=sys.stderr); bad = 1; continue
        if fn == "trigger_set.json":
            ok = isinstance(data, list) and data and all(
                isinstance(x, dict) and isinstance(x.get("query"), str) and isinstance(x.get("should_trigger"), bool) for x in data)
        else:
            ok = (isinstance(data, dict) and data.get("skill_name") == name and isinstance(data.get("evals"), list) and data["evals"]
                  and all(isinstance(e, dict) and e.get("prompt") and e.get("expected_output") and isinstance(e.get("expectations", []), list) for e in data["evals"]))
        if not ok:
            print(f"ERROR: {path} does not match the documented shape (see AGENTS.md)", file=sys.stderr); bad = 1
sys.exit(bad)
PY

[ "$fail" -eq 0 ] && echo "OK: skills, manifests and docs are consistent"
exit "$fail"
