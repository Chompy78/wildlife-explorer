#!/usr/bin/env python3
"""Fact-check game content with two local AI models (Ollama). Run: python3 -I scripts/review-facts-local-ai.py --model qwen2.5:14b
Stdlib only. Resumable: each batch result is cached per model in the cache dir. Nothing in the game is changed.
Run once per model (in the background if slow), then: python3 -I scripts/review-facts-local-ai.py --report
Writes docs/reports/2026-12-10-fact-check.md (flags kept only where both models agree; single-model flags listed apart)."""
import argparse, hashlib, json, os, sys, urllib.request

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DATA = os.path.join(ROOT, "godot/data/game_data.json")
REPORT = os.path.join(ROOT, "docs/reports/2026-12-10-fact-check.md")
CACHE = "/tmp/claude-1000/s/650126815687/scratchpad/fact-cache"
OLLAMA = "http://localhost:11434/api/chat"
MODELS = ["qwen2.5:14b", "llama3.1:8b"]
BATCH = 10

def items():
    d = json.load(open(DATA, encoding="utf-8"))
    names = {a["id"]: a["name"] for a in d["animals"]}
    dest = {x["id"]: x["name"] for x in d["destinations"]}
    out = []
    def add(i, kind, text, about):
        if text and text.strip():
            out.append({"id": i, "kind": kind, "about": about, "text": text.strip()})
    for a in d["animals"]:
        add(f"animal:{a['id']}:funFact", "fact", a.get("funFact"), a["name"])
    for key, label in (("facts", "fact"), ("bonusFacts", "bonus fact")):
        for aid, lst in d[key].items():
            for n, t in enumerate(lst):
                add(f"{key}:{aid}:{n}", label, t, names.get(aid, aid))
    for a in d["animals"]:
        add(f"habitat-time:{a['id']}", "game data (mini games 'Where does it live' and 'Day or Night')",
            f"In the game, the {a['name']} lives in the park area '{a['habitat']}' (a pond, meadow, bush or similar park setting) and is active: {a['activeTime']}. "
            f"Behaviours: {', '.join(a.get('behaviours', []))}.", a["name"])
        if "nonNative" in a:
            c = a["nonNative"]["correctHabitatId"]
            add(f"habitat-quiz:{a['id']}", "habitat quiz (non-native animal)",
                f"Quiz: the {a['name']} is photographed in '{a['habitat']}' where it is not native. Player picks where it really belongs. Marked correct answer: {dest.get(c, c)}. "
                f"Choices: {', '.join(x['name'] for x in d['destinations'] if x.get('quizEligible'))}. Note shown: {a['nonNative']['impactNote']}", a["name"])
    ids = ["duck", "frog", "butterfly", "rabbit", "lizard", "park-bird", "rare-owl"]
    for i in ids:
        for n, f in enumerate([next(a for a in d["animals"] if a["id"] == i)["funFact"]] + d["facts"].get(i, [])):
            add(f"ranger-quiz:{i}:{n}", "biome quiz",
                f'Question: "{f}" Which animal is this about? Marked correct answer: {names[i]}. Other choices come from: {", ".join(names[x] for x in ids if x != i)}.', names[i])
    return out

PROMPT = """You are a careful zoologist fact-checking a children's wildlife game (ages 8 to 14, Australian setting but animals from many places).
For each item below, flag ONLY if you believe it is factually WRONG or misleading, or (for quiz items) the marked answer is wrong or another listed choice is also a correct answer.
Check: habitat, diet, speed, size, behaviour, numbers, and whether the fact really matches the named animal. Simplifications for kids are fine; do not flag style or vague wording.
Most items are correct; do not flag them. Never state a correction as fact; say what is doubtful.
Reply with strict JSON only: {"flags":[{"id":"<item id>","concern":"<one short sentence>"}]}
Use {"flags":[]} if none.

ITEMS:
"""

def chat(model, prompt):
    body = json.dumps({"model": model, "stream": False, "format": "json", "think": False,
                       "options": {"temperature": 0, "num_predict": 700},
                       "messages": [{"role": "user", "content": prompt}]}).encode()
    req = urllib.request.Request(OLLAMA, body, {"Content-Type": "application/json"})
    with urllib.request.urlopen(req, timeout=900) as r:
        return json.load(r)["message"]["content"]

def cpath(model, key):
    return os.path.join(CACHE, model.replace(":", "_") + "-" + key + ".json")

