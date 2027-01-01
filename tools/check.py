#!/usr/bin/env python3
"""Fails the build when a house rule is broken. Run it any time: python3 tools/check.py"""
import hashlib, json, pathlib, re, struct, sys
ROOT = pathlib.Path(__file__).resolve().parent.parent
APP, RES = ROOT / "PramDad", ROOT / "PramDad" / "Resources"
bad = []
def rule(name, faults):
    faults = list(faults); print(("PASS " if not faults else "FAIL ") + name)
    for f in faults[:12]: print("     " + str(f))
    bad.extend(faults)
code = {p: p.read_text() for p in sorted(APP.glob("*/*.swift"))}
rel = lambda p: p.relative_to(ROOT)
def find(pattern, files=None, flags=re.I): return (f"{rel(p)}: {m.group(0)}" for p, t in (files or code).items() for m in re.finditer(pattern, t, flags))

# 1. nobody else's names
BRANDS = r"\b(thameslink|national rail|transport for london|tfl|oyster card|southeastern|southern rail|great northern|elizabeth line|jubilee line|routemaster|starbucks|costa|pret|greggs|nero|gail's|tesco|sainsbury\w*|waitrose|boots|lidl|aldi|asda|marks (?:and|&) spencer|john lewis|apple watch|iphone|google|uber|lime bike|deliveroo|just eat|bugaboo|silver cross|babyzen|yoyo|cybex|uppababy|icandy|maclaren|stokke|pampers|huggies|calpol|aptamil|tommee tippee|sudocrem|peppa|bluey|paddington bear|gruffalo|lego|disney|santander|coca.cola|monopoly|grand theft|gta|tate modern|the shard|london eye|harrods|selfridges|hamleys|fortnum\w*|iceland|nike|adidas|patagonia|north face)\b"
text = dict(code); text.update({p: p.read_text() for p in RES.glob("*.json")}); text.update({p: p.read_text() for p in (RES / "Models").glob("*.json")})
rule("No company, product or operator names in the words or the data", find(BRANDS, text))
rule("No em dashes in the words", find("\u2014", code))
rule("Pictures for the street are always full colour", find(r"UIGraphicsImageRenderer", {p: t for p, t in code.items() if p.parent.name == "World"}))
rule("No shade that can put the lights out", find(r"screenSpaceAmbientOcclusion", code))
rule("No unkind words", find(r"\b(stupid|idiot|ugly|hate|kill|damn|hell|bloody|crap|fat|dumb|drunk|beer|wine|pint|cigarette|gamble|casino)\b", {p: t for p, t in code.items() if p.parent.name == "Core"}))

# 2. nothing that should not be in the app
rule("No web view, network, location, camera, contacts, adverts or tracking", find(r"\b(WebKit|WKWebView|UIWebView|URLSession|NWConnection|CLLocation\w*|AVCapture\w*|CNContact\w*|ATTracking\w*|AdSupport|ASIdentifierManager|GKLocalPlayer|https?://(?!github\.com/malexmes/pram-dad-game/blob/main/docs/PRIVACY\.md\")\S+)", flags=0))
rule("Only the optional sign-in may reach CloudKit, and only when it is switched on", (str(rel(p)) for p, t in code.items() if "CloudKit" in re.sub(r"//.*", "", t) and not (p.name == "CloudDesk.swift" and t.startswith("#if ACCOUNT"))))
rule("No calls that need a declared reason", find(r"\b(UserDefaults|systemUptime|mach_absolute_time|volumeAvailableCapacity\w*|creationDate|modificationDate|activeInputModes|statfs)\b", flags=0))
rule("No outside packages", (str(rel(p)) for p in ROOT.rglob("Package.resolved") if ".build" not in p.parts))
rule("No force tries, forced casts or deliberate stops", find(r"(\btry!|\bas!|\bfatalError\(|\bpreconditionFailure\()", flags=0))
rule("No forced answers from a list, and no audio engine", (x for x in find(r"\][!](?![=])|\.(?:first|last|min\(\)|max\(\)|randomElement\(\))!|\bAVAudio(?:Engine|PlayerNode)\b", flags=0) if "Bot.swift" not in x))
rule("No unfinished notes", find(r"\b(TODO|FIXME|XXX|HACK|lorem ipsum|placeholder)\b"))

