#!/usr/bin/env python3
"""Review player-facing text with local AI (Ollama). Run: python3 -I scripts/review-text-local-ai.py
Stdlib only. Resumable: results cached per batch in the cache dir. Writes docs/reports/2026-12-09-text-review.md.
Nothing in the game is changed; output is suggestions only."""
import argparse, hashlib, json, os, re, sys, urllib.request

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DATA = os.path.join(ROOT, "godot/data/game_data.json")
MINI = os.path.join(ROOT, "godot/scripts/minigames_screen.gd")
REPORT = os.path.join(ROOT, "docs/reports/2026-12-09-text-review.md")
CACHE = "/tmp/claude-1000/s/650126815687/scratchpad/text-review-cache"
OLLAMA = "http://localhost:11434/api/chat"
FIRST, SECOND = "qwen2.5:14b", "mistral-small3.2:24b"
BATCH = 15

def items():
    d = json.load(open(DATA, encoding="utf-8"))
    out = []
    def add(i, kind, text, extra=""):
        if text and text.strip():
            out.append({"id": i, "kind": kind, "text": text.strip(), "extra": extra})
    names = {a["id"]: a["name"] for a in d["animals"]}
    for a in d["animals"]:
        add(f"animal:{a['id']}:funFact", "fact", a.get("funFact"), a["name"])
        add(f"animal:{a['id']}:tip", "photo tip", (a.get("photographyTip") or {}).get("hint"), a["name"])
        if "nonNative" in a:
            add(f"animal:{a['id']}:impactNote", "non-native note", a["nonNative"]["impactNote"], a["name"])
    for key, label in (("facts", "fact"), ("bonusFacts", "bonus fact")):
        for aid, lst in d[key].items():
            for n, t in enumerate(lst):
                add(f"{key}:{aid}:{n}", label, t, names.get(aid, aid))
    for b in d["biomes"]:
        for f in ("arrivalMessage", "aboutText"):
            add(f"biome:{b['id']}:{f}", "biome text", b.get(f))
        for l in b["locations"]:
            add(f"biome:{b['id']}:{l['name']}", "location description", l["description"], l["name"])
    for x in d["destinations"]:
        add(f"destination:{x['id']}", "destination text", x.get("preview"), x["name"])
    for x in d["roles"]:
        add(f"role:{x['id']}", "role description", x["description"], x["name"])
    for x in d["parkLocations"]:
        add(f"park:{x['id']}:description", "location description", x["description"], x["name"])
        add(f"park:{x['id']}:note", "location note", x.get("gameplayNote"), x["name"])
    q = d["lostPuppyQuest"]
    add("quest:description", "quest clue", q["description"])
    for n, s in enumerate(q["steps"]):
        add(f"quest:step{n+1}", "quest clue", s)
    for x in d["achievements"].values():
        add(f"achievement:{x['id']}", "achievement", x["description"], x["name"])
    # mini game blurbs live in the Godot script
    for m in re.finditer(r'\["(\w+)",\s*"[^"]*",\s*"([^"]+)",\s*"([^"]+)"\]', open(MINI, encoding="utf-8").read()):
        add(f"minigame:{m.group(1)}", "mini game text", m.group(3), m.group(2))
    return out, d, names

def quiz_items(d, names):
    # Ranger Quiz (overlays.gd): shows a fact, player picks the animal among 3 park animals.
    ids = ["duck", "frog", "butterfly", "rabbit", "lizard", "park-bird", "rare-owl"]
    animals = {a["id"]: a for a in d["animals"]}
    out = []
    for i in ids:
        for n, f in enumerate([animals[i]["funFact"]] + d["facts"].get(i, [])):
            out.append({"id": f"quiz:{i}:{n}", "kind": "quiz",
                        "text": f'Question: "{f}" Which animal is this about? Marked correct answer: {names[i]}. '
                                f'Other possible choices: {", ".join(names[x] for x in ids if x != i)}.',
                        "extra": names[i]})
    return out