def load_flags(model, its):
    """-> (set of checked item ids, {id: concern})"""
    checked, flags = set(), {}
    ids = {i["id"] for i in its}
    for n in range(0, len(its), BATCH):
        b = its[n:n + BATCH]
        p = cpath(model, hashlib.md5(json.dumps(b).encode()).hexdigest()[:10])
        if not os.path.exists(p):
            continue
        try:
            v = json.loads(json.load(open(p)))
            fl = [x for x in v.get("flags", []) if isinstance(x, dict) and x.get("id") in ids]
        except Exception:
            continue
        checked.update(i["id"] for i in b)
        for x in fl:
            flags[x["id"]] = str(x.get("concern", ""))
    return checked, flags

def run(model, its, limit):
    os.makedirs(CACHE, exist_ok=True)
    batches = [its[i:i + BATCH] for i in range(0, len(its), BATCH)]
    done = 0
    for bn, b in enumerate(batches):
        p = cpath(model, hashlib.md5(json.dumps(b).encode()).hexdigest()[:10])
        if os.path.exists(p):
            continue
        if limit and done >= limit:
            break
        txt = "\n".join(f'{i["id"]} | kind: {i["kind"]} | about: {i["about"]} | text: {i["text"]}' for i in b)
        print(f"{model} batch {bn+1}/{len(batches)}", flush=True)
        try:
            json.dump(chat(model, PROMPT + txt), open(p, "w"))
        except Exception as e:
            print("  error:", e, file=sys.stderr)
        done += 1

def esc(s):
    return s.replace("|", "\\|").replace("\n", " ")

def report(its):
    byid = {i["id"]: i for i in its}
    res = {m: load_flags(m, its) for m in MODELS}
    both = sorted(set(res[MODELS[0]][1]) & set(res[MODELS[1]][1]))
    common_checked = res[MODELS[0]][0] & res[MODELS[1]][0]
    L = ["# Factual accuracy check (local AI)", "",
         "**[VERIFY] Suggestions for Indie to check; local models can be wrong; nothing has been changed.**", "",
         f"Date: 2026-12-10. Two models independently checked each item (temperature 0): {MODELS[0]} and {MODELS[1]}. "
         "A flag is kept here only where both models flagged the same item. Items flagged by one model only are listed separately for human judgement.", "",
         "## Coverage", "", f"- Total items: {len(its)} (animal fun facts, extra facts, bonus facts, habitat and active-time data used by the mini games, habitat-quiz answers, Ranger Quiz questions)"]
    for m in MODELS:
        L.append(f"- {m}: {len(res[m][0])} of {len(its)} checked, {len(res[m][1])} flagged")
    L += [f"- Checked by both models: {len(common_checked)} of {len(its)}", "",
          "Note: the game has no separate quiz question text. The Ranger Quiz and Who Am I mini game reuse the animal facts, and the Where-does-it-live and Day-or-Night games reuse each animal's habitat and active time.", "",
          f"## Flagged by both models ({len(both)})", ""]
    if both:
        L += ["| Id | Text | Concern | Models agreed |", "|---|---|---|---|"]
        for i in both:
            c = " / ".join(f"{m}: {res[m][1][i]}" for m in MODELS)
            L.append(f"| {esc(i)} | {esc(byid[i]['text'])} | [VERIFY] {esc(c)} | {', '.join(MODELS)} |")
    else:
        L.append("None.")
    L += ["", "## Flagged by one model only", "SINGLE_PLACEHOLDER"]
    singles = []
    for m in MODELS:
        for i, c in sorted(res[m][1].items()):
            if i not in both:
                singles.append((i, m, c))
    L[-1] = ""
    if singles:
        L += ["| Id | Text | Concern | Model |", "|---|---|---|---|"]
        for i, m, c in singles:
            L.append(f"| {esc(i)} | {esc(byid[i]['text'])} | [VERIFY] {esc(c)} | {m} |")
    else:
        L.append("None.")
    L.append("")
    open(REPORT, "w", encoding="utf-8").write("\n".join(L))
    print("report written:", REPORT, "both:", len(both), "singles:", len(singles))

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--model", help="model to run (one of %s)" % MODELS)
    ap.add_argument("--limit", type=int, default=0, help="run at most N new batches (0 = all)")
    ap.add_argument("--report", action="store_true", help="rebuild report from cache, no AI calls")
    a = ap.parse_args()
    its = items()
    if a.model:
        run(a.model, its, a.limit)
    if a.report or a.model:
        report(its)

main()
