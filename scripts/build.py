#!/usr/bin/env python3
"""
VesperUI Bundler & Luau Static Integrity Validator
Compiles modular Roblox ModuleScripts in `src/` into a single standalone `dist/VesperUI.lua`.
Zero external dependencies — requires only Python 3.
"""

from __future__ import annotations

import os
import re
import sys
from pathlib import Path
from typing import Dict, List, Set, Tuple

ROOT = Path(__file__).resolve().parent.parent
SRC_DIR = ROOT / "src"
DIST_FILE = ROOT / "dist" / "VesperUI.lua"

REQUIRE_RE = re.compile(r"require\(\s*(script(?:\.[A-Za-z_][A-Za-z0-9_]*)*)\s*\)")


def module_id_from_path(file_path: Path) -> str:
    rel = file_path.relative_to(SRC_DIR).with_suffix("")
    return rel.as_posix()


def resolve_require(caller_id: str, expr: str) -> str:
    """Resolve a Roblox `script.Parent.X.Y` require path into a canonical module ID."""
    parts = expr.split(".")
    assert parts[0] == "script"

    # In Rojo/Roblox, `init.lua` represents its directory, whereas `Foo.lua` is a child of its directory.
    if caller_id == "init":
        cur_parts: List[str] = []
    elif caller_id.endswith("/init"):
        cur_parts = caller_id.split("/")[:-1]
    else:
        cur_parts = caller_id.split("/")

    for token in parts[1:]:
        if token == "Parent":
            if not cur_parts:
                raise ValueError(f"[{caller_id}] require '{expr}' escapes src root!")
            cur_parts.pop()
        else:
            cur_parts.append(token)

    return "/".join(cur_parts)


def strip_directives(source: str) -> str:
    lines = source.splitlines()
    out: List[str] = []
    for idx, line in enumerate(lines):
        if idx == 0 and line.strip().startswith("--!"):
            continue
        # Inside bundled module wrapper functions, Luau `export type` is illegal (only top-level allows `export`).
        # Rewrite `export type ` at line start to `type ` so the bundle compiles cleanly in Luau!
        line = re.sub(r"^(\s*)export\s+type\s+", r"\1type ", line)
        out.append(line)
    return "\n".join(out).strip()


def validate_tokens_and_presets(modules: Dict[str, str]) -> List[str]:
    errors: List[str] = []

    tm = modules.get("Themes/ThemeManager", "")
    base_match = re.search(r"Alabaster\s*=\s*\{(.*?)\n\t\},", tm, re.S)
    if not base_match:
        return ["Themes/ThemeManager: Could not locate Alabaster theme palette"]
    valid_tokens = set(re.findall(r"^\s*([A-Za-z0-9_]+)\s*=", base_match.group(1), re.M))

    for theme_name in ("Alabaster", "Glacier", "Porcelain", "Graphite", "Obsidian", "Noir"):
        m = re.search(rf"{theme_name}\s*=\s*\{{(.*?)\n\t\}},", tm, re.S)
        if not m:
            errors.append(f"Themes/ThemeManager: Missing theme '{theme_name}'")
            continue
        keys = set(re.findall(r"^\s*([A-Za-z0-9_]+)\s*=", m.group(1), re.M))
        missing = valid_tokens - keys
        extra = keys - valid_tokens
        if missing or extra:
            errors.append(f"Themes/ThemeManager: Theme '{theme_name}' token mismatch (missing={missing}, extra={extra})")

    anim = modules.get("Core/Animator", "")
    p_match = re.search(r"Animator\.Presets\s*=\s*\{(.*?)\n\}", anim, re.S)
    valid_presets = set(re.findall(r"^\s*([A-Za-z0-9_]+)\s*=", p_match.group(1), re.M)) if p_match else set()

    for mod_id, txt in modules.items():
        for m in re.finditer(r'ThemeManager\.Get\(\s*"([A-Za-z0-9_]+)"\s*\)', txt):
            if m.group(1) not in valid_tokens:
                errors.append(f"[{mod_id}] Unknown ThemeManager.Get token: '{m.group(1)}'")
        for m in re.finditer(r'Creator\.Stroke\(\s*"([A-Za-z0-9_]+)"', txt):
            if m.group(1) not in valid_tokens:
                errors.append(f"[{mod_id}] Unknown Creator.Stroke token: '{m.group(1)}'")
        for tm_m in re.finditer(r"Theme\s*=\s*\{(.*?)\}", txt, re.S):
            for kv in re.finditer(r'=\s*"([A-Za-z0-9_]+)"', tm_m.group(1)):
                if kv.group(1) not in valid_tokens:
                    errors.append(f"[{mod_id}] Unknown Theme binding token: '{kv.group(1)}'")
        for m in re.finditer(r'Animator\.Tween\([^;\n]+?,\s*"([A-Za-z0-9_]+)"', txt):
            if m.group(1) not in valid_presets:
                errors.append(f"[{mod_id}] Unknown Animator preset: '{m.group(1)}'")
        if "!=" in txt:
            errors.append(f"[{mod_id}] C-style '!=' operator found (use '~=' in Luau)")

    return errors


