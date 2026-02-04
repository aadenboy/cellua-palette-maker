-- version 3 BILLION

function assertlower(cond, message)
    if not cond then
        error(message, 3)
    end
end

Vector2 = {meta = {}}

function Vector2.new(x, y)
    -- synopsis: creates a new vector2 object
    -- Vector2.new(x, y)
    -- x: number    - x coordinate
    -- y: number    - y coordinate
    -- returns: vector2

    if type(x) == "table" then x, y = x[1], x[2] end
    assertlower(x ~= nil and y ~= nil, "Vector2.new expects two arguments X and Y")
    assertlower(type(x) == "number", "argument 1 must be a number")
    assertlower(type(y) == "number", "argument 2 must be a number")
    local vec = {x = x, y = y}
    setmetatable(vec, Vector2.meta)
    return vec
end

function Vector2.fromAngle(deg)
    -- synopsis: creates a new vector2 object from a given angle, i.e 0º = Vector2.new(1, 0), 90º = Vector2.new(0, 1), etc.
    -- Vector2.fromAngle(deg)
    -- deg: number  - the angle to create the vector2 from
    -- returns: vector2

    assertlower(deg ~= nil, "Vector2.fromAngle expects an argument")
    assertlower(type(deg) == "number", "argument 1 must be a number")
    return Vector2.new(math.round(math.cos(deg * math.pi / 180), 3), math.round(math.sin(deg * math.pi / 180), 3))
end

function Vector2.middle(...)
    -- synopsis: returns the middle of multiple points
    -- Vector2.middle(v1, v2 [, v3 [, v4 [, ...]]])
    -- v1, v2, ...: vector2 - the vectors to get the middle of

    local t = Vector2.new(0, 0)
    local vecs = ({...})

    for i=1, #vecs do
        assertlower(typeof(vecs[i]) == "vector2", "argument "..i.."is not a vector2")
        t = t + vecs[i]
    end

    return t / #vecs
end

function Vector2.normal(a, b)
    -- synopsis: returns the normal of a line segment, AB
    -- a: vector2 - the first point of line segment AB
    -- b: vector2 - the second point of line segment AB
    -- returns: vector2

    return Vector2.new(-(b.y - a.y), b.x - a.x)
end

function Vector2.intersection(a, b, c, d)
    -- synopsis: returns the intersection of two line segments, AB and CD
    -- Vector2.intersection(a, b, c, d)
    -- a: vector2 - the first point of line segment AB
    -- b: vector2 - the second point of line segment AB
    -- c: vector2 - the first point of line segment CD
    -- d: vector2 - the second point of line segment CD
    -- returns: vector2
    -- Note: if there is no valid intersection point, this function will return nil

    local denom = (b.x - a.x) * (d.y - c.y) - (b.y - a.y) * (d.x - c.x)
    if denom == 0 then return end

    local t = ((c.x - a.x) * (d.y - c.y) - (c.y - a.y) * (d.x - c.x)) / denom
    local u = ((c.x - a.x) * (b.y - a.y) - (c.y - a.y) * (b.x - a.x)) / denom
    if not math.inside(t, 0, 1) or not math.inside(u, 0, 1) then return end

    return Vector2.new(a.x + t * (b.x - a.x), a.y + t * (b.y - a.y))
end

