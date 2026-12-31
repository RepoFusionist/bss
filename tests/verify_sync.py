from pathlib import Path
import sys,re,subprocess,os,shutil
base=Path(__file__).resolve().parent
local=(base/'merged').exists()
root=base/'merged' if local else base.parent
bundle_modules=None
if '--bundle' in sys.argv:
 from bundle_checks import load_modules
 sys.argv.remove('--bundle')
 bundle_modules=load_modules(root)
samples=base/'next' if local else base/'fixtures'
temp=base/'checks' if local else Path(os.environ.get('TEMP','/tmp'))/'atlas-zh-checks'
temp.mkdir(exist_ok=True)
luau=str(base/'luau.exe') if local else shutil.which('luau')
def get(k):
 p=root/'src'/(k+'.luau')
 if not p.exists():p=root/'src'/k/'init.luau'
 return p.read_text('utf8')
def fixture(n):return (samples/(n+'.luau')).read_text('utf8')
def run(k,s):
 if len(sys.argv)>1 and k not in sys.argv[1:]:return
 f=temp/(k+'.luau');f.write_text(s,'utf8')
 a=subprocess.run([luau,f.name],cwd=temp,capture_output=True)
 output=a.stdout.decode('utf8','replace').strip()
 if k=='schema' and a.returncode==0:
  from verify_wiring import check_controls
  records=[l for l in output.splitlines() if l.startswith('@control\t')]
  english=[l for l in records if re.search('[a-zA-Z]',l.split('\t',3)[3]) and not re.search('[\u4e00-\u9fff]',l.split('\t',3)[3])]
  assert not english,english[:8]
  check_controls({l.split('\t')[1]:l.split('\t')[2] for l in records})
  output='\n'.join(l for l in output.splitlines() if not l.startswith('@control\t'))
 print(output,flush=True)
 if a.returncode:
  failures.append(k);print(k,a.stderr.decode('utf8','replace')[:590],flush=True)
failures=[]
def modules(keys,extra=''):
 result='''local creators, cache = {}, {}
local function require(key)
 if not cache[key] then
  local create=creators[key]
  assert(create, "missing mock "..tostring(key))
  cache[key]={value=create()}
 end
 return cache[key].value
end
'''+extra+'\n'
 if bundle_modules:
  return result+bundle_modules(keys)
 for n in keys:
  result+='creators["@s/'+n+'"]=function()\n'+get(n)+'\nend\n'
 return result
def aliases(mapping):
 return ''.join('function a.'+k+'() return require("@s/'+v+'") end\n' for k,v in mapping.items())
def mock(mapping):return ''.join('creators["@s/'+k+'"]=a.'+v+'\n'for k,v in mapping.items())
for k in ['cards','translate']:
 keys={'match_board':'features/match_board','match_turns':'features/match_turns'}if k=='cards'else {'game_text':'features/game_text'}
 keys['zhCN']='utils/zhCN'
 code=fixture(k).replace('-- insert modules',modules(list(keys.values()),mock({'services':'a','state':'f','core/config':'h'}))+aliases(keys))
 if k=='cards':
  rare='''newGame()
cfg.memorymatch_rare_hunt=true
cfg.memorymatch_bl_Basic=nil
cfg.memorymatch_rare_Basic={Honey=1,Treat=9}
active.RevealedTiles={"Honey","Honey","Treat","Treat"}
tick(1)tick()
assert(#selected==1 and selected[1]==3,"rare pair priority")
newGame()
active.RevealedTiles={"Honey","Honey","Treat"}
tick(1)tick()
assert(#selected==1 and selected[1]==4,"hunt rare before known low pair")
newGame()
cfg.memorymatch_bl_Basic={Treat=true}
active.RevealedTiles={"Honey","Honey","Treat","Treat"}
tick(1)tick()
assert(#selected==1 and selected[1]==1,"blacklist over priority")
print("Rare Hunt: highest pair, unrevealed partner, blacklist ok")
'''
  code=code.replace('screen.Destroying:Fire()',rare+'screen.Destroying:Fire()')
 run(k,fixture('vector')+'\n'+code)