def check_luau_syntax_balance(name: str, source: str) -> List[str]:
    """
    Lightweight Luau lexical & delimiter validator.
    Checks:
      - Unterminated strings / long brackets
      - Balanced (), {}, []
    """
    errors: List[str] = []
    n = len(source)
    i = 0
    line = 1
    stack: List[Tuple[str, int]] = []
    matching = {")": "(", "}": "{", "]": "["}

    while i < n:
        ch = source[i]

        if ch == "\n":
            line += 1
            i += 1
            continue

        # Comments
        if ch == "-" and i + 1 < n and source[i + 1] == "-":
            i += 2
            # Long comment --[=[ ... ]=]
            if i < n and source[i] == "[":
                eq = 0
                j = i + 1
                while j < n and source[j] == "=":
                    eq += 1
                    j += 1
                if j < n and source[j] == "[":
                    close_seq = "]" + ("=" * eq) + "]"
                    end_pos = source.find(close_seq, j + 1)
                    if end_pos == -1:
                        errors.append(f"{name}:{line}: Unterminated long comment")
                        break
                    line += source[j + 1 : end_pos].count("\n")
                    i = end_pos + len(close_seq)
                    continue
            # Single-line comment
            nl = source.find("\n", i)
            if nl == -1:
                break
            i = nl
            continue

        # Quoted strings
        if ch in ('"', "'", "`"):
            quote = ch
            start_line = line
            i += 1
            closed = False
            while i < n:
                c = source[i]
                if c == "\\":
                    i += 2
                    continue
                if c == "\n":
                    line += 1
                    if quote != "`":
                        break
                if c == quote:
                    i += 1
                    closed = True
                    break
                i += 1
            if not closed:
                errors.append(f"{name}:{start_line}: Unterminated string literal")
            continue

        # Long bracket string [[ ... ]]
        if ch == "[":
            eq = 0
            j = i + 1
            while j < n and source[j] == "=":
                eq += 1
                j += 1
            if j < n and source[j] == "[":
                start_line = line
                close_seq = "]" + ("=" * eq) + "]"
                end_pos = source.find(close_seq, j + 1)
                if end_pos == -1:
                    errors.append(f"{name}:{start_line}: Unterminated long string")
                    break
                line += source[j + 1 : end_pos].count("\n")
                i = end_pos + len(close_seq)
                continue

        # Delimiters
        if ch in ("(", "{", "["):
            stack.append((ch, line))
        elif ch in (")", "}", "]"):
            if not stack or stack[-1][0] != matching[ch]:
                errors.append(f"{name}:{line}: Unexpected closing '{ch}'")
            else:
                stack.pop()

        i += 1

    for opener, open_line in stack:
        errors.append(f"{name}:{open_line}: Unclosed '{opener}'")

    return errors


def detect_cycles(graph: Dict[str, Set[str]]) -> List[str]:
    visited: Set[str] = set()
    active: Set[str] = set()
    cycle_errors: List[str] = []

    def dfs(node: str, trail: List[str]) -> None:
        visited.add(node)
        active.add(node)
        for dep in sorted(graph.get(node, ())):
            if dep in active:
                cycle_errors.append("Circular require detected: " + " -> ".join(trail + [dep]))
            elif dep not in visited:
                dfs(dep, trail + [dep])
        active.remove(node)

    for mod in sorted(graph):
        if mod not in visited:
            dfs(mod, [mod])

    return cycle_errors


