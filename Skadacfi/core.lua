--[[
Skada Chat Frame Integrator by Raka@Raka.Rocks
Embed Skada Damage Meter window to a Chat window.

Usage:
1. Create chat windows you want Skada window to fit in.
2. By default, the first Skada window will be embedded into "Skada" chat window, but there're more options now, see below.
2-1. You can manually embed a Skada window to any Chat window you want by using command: /scfi n x , where n is the number of Skada Window, x is the name of the chat window. For example, if you want to embed the second Skada window into Chat window called "Threat", use command /scfi 2 threat .
2-2. The addon will automatically remember this operation and save it to a per-character settings file.
2-3. After that you can use /scfi to embed all windows you previously done embedding.
2-4. If you don't know the numbers of Skada Windows, use command "/scfi stat" to get them.
2-5. If you want to release a Skada window from chat window, use command "/scfi rm n", where n is the number of the Skada Window. Or just reset(see below) and re-integrate again.
2-6. If you want to reset all the settings you have done before, use command "/scfi reset" and addon will fall back to its default behaviors after a UI reload.
2-7. If the Skada window doesn't sit evenly inside your chat background, use command "/scfi offset l r t b" to move its left, right, top and bottom edges (positive = outward, negative = inward). For example /scfi offset 0 1 1 0 . "/scfi offset" shows the current values, "/scfi offset reset" sets them back to 0.
3. If this addon failed to embed Skada windows, use /skadacfi or /scfi to manually embed.
4. When in doubt, /reload.
]]
local Skada = Skada
local SCFI = {}

-- Number of chat windows. NUM_CHAT_WINDOWS is a deprecated fallback global that
-- only exists while Blizzard's deprecation addons are loaded; use the constant.
local MAX_CHAT_WINDOWS = (Constants and Constants.ChatFrameConstants and Constants.ChatFrameConstants.MaxChatWindows) or NUM_CHAT_WINDOWS or 10

if not ScfiDB then
	ScfiDB = {
		[1] = 'skada'
	}
end

--locale
local L = {}
if (GetLocale() == 'zhCN') then
	L = {
		'|cFFFF5151SkadaCFI|r: 请新建一个新的"%s"聊天窗口，然后执行/SkadaCFI或/scfi。',
		'|cFFFF5151SkadaCFI|r: 整合失败。找不到Skada窗口%d。',
		'|cFFFF5151SkadaCFI|r: 执行整合中……',
		'|cFFFF5151SkadaCFI|r: 尝试整合Skada窗口 #%d 到聊天窗口 %s ...',
		'===SCFI:当前Skada窗口===',
		'窗口ID：%d ，窗口标题：%s ',
		'|cFFFF5151SkadaCFI|r: 释放Skada窗口 #%d ...',
		'|cFFFF5151SkadaCFI|r: 边距（左 右 上 下）：%s %s %s %s',
		'|cFFFF5151SkadaCFI|r: 用法：/scfi offset 左 右 上 下（例如 /scfi offset 0 1 1 0），正数向外扩展该边，负数向内收缩，范围 -100 到 100。/scfi offset reset 恢复为 0 0 0 0。'
	}
else
	L = {
		'|cFFFF5151SkadaCFI|r: Please Create a new chat tab called "%s" then SkadaCFI or /scfi.',
		'|cFFFF5151SkadaCFI|r: Integrate failed. Skada window #%d not found.',
		'|cFFFF5151SkadaCFI|r: Integrating...',
		'|cFFFF5151SkadaCFI|r: Trying to integrate Skada Window #%d to Chat window %s ...',
		'===SCFI: Current Skada Windows===',
		'Window ID： %d , Window Title: %s ',
		'|cFFFF5151SkadaCFI|r: Releasing Skada Window #%d ...',
		'|cFFFF5151SkadaCFI|r: Offsets (left right top bottom): %s %s %s %s',
		'|cFFFF5151SkadaCFI|r: Usage: /scfi offset <left> <right> <top> <bottom> (for example /scfi offset 0 1 1 0). A positive number moves that edge of the Skada window outward, a negative one inward, -100 to 100. /scfi offset reset sets them back to 0 0 0 0.'
	}
end

SCFI.L = L

function SCFI:GetSkadaChatFrame(cname, quiet) --Find Chat Tab named cname
	local skadatabindex = 0
	for i = 1, MAX_CHAT_WINDOWS do
		local name = GetChatWindowInfo(i)
		if name and string.lower(name) == string.lower(cname) then
			skadatabindex = i
			break
		end
	end
	
	if skadatabindex == 0 and not quiet then
		print(string.format(SCFI.L[1], cname))
	end
	
	return skadatabindex
end