Vector2.meta = {
    __type = "vector2",
    __tostring = function(thing)
        return "{"..thing.x..", "..thing.y.."}"
    end,
    __concat = function(thing, other)
        return (typeof(thing) == "vector2" and tostring(thing) or thing)..(typeof(other) == "vector2" and tostring(other) or other)
    end,
    __eq = function(a, b)
        return a.x == b.x and a.y == b.y
    end,
    __unm = function(a)
        return Vector2.new(-a.x, -a.y)
    end,
    __add = function(a, b)
        assertlower(typeof(a) == "vector2" or typeof(a) == "vector3", "attempted to add a '"..typeof(a).."' with a 'vector2'")
        assertlower(typeof(b) == "vector2" or typeof(b) == "vector3", "attempted to add a 'vector2' with a '"..typeof(b).."'")
        if typeof(a) == "vector3" or typeof(b) == "vector3" then
            return Vector3.new(a.x + b.x, a.y + b.y, (a.z or 0) + (b.z or 0))
        end
        return Vector2.new(a.x + b.x, a.y + b.y)
    end,
    __sub = function(a, b)
        assertlower(typeof(a) == "vector2" or typeof(a) == "vector3", "attempted to sub a '"..typeof(a).."' with a 'vector2'")
        assertlower(typeof(b) == "vector2" or typeof(b) == "vector3", "attempted to sub a 'vector2' with a '"..typeof(b).."'")
        if typeof(a) == "vector3" or typeof(b) == "vector3" then
            return Vector3.new(a.x - b.x, a.y - b.y, (a.z or 0) - (b.z or 0))
        end
        return Vector2.new(a.x - b.x, a.y - b.y)
    end,
    __mul = function(a, b)
        assertlower(typeof(a) == "vector2" or typeof(a) == "number", "attempted to mul a '"..typeof(a).."' with a 'vector2'")
        assertlower(typeof(b) == "vector2" or typeof(b) == "number", "attempted to mul a 'vector2' with a '"..typeof(b).."'")
        a = typeof(a) == "number" and {x = a, y = a} or a
        b = typeof(b) == "number" and {x = b, y = b} or b
        return Vector2.new(a.x * b.x, a.y * b.y)
    end,
    __div = function(a, b)
        assertlower(typeof(a) == "vector2" or typeof(a) == "number", "attempted to div a '"..typeof(a).."' with a 'vector2'")
        assertlower(typeof(b) == "vector2" or typeof(b) == "number", "attempted to div a 'vector2' with a '"..typeof(b).."'")
        a = typeof(a) == "number" and {x = a, y = a} or a
        b = typeof(b) == "number" and {x = b, y = b} or b
        return Vector2.new(a.x / b.x, a.y / b.y)
    end,
    __mod = function(a, b)
        assertlower(typeof(a) == "vector2", "attempted to mod a '"..typeof(a).."' with a 'vector2'")
        assertlower(typeof(b) == "vector2", "attempted to mod a 'vector2' with a '"..typeof(b).."'")
        return Vector2.new(a.x % b.x, a.y % b.y)
    end,
    __exp = function(a, b)
        assertlower(typeof(a) == "vector2" or typeof(a) == "number", "attempted to pow a '"..typeof(a).."' with a 'vector2'")
        assertlower(typeof(b) == "vector2" or typeof(a) == "number", "attempted to pow a 'vector2' with a '"..typeof(b).."'")
        a = typeof(a) == "number" and {x = a, y = a} or a
        b = typeof(b) == "number" and {x = b, y = b} or b
        return Vector2.new(a.x^b.x, a.y^b.y)
    end,
    __index = {
        x = 0,
        y = 0,
        deepcopy = function(self)
            -- synopsis: returns a deep copy of the self vector
            -- <vector2>:deepcopy()
            -- returns: vector2

            return Vector2.new(self.x, self.y)
        end,
        magnitude = function(self)
            -- synopsis: gives the distance from {0, 0}
            -- <vector2>:magnitude()
            -- returns: number

            return math.sqrt(self.x^2 + self.y^2)
        end,
        distfrom = function(self, vector)
            -- synopsis: gives the distance from self vector to another
            -- <vector2>:distfrom(vector)
            -- vector: vector2  - the vector2 to calculate distance from

            return math.sqrt((self.x - vector.x)^2 + (self.y - vector.y)^2)
        end,
        rotaround = function(self, vector, deg)
            -- synopsis: rotates a vector2 around another
            -- <vector2>:rotaround(vector, deg)
            -- vector: vector2  - the vector2 to rotate around
            -- deg: number      - the amount of degrees to rotate around (counter-clockwise)
            -- returns: vector2

            if deg % 360 == 0 then return self end
            deg = deg * math.pi / 180
            local ovec = self - vector
            local nvec = Vector2.new(ovec.x * math.cos(deg) - ovec.y * math.sin(deg), ovec.x * math.sin(deg) + ovec.y * math.cos(deg))
            return nvec + vector
        end,
        unpack = function(self)
            -- synopsis: unpacks a vector2 into a tuple for functions
            -- <vector2>:unpack()
            -- returns: number, number

            return self.x, self.y
        end,
        round = function(self, figs)
            -- synopsis: rounds the vector2
            -- <vector2>:round([figs=0])
            -- figs: number - amount of sigfigs to preserve, e.g Vector2.new(2.8531, 9.3278):round(2) returns Vector2.new(2.85, 9.33)
            -- returns: vector2

            return Vector2.new(math.round(self.x, figs), math.round(self.y, figs))
        end,
        clamp = function(self, xmin, xmax, ymin, ymax)
            -- synopsis: clamps the x and y coordinates
            -- <vector2>:clamp(xmin, xmax, ymin, ymax)
            -- xmin: number - x minimum
            -- xmax: number - x maximum
            -- ymin: number - y minimum
            -- ymax: number - y maximum

            return Vector2.new(math.clamp(self.x, xmin, xmax), math.clamp(self.y, ymin, ymax))
        end,
        dot = function(self, other)
            -- synopsis: performs dot product on two vector2s
            -- <vector2>:dot(other)
            -- other: vector2   - the other vector2
            -- returns: number

            return self.x * other.x + self.y * other.y
        end,
        anglefrom = function(self, vector)
            -- synopsis: gives the angle from two vector2s
            -- <vector2>:anglefrom(thing)
            -- vector: vector2  - the other vector2
            -- returns: number

            local diff = vector - self
            local deg = math.atan2(diff.y, diff.x) * 180 / math.pi

            return deg < 0 and (deg + 360) or deg
        end,
        normal = function(self)
            -- synopsis: normalizes a vector to a unit vector
            -- <vector2>:normal()
            -- returns: vector2

            return self / self:magnitude()
        end,
        iscard = function(self)
            -- synopsis: checks if a vector points in a cardinal direction
            -- <vector2>:iscard()
            -- returns: boolean

            return ((self.x ~= 0 and self.y == 0) or (self.x == 0 and self.y ~= 0)) and (self.x ~= 0 or self.y ~= 0)
        end,
        isunit = function(self)
            -- synopsis: checks if a vector is a unit vector
            -- <vector2>:isunit()
            -- returns: boolean

            return self == self:normal()
        end,
        midfrom = function(self, vector)
            -- synopsis: gives the midpoint of two vectors
            -- <vector2>:midfrom(vector)
            -- vector: vector2  - the other vector2
            -- returns: vector2

            return (self + vector) / 2
        end,
        lerp = function(self, vector, t)
            -- synopsis: lerps two vectors
            -- <vector2>:lerp(vector, t)
            -- vector: vector2 - end vector
            -- t:      number  - lerp value, 0 to 1
            -- return: vector2

            return self + (vector - self) * t
        end
    }
}