def cut(n,start,end):
 s=get(n);i=s.index(start);return s[i:s.index(end,i+len(start))]
run('coconut','''local State={FieldName="Rose"}; local StateConfig={}
local used=0
local Remotes={GetBuffInfo=function()return false end,Event={PlayerActivesCommand=function(data) assert(data.Name=="Coconut");used+=1 end}}
local function FindField(p)return p end
'''+cut('tasks/farm/convert','const function try_field_converter','\nend\n')+'''
end
local times={}
local function check(stand,use,bag,inventory,field,now,expect)
 StateConfig.convert_coconut_stand=stand
 StateConfig.convert_coconut_use=use
 StateConfig.convert_coconut_stand_at=30
 StateConfig.convert_coconut_use_at=80
 assert(try_field_converter({Eggs={Coconut=inventory}},times,bag,now,{Position=field})==expect)
end
check(false,true,95,1,"Rose",100,false)
check(true,false,95,1,"Rose",100,false)
check(true,true,79,1,"Rose",100,false)
check(true,true,80,0,"Rose",100,false)
check(true,true,80,1,"Other",100,false)
check(true,true,80,1,"Rose",100,true)
check(true,true,98,1,"Rose",109,false)
check(true,true,98,1,"Rose",111,true)
assert(used==2)
print("8 coconut conditions ok")
''')
keys=dict(timers='features/timers',mobs_core='features/mobs_core',keep_away_core='features/keep_away_core',keep_away='features/keep_away',loot='features/loot',mobs='tasks/main/mobs',mondo='tasks/main/mondo',avoid_mondo='tasks/farm/avoid/avoid_mondo',boss_core='features/boss_core',bosses='tasks/main/combat',zhCN='utils/zhCN',g='core/manager',bR='tasks',b_='tasks/main/set_field',b4='tasks/farm/avoid/context',b6='tasks/farm/avoid/avoid_snail',bT='tasks/main/interrupt')
instances=dict(state='f',services='a',types='b',remotes='d',movement='bC',tasks_unused='unused')
instances.update({'movement/field':'i','features/quests':'w','core/config':'h','core/tasks':'B','listeners/state':'v','features/materials':'aq'})
mock_fight='''local function getthreadidentity() return 0 end
local function setthreadidentity() end
local function warn(...)error(table.concat({...}," "))end
config.OnChange=config.Subscribe
field.ListBlue=function()return{}end;field.ListRed=field.ListBlue;field.ListWhite=field.ListBlue
quests.State.List={}
function quests.Wants(name)
 if not cfg.quest_enabled then return false end
 local combat=require("@s/features/boss_core")
 if name=="Ant" then return cfg.quest_ants and combat.QuestAnt(quests.State.Priority) end
 return cfg.quest_mobs and combat.QuestMob(name,quests.State.Priority)
end
creators["@s/core/stall"]=function()return {Blocked=function()return false end}end
creators["@s/features/badges"]=function()return {Reset=function()end}end
creators["@s/features/boosts"]=function()return {FarmField=function()return nil end}end
local ClientMonsterTools,ReplicatedStorage,SecureCall,Cache=n,f,e,x
'''+cut('remotes','const function IsMobReady','\nend\n')+'\nend\nremotes.IsMobReady=IsMobReady\n'
fight=fixture('vector')+'\n'+fixture('fights')+'\n'+fixture('mob_scenarios')
fight=fight.replace('context.IgnoreConvert','context.SkipConvert').replace('context.Loot,','context.LootOnly,').replace('"setfield"','"set_field"').replace('runner.Add("simulated_field"','runner.Add("flower"').replace('EnabledTasks.simulated_field','EnabledTasks.flower').replace('end,true)\nrunner','end)\nrunner')
run('fights',fight.replace('-- insert modules',modules(list(keys.values())+['tasks/order','features/field_rotation','features/quest_fields','tasks/farm/avoid/weapons'],mock(instances)+mock_fight)+aliases(keys)))
names=[k.relative_to(root/'src').as_posix()[:-5]for k in (root/'src').rglob('*.luau')]
schema=[n for n in names if n.startswith(('ui_schema/','ui_modals/schema/','utils/constants/')) and not n.endswith('/init')]+['ui_schema','core/config','features/planter_rewards','utils/bear_priorities','utils/farm_priorities','utils/order','tasks/order','utils/sticker_names','utils/zhCN']
schema.extend(['features/token_priority','features/materials'])
modalids=re.findall(r'require\("@s/(ui_modals/schema/[^"]+)"',get('ui_modals').split('Schemas = {')[1])
schema_env='''local _G={}
local function dummy()return {}end
local function empty()return {}end
local cfg={OriginalColor={ToHex=function()return "ffffff"end}}
local mocks={["library/utils"]=cfg,
 services={LocalPlayer={},Players={}},state={},["movement/field"]={List=empty},
 remotes={StickerTypes={},MemoryMatchGameTypes={Basic={Pool={{Name="Honey"}}},Night = {Pool={{Name="Honey"}}},
  BadgeGuild={Pool={}},["35Zone"]={Pool={}},Winter={Pool={}}}},
 ["features/config/files"]={},["features/config/autoload"]={},["features/hive_select"]={},types={}}
for k,v in mocks do creators["@s/"..k]=function()return v end end
'''
panel_modules=schema+['ui_modals','ui_config_actions/library','features/hive_core','features/hive_select',
 'utils/sticker_zh','library/choices','library/elements/modal']
