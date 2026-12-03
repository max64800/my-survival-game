"""F754: the owner's must-never-break rules, checked by the computer instead of remembered by Claude.

  python3 tools/hooks/guard.py commit   (git pre-commit hook, tools/githooks/pre-commit)
      Refuses a commit whose new lines hold a personal path, this computer's user name or e-mail,
      or something that looks like a key/password (the GitHub repo is public).
  python3 tools/hooks/guard.py games    (Claude Stop hook)
      Lists marked test games (claude=...) still running; ones started over an hour ago get closed
      (nobody is using them, CLAUDE.md "Leftover games").
  python3 tools/hooks/guard.py selftest
"""
import getpass, os, re, subprocess, sys, time

SECRET = re.compile(
    r"-----BEGIN [A-Z ]*PRIVATE KEY|ghp_[A-Za-z0-9]{30,}|github_pat_[A-Za-z0-9_]{20,}|sk-ant-[A-Za-z0-9_-]{20,}"
    r"|AKIA[0-9A-Z]{16}|xox[bp]-[A-Za-z0-9-]{20,}|(?i:steam\w*(?:password|passwd|api_?key|webapi)\s*[=:]\s*['\"]?[A-Za-z0-9]{8,})")
PATH = re.compile(r"(?<![\w.])(?:/Users/|/home/|[A-Za-z]:[\\/]+Users[\\/]+)(?!Shared\b|Public\b|runner\b|<|\$|%|\{)[\w.-]+", re.I)


def _me() -> list:
    """This computer's user name and the git e-mail (never written in this file: the repo is public)."""
    out = set()
    try:
        out.add(getpass.getuser())
    except Exception:
        pass
    mail = subprocess.run(["git", "config", "user.email"], capture_output=True, text=True).stdout.strip()
    if mail:
        out.update({mail, mail.split("@")[0]})
    return [w for w in out if len(w) >= 4 and w.lower() not in ("user", "admin", "runner", "root")]


def bad_lines(added: list, me: list) -> list:
    hits = []
    for where, line in added:
        why = ("a key or password" if SECRET.search(line) else "a personal folder path" if PATH.search(line)
               else "your user name or e-mail" if any(w.lower() in line.lower() for w in me) else "")
        if why:
            hits.append(f"  {where}: {why}: {line.strip()[:90]}")
    return hits


def commit() -> int:
    diff = subprocess.run(["git", "diff", "--cached", "-U0", "--no-color", "--diff-filter=AM"],
                          capture_output=True, text=True, encoding="utf-8", errors="replace").stdout
    added, f = [], "?"
    for line in diff.splitlines():
        if line.startswith("+++ "):
            f = line[6:] if line.startswith("+++ b/") else line[4:]
        elif line.startswith("+") and f != "tools/hooks/guard.py" and not f.endswith((".png", ".glb", ".import", ".ogg", ".wav", ".mp4")):
            added.append((f, line[1:]))
    hits = bad_lines(added, _me())
    if not hits:
        return 0
    print("COMMIT STOPPED (F754, the repo is public). These new lines look private:")
    print("\n".join(hits[:20]))
    print("Fix them (use res://, user:// or a relative path). Only if it's truly fine: git commit --no-verify")
    return 1


def _games() -> list:
    """[(seconds running, pid, command)] for Godot processes started with claude=..."""
    rows = []
    if os.name == "nt":
        ps = ("Get-CimInstance Win32_Process -Filter \"Name like 'Godot%'\" | ForEach-Object { "
              "'{0}|{1}|{2}' -f [int]((Get-Date) - $_.CreationDate).TotalSeconds, $_.ProcessId, $_.CommandLine }")
        out = subprocess.run(["powershell", "-NoProfile", "-Command", ps], capture_output=True, text=True).stdout
        for r in out.splitlines():
            parts = r.split("|", 2)
            if len(parts) == 3 and parts[0].isdigit():
                rows.append((int(parts[0]), int(parts[1]), parts[2]))
    else:
        out = subprocess.run(["ps", "-axo", "etimes=,pid=,command="], capture_output=True, text=True).stdout
        for r in out.splitlines():
            parts = r.split(None, 2)
            if len(parts) == 3 and parts[0].isdigit() and "godot" in parts[2].lower():
                rows.append((int(parts[0]), int(parts[1]), parts[2]))
    return [r for r in rows if "claude=" in r[2]]


def games() -> int:
    left = []
    for secs, pid, cmd in _games():
        if secs > 3600:
            try:
                os.kill(pid, 9) if os.name != "nt" else subprocess.run(["taskkill", "/F", "/PID", str(pid)], capture_output=True)
                print(f"Closed a leftover test game (running {secs // 60} min): {cmd[-60:]}")
            except Exception:
                pass
        else:
            left.append(f"{cmd[cmd.find('claude='):][:40]} ({secs // 60} min)")
    if left:
        print("Test games still running: " + ", ".join(left) + ". Close yours before you finish (CLAUDE.md).")
    return 0


def selftest() -> int:
    me = ["dwarfowner"]
    cases = {"x = load('res://a.gd')": False, "path C:\\Users\\dwarfowner\\game": True, "see /Users/Shared/x": False,
             "steam_api_key = 'ABCDEF1234567890'": True, "by dwarfowner": True, "ghp_" + "a" * 36: True,
             "/home/bob/x": True, "C:/Users/<you>/Videos": False, "OS.get_environment('HOME')": False,
             "https://site.com/home/2012/x": False}
    wrong = [t for t, want in cases.items() if bool(bad_lines([("t", t)], me)) != want]
    print("guard selftest:", "ok" if not wrong else f"WRONG: {wrong}")
    return 1 if wrong else 0


if __name__ == "__main__":
    sys.exit({"commit": commit, "games": games, "selftest": selftest}[sys.argv[1] if len(sys.argv) > 1 else "selftest"]())