Vector3 = {meta = {}}

function Vector3.new(x, y, z)
    -- synopsis: creates a new vector3 object
    -- Vector3.new(x, y)
    -- x: number    - x coordinate
    -- y: number    - y coordinate
    -- z: number    - z coordinate
    -- returns: vector3

    if type(x) == "table" then x, y, z = x[1], x[2], x[3] end
    assertlower(x ~= nil and y ~= nil and z ~= nil, "Vector3.new expects three arguments")
    assertlower(type(x) == "number", "argument 1 must be a number")
    assertlower(type(y) == "number", "argument 2 must be a number")
    assertlower(type(z) == "number", "argument 3 must be a number")
    local vec = {x = x, y = y, z = z}
    setmetatable(vec, Vector3.meta)
    return vec
end

function Vector3.fromAngles(pitch, yaw)
    -- synopsis: creates a new vector3 object from a given pitch and yaw
    -- Vector3.fromAngles(pitch, yaw)
    -- pitch: number - the rotation around the X axis
    -- yaw: number   - the rotation around the Y axis

    assertlower(pitch ~= nil and yaw ~= nil, "Vector3.fromAngles expects two arguments")
    assertlower(type(pitch) == "number", "argument 1 must be a number")
    assertlower(type(yaw)   == "number", "argument 2 must be a number")
    pitch, yaw = math.rad(pitch), math.rad(yaw)
    local xz = math.cos(pitch)
    x = xz * math.cos(yaw)
    y = math.sin(pitch)
    z = xz * math.sin(-yaw)

    return Vector3.new(x, y, z)
end

function Vector3.middle(...)
    -- synopsis: returns the middle of multiple points
    -- Vector3.middle(v1, v2 [, v3 [, v4 [, ...]]])
    -- v1, v2, ...: vector3 - the vectors to get the middle of

    local t = Vector3.new(0, 0, 0)

    for i=1, #({...}) do
        t = t + ({...})[i]
    end

    return t / #({...})
end

