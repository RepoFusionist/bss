"""Static wiring checks, plus an optional comparison to the pinned upstream Git history."""
from pathlib import Path
import collections
import functools
import re
import subprocess
import sys

from bundle_checks import paths

ROOT = Path(__file__).resolve().parents[1]
SRC = ROOT / 'src'
TASK = re.compile(r'\b(?:Manager\.Add|add_task)\(\s*"(\w+)"')
CALLBACK = re.compile(r'\b(?:OnChange|register_action)\(\s*"(\w+)"')
ALIASES = dict(avoidmobs='avoid_mobs', avoidmondo='avoid_mondo', avoidvicious='avoid_vicious',
               dupedsmiley='duped_smiley', fuzzbombs='fuzz_bombs', huntvicious='vicious',
               preciseavoid='precise_avoid', precisemaintain='precise_maintain',
               prioritytoken='prio_token', setfield='set_field', tokenlink='token_link',
               xflamelineup='xflame_lineup')
# Upstream currently exposes the controls, but has no complete action.
UNFINISHED = set("""baby_love baby_love_farm windy windy_degrade mondo_prep roboparty
roboparty_spawn gummy_beacon gummy_beacon_activate dapper rbc_precise rbc_boosters
rbc_booster_srbc rbc_stacker rbc_stacker_rbc quest_rage_tokens combo_field""".split())
NO_BUTTON = {'bqs_buy_open', 'rbc_beepriority_open', 'rbc_upgrades_open'}
DYNAMIC = {
    'materials_': ('features/materials', 'StateConfig[material.Enabled]', 'ConfigPrefix(material.Name)'),
    'planters_manual_': ('features/planters/manual', 'planters_manual_planter', 'Harvesting.GetConfig(prefix)'),
    'planters_cycles_': ('features/planters/cycles', 'planters_cycles_cycle', 'Harvesting.GetConfig'),
    'planters_nectar_': ('features/planters/nectar', 'Values[key]', 'string.lower(nectar)'),
    'planters_rewards_': ('features/planter_rewards', 'config["planters_rewards_" .. entry.Wax]'),
    'smiley_': ('tasks/farm/duped/duped_smiley', 'Config.Values[`smiley_{value}`]'),
    'bqdel_': ('features/beequips', '"bqdel_"', 'StateConfig[key]'),
    'blooms_': ('tasks/farm/particles/blooms', 'StateConfig[`blooms_{key}`]'),
    'petals_': ('tasks/farm/particles/petals', 'StateConfig[`petals_{color}`]'),
    'lobs_': ('tasks/farm/particles/lobs', 'StateConfig[`lobs_{name}`]'),
    'amulet_': ('features/amulet_rules', 'Config.Values[group.Master]', 'Config.Values[group.Keep]'),
    'rbc_tool': ('tasks/main/rbc', 'ConfigValues[`rbc_{kind}`]', 'ConfigValues[`rbc_{color}_{kind}`]'),
}


def clean(text):
    return re.sub(r'--\[(=*)\[.*?\]\1\]|--[^\n]*', '', text, flags=re.S)


def read(name):
    p = SRC / (name + '.luau')
    if not p.exists():
        p = SRC / name / 'init.luau'
    return clean(p.read_text('utf8'))


def inspect():
    sources = {name: read(name) for name in paths(SRC) + ['main']}
    tasks = collections.Counter(t for k, s in sources.items() if k.startswith('tasks/') for t in TASK.findall(s))
    assert all(c == 1 for c in tasks.values()), tasks.most_common(4)
    order = re.findall(r'"(\w+)"', sources['tasks/order'])
    assert len(set(order)) == len(order) and not set(tasks) - set(order)
    setup = re.findall(r'require\("@s/(tasks/[^"]+)"\)', sources['tasks/setup'])
    assert len(set(setup)) == len(setup) and setup[-1] == 'tasks/apply_priorities'
    for key, text in sources.items():
        if key.startswith('tasks/') and TASK.search(text):
            assert key in setup, 'Unscheduled task module ' + key
    impl = '\n'.join(text for key, text in sources.items()
                     if not key.startswith(('ui_schema', 'ui_modals/schema/', 'utils/constants/', 'utils/zhCN',
                                            'tasks/order', 'tasks/setup', 'remotes/types', 'features/game_text')))
    # Exclude the bilingual dictionary above. Only its actual config reads count.
    impl += '\n' + '\n'.join(re.findall(r'Config\.State\.(bss_\w+)', sources['features/game_text']))
    for name in tasks:
        if name in {'hive_jelly', 'hive_mutations'}:
            assert 'Manager.Cancel(name, StateConfig[work.Setting]' in sources['tasks/main/hive']
        else:
            assert re.search(r'\b(?:EnabledTasks|enabled)\.' + name + r'\b|\bCancel\(\s*"' + name + '"', impl), name
    callbacks = collections.Counter(CALLBACK.findall(impl))
    assert all(c == 1 for c in callbacks.values()), callbacks.most_common(4)
    assert 'Modals.Amulets(library, group.Key)' in sources['ui_config_actions/library']
    callbacks.update({'amulet_' + group + '_open': 1 for group in ('kb', 'cog', 'ant', 'snail')})
    callbacks['star_amulet_open'] = 1
    for key, (module, *reads) in DYNAMIC.items():
        for expression in reads:
            assert expression in sources[module], (key, module, expression)
    return tasks, callbacks, impl