def build() -> int:
    if not SRC_DIR.exists():
        print(f"ERROR: Source directory not found: {SRC_DIR}", file=sys.stderr)
        return 1

    lua_files = sorted(SRC_DIR.rglob("*.lua"))
    modules: Dict[str, str] = {}
    deps: Dict[str, Set[str]] = {}
    all_errors: List[str] = []

    for path in lua_files:
        mod_id = module_id_from_path(path)
        raw = path.read_text(encoding="utf-8")
        all_errors.extend(check_luau_syntax_balance(mod_id, raw))
        modules[mod_id] = raw
        deps[mod_id] = set()

    if "init" not in modules:
        print("ERROR: Missing src/init.lua entrypoint!", file=sys.stderr)
        return 1

    rewritten: Dict[str, str] = {}
    for mod_id, raw in modules.items():
        cleaned = strip_directives(raw)

        def repl(match: re.Match[str]) -> str:
            expr = match.group(1)
            target = resolve_require(mod_id, expr)
            if target not in modules:
                all_errors.append(f"[{mod_id}] Unresolved require: {expr} -> '{target}'")
                return match.group(0)
            deps[mod_id].add(target)
            return f'__vesper_require("{target}")'

        rewritten[mod_id] = REQUIRE_RE.sub(repl, cleaned)

    all_errors.extend(detect_cycles(deps))
    all_errors.extend(validate_tokens_and_presets(modules))

    # Also validate examples/Demo.lua if present
    demo_path = ROOT / "examples" / "Demo.lua"
    if demo_path.exists():
        all_errors.extend(check_luau_syntax_balance("examples/Demo.lua", demo_path.read_text(encoding="utf-8")))

    if all_errors:
        print("Build failed with validation errors:", file=sys.stderr)
        for err in all_errors:
            print("  -", err, file=sys.stderr)
        return 1

    # Assemble single-file bundle
    ordered_ids = [m for m in sorted(rewritten.keys()) if m != "init"] + ["init"]
    parts: List[str] = [
        "--[[",
        "    VesperUI v2.1.0 — Liquid Glass + Floating Icon Rail + Bento Roblox UI Library",
        "    Built automatically from modular source (`src/`) via `scripts/build.py`.",
        "    Supports Roblox Studio (LocalScript / ModuleScript) & standalone environments.",
        "]]",
        "",
        "local __VESPER_MODULES = {}",
        "local __VESPER_CACHE = {}",
        "",
        "local function __vesper_require(id)",
        "\tif __VESPER_CACHE[id] ~= nil then",
        "\t\treturn __VESPER_CACHE[id]",
        "\tend",
        "\tlocal loader = __VESPER_MODULES[id]",
        "\tif not loader then",
        '\t\terror("[VesperUI] Missing internal module: " .. tostring(id))',
        "\tend",
        "\tlocal result = loader()",
        "\t__VESPER_CACHE[id] = result",
        "\treturn result",
        "end",
        "",
    ]

    for mod_id in ordered_ids:
        body = rewritten[mod_id]
        indented = "\n".join(("\t" + ln if ln else "") for ln in body.splitlines())
        parts.append(f'-- === Module: {mod_id} ===')
        parts.append(f'__VESPER_MODULES["{mod_id}"] = function()')
        parts.append(indented)
        parts.append("end")
        parts.append("")

    parts.append('return __vesper_require("init")')
    parts.append("")

    bundle = "\n".join(parts)

    # Validate assembled bundle too
    bundle_errors = check_luau_syntax_balance("dist/VesperUI.lua", bundle)
    if bundle_errors:
        print("Bundled output failed validation:", file=sys.stderr)
        for err in bundle_errors:
            print("  -", err, file=sys.stderr)
        return 1

    DIST_FILE.parent.mkdir(parents=True, exist_ok=True)
    DIST_FILE.write_text(bundle, encoding="utf-8")

    kb = len(bundle.encode("utf-8")) / 1024.0
    print(f"Built {DIST_FILE.relative_to(ROOT)} ({len(ordered_ids)} modules, {bundle.count(chr(10)) + 1} lines, {kb:.1f} KB)")
    return 0


if __name__ == "__main__":
    raise SystemExit(build())