function Vector3.intersect(v, vd, p, pd)
    -- synopsis: returns the intersection point between a vector and a plane
    -- Vector3.intersect(v, vd, p, pd)
    -- v: vector3  - the position of the vector
    -- vd: vector3 - the direction of the vector
    -- p: vector3  - the position of the plane
    -- pd: vector3 - the normal of the plane
    -- returns: vector3 or nil, would be nil if it never intersects (i.e is parallel)

    local i = v + ((p - v) * pd) / (vd * pd) * vd
    if i.x ~= i.x then return nil end
    return i
end
function Vector3.intersectMag(v, vd, p, pd)
    -- synopsis: like Vector3.intersect, but with magnitude
    -- Vector3.intersect(v, vd, p, pd)
    -- v: vector3  - the position of the vector
    -- vd: vector3 - the direction of the vector (not a unit vector)
    -- p: vector3  - the position of the plane
    -- pd: vector3 - the normal of the plane
    -- returns: vector3 if it reaches the plane, nil otherwise

    local mag = vd:magnitude()
    local i = Vector3.intersect(v, vd:normal(), p, pd)
    if not i or i:distfrom(v) > mag then return nil end
    return i
end

function Vector3.normal(a, b, c)
    -- synopsis: returns the normal of a triangle
    -- Vector3.normal(a, b, c)
    -- a: vector3 - the first point of the triangle
    -- b: vector3 - the second point of the triangle
    -- c: vector3 - the third point of the triangle
    -- returns: vector3
   
    return (b - a):cross(c - a):normal()
end

