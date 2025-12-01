

function table_count(tbl)
    local count = 0
    for k, v in pairs(tbl) do count = count + 1 end
    return count
end

function split_str(str, sep)
    local sep, fields = sep or ":", {}
    local pattern = string.format("([^%s]+)", sep)
    str:gsub(pattern, function(c) fields[#fields+1] = c end)
    return fields
end

function VRDEV_IsModeEnabled(mode)
    if VRDEV_CONFIG.ENABLED then
        return VRDEV_CONFIG.DEV_MODES[mode]
    else
        return false
    end
end