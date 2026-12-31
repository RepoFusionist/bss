"""Run fixtures against the actual module functions inside the published Luau file.

Generate an index from a temporary build that appends only a list of requires
after main. Verify the entire module section byte-for-byte before using its
names. The production entrypoint and live services are never started.
"""
import json
import re
import subprocess
import tempfile
from pathlib import Path


def module_section(text):
    text = text[text.index("local a={cache={}}"):]
    return text[:text.rindex("\nwhile not game:IsLoaded() do")].rstrip()


def paths(source):
    todo = ["main"]
    seen = set()
    while todo:
        name = todo.pop()
        if name in seen or name.endswith(".dev") or name == "movement/pathfinding/draw_route":
            continue
        seen.add(name)
        path = source / (name + ".luau")
        if not path.exists():
            path = source / name / "init.luau"
        text = re.sub(r'--\[(=*)\[.*?\]\1\]|--[^\n]*', '', path.read_text('utf8'), flags=re.S)
        todo.extend(re.findall(r'require\(\s*"@s/([^"]+)"\s*\)', text))
    return sorted(seen - {"main"})


def load_modules(root: Path):
    src = root / "src"
    names = paths(src)
    entry = (src / "main.luau").read_text("utf8")
    entry += '\nreturn {"ATLAS_MODULE_INDEX",\n'
    entry += "".join(f'require("@s/{name}"),\n' for name in names)
    entry += '}\n'
    with tempfile.TemporaryDirectory(dir=root) as directory:
        probe = Path(directory) / "index.luau"
        result = Path(directory) / "indexed.lua"
        probe.write_bytes(entry.encode())
        subprocess.run(["darklua", "process", "-c", "darklua.json", str(probe), str(result)],
                       cwd=root, check=True)
        text = result.read_text("utf8")

    text = re.sub(r'\n[ \t]*\n[ \t\n]*', '\n\n', text)
    text = re.sub(r'[ \t]+\n', '\n', text)
    watcher = json.dumps((src / "listeners/events/watcher.luau").read_text("utf8"), ensure_ascii=False)
    text = re.sub(r"""["']__WATCHER_SOURCE__["']""", lambda _: watcher, text)
    actual = module_section((root / "bss.lua").read_text("utf8"))
    assert actual == module_section(text), "Release module section differs from indexed build. Rebuild bss.lua."
    refs = re.findall(r'\ba\.(\w+)\(\)', text.split("ATLAS_MODULE_INDEX", 1)[1])
    assert len(refs) == len(names) == len(set(refs)), (len(names), len(refs), len(set(refs)))
    ids = dict(zip(names, refs))
    print("Bundle: verified identical module section,", len(ids), "indexed module functions")

    def install(keys):
        lines = ["do", actual]
        for name in keys:
            if name in ids:
                lines.append(f'creators["@s/{name}"]=a.{ids[name]}')
        # Preserve fixture-level mocks, including those installed after 'require'.
        for name, ref in ids.items():
            lines.append(f'a.{ref}=function()return require("@s/{name}")end')
        return "\n".join(lines) + "\nend\n"

    return install