Vector3.meta = {
    __type = "vector3",
    __tostring = function(thing)
        return "{"..thing.x..", "..thing.y..", "..thing.z.."}"
    end,
    __concat = function(thing, other)
        return (typeof(thing) == "vector3" and tostring(thing) or thing)..(typeof(other) == "vector3" and tostring(other) or other)
    end,
    __eq = function(a, b)
        return a.x == b.x and a.y == b.y and a.z == b.z
    end,
    __unm = function(a)
        return Vector3.new(-a.x, -a.y, -a.z)
    end,
    __add = function(a, b)
        assertlower(typeof(a) == "vector3" or typeof(a) == "vector2", "attempted to add a '"..typeof(a).."' with a 'vector3'")
        assertlower(typeof(b) == "vector3" or typeof(b) == "vector2", "attempted to add a 'vector3' with a '"..typeof(b).."'")
        return Vector3.new(a.x + b.x, a.y + b.y, (a.z or 0) + (b.z or 0))
    end,
    __sub = function(a, b)
        assertlower(typeof(a) == "vector3" or typeof(a) == "vector2", "attempted to sub a '"..typeof(a).."' with a 'vector3'")
        assertlower(typeof(b) == "vector3" or typeof(b) == "vector2", "attempted to sub a 'vector3' with a '"..typeof(b).."'")
        a = typeof(a) == "vector2" and {x = a.x, y = a.y, z = 0} or a
        b = typeof(a) == "vector2" and {x = a.x, y = a.y, z = 0} or b
        return Vector3.new(a.x - b.x, a.y - b.y, (a.z or 0) - (b.z or 0))
    end,
    __mul = function(a, b)
        assertlower(typeof(a) == "vector3" or typeof(a) == "number" or typeof(a) == "quaternion", "attempted to mul a '"..typeof(a).."' with a 'vector3'")
        assertlower(typeof(b) == "vector3" or typeof(b) == "number" or typeof(b) == "quaternion", "attempted to mul a 'vector3' with a '"..typeof(b).."'")
        if typeof(a) == "quaternion" or typeof(b) == "quaternion" then
            local qvec = Quaternion.new(0, a.x, a.y, a.z)
            local result = b * qvec * b:inverse()
            return Vector3.new(result.x, result.y, result.z)
        else
            a = typeof(a) == "number" and {x = a, y = a, z = a} or a
            b = typeof(b) == "number" and {x = b, y = b, z = b} or b
            return Vector3.new(a.x * b.x, a.y * b.y, a.z * b.z)
        end
    end,
    __div = function(a, b)
        assertlower(typeof(a) == "vector3" or typeof(a) == "number", "attempted to div a '"..typeof(a).."' with a 'vector3'")
        assertlower(typeof(b) == "vector3" or typeof(b) == "number", "attempted to div a 'vector3' with a '"..typeof(b).."'")
        a = typeof(a) == "number" and {x = a, y = a, z = a} or a
        b = typeof(b) == "number" and {x = b, y = b, z = b} or b
        return Vector3.new(a.x / b.x, a.y / b.y, a.z / b.z)
    end,
    __mod = function(a, b)
        assertlower(typeof(a) == "vector3", "attempted to mod a '"..typeof(a).."' with a 'vector3'")
        assertlower(typeof(b) == "vector3", "attempted to mod a 'vector3' with a '"..typeof(b).."'")
        return Vector3.new(a.x % b.x, a.y % b.y, a.z % b.z)
    end,
    __exp = function(a, b)
        assertlower(typeof(a) == "vector3" or typeof(a) == "number", "attempted to pow a '"..typeof(a).."' with a 'vector3'")
        assertlower(typeof(b) == "vector3" or typeof(a) == "number", "attempted to pow a 'vector3' with a '"..typeof(b).."'")
        a = typeof(a) == "number" and {x = a, y = a, z = a} or a
        b = typeof(b) == "number" and {x = b, y = b, z = b} or b
        return Vector3.new(a.x^b.x, a.y^b.y, a.z^b.z)
    end,
    __index = {
        x = 0,
        y = 0,
        z = 0,
        deepcopy = function(self)
            -- synopsis: returns a deep copy of the self vector
            -- <vector3>:deepcopy()
            -- returns: vector3

            return Vector3.new(self.x, self.y)
        end,
        magnitude = function(self)
            -- synopsis: gives the distance from {0, 0, 0}
            -- <vector3>:magnitude()
            -- returns: number

            return math.sqrt(self.x^2 + self.y^2 + self.z^2)
        end,
        distfrom = function(self, vector)
            -- synopsis: gives the distance from self vector to another
            -- <vector3>:distfrom(vector)
            -- vector: vector3 - the vector3 to calculate distance from

            return math.sqrt((self.x - vector.x)^2 + (self.y - vector.y)^2 + (self.z - vector.z)^2)
        end,
        rotaround = function(self, origin, axis, deg)
            -- synopsis: rotates a vector3 around an axis
            -- <vector3>:rotaround(origin, axis, deg)
            -- origin: vector3  - the origin of the axis to rotate around
            -- axis: vector3    - the axis to rotate around
            -- deg: number      - the amount of degrees to rotate around (counter-clockwise)
            -- returns: vector3

            if not deg then origin, axis, deg = Vector3.new(0, 0, 0), origin, axis end
            if deg % 360 == 0 then return self end
            if typeof(axis) == "quaternion" then axis = Vector3.new(0, 0, 1) * axis end

            self = self - origin
            local r = math.rad(deg)
            local q = Quaternion.new(
                math.cos(r / 2),
                math.sin(r / 2) * axis.x,
                math.sin(r / 2) * axis.y,
                math.sin(r / 2) * axis.z
            )
            local v = Quaternion.new(0, self.x, self.y, self.z)
            local rotated = q * v * q:inverse()

            return Vector3.new(rotated.x, rotated.y, rotated.z) + origin
        end,
        rotcardinal = function(self, origin, rots)
            -- synopsis: rotates a vector3 with a pitch, yaw, and roll
            -- <vector3>:rotaround(origin, rots)
            -- origin: vector3  - the origin of the axis to rotate around
            -- rots: vector3    - the pitch, yaw, and roll
            -- returns: vector3

            if not rots then origin, rots = Vector3.new(0, 0, 0), origin end
            if rots == Vector3.new(0, 0, 0) then return self end
            return self:rotaround(origin, Vector3.new(0, 0, 1), rots.z)
                       :rotaround(origin, Vector3.new(0, 1, 0), rots.y)
                       :rotaround(origin, Vector3.new(1, 0, 0), rots.x)
        end,
        unpack = function(self)
            -- synopsis: unpacks a vector3 into a tuple for functions
            -- <vector3>:unpack()
            -- returns: number, number, number

            return self.x, self.y, self.z
        end,
        round = function(self, figs)
            -- synopsis: rounds the vector3
            -- <vector3>:round([figs=0])
            -- figs: number - amount of sigfigs to preserve, e.g Vector3.new(2.8531, 9.3278, -5.4459):round(2) returns Vector3.new(2.85, 9.33, -5.5)
            -- returns: vector3

            return Vector3.new(math.round(self.x, figs), math.round(self.y, figs), math.round(self.z, figs))
        end,
        clamp = function(self, min, max)
            -- synopsis: clamps the values to be between min and max
            -- <vector3>:clamp(xmin, xmax, ymin, ymax)
            -- min: vector3 - minimum value
            -- max: vector3 - maximum value

            return Vector3.new(math.clamp(self.x, min.x, max.x), math.clamp(self.y, min.y, max.y), math.clamp(self.z, min.z, max.z))
        end,
        dot = function(self, other)
            -- synopsis: performs dot product on two vector3s
            -- <vector3>:dot(other)
            -- other: vector3 - the other vector3
            -- returns: number

            return self.x * other.x + self.y * other.y + self.z * other.z
        end,
        rotationto = function(self, other)
            -- synopsis: gives a quaternion representing a rotation from one vector3 to another
            -- <vector3>:rotationto(other)
            -- other: vector3 - the other vector3
            -- returns: quaternion

            local from = Vector3.new(0, 0, 1)
            local to = (other - self):normal()
            if from == to then return Quaternion.identity()
            elseif from == -to then
                local axis = from:cross(Vector3.new(1, 0, 0))
                if axis:magnitude() < 1e-6 then
                    axis = from:cross(Vector3.new(0, 1, 0))
                end
                return Quaternion.fromAxisAngle(axis:normal(), 180):normal()
            else
                local axis = from:cross(to):normal() * Vector3.new(-1, 1, 1) -- why? NO IDEA!
                local angle = math.acos(from:dot(to)) * 180 / math.pi
                return Quaternion.fromAxisAngle(axis, -angle):normal()
            end
        end,
        rotateto = function(self, other) -- alternate
            -- alternate method I guess. it might work better or just completely differently SHRUGGGG
            local axis = self:cross(other):normal()
            local angle = math.acos(self:dot(other))
            return Quaternion.new(math.cos(angle/2), axis.x * math.sin(angle/2), axis.y * math.sin(angle/2), axis.z * math.sin(angle/2))
        end,
        normal = function(self)
            -- synopsis: normalizes a vector to a unit vector
            -- <vector3>:normal()
            -- returns: vector3

            return self / self:magnitude()
        end,
        iscard = function(self)
            -- synopsis: checks if a vector points in a cardinal direction
            -- <vector3>:iscard()
            -- returns: boolean

            return (self.x ~= 0 or  self.y ~= 0 or  self.z ~= 0) and
                   (
                    (self.x ~= 0 and self.y == 0 and self.z == 0) or
                    (self.x == 0 and self.y ~= 0 and self.z == 0) or
                    (self.x == 0 and self.y == 0 and self.z ~= 0)
                   )
        end,
        isunit = function(self)
            -- synopsis: checks if a vector is a unit vector
            -- <vector3>:isunit()
            -- returns: boolean

            return self == self:normal()
        end,
        midfrom = function(self, vector)
            -- synopsis: gives the midpoint of two vectors
            -- <vector3>:midfrom(vector)
            -- vector: vector3  - the other vector3
            -- returns: vector3

            return (self + vector) / 2
        end,
        lerp = function(self, vector, t)
            -- synopsis: lerps two vectors
            -- <vector3>:lerp(vector, t)
            -- vector: vector3 - end vector
            -- t:      number  - lerp value, 0 to 1
            -- return: vector3

            return self + (vector - self) * t
        end,
        cross = function(a, b)
            -- synopsis: performs cross product on two vector3s
            -- <vector3>:cross(a, b)
            -- a: vector3 - first vector
            -- b: vector3 - second vector
            -- returns: vector3

            return Vector3.new(
                a.y * b.z - a.z * b.y,
                a.x * b.z - a.z * b.x,
                a.x * b.y - a.y * b.x
            )
        end
    }
}