-- Blizzard prints some notices (Battle.net connected/disconnected, chat server reconnects,
-- regional chat) into every chat window whatever its message types, and chat history addons
-- put saved lines back at login. Removing the message groups can't keep those out, so a chat
-- window that holds a Skada window has its text hidden instead. The lines are kept, just not drawn.
function SCFI:SetChatTextShown(index, show)
	local chatframe = index and _G['ChatFrame' .. index]
	local text = chatframe and chatframe.FontStringContainer
	if text then
		text:SetShown(show)
	end
end

-- Show the text in chat window cname again once no Skada window is embedded there any more.
function SCFI:ReleaseChatText(cname)
	if not cname then return end
	local index = SCFI:GetSkadaChatFrame(cname, true)
	if index == 0 then return end
	for _, v in pairs(ScfiDB) do
		-- ScfiDB also holds the offsets table; only chat window names count here
		if type(v) == 'string' and SCFI:GetSkadaChatFrame(v, true) == index then return end
	end
	SCFI:SetChatTextShown(index, true)
end

-- Extra room around every embedded Skada window: left, right, top, bottom, in the same units
-- as the chat window's size. A positive number moves that edge outward, a negative one inward.
-- Lets a UI whose chat background isn't centered on the chat window (or a Skada skin that draws
-- outside the window) line the meter up evenly. Saved per character with /scfi offset.
local MAX_OFFSET = 100

function SCFI:GetOffsets()
	local o = type(ScfiDB) == 'table' and ScfiDB.offset
	if type(o) ~= 'table' then return 0, 0, 0, 0 end
	return tonumber(o[1]) or 0, tonumber(o[2]) or 0, tonumber(o[3]) or 0, tonumber(o[4]) or 0
end

function SCFI:AnchorWindow(win, chattab)
	local left, right, top = SCFI:GetOffsets()
	local y = 0
	if not win.db.reversegrowth and win.db.enabletitle then
		y = -1 * win.db.barheight
	end
	win.bargroup:ClearAllPoints()
	-- Centered like before; the window is left + right wider, so shift it by half the difference
	win.bargroup:SetPoint('TOP', chattab, 'TOP', (right - left) / 2, y + top)
end

function SCFI:EmbedSkada(index, windex)
	if not index then return end
	if index == 0 or index > MAX_CHAT_WINDOWS then return end
	local shown = false
	local chattab = _G['ChatFrame' .. index]
	local sw = Skada:GetWindows()
	shown = select(7, GetChatWindowInfo(index))
	if not sw[windex] then
		print(string.format(SCFI.L[2], windex))
		if ScfiDB[windex] then
			ScfiDB[windex] = nil
		end
		return
	end
	local left, right, top, bottom = SCFI:GetOffsets()
	sw[windex].db.barwidth = chattab:GetWidth() + left + right
	if sw[windex].db.enabletitle then
		sw[windex].db.background.height = chattab:GetHeight() - sw[windex].db.barheight + 3 + top + bottom
	else
		sw[windex].db.background.height = chattab:GetHeight() + 3 + top + bottom
	end
	sw[windex].db.hidden = not shown
	sw[windex].db.barslocked = true
	Skada:ApplySettings()
	SCFI:AnchorWindow(sw[windex], chattab)
	sw[windex]:UpdateDisplay(true)
	SCFI:SetChatTextShown(index, false)
end

-- Embed every saved window again, e.g. after the offsets change. Doesn't hook the chat tabs again.
function SCFI:ReembedAll()
	for k, v in ipairs(ScfiDB) do
		local i = SCFI:GetSkadaChatFrame(v, true)
		if i ~= 0 then
			SCFI:EmbedSkada(i, k)
		end
	end
end

-- /scfi offset                  show the current offsets and how to change them
-- /scfi offset <l> <r> <t> <b>  save new offsets and embed again
-- /scfi offset reset            back to 0 0 0 0
function SCFI:OffsetCommand(msg)
	msg = string.lower(msg or '')
	if msg == 'reset' then
		ScfiDB.offset = nil
		SCFI:ReembedAll()
	elseif msg ~= '' then
		local values, words = {}, 0
		for word in msg:gmatch('%S+') do
			words = words + 1
			values[words] = tonumber(word) or false
		end
		local valid = words == 4
		for i = 1, 4 do
			local v = values[i]
			if not v or v ~= v or math.abs(v) > MAX_OFFSET then
				valid = false
			end
		end
		if not valid then
			print(SCFI.L[9])
			return
		end
		ScfiDB.offset = values
		SCFI:ReembedAll()
	end
	print(string.format(SCFI.L[8], SCFI:GetOffsets()))
	if msg == '' then
		print(SCFI.L[9])
	end
end