def chat(model, prompt):
    body = json.dumps({"model": model, "stream": False, "format": "json", "options": {"temperature": 0},
                       "messages": [{"role": "user", "content": prompt}]}).encode()
    req = urllib.request.Request(OLLAMA, body, {"Content-Type": "application/json"})
    with urllib.request.urlopen(req, timeout=900) as r:
        return json.load(r)["message"]["content"]

FIRST_PROMPT = """You are reviewing text for a calm wildlife photography game for children aged 8 to 14 (Australian English preferred).
Canon: calm observation only. No harming, collecting, capturing or taking animals.
For each item below, flag ONLY real problems, in these categories:
- "reading": reading level clearly above about age 12 (hard words or very long sentences)
- "factual": factual doubt. Say what to CHECK; never state a correction as fact
- "unsuitable": unsuitable for children
- "canon": suggests harming, collecting or capturing an animal
- "answer": (quiz items only) the marked correct answer looks wrong or ambiguous
Most items are fine; do not flag them. Do not flag mere style. Items of kind "quiz" are fact-to-animal questions.
Reply with strict JSON only: {"flags":[{"id":"<item id>","category":"<one of the above>","reason":"<one short sentence>"}]}
Use {"flags":[]} if none.

ITEMS:
"""
SECOND_PROMPT = """You are a careful fact-checker for a children's wildlife game (ages 8 to 14). Below are items another reviewer flagged.
For each, say whether you also have doubt ("agree": true) or think it is fine ("agree": false). Be strict: only agree when the doubt is real.
Never state a correction as fact; the reason should say what to check.
Reply with strict JSON only: {"verdicts":[{"id":"<id>","agree":true|false,"reason":"<one short sentence>"}]}

ITEMS (with the first reviewer's concern):
"""

def cached(name, fn):
    os.makedirs(CACHE, exist_ok=True)
    p = os.path.join(CACHE, name + ".json")
    if os.path.exists(p):
        return json.load(open(p))
    try:
        res = fn()
    except Exception as e:
        print("  error:", e, file=sys.stderr)
        return None
    json.dump(res, open(p, "w"))
    return res

def parse(s, key):
    try:
        v = json.loads(s)
        return [x for x in v.get(key, []) if isinstance(x, dict) and "id" in x]
    except Exception:
        return None

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--limit", type=int, default=0, help="review only the first N items (0 = all)")
    ap.add_argument("--report-only", action="store_true", help="rebuild report from cache, no AI calls")
    a = ap.parse_args()
    its, d, names = items()
    its += quiz_items(d, names)
    if a.limit:
        its = its[:a.limit]
    byid = {i["id"]: i for i in its}
    flags = {}  # (id,cat) -> reason
    batches = [its[i:i + BATCH] for i in range(0, len(its), BATCH)]
    for bn, b in enumerate(batches):
        key = hashlib.md5(json.dumps(b).encode()).hexdigest()[:10]
        print(f"batch {bn+1}/{len(batches)}", flush=True)
        def run():
            txt = "\n".join(f'{i["id"]} | kind: {i["kind"]}' + (f' | about: {i["extra"]}' if i["extra"] else "") + f' | text: {i["text"]}' for i in b)
            return chat(FIRST, FIRST_PROMPT + txt)
        if a.report_only:
            p = os.path.join(CACHE, f"first-{key}.json")
            raw = json.load(open(p)) if os.path.exists(p) else None
        else:
            raw = cached(f"first-{key}", run)
        fl = parse(raw, "flags") if raw else None
        if fl is None:
            print("  unparseable/missing, skipped"); continue
        for f in fl:
            if f["id"] in byid and f.get("category") in ("reading", "factual", "unsuitable", "canon", "answer"):
                flags[(f["id"], f["category"])] = {"reason": str(f.get("reason", "")), "models": [FIRST]}
    # second opinion on factual/answer
    need = [(k, v) for k, v in flags.items() if k[1] in ("factual", "answer")]
    for n in range(0, len(need), BATCH):
        chunk = need[n:n + BATCH]
        key = hashlib.md5(json.dumps([[k, v["reason"]] for k, v in chunk]).encode()).hexdigest()[:10]
        def run():
            txt = "\n".join(f'{k[0]} | concern ({k[1]}): {v["reason"]} | text: {byid[k[0]]["text"]}' for k, v in chunk)
            return chat(SECOND, SECOND_PROMPT + txt)
        print(f"second opinion {n//BATCH+1}/{(len(need)+BATCH-1)//BATCH}", flush=True)
        if a.report_only:
            p = os.path.join(CACHE, f"second-{key}.json")
            raw = json.load(open(p)) if os.path.exists(p) else None
        else:
            raw = cached(f"second-{key}", run)
        vs = parse(raw, "verdicts") if raw else None
        for k, v in chunk:
            v["second"] = "none"
        if vs:
            for x in vs:
                for k, v in chunk:
                    if k[0] == x["id"]:
                        agree = x.get("agree") is True
                        v["second"] = "agree" if agree else "disagree"
                        if agree:
                            v["models"].append(SECOND)
                            v["reason2"] = str(x.get("reason", ""))
    kept = {k: v for k, v in flags.items() if k[1] not in ("factual", "answer") or len(v["models"]) == 2}
    dropped = len(flags) - len(kept)
    write_report(its, byid, flags, kept, dropped, len(batches), bool(a.limit))