Quaternion = {meta = {}}

function Quaternion.new(w, x, y, z)
    -- synopsis: creates a new quaternion object
    -- Quaternion.new(x, y)
    -- x: number    - x coordinate
    -- y: number    - y coordinate
    -- z: number    - z coordinate
    -- returns: quaternion

    if typeof(w) == "table" then w, x, y, z = w[1], w[2], w[3], w[4] end
    assertlower(w ~= nil, x ~= nil and y ~= nil and z ~= nil, "Quaternion.new expects four arguments")
    assertlower(type(w) == "number", "argument 1 must be a number")
    assertlower(type(x) == "number", "argument 2 must be a number")
    assertlower(type(y) == "number", "argument 3 must be a number")
    assertlower(type(z) == "number", "argument 4 must be a number")
    local quat = {w = w, x = x, y = y, z = z}
    setmetatable(quat, Quaternion.meta)
    return quat
end

function Quaternion.identity() return Quaternion.new(1, 0, 0, 0) end

-- I'm tired of documenting tbh
function Quaternion.fromEuler(pitch, yaw, roll)
    if typeof(pitch) == "vector3" then pitch, yaw, roll = pitch.x, pitch.y, pitch.z end
    if typeof(pitch) == "table" then pitch, yaw, roll = pitch[1], pitch[2], pitch[3] end
    local cx = math.cos(math.rad(pitch) / 2)
    local cy = math.cos(math.rad(yaw) / 2)
    local cz = math.cos(math.rad(roll) / 2)
    local sx = math.sin(math.rad(pitch) / 2)
    local sy = math.sin(math.rad(yaw) / 2)
    local sz = math.sin(math.rad(roll) / 2)

    return Quaternion.new(
        cx * cy * cz + sx * sy * sz,
        sx * cy * cz - cx * sy * sz,
        cx * sy * cz + sx * cy * sz,
        cx * cy * sz - sx * sy * cz
    )