# 3. clean parts
rule("The rules know nothing about drawing", find(r"import (SwiftUI|UIKit|SceneKit|AVFoundation)", {p: t for p, t in code.items() if p.parent.name == "Core"}, 0))
rule("The street knows nothing about screens", find(r"import SwiftUI|\bDirector\b", {p: t for p, t in code.items() if p.parent.name == "World"}, 0))
rule("No file over 560 lines", (f"{rel(p)}: {t.count(chr(10))}" for p, t in code.items() if t.count("\n") > 560))
rule("No line over 135 letters, apart from words", (f"{rel(p)}:{i + 1}" for p, t in code.items() for i, l in enumerate(t.split("\n")) if len(l) > 135 and '"' not in l and "//" not in l))
rule("No code from the earlier game", find(r"\b(snatch\w*|terminum|three\.js)\b", {p: t for p, t in code.items() if p.name != "SettingsScreens.swift"}))

# 4. every file accounted for
register = (ROOT / "docs" / "ASSET_LICENSING.md").read_text() if (ROOT / "docs" / "ASSET_LICENSING.md").exists() else ""
folders = {p.relative_to(RES).parts[0] for p in RES.rglob("*") if p.is_file()}
rule("Every folder and file of art or data is in the licence register", (f for f in sorted(folders) if f"`{f}" not in register))
MUSIC = {"lullaby.m4a": "123175fbfa14f490f8a5a476dc4992e44d728540d3272b15fa6ca441c7303418", "road.m4a": "2e30b356c677fe939bc1f7c91ff177205e2262d7287f5df79b57d1278239a6db", "together.m4a": "6a2d6967614b86117b8948ff2ab85084b852ff97f3fbbec54ca02a70995edaf4", "walk.m4a": "85f5284a7e94cd00939dce3759afd623c79e72e8b896a1d343a2ba0c741d9511"}  # the four CC0 tunes in the licence register, and nothing else
rule("No film, and no music apart from the four CC0 tunes in the register", (rel(p) for p in APP.rglob("*") if p.suffix.lower() in {".mp3", ".wav", ".m4a", ".aac", ".ogg", ".mp4", ".mov", ".caf", ".mid"} and MUSIC.get(p.name) != hashlib.sha256(p.read_bytes()).hexdigest()))
rule("No keys, certificates or passwords", (rel(p) for p in ROOT.rglob("*") if p.suffix in {".p8", ".p12", ".mobileprovision", ".cer", ".pem", ".key"} and ".build" not in p.parts))
size = sum(p.stat().st_size for p in RES.rglob("*") if p.is_file()) / 1e6
rule(f"The app's own files are under 200 MB ({size:.0f} MB)", [size] if size > 200 else [])

# 5. what the store insists on
icon = (APP / "Assets.xcassets/AppIcon.appiconset/icon.png").read_bytes(); w, h, _, kind = struct.unpack(">IIBB", icon[16:26])
rule("The icon is 1024 by 1024 with no see-through parts", [] if (w, h) == (1024, 1024) and kind in (0, 2) else [f"{w}x{h}, type {kind}"])
privacy = (APP / "PrivacyInfo.xcprivacy").read_text(); nothing = "<key>NSPrivacyCollectedDataTypes</key><array/>" in privacy
on = "ACCOUNT" in (ROOT / "PramDad.xcodeproj" / "project.pbxproj").read_text()  # the optional sign-in, docs/ACCOUNT.md
rule("The privacy file says there is no tracking, and is true about what is collected", [] if "<key>NSPrivacyTracking</key><false/>" in privacy and nothing != on else ["PrivacyInfo.xcprivacy"])
words = " ".join(code.values()); rule("Credits, disclaimer and map notice are in the app", (n for n in ["OpenStreetMap contributors", "Open Government Licence", "not connected with", "Overture Maps", "Open Font Licence", "PROVIDED"] if n not in words))
sys.exit(1 if bad else 0)