function SCFI:ShowSkadaWindow(cindex)
	if not cindex then return end
	local chattab = _G['ChatFrame' .. cindex]
	local windex = SCFI:IDtoSW(cindex)
	if windex ~= 0 then
		local sw = Skada:GetWindows()
		if sw[windex].db.hidden then
			sw[windex].db.hidden = false
		end
		SCFI:AnchorWindow(sw[windex], chattab)
		sw[windex]:Show()
		Skada:ApplySettings()
	end
end

function SCFI:HideSkadaWindow(cindex)
	if not cindex then return end
	local windex = SCFI:IDtoSW(cindex)
	local sw = Skada:GetWindows()
	if windex ~= 0 then
		if not sw[windex].db.hidden then
			sw[windex].db.hidden = true
		end
		sw[windex]:Hide()
		Skada:ApplySettings()
	end
end

function SCFI:IDtoSW(cindex)
	for k, v in ipairs(ScfiDB) do
		local i = SCFI:GetSkadaChatFrame(v)
		if tonumber(i) == tonumber(cindex) then
			return k
		end
	end
	return 0
end

function SCFI:BindSkadaToChatFrame(index)
	if not index then return end
	if index == 0 or index > MAX_CHAT_WINDOWS then return end
	local chattab = _G['ChatFrame' .. index]	-- that tab
	chattab:HookScript('OnShow', function(self)
		SCFI:ShowSkadaWindow(self:GetName():match('%d+$'))
	end)
	chattab:HookScript('OnHide', function(self)
		SCFI:HideSkadaWindow(self:GetName():match('%d+$'))
	end)
end

function SCFI:CoreFunction()
	if not ScfiDB then return end
	for k, v in ipairs(ScfiDB) do
		local i = SCFI:GetSkadaChatFrame(v)
		local chatframe = _G['ChatFrame' .. i]
		if chatframe then
			-- frame methods; the old ChatFrame_RemoveAll* globals are deprecated fallbacks
			if chatframe.RemoveAllChannels then chatframe:RemoveAllChannels() else ChatFrame_RemoveAllChannels(chatframe) end
			if chatframe.RemoveAllMessageGroups then chatframe:RemoveAllMessageGroups() else ChatFrame_RemoveAllMessageGroups(chatframe) end
			SCFI:EmbedSkada(i, k)
			SCFI:BindSkadaToChatFrame(i)
		end
	end
end

_G.SCFI = SCFI

--Try to embed on startup
local frame = CreateFrame('Frame', nil)
frame:RegisterEvent('PLAYER_ENTERING_WORLD')
frame:SetScript('OnEvent', function(self, event)
	SCFI:CoreFunction()
	self:UnregisterAllEvents()
	self = nil
end)

--Manually embed
SLASH_SCFI1, SLASH_SCFI2 = '/skadacfi', '/scfi'
local function aphandler(msg)
	local arg1, arg2 = msg:match('^(%S*)%s*(.-)$')
	if string.lower(arg1) == 'offset' then
		SCFI:OffsetCommand(arg2)
	elseif string.len(arg1) > 0 and string.len(arg2) > 0 then
		if string.lower(arg1) ~= 'rm' then
			print(string.format(L[4], arg1, arg2))
			local i = SCFI:GetSkadaChatFrame(arg2)
			if tonumber(i) ~= 0 then
				local old = ScfiDB[tonumber(arg1)]
				SCFI:EmbedSkada(i, tonumber(arg1))
				SCFI:BindSkadaToChatFrame(i)
				ScfiDB[tonumber(arg1)] = arg2
				SCFI:ReleaseChatText(old)
			end
		else
			print(string.format(L[7], arg2))
			local i = tonumber(arg2)
			local sw = Skada:GetWindows()
			if sw[i] then
				local old = ScfiDB[i]
				if ScfiDB[i] then
					ScfiDB[i] = nil
				end
				sw[i].db.barslocked = false
				sw[i].db.hidden = false
				Skada:ApplySettings()
				SCFI:ReleaseChatText(old)
			else
				print(string.format(SCFI.L[2], i))
			end
		end
	elseif string.lower(arg1) == 'reset' then
		ScfiDB = {
			[1] = 'skada'
		}
		for i, win in ipairs(Skada:GetWindows()) do
			win.db.barslocked = false
			win.db.hidden = false
		end
		Skada:ApplySettings()
		ReloadUI()
	elseif string.lower(arg1) == 'stat' then
		print(SCFI.L[5])
		for i, win in ipairs(Skada:GetWindows()) do
			print(string.format(SCFI.L[6], i, win.db.name or 'Skada'))
		end
		print(string.format(SCFI.L[8], SCFI:GetOffsets()))
	else
		print(SCFI.L[3])
		SCFI:CoreFunction()
	end
	for i, win in ipairs(Skada:GetWindows()) do
		win:UpdateDisplay(true)
	end
end
SlashCmdList['SCFI'] = aphandler