end

function Quaternion.fromAxisAngle(axis, angle)
    angle = math.rad(angle)
    local s = math.sin(angle/2)
    return Quaternion.new(math.cos(angle/2), axis.x * s, axis.y * s, axis.z * s)
end

Quaternion.meta = {
    __type = "quaternion",
    __tostring = function(thing)
        return "{"..thing.w..", "..thing.x..", "..thing.y..", "..thing.z.."}"
    end,
    __concat = function(thing, other)
        return (typeof(thing) == "quaternion" and tostring(thing) or thing)..(typeof(other) == "quaternion" and tostring(other) or other)
    end,
    __eq = function(a, b)
        return a.w == a.w and a.x == b.x and a.y == b.y and a.z == b.z
    end,
    __mul = function(a, b)
        assertlower(typeof(a) == "quaternion" or typeof(a) == "vector3", "attempted to mul a '"..typeof(a).."' with a 'quaternion'")
        assertlower(typeof(b) == "quaternion" or typeof(b) == "vector3", "attempted to mul a 'quaternion' with a '"..typeof(b).."'")
        if typeof(a) == "quaternion" and typeof(b) == "quaternion" then
            return Quaternion.new(
                a.w*b.w - a.x*b.x - a.y*b.y - a.z*b.z,
                a.w*b.x + a.x*b.w + a.y*b.z - a.z*b.y,
                a.w*b.y - a.x*b.z + a.y*b.w + a.z*b.x,
                a.w*b.z + a.x*b.y - a.y*b.x + a.z*b.w
            )
        else
            local qvec = Quaternion.new(0, b.x, b.y, b.z)
            local result = a * qvec * a:inverse()
            return Vector3.new(result.x, result.y, result.z)
        end
    end,
    __index = {
        inverse = function(self)
            local normSq = self.w^2 + self.x^2 + self.y^2 + self.z^2
            return Quaternion.new(
                self.w / normSq,
                -self.x / normSq,
                -self.y / normSq,
                -self.z / normSq
            )
        end,
        slerp = function(self, other, t)
            local ctheta = self.w * other.w + self.x * other.x + self.y * other.y + self.z * other.z
            if ctheta < 0 then
                other = Quaternion.new(-other.w, -other.x, -other.y, -other.z)
                ctheta = -ctheta
            end
            if ctheta > 0.9995 then -- arbitrary
                local w = self.w * (1 - t) + other.w * t
                local x = self.x * (1 - t) + other.x * t
                local y = self.y * (1 - t) + other.y * t
                local z = self.z * (1 - t) + other.z * t
                return Quaternion.new(w, x, y, z):normal()
            end

            local theta = math.acos(ctheta)
            local stheta = math.sin(theta)

            local a = math.sin((1 - t) * theta) / stheta
            local b = math.sin(t * theta) / stheta

            local w = self.w * a + other.w * b
            local x = self.x * a + other.x * b
            local y = self.y * a + other.y * b
            local z = self.z * a + other.z * b

            return Quaternion.new(w, x, y, z)
        end,
        normal = function(self)
            local mag = math.sqrt(self.w^2 + self.x^2 + self.y^2 + self.z^2)
            if mag == 0 then return Quaternion.new(1, 0, 0, 0) end
            return Quaternion.new(
                self.w / mag,
                self.x / mag,
                self.y / mag,
                self.z / mag
            )
        end,
        dot = function(self, other)
            return self.x * other.x + self.y * other.y + self.z * other.z + self.w * other.w
        end
    }
}

Matrix4 = {meta = {}}

