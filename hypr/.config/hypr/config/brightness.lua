local backlight = "/sys/class/backlight/intel_backlight/"
local direction = 0
local progress
local ticks_since_overlay = 0

local function show_overlay()
    if progress then
        hl.exec_cmd(string.format(
            "swayosd-client --custom-progress %.4f --custom-icon display-brightness-symbolic",
            progress
        ))
        ticks_since_overlay = 0
    end
end

local function read_level(name)
    local file = assert(io.open(backlight .. name, "r"))
    local value = file:read("*n")
    file:close()
    return assert(value, "Invalid backlight value in " .. name)
end

local function step()
    local maximum = read_level("max_brightness")
    local current = read_level("brightness")
    local minimum = math.ceil(maximum * 0.05)
    local increment = math.max(1, math.floor(maximum * 0.005))
    local target = math.max(minimum, math.min(maximum, current + direction * increment))
    if target == current then
        return current / maximum, false
    end

    local file = assert(io.open(backlight .. "brightness", "w"))
    local written, write_error = file:write(tostring(target), "\n")
    local closed, close_error = file:close()
    assert(written, write_error)
    assert(closed, close_error)
    return target / maximum, target > minimum and target < maximum
end

local timer
local function tick(show_now)
    local ok, value, keep_going = pcall(step)
    if not ok then
        print("Brightness ramp: " .. tostring(value))
        return false
    end
    progress = value
    ticks_since_overlay = ticks_since_overlay + 1
    if show_now or ticks_since_overlay >= 4 or not keep_going then
        show_overlay()
    end
    return keep_going
end

timer = hl.timer(function()
    if not tick() then
        timer:set_enabled(false)
    end
end, { timeout = 25, type = "repeat" })
timer:set_enabled(false)

local function bind_brightness(key, delta)
    hl.bind(key, function()
        direction = delta
        progress = nil
        local keep_going = tick(true)
        timer:set_enabled(keep_going)
    end, { locked = true })
    hl.bind(key, function()
        if direction == delta then
            timer:set_enabled(false)
            if ticks_since_overlay > 0 then
                show_overlay()
            end
        end
    end, { locked = true, release = true })
end

bind_brightness("XF86MonBrightnessUp", 1)
bind_brightness("XF86MonBrightnessDown", -1)
