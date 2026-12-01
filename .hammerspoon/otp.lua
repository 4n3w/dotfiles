-- Menu bar lock for the otp script. With one code stored, a click copies it
-- to the clipboard. With several, the click opens a menu of the names in
-- `otp list`, and picking one copies its code.
--
-- The otp script (linked into ~/bin by install.sh) does the work: secrets
-- stay in the login Keychain and oathtool generates the codes.

local M = {}

local otpBin = os.getenv("HOME") .. "/bin/otp"
-- Hammerspoon's PATH has no Homebrew, which is where oathtool lives.
local otpPath = "/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin"

local lockedIcon = hs.image.imageFromName("NSLockLockedTemplate"):setSize({ w = 16, h = 16 })
local unlockedIcon = hs.image.imageFromName("NSLockUnlockedTemplate"):setSize({ w = 16, h = 16 })

function M.names()
    local out = hs.execute("PATH=" .. otpPath .. " '" .. otpBin .. "' list") or ""
    local names = {}
    for name in out:gmatch("[^\n]+") do
        table.insert(names, name)
    end
    return names
end

-- A menu bar item with a menu attached never runs its click callback, so the
-- menu is attached only while there is something to choose between.
function M.setMode(names)
    if #names == 1 then
        M.menu:setMenu(nil)
        M.menu:setTooltip("Copy the " .. names[1] .. " OTP code")
    else
        M.menu:setMenu(M.items)
        M.menu:setTooltip("Copy an OTP code")
    end
end

-- The task and timer are kept on M so they are not garbage collected before
-- they finish.
function M.copy(name)
    M.task = hs.task.new(otpBin, function(exitCode, _, stdErr)
        hs.alert.show((stdErr:gsub("%s+$", "")))
        if exitCode == 0 then
            -- Flash the open lock while the code is fresh on the clipboard.
            M.menu:setIcon(unlockedIcon)
            M.timer = hs.timer.doAfter(3, function() M.menu:setIcon(lockedIcon) end)
        end
        -- Picks up codes added or removed since the lock was last used.
        M.setMode(M.names())
    end, { name })
    local env = M.task:environment()
    env.PATH = otpPath
    M.task:setEnvironment(env)
    M.task:start()
end

-- Runs only while no menu is attached, which is when one code was stored at
-- the last look.
function M.click()
    local names = M.names()
    M.setMode(names)
    if #names == 1 then
        M.copy(names[1])
    elseif #names == 0 then
        hs.alert.show("No OTP codes stored (otp add <name>)")
    else
        -- A code was added since the last look. The menu is attached now,
        -- but it takes another click to open it.
        hs.alert.show(#names .. " OTP codes stored, click the lock again to pick one")
    end
end

-- Rebuilt every time the menu opens, so new `otp add` entries show up on
-- their own.
function M.items()
    local items = {}
    for _, name in ipairs(M.names()) do
        table.insert(items, { title = name, fn = function() M.copy(name) end })
    end
    if #items == 0 then
        table.insert(items, { title = "No codes stored (otp add <name>)", disabled = true })
    end
    return items
end

-- Kept on the returned table so the menu bar item is not garbage collected.
M.menu = hs.menubar.new()

if M.menu then
    M.menu:setIcon(lockedIcon)
    M.menu:setClickCallback(M.click)
    M.setMode(M.names())
end

return M
