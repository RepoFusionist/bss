"""Generate the single-file release from modular sources. Run with darklua 0.19 and Luau CLI on PATH."""
from pathlib import Path
import os, re, json, subprocess, hashlib, tempfile
root=Path(__file__).resolve().parent
os.chdir(root)
def run(*args):
 subprocess.run(args,check=True)
with tempfile.TemporaryDirectory(dir=root) as tmp:
 temp=Path(tmp)
 run('darklua','process','-c','darklua.json','src/main.luau',str(temp/'bundle.lua'))
 src=(temp/'bundle.lua').read_text('utf8')
 watcher=Path('src/listeners/events/watcher.luau').read_text('utf8')
 src=re.sub(r'\n[ \t]*\n[ \t\n]*','\n\n',src)
 src=re.sub(r'[ \t]+\n','\n',src)
 src,n=re.subn(r"""["']__WATCHER_SOURCE__["']""",lambda _:json.dumps(watcher,ensure_ascii=False),src)
 assert n==1, 'missing reconnect script'
 src=src.replace('Provided without warranty; see LICENSE.','''Provided without warranty; see LICENSE.
Modified 2026-12-31 by RepoFusionist. Chinese UI, translation, combat and Memory Match integration.
Based on Chris12089/atlasbss ef8bd446e10f3f26641630f670824d169f239c25 and Bss-bee/bss 36019859.
Includes adaptations of the pull requests credited in UPSTREAM.md, and the response handling from #91.
Source: https://github.com/RepoFusionist/bss''',1)
 assert '__WATCHER_SOURCE__' not in src
 assert not re.search(r"""require\s*\(?\s*["']@s/""",src), 'unresolved module'
 for item in ['memorymatch_rare_hunt','memorymatch_autoplay','mob_hunt_status','convert_coconut_use_at','bss_translate_online','自动翻牌','自动采集','boosters_first','timer_mob_beetle','planters_rewards_enabled','multi_field','hive_mutations','ant_challenge','snowbear','https://bot.sunxiaochuan258.de5.net/atlas/bss.lua']:
  assert item in src,item
 for item in ['quest_feed_bees','quest_rj_bee_bl','quest_share_beans','quest_windshrine','quests_priority',
              'planters_rewards_enabled','rbc_materials_open','boosters_dice_time','ignore_honey_tokens',
              'priority_loot','webhook_graph_test','webhook_balloon_cleanup','atlas/_rejoin_url.txt',
              '禁止使用皇家果冻的蜜蜂','采集优先类别','拾取掉落优先类别',
              'amulet_kb_open','RBCMonetize','HighestRound','webhook_monsters','Total Windy Kills',
              '本次累计','RemainingTime','field_star','quest_priority_','smiley_marks','Sprouts Planted',
              'for attempt = 1, 5 do','机械熊挑战','配置甲虫王护符',
              'AtlasPause','暂停','继续','rbc_modal_','已收获','全不选','代币优先级','刷新库存',
              '设置物品使用间隔','item_intervals_open']:
  assert item in src,item
 output=temp/'checked.lua'
 output.write_bytes(src.encode())
 run('luau-compile','--null',str(output))
 print('SHA-256',hashlib.sha256(output.read_bytes()).hexdigest(),'bytes',output.stat().st_size)
 output.replace(root/'bss.lua')