def check_controls(controls):
    tasks, callbacks, impl = inspect()
    switches = {key for key, kind in controls.items() if kind == 'switch'}
    buttons = {key for key, kind in controls.items() if kind == 'button'}
    assert buttons - callbacks.keys() == NO_BUTTON, sorted(buttons - callbacks.keys())
    assert UNFINISHED <= switches
    tokens = set(re.findall(r'\b[a-z][a-z0-9_]*\b', impl))
    indirect = switches - UNFINISHED - tokens
    unresolved = {key for key in indirect if not key.startswith(tuple(DYNAMIC))}
    assert not unresolved, sorted(unresolved)
    print(f'Wiring: {len(tasks)} tasks, {len(controls)} controls, {len(switches)} switches '
          f'({len(indirect)} dynamic, {len(UNFINISHED)} incomplete upstream), '
          f'{len(buttons)-len(NO_BUTTON)}/{len(buttons)} buttons with callbacks')


def compare_upstream(repo):
    """Read only the public src trees at the versions pinned in UPSTREAM.md."""
    notes = (ROOT / "UPSTREAM.md").read_text('utf8')
    main = re.search(r'Chris12089/atlasbss/tree/([a-f0-9]{40})', notes)[1]
    pulls = dict(re.findall(r'/pull/(\d+)\).*?/commit/([a-f0-9]{40})', notes))
    assert len(pulls) == 57
    git = ['git', '-C', str(repo)]
    commits = [main, *pulls.values()]
    log = subprocess.check_output(git + ['rev-list', '--parents', *commits], text=True)
    parents = {items[0]: items[1:] for items in map(str.split, log.splitlines())}
    history = subprocess.check_output(git + ['rev-list', main], text=True).splitlines()

    def common(head):
        stack = [head]
        visited = set()
        while stack:
            oid = stack.pop()
            if oid not in visited:
                visited.add(oid)
                stack.extend(parents[oid])
        return next(oid for oid in history if oid in visited)

    tasks, _, _ = inspect()
    with subprocess.Popen(git + ['cat-file', '--batch'], stdin=subprocess.PIPE, stdout=subprocess.PIPE) as proc:
        @functools.lru_cache(None)
        def obj(oid):
            proc.stdin.write(oid.encode('ascii') + b'\n')
            proc.stdin.flush()
            meta = proc.stdout.readline().split()
            assert len(meta) == 3, f'Missing Git object {oid}'
            raw = proc.stdout.read(int(meta[2]))
            assert proc.stdout.read(1) == b'\n'
            return raw

        fmt = subprocess.check_output(git + ['rev-parse', '--show-object-format']).strip()
        oid_bytes = 32 if fmt == b'sha256' else 20

        @functools.lru_cache(None)
        def tree(oid):
            files = {}
            data = obj(oid)
            start = 0
            while start < len(data):
                end = data.index(b'\0', start)
                mode, name = data[start:end].decode('utf8').split(' ', 1)
                start = end + 1 + oid_bytes
                child = data[end+1:start].hex()
                if mode == "40000":
                    files.update({name + '/' + key: value for key, value in tree(child).items()})
                elif name.endswith('.luau'):
                    files[name] = child
            return files

        files = tree(main + ':src')
        versions = set(files.items())
        changed = 0
        for head in pulls.values():
            before, after = tree(common(head) + ':src'), tree(head + ':src')
            for name in before.keys() | after.keys():
                if before.get(name) == after.get(name):
                    continue
                changed += 1
                if name in after:
                    versions.add((name, after[name]))
        upstream_tasks = set()
        for name, oid in versions:
            if name.startswith('tasks/'):
                upstream_tasks.update(TASK.findall(clean(obj(oid).decode('utf8'))))
        proc.stdin.close()
        assert proc.wait() == 0
    translated = {ALIASES.get(name, name) for name in upstream_tasks}
    missing = translated - tasks.keys()
    assert not missing, f'Missing upstream task registrations: {sorted(missing)}'
    print(f'Upstream {main[:8]}: {len(files)} modules, {len(pulls)} pull requests, '
          f'{changed} file changes, {len(upstream_tasks)} upstream task names, '
          f'{len(translated)} after renames, {len(tasks)} registered locally')


if __name__ == '__main__':
    if len(sys.argv) == 2:
        compare_upstream(Path(sys.argv[1]))
    else:
        print('Local registered tasks:', len(inspect()[0]))