def esc(s):
    return s.replace("|", "\\|").replace("\n", " ")

def write_report(its, byid, flags, kept, dropped, nb, limited):
    cats = {}
    for k in kept:
        cats[k[1]] = cats.get(k[1], 0) + 1
    L = ["# Player-facing text review (local AI)", "",
         "**Suggestions for Indie to accept or ignore; local AI can be wrong; nothing has been changed.**", "",
         f"Date: 2026-12-09. Reviewer: {FIRST} (temperature 0); second opinion from {SECOND} on factual and answer flags, keeping only those both models flagged. "
         "Factual items are marked 'check', not corrected. Reading, unsuitable and Canon flags come from the first model alone, so treat them as lighter evidence."
         + (" PARTIAL RUN (--limit used)." if limited else ""), "",
         "## Counts", "",
         f"- Items reviewed: {len(its)} in {nb} batches (facts, bonus facts, photo tips, descriptions, location notes, quest clues, mini game text, non-native notes, and {sum(1 for i in its if i['kind']=='quiz')} Ranger Quiz questions rebuilt from the game logic)",
         f"- First-pass flags: {len(flags)}",
         f"- Factual/answer flags dropped because the second model disagreed: {dropped}",
         f"- Flags kept: {len(kept)}"] + [f"  - {c}: {n}" for c, n in sorted(cats.items())] + ["",
         "Note: the quiz is generated at run time (a fact, three animal names), so quiz items are the fact plus its marked answer; no separate question text exists in the data.", "",
         "## Kept flags", ""]
    if kept:
        L += ["| Id | Text | Category | Reason | Models |", "|---|---|---|---|---|"]
        order = ["canon", "unsuitable", "answer", "factual", "reading"]
        for k, v in sorted(kept.items(), key=lambda kv: (order.index(kv[0][1]), kv[0][0])):
            reason = v["reason"] + (f" (2nd: {v['reason2']})" if v.get("reason2") else "")
            if k[1] in ("factual", "answer"):
                reason = "Check: " + reason
            L.append(f"| {esc(k[0])} | {esc(byid[k[0]]['text'])} | {k[1]} | {esc(reason)} | {', '.join(v['models'])} |")
    else:
        L.append("None.")
    L.append("")
    os.makedirs(os.path.dirname(REPORT), exist_ok=True)
    open(REPORT, "w", encoding="utf-8").write("\n".join(L))
    print("report written:", REPORT, "kept", len(kept))

main()
