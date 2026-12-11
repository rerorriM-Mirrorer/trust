local TrustCommands = require('cylibs/trust/commands/trust_commands')
local MenuPreferences = require('cylibs/ui/menu/menu_preferences')
local SaveTrace = require('cylibs/ui/menu/menu_save_trace')
local MenuTrustCommands = setmetatable({}, {__index = TrustCommands })
MenuTrustCommands.__index = MenuTrustCommands
MenuTrustCommands.__class = "MenuTrustCommands"

function MenuTrustCommands.new(trust, action_queue, hud)
    local self = setmetatable(TrustCommands.new(), MenuTrustCommands)

    self.trust = trust
    self.action_queue = action_queue
    self.hud = hud

    self:add_command('default', self.handle_toggle_menu, 'Open the Trust menu or save and close all Trust menu levels')
    self:add_command('open', self.handle_open, 'Open Trust menus; preserve an already open menu')
    self:add_command('close', self.handle_close, 'Save eligible options and close all Trust menus')
    self:add_command('discard', self.handle_discard, 'Close menus without applying the pending editor draft')
    self:add_command('status', self.handle_status, 'Show menu test build and saved preferences')
    self:add_command('rendertrace', self.handle_render_trace, 'Record menu input (keyboard + controller) and drawing to data/menutrace-<name>.txt: //trust menu rendertrace [on|mark|save|off|status]')
    self:add_command('cursorfront', self.handle_cursor_front, 'Redraw the menu cursor on top each time it appears: //trust menu cursorfront [on|off]')
    self:add_command('trace', self.handle_trace, 'Trace menu saves: //trust menu trace [on|off|status|dump|clear]')
    self:add_command('flashfix', self.handle_flash_fix, 'Show new menu images one frame after their picture is set (white flash fix): //trust menu flashfix [on|off]')

    return self
end

-- A: controller callers need an idempotent open. Preserve the current submenu,
-- cursor and pending draft if already visible; direct input needs no key delay.
function MenuTrustCommands:handle_open()
    if not self.hud.trustMenu:isVisible() then
        self.hud:openMenu(self.hud:getMainMenuItem())
    end
    return true
end

function MenuTrustCommands:handle_close()
    local success = self.hud.trustMenu:closeAll()
    return success ~= false, success == false and 'Correct the editor or use //trust menu discard.' or nil
end

function MenuTrustCommands:handle_discard()
    self.hud.trustMenu:closeAll(true)
    return true
end

function MenuTrustCommands:handle_status()
    local view = self.hud:getViewStack():getCurrentView()
    local editorStatus = view and view.exitSaveStatus and view:exitSaveStatus() or 'no eligible editor'
    local controller=windower and windower.trust and windower.trust.controller_menu
    local controllerStatus=controller and string.format('%s, accepted %d, rejected %d',controller.mode or 'closed',controller.accepted,controller.rejected) or 'unavailable'
    local loaded, CollectionView = pcall(require, 'cylibs/ui/collection_view/collection_view')
    if not loaded then CollectionView = {} end
    return true, string.format((_addon and _addon.build or 'Trust')..' | explicit open: true | save on exit: %s | adjacent: %s | IJKL: %s | editor: %s | controller: %s | cursor on top: %s, re-created %d times',
        tostring(MenuPreferences.get('save_on_exit')), tostring(MenuPreferences.get('adjacent')),
        tostring(MenuPreferences.get('ijkl')), editorStatus,controllerStatus,
        CollectionView.cursorFront == false and 'off' or 'on', CollectionView.cursorRecreated or 0)
end

-- Diagnostic switch for the cursor-on-top fix (see ImageView:bringToFront). Not saved:
-- it resets to on when Trust reloads.
function MenuTrustCommands:handle_render_trace(_, mode)
    local MenuTrace = require('cylibs/ui/diagnostics/menu_trace')
    local player = windower.ffxi.get_player()
    local keyboard = require('cylibs/ui/input/keyboard')
    return MenuTrace.command(mode, windower.addon_path..'data/menutrace-'..((player and player.name) or 'unknown')..'.txt', {
        images = require('images'),
        register = windower.register_event, unregister = windower.unregister_event,
        key_name = function(key)
            local ok, name = pcall(function() return keyboard.input():getKey(key, 0) end)
            return ok and name or ''
        end,
        version = _addon and _addon.version,
    })
end

function MenuTrustCommands:handle_cursor_front(_, action)
    local CollectionView = require('cylibs/ui/collection_view/collection_view')
    if action == 'on' or action == 'off' then
        CollectionView.cursorFront = (action == 'on')
    elseif action ~= nil and action ~= 'status' then
        return false, 'Usage: //trust menu cursorfront [on|off]'
    end
    return true, string.format('Menu cursor redraw on top: %s | re-created %d times since load',
        CollectionView.cursorFront == false and 'OFF' or 'ON', CollectionView.cursorRecreated or 0)
end

-- Fork (Flash1): session toggle for ImageView.DeferShow, like cursorfront.
function MenuTrustCommands:handle_flash_fix(_, action)
    local ImageView = require('cylibs/ui/image_view')
    if action == 'on' or action == 'off' then
        ImageView.DeferShow = (action == 'on')
    elseif action ~= nil and action ~= 'status' then
        return false, 'Usage: //trust menu flashfix [on|off]'
    end
    return true, string.format('Menu white flash fix: %s | images held back one frame: %d since load',
        ImageView.DeferShow == false and 'OFF' or 'ON', ImageView.deferredShows or 0)
end

function MenuTrustCommands:handle_trace(_, action)
    action=type(action)=='string' and action:lower() or 'status'
    if action=='on' or action=='off' then
        SaveTrace.setEnabled(action=='on')
        local view=self.hud:getViewStack():getCurrentView()
        if SaveTrace.enabled and view and view.exitSaveStatus then
            SaveTrace.editor(view,'current-editor',view:exitSaveStatus(),view:readDraft())
        end
    elseif action=='clear' then SaveTrace.clear()
    elseif action=='dump' then return SaveTrace.dump()
    elseif action~='status' then return false,'Usage: //trust menu trace [on|off|status|dump|clear]' end
    return true,'Menu save trace '..(SaveTrace.enabled and 'ON' or 'OFF')..' | retained events: '..#SaveTrace.entries
end

function MenuTrustCommands:get_command_name()
    return 'menu'
end

-- // trust menu
function MenuTrustCommands:handle_toggle_menu(configKey)
    -- A single bank button toggles the entire menu stack. Named menu shortcuts
    -- retain their existing route; bare menu uses the validated close path.
    if configKey == nil then
        if self.hud.trustMenu:isVisible() then
            return self:handle_close()
        end
        return self:handle_open()
    end
    local success = true
    local message

    coroutine.schedule(function()
        local menuItem = self.hud:getMenuItem(configKey)
        if menuItem then
            self.hud:openMenu(menuItem)
        else
            self.hud:toggleMenu()
        end
    end, 0.2)

    return success, message
end

return MenuTrustCommands

