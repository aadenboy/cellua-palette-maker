-- boiler!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!! version 1
local utf8 = require "utf8"

function math.round(n, figs)
    figs = figs or 0
    n = n * 10^figs
    return n - math.floor(n) >= 0.5 and math.ceil(n) / 10^figs or math.floor(n) / 10^figs
end

function math.snap(n, to, method)
    return math[method or "floor"](n / to) * to
end

function math.clamp(n, min, max)
    return math.min(math.max(n, math.min(min, max)), math.max(min, max))
end

function math.inside(n, from, to, set)
    set = set or "[]"
    from, to = math.min(from, to), math.max(from, to)
    return n == math.clamp(n, from, to) and ((n ~= from and set:sub(1, 1) == "(") or set:sub(1, 1) == "[") and ((n ~= to and set:sub(2, 2) == ")") or set:sub(2, 2) == "]")
end

function math.sign(n, zero)
    return n == 0 and (zero or 1) or (n / math.abs(n))
end

function math.lerp(from, to, t)
    return from + (to - from) * t
end

function math.log2(n)
    return math.log(n) / math.log(2)
end

function string.split(str, pattern, strict)
    local got = {}
    for m in string.gmatch(str..pattern, "(.-)"..pattern) do
        if not strict or #m > 0 then got[#got+1] = m end
    end
    return got
end

function string.gsplit(str, pattern)
    local got = {}
    for m in str:gmatch(pattern) do table.insert(got, m) end
    return got
end

function string.trim(s)
    return s:match("^%s*(.-)%s*$")
end

function fromRGB(r, g, b, a)
    return r / 255, g / 255, b / 255, (a or 255) / 255
end