panel_modules.extend(n for n in names if n.startswith('ui_modals/') and n.count('/')==1 and n!='ui_modals/init')
ui_prelude=fixture('vector')+'\n'+fixture('ui_mock')+'\n'
setup,checks=fixture('panels').split('-- insert modules')
stickers=re.findall(r'\|\s*"([^"]+)"',get('remotes/types_gen/stickers').split('export type StickerName')[1])
assert len(stickers)>=299
checks=checks.replace('-- sticker names',','.join('"'+s+'"' for s in stickers))
run('panels',ui_prelude+setup+modules(panel_modules,schema_env)+checks)
setup,checks=fixture('pause').split('-- insert modules')
run('pause',ui_prelude+setup+modules(['core/tasks','core/pause','library/features/pause_button','startup/2.farming'])+checks)
run('schema',modules(schema,schema_env)+'''
local tabs=require("@s/ui_schema")
local modals={'''+','.join('require("@s/'+n+'")'for n in modalids)+'''}
local cfg=require("@s/core/config")
cfg.GenerateDefaults(tabs)
cfg.GenerateDefaults(modals)
local seen={}
local function walk(nodes)
 for _,node in nodes do
  if node.Children then walk(node.Children)
  elseif node.ID then
   assert(not seen[node.ID],"duplicate control "..node.ID)
   seen[node.ID]=node
   print("@control",node.ID,node.Kind,(node.Title or node.Text or ""):gsub("[%c]"," ").."")
  end
 end
end
walk(tabs);walk(modals)
local count=0
for id in cfg.Defaults do count+=1 end
assert(#tabs==10 and #modals==16 and count>=808)
for _,id in {"bss_translate","bss_translate_online","memorymatch_autoplay"}do assert(cfg.State[id]==true,id)end
for _,id in {"autofarm","webhook","dashboard","bq_del","stacker_discard","star_amulet","memorymatch_rare_hunt","hive_rj","hive_mutations","hive_lvl_up","convert_coconut_use","convert_coconut_stand","multi_field","boosters_first","planters_rewards_enabled"}do assert(cfg.State[id]==false,id)end
for _,id in {"timer_mob_beetle","mob_hunt_status","memorymatch_bl_Basic","memorymatch_rare_Night","smiley_duped_min","bqs_del_open","quest_bear_order","farm_priorities","ladybug","vicious","snowbear","hive_rj_slots","ant","mondo","king_beetle","tunnel_bear","spider","sparkles","meteors"}do assert(seen[id],id)end
assert(cfg.State.memorymatch_bl_Basic~=cfg.State.memorymatch_bl_Night)
assert(cfg.State.memorymatch_bl_Winter~=cfg.State.memorymatch_bl_BadgeGuild)
for _,item in require("@s/features/materials").List do
 local prefix=require("@s/features/materials").ConfigPrefix(item.Name)
 assert(seen[prefix] and seen[prefix.."_interval"] and seen[prefix.."_after_interval"],prefix)
end
assert(seen.amulet_kb_open and seen.amulet_kb_stats and seen.amulet_kb_stat_bee_attack)
assert(seen.quest_rj_bee_bl.Options.Multiple and not seen.quest_rj_bee_bl.Options.Blacklist)
assert(seen.winds_fields_bl.Options.Blacklist and seen.guidingfieldsbl.Options.Blacklist)
assert(seen.smiley_marks and seen.smiley_marks_min and seen.smiley_precise_marks)
assert(seen.meteor.Options.Glider and seen.dispenser_royaljelly.Options.Glider and not seen.star_amulet.Options.Glider)
assert(cfg.IsPrivate("dashboard_key") and cfg.IsPrivate("webhook_url") and cfg.IsPrivate("private_server_link"))
print("UI: tabs",#tabs,"modals",#modals,"settings",count,"defaults, private fields, timers, match buckets ok")
''')
run('priorities',modules(['tasks/order','core/manager','features/field_rotation','features/boosts_core','features/quest_fields','features/bosses_core','movement/pathfinding/access_core','features/stickers','utils/order'],'''
local state={Context={}}
creators["@s/state"]=function()return state end
creators["@s/types"]=function()return {} end
local opts={discard_stickers={["Aries Star Sign"]=true,["Cub"]=true,["Alert"]=true}}
creators["@s/core/config"]=function()return {State=opts}end
creators["@s/remotes"]=function()return {StickerTypes={["Aries Star Sign"]={CosmeticType="Sticker"},Cub={CosmeticType="Cub Skin"},Alert={CosmeticType="Sticker"}}} end
''')+'''
local boss=require("@s/features/bosses_core")
assert(boss.Back(370,380,45,300,1000)==335)
assert(boss.Back(300,310,45,300,1000)==nil)
local access=require("@s/movement/pathfinding/access_core")
assert(access.CanUseJumpLinks(75,196.2) and not access.CanUseJumpLinks(55,196.2))
local watch=require("@s/features/boosts_core").BagWatch()
for i=0,5 do assert(not watch(100,100,i)) end
assert(watch(100,100,6) and not watch(50,100,7))
local rotation=require("@s/features/field_rotation").New()
local cfg={multi_field=true, field="Red",field2="Locked",field3="Blue",field_switch_interval=1}
local available={Blue=true,Red=true}
assert(rotation.Get(cfg,available,0)=="Red" and rotation.Get(cfg,available,60)=="Blue" and rotation.Get(cfg,available,120)=="Red")
local fields=require("@s/features/quest_fields")
assert(fields.ActiveBoost({TimerStart=0,TimerDur=100,Combo=5},99)==5)
assert(fields.ActiveBoost({TimerStart=0,TimerDur=100,Combo=5},100)==0)
local qs={{Type="Farm",Field="Red"},{Type="Goo",Field="Blue"},{Type="Farm",Field="Locked"}}
assert(fields.Select(qs,available,{},{},"Red",function(name)return if name=="Red" then 0 else 2 end,false)=="Blue")
local order=require("@s/tasks/order")
local manager=require("@s/core/manager")
local seen={}
for _,arr in {order.main,order.farm} do
 for i=#arr,1,-1 do
  local key=arr[i]
  assert(not seen[key],key);seen[key]=true
  manager.Add(key,function()end)
 end
end
for i,v in manager.Queue do assert(order.main[i]==v.Name) end
for i,v in manager.Fallback do assert(order.farm[i]==v.Name) end
assert(manager.Priorities.mobs<manager.Priorities.set_field)
assert(manager.Priorities.vicious<manager.Priorities.mobs)
local parse=require("@s/utils/order")({{Name="token_link"},{Name="fuzz_bombs"}}).Parse
assert(parse("fuzzbombs,tokenlink")[1]=="fuzz_bombs")
local function sticker(name,placed)return {GetTypeName=function()return name end,IsPlaced=function()return placed end}end
local cards={sticker("Aries Star Sign"),sticker("Cub"),sticker("Alert",true)}
local safe=require("@s/features/stickers")
assert(not safe.DiscardChoice({Stickers={Book=cards}}))
local plain=sticker("Alert");table.insert(cards,plain)
assert(safe.DiscardChoice({Stickers={Book=cards}})==plain)
print("Priorities:",#order.main,#order.farm,"old config, boss range, gates, boosts, rotating fields, sticker exclusions ok")
''')
registration=re.findall(r'require\("@s/(tasks/[^"]+)"\)',get('tasks/setup'))
assert registration[-1]=='tasks/apply_priorities' and 'tasks/farm/particles/sparkles' in registration
for suite, names in {
 'websocket': ['integrations/websocket','features/follow','integrations/webhook_transport'],
 'toy_trips': ['tasks/main/toys','features/wind_shrine','utils/format'],
 'routes': ['movement/pathfinding','movement/pathfinding/search','movement/pathfinding/shortcut_cost',
            'movement/pathfinding/paths','movement/pathfinding/paths/glider','movement/pathfinding/glider',
            'movement/pathfinding/access_core','movement/pathfinding/route_rules','movement/pathfinding/detours',
            *['movement/pathfinding/mesh_data/'+k for k in ['waypoints','connections','cannonlinks','jumplinks','edge_rules','node_rules']]],
 'legacy': ['core/config','features/config/files','utils/order','utils/bear_priorities','utils/constants/smiley',
            'utils/constants/bear_morph','utils/zhCN','listeners/get_item_field','tasks/farm/duped/duped_smiley'],
 'sprouts': ['integrations/webhook_events','tasks/main/sprouts'],
 'targets': ['core/listeners','features/puff_reader','features/puffshrooms','listeners/events/puffshrooms',
             'listeners/events/particles','tasks/main/guiding','tasks/main/puffshrooms','utils/zhCN'],
 'rounds': ['features/rbc','tasks/main/rbc','listeners/events/rbc','features/planters/harvest',
            'features/planters/nectar','features/planters/plant','tasks/main/planter_field','utils/zhCN'],
 'compat': ['features/amulets_core','features/amulets','features/amulet_rules','listeners/events/amulets',
            'utils/constants/amulets','utils/zhCN','movement/face','movement/pathfinding/glider',
            'core/manager','tasks/order','utils/order','utils/farm_priorities','tasks/apply_priorities','library/can_enable'],
 'actions': ['features/quests','features/boss_core','features/boosters','features/toys','movement/pathfinding/glider','features/rbc',
             'features/puffshrooms','features/puff_reader','features/materials','tasks/main/quests_priority',
             'tasks/main/claim_quests','tasks/main/boosters','tasks/main/ant_challenge',
             'tasks/main/vicious','tasks/main/planters','utils/zhCN'],
 'delivery': ['integrations/webhook','integrations/webhook_events','integrations/webhook_payload',
              'integrations/webhook_transport','listeners/events/webhook','features/balloon_pollen',
              'features/rejoin_url','utils/format','core/config','integrations',
              'features/config/autoload','utils/autoload_store'],
 'collection': ['features/token_priority','movement/token','tasks/farm/tokens/prio_token',
                'tasks/farm/tokens/token','tasks/farm/tokens/token_link','features/boss_core',
                'listeners/events/monsters','listeners/hooks/tokens'],
}.items():
 case = fixture(suite)
 setup, checks = case.split('-- insert modules')
 run(suite,fixture('vector')+'\n'+setup+modules(names)+checks)
if failures:raise SystemExit(str(failures))