function Matrix4.new(...)
    -- synopsis: creates a new matrix4 object
    -- Matrix4.new(...) (you get the idea)
    -- returns: matrix4

    local m = {}
    for i=1, 16 do m[i] = select(i, ...) or 0 end
    setmetatable(m, Matrix4.meta)
    return m
end

function Matrix4.identity()
    return Matrix4.new(
        1, 0, 0, 0,
        0, 1, 0, 0,
        0, 0, 1, 0,
        0, 0, 0, 1
    )
end

function Matrix4.translate(x, y, z)
    if typeof(x) == "vector3" then x, y, z = x.x, x.y, x.z end
    return Matrix4.new(
        1, 0, 0, x,
        0, 1, 0, y,
        0, 0, 1, z,
        0, 0, 0, 1
    )
end

function Matrix4.scale(x, y, z)
    if typeof(x) == "vector3" then x, y, z = x.x, x.y, x.z end
    if not y or not z then y, z = x, x end
    return Matrix4.new(
        x, 0, 0, 0,
        0, y, 0, 0,
        0, 0, z, 0,
        0, 0, 0, 1
    )
end

function Matrix4.fromQuaternion(x, y, z, w)
    if typeof(x) == "quaternion" then x, y, z, w = x.x, x.y, x.z, x.w end
    return Matrix4.new(
        1 - 2*y^2 - 2*z^2, 2*x*y - 2*z*w, 2*x*z + 2*y*w, 0,
        2*x*y + 2*z*w, 1 - 2*x^2 - 2*z^2, 2*y*z - 2*x*w, 0,
        2*x*z - 2*y*w, 2*y*z + 2*x*w, 1 - 2*x^2 - 2*y^2, 0,
        0, 0, 0, 1
    )
end

Matrix4.meta = {
    __type = "matrix4",
    __tostring = function(thing)
        return "{"..table.concat(thing, ", ").."}"
    end,
    __concat = function(thing, other)
        return (typeof(thing) == "matrix4" and tostring(thing) or thing)..(typeof(other) == "matrix4" and tostring(other) or other)
    end,
    __mul = function(a, b)
        assertlower(typeof(a) == "matrix4" or typeof(a) == "number", "attempted to mul a '"..typeof(a).."' with a 'matrix4'")
        assertlower(typeof(b) == "matrix4" or typeof(b) == "number", "attempted to mul a 'matrix4' with a '"..typeof(b).."'")
        if typeof(a) == "number" then a = {a, a, a, a, a, a, a, a, a, a, a, a, a, a, a, a} end -- silly
        if typeof(b) == "number" then b = {b, b, b, b, b, b, b, b, b, b, b, b, b, b, b, b} end
        -- SCARY !!!!
        return Matrix4.new(
            a[1]*b[1] + a[2]*b[5] + a[3]*b[9]  + a[4]*b[13],
            a[1]*b[2] + a[2]*b[6] + a[3]*b[10] + a[4]*b[14],
            a[1]*b[3] + a[2]*b[7] + a[3]*b[11] + a[4]*b[15],
            a[1]*b[4] + a[2]*b[8] + a[3]*b[12] + a[4]*b[16],
            a[5]*b[1] + a[6]*b[5] + a[7]*b[9]  + a[8]*b[13],
            a[5]*b[2] + a[6]*b[6] + a[7]*b[10] + a[8]*b[14],
            a[5]*b[3] + a[6]*b[7] + a[7]*b[11] + a[8]*b[15],
            a[5]*b[4] + a[6]*b[8] + a[7]*b[12] + a[8]*b[16],
            a[9]*b[1] + a[10]*b[5] + a[11]*b[9]  + a[12]*b[13],
            a[9]*b[2] + a[10]*b[6] + a[11]*b[10] + a[12]*b[14],
            a[9]*b[3] + a[10]*b[7] + a[11]*b[11] + a[12]*b[15],
            a[9]*b[4] + a[10]*b[8] + a[11]*b[12] + a[12]*b[16],
            a[13]*b[1] + a[14]*b[5] + a[15]*b[9]  + a[16]*b[13],
            a[13]*b[2] + a[14]*b[6] + a[15]*b[10] + a[16]*b[14],
            a[13]*b[3] + a[14]*b[7] + a[15]*b[11] + a[16]*b[15],
            a[13]*b[4] + a[14]*b[8] + a[15]*b[12] + a[16]*b[16]
        )
    end,
    __index = {} -- empty for now because evil (use multiplication)
}