function fromHEX(h)
    h = h:sub(1, 1) == "#" and h:sub(2, -1) or h
    h = h:lower()
    assert(#h == 3 or #h == 4 or #h == 6 or #h == 8, "malformed hex code")
    assert(h:find("[^abcdef1234567890]") == nil, "malformed hex code")
    local vals = {}

    for i=1, #h, #h < 6 and 1 or 2 do
        vals[#vals+1] = tonumber(string.rep(string.sub(h, i, #h < 6 and i or i + 1), #h < 6 and 2 or 1), 16)
    end

    return vals[1] / 255, vals[2] / 255, vals[3] / 255, (vals[4] or 255) / 255
end

function fromHSV(h, s, v, a)
    h = h / 360
    s = s / 100
    v = v / 100

    local r, g, b;

    if s == 0 then
        r, g, b = v, v, v; -- achromatic
    else
        local function hue2rgb(p, q, t)
            if t < 0 then t = t + 1 end
            if t > 1 then t = t - 1 end
            if t < 1 / 6 then return p + (q - p) * 6 * t end
            if t < 1 / 2 then return q end
            if t < 2 / 3 then return p + (q - p) * (2 / 3 - t) * 6 end
            return p;
        end

        local q = v < 0.5 and v * (1 + s) or v + s - v * s;
        local p = 2 * v - q;
        r = hue2rgb(p, q, h + 1 / 3);
        g = hue2rgb(p, q, h);
        b = hue2rgb(p, q, h - 1 / 3);
    end

    return r, g, b, a or 1
end

function validUTF8(text)
    text = tostring(text)
    local success, pos = utf8.len(text)

    if not success then
        text = text:sub(0, pos-1).."�"..text:sub(pos+1, -1)
        return validUTF8(text)
    end

    return text
end

function typeof(thing)
    return getmetatable(thing) and getmetatable(thing).__type or type(thing)
end

function dump(thing, depth, seen)
    if type(thing) ~= "table" then return type(thing) == "string" and "\""..thing.."\"" or tostring(thing) end
    seen = seen or {}
    if seen[thing] then return "{...}" end
    seen[thing] = true
    depth = depth or 1
    local build = "{"
    local prefix = ("  "):rep(depth)
    local any = false
    for i,v in pairs(thing) do
        any = true
        build = build.."\n"..prefix
              .."["..(type(i) == "string" and "\""..i.."\"" or tostring(i)).."]"
              .." = "..dump(v, depth + 1, seen)..","
    end
    return any and build:sub(1, -2).."\n"..prefix:sub(1, -2).."}" or "{}"
end

function table.copy(t, seen)
    if type(t) ~= "table" then return t end

    seen = seen or {}
    local n = {}
    if getmetatable(t) then setmetatable(n, getmetatable(t)) end
    for i,v in pairs(t) do
        if type(v) == "table" and not seen[v] then
            seen[v] = true
            n[i] = table.copy(v, seen)
        else
            n[i] = v
        end
    end
    return n
end
function table.join(a, b)
    local t = {}
    for i,v in ipairs(a) do table.insert(t, v) end
    for i,v in ipairs(b) do table.insert(t, v) end
    return t
end
function table.joinall(a, b)
    local t = {}
    local sa, sb = {}, {}
    for i,v in ipairs(a) do table.insert(t, v); sa[i] = true end
    for i,v in ipairs(b) do table.insert(t, v); sb[i] = true end
    for i,v in pairs(a) do if not sa[i] then t[i] = v end end
    for i,v in pairs(b) do if not sb[i] then t[i] = v end end
    return t
end
function table.wrapget(t, ...)
    local f = {}
    for i,v in ipairs({...}) do table.insert(f, t[(v-1)%#t+1]) end
    return unpack(f)
end

function segment(p, width, open)
    local t = {open = open}
    for i=1, open and #p-2 or #p, 2 do
        local from = Vector2.new(p[i], p[i+1])
        local to = Vector2.new(table.wrapget(p, i+2, i+3))
        local dist = from:distfrom(to)
        table.insert(t, from.x)
        table.insert(t, from.y)
        local n = (to - from):normal() * width
        for j=1, math.floor(dist/width) do
            local this = from+n*j
            table.insert(t, this.x)
            table.insert(t, this.y)
        end
        if i == (open and #p-3 or #p-1) then
            table.insert(t, to.x)
            table.insert(t, to.y)
        end
    end
    return t
end
function segment3(p, width, open)
    local t = {open = open, full = true}
    for i=1, open and #p-3 or #p, 3 do
        local from = Vector3.new(p[i], p[i+1], p[i+2])
        local to = Vector3.new(table.wrapget(p, i+3, i+4, i+5))
        local dist = from:distfrom(to)
        table.insert(t, from.x)
        table.insert(t, from.y)
        table.insert(t, from.z)
        local n = (to - from):normal() * width
        for j=1, math.floor(dist/width) do
            local this = from+n*j
            table.insert(t, this.x)
            table.insert(t, this.y)
            table.insert(t, this.z)
        end
    end
    return t
end
function box(x, y, w, h) return {x,y,x+w,y,x+w,y+h,x,y+h} end
function arcpoly(x, y, a, b, rx, ry, s, p)
    if not s and not p then rx, ry, s = rx, rx, ry end
    p = p or {}
    for i=0, s, 1 do
        local t = math.rad(math.lerp(a, b, i/s))
        table.insert(p, x+math.cos(t)*rx)
        table.insert(p, y+math.sin(t)*ry)
    end
    return p
end
function calcarc(x1, y1, x4, y4, xc, yc) -- taken from https://stackoverflow.com/a/44829356
    -- meant for use when connecting two arbitrary positions with a bezier
    -- use bevel() if the arc is 180º or arcpoly() if you know the angles
    local ax = x1 - xc
    local ay = y1 - yc
    local bx = x4 - xc
    local by = y4 - yc
    local q1 = ax * ax + ay * ay
    local q2 = q1 + ax * bx + ay * by
    local k2 = (4/3) * (ax * by - ay * bx) / (math.sqrt(2 * q1 * q2) + q2)

    local x2 = xc + ax - k2 * ay
    local y2 = yc + ay + k2 * ax
    local x3 = xc + bx + k2 * by
    local y3 = yc + by - k2 * bx
    return x2, y2, x3, y3
end
function bezier(x1, y1, x2, y2, x3, y3, x4, y4, s, p)
    p = p or {}
    for i=0, s do
        local t = i/s
        table.insert(p, (1-t)^3*x1+3*(1-t)^2*t*x2+3*(1-t)*t^2*x3+t^3*x4)
        table.insert(p, (1-t)^3*y1+3*(1-t)^2*t*y2+3*(1-t)*t^2*y3+t^3*y4)
    end
    return p
end
function chamfer(x, y, w, h, c)
    if not c then c = {0, 0, 0, 0, 0, 0, 0, 0}
    elseif type(c) == "number" then c = {c, c, c, c, c, c, c, c}
    elseif #c == 4 then c = {c[1], c[1], c[2], c[2], c[3], c[3], c[4], c[4]} end
    return table.join(
        c[1] == 0 and {x,   y  } or {x,        y+c[1],   x+c[2],   y       },
        c[2] == 0 and {x+w, y  } or {x+w-c[3], y,        x+w,      y+c[4]  },
        c[3] == 0 and {x+w, y+h} or {x+w,      y+h-c[5], x+w-c[6], y+h     },
        c[4] == 0 and {x,   y+h} or {x+c[7],   y+h,      x,        y+h-c[8]}
    )
end
function bevel(x, y, w, h, rads, sides)
    if type(rads) == "number" then rads = {rads, rads, rads, rads, rads, rads, rads, rads}
    elseif #rads == 4 then rads = {rads[1], rads[1], rads[2], rads[2], rads[3], rads[3], rads[4], rads[4]} end
    if sides <= 0 then return box(x, y, w, h) end
    if sides == 1 then return chamfer(x, y, w, h, rads) end
    local r90 = math.pi/2
    local poly = {0, rads[2], 0, h-rads[8]}
    if rads[7] > 0 and rads[8] > 0 then for i=1, sides-1 do
        table.insert(poly, rads[7]-math.cos((i/sides)*r90)*rads[7])
        table.insert(poly, h-rads[8]+math.sin((i/sides)*r90)*rads[8])
    end end
    table.insert(poly, rads[7]); table.insert(poly, h)
    table.insert(poly, w-rads[5]); table.insert(poly, h)
    if rads[5] > 0 and rads[6] > 0 then for i=1, sides-1 do
        table.insert(poly, w-rads[5]-math.cos(r90+(i/sides)*r90)*rads[5])
        table.insert(poly, h-rads[6]+math.sin(r90+(i/sides)*r90)*rads[6])
    end end
    table.insert(poly, w); table.insert(poly, h-rads[6])
    table.insert(poly, w); table.insert(poly, rads[4])
    if rads[3] > 0 and rads[4] > 0 then for i=1, sides-1 do
        table.insert(poly, w-rads[3]-math.cos(math.pi+(i/sides)*r90)*rads[3])
        table.insert(poly, rads[4]+math.sin(math.pi+(i/sides)*r90)*rads[4])
    end end
    table.insert(poly, w-rads[3]); table.insert(poly, 0)
    table.insert(poly, rads[1]); table.insert(poly, 0)
    if rads[1] > 0 and rads[2] > 0 then for i=1, sides-1 do
        table.insert(poly, rads[1]-math.cos(math.pi*1.5+(i/sides)*r90)*rads[1])
        table.insert(poly, rads[2]+math.sin(math.pi*1.5+(i/sides)*r90)*rads[2])
    end end
    for i,v in ipairs(poly) do poly[i] = v + (i % 2 == 1 and x or y) end
    return poly
end
function dashPoly(points, gap, width, offset, disconnect)
    if not disconnect then points = table.join(points, {points[1], points[2]}) end
    local current = (offset or 0) % (width + gap)
    for i=1, #points - 2, 2 do
        local from = Vector2.new(points[i], points[i+1])
        local to = Vector2.new(points[i+2], points[i+3])
        local len = from:distfrom(to)
        if current > gap then
            current = current - gap
            local n = from:lerp(to, math.max(0, current/len))
            love.graphics.line(from.x, from.y, n.x, n.y)
            current = current + gap
        end
        while current < len do
            local ls = from:lerp(to, math.max(0, current/len))
            local le = from:lerp(to, math.min(1, (current + width)/len))
            love.graphics.line(ls.x, ls.y, le.x, le.y)
            if current + width < len then
                current = current + width + gap
            else break end
        end
        current = current - len
    end
end
function dashPolyRel(points, pos, r, sx, sy, gap, width, offset, disconnect)
    dashPoly(CamPoly(points, pos, r, sx, sy), gap*camera.z, width*camera.z, offset*camera.z, disconnect)
end
function tracePoly(points, t)
    local points = table.join(points, {points[1], points[2]})
    local final = {points[1], points[2]}
    local current = 0
    local total = 0
    for i=1, #points - 2, 2 do
        local from = Vector2.new(points[i], points[i+1])
        local to = Vector2.new(points[i+2], points[i+3])
        total = total + from:distfrom(to)
    end
    local target = total * t
    for i=1, #points - 2, 2 do
        local from = Vector2.new(points[i], points[i+1])
        local to = Vector2.new(points[i+2], points[i+3])
        local len = from:distfrom(to)
        if current + len <= target then
            table.insert(final, to.x)
            table.insert(final, to.y)
            current = current + len
        else
            local lerp = from:lerp(to, (target - current) / len)
            table.insert(final, lerp.x)
            table.insert(final, lerp.y)
            break
        end
    end
    if #final == 4 then final[5], final[6] = final[3], final[4] end
    return final
end