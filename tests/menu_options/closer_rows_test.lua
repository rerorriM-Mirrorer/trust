-- Chain3 (A 2026-12-13): Skillchains closer rows: "Ability (Actor)", greyed when off or
-- unavailable, state in the info line, ability icon.
local file = assert(io.open('ui/settings/menus/skillchains/PartyChainMenuItem.lua')); local src = file:read('*a'); file:close()
for name in src:gmatch("require%('([^']+)'%)") do package.loaded[name] = package.loaded[name] or {} end
package.loaded['cylibs/ui/menu/menu_item'] = { new = function() return {} end }
L = function(t) return t end
local M = dofile('ui/settings/menus/skillchains/PartyChainMenuItem.lua')
local states = {}
local c = { sc = { closer_state = function(_, e) return states[e.ability] or 'unavailable' end } }
states['Predator Claws'] = 'ready'; states['Savage Blade'] = 'available'
local text, enabled = M.rowText({ enabled = true, member = 'Cioara', ability = 'Predator Claws' }, c)
assert(text == 'Predator Claws (Cioara)' and enabled == true, text)
text, enabled = M.rowText({ enabled = false, member = 'Clairvaux', ability = 'Savage Blade' }, c)
assert(text == 'Savage Blade (Clairvaux)' and enabled == false, 'off is grey')
text, enabled = M.rowText({ enabled = true, ability = 'Meteor Strike' }, c)
assert(text == 'Meteor Strike (anyone)' and enabled == false, 'unavailable is grey')
assert(M.rowDescription({ enabled = true, ability = 'Predator Claws' }, c) == 'Predator Claws: On, ready now.')
assert(M.rowDescription({ enabled = false, ability = 'Meteor Strike' }, c) == 'Meteor Strike: Off, nobody has it right now.')
assert(src:find('AssetManager.imageItemForAbility(entry.ability)', 1, true), 'closer rows have icons')
assert(not src:find('[%s]', 1, true), 'no [On]/[Off] text')
print('PASS closer_rows_test 7')
