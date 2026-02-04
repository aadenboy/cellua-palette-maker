require "boiler"
require "keys"
require "vector"
require "cinfo"
local Quanta = require("quanta")

love.graphics.setDefaultFilter("nearest")
local tex = {
	nonexistant = {
		image = love.graphics.newImage("textures/nonexistant.png"),
		data = love.image.newImageData("textures/nonexistant.png")
	}
}
function gettex(a) return (tex[a] or tex.nonexistant).image end
function getraw(a) return (tex[a] or tex.nonexistant).data end

function luma(r, g, b)
	if type(r) == "table" then r, g, b = r[1], r[2], r[3] end
	return 0.2126 * r + 0.7152 * g + 0.0722 * b
end
function inside(pos, size)
    return math.inside(mouse.x, pos.x, pos.x + size.x) and math.inside(mouse.y, pos.y, pos.y + size.y)
end
function key(...) return table.concat({...}, ",") end
local listcur = 0
local catcur = 0
local cellcur = nil

local palettes = {}
local highlightShader = love.graphics.newShader([[
	uniform vec3 target;
    uniform int mode;
	uniform vec2 offset;

    vec4 effect(vec4 color, Image tex, vec2 tpos, vec2 spos) {
		float alpha = 0.0;
		spos += offset;
		vec4 tcol = Texel(tex, tpos);
		if (distance(tcol.rgb, target.rgb) < 0.0001) {
			if (mode == 0) {
				alpha = mod(spos.x - floor(spos.y / 10.0) * 10.0, 20.0) < 10.0 ? 0.5 : 0.0;
			}
			else if (mode == 1) {
				alpha = mod(spos.x - spos.y, 20.0) < 10.0 ? 0.5 : 0.0;
			}
			else if (mode == 2) {
				float dir = mod(spos.x, 20.0) < 10.0 ? 1.0 : -1.0;
				float lower = dir == 1.0 ? 0.5 : 0.0;
				float higher = dir == 1.0 ? 0.0 : 0.5;
				alpha = mod(spos.y + mod(spos.x, 10.0) * dir, 20.0) < 10.0 ? lower: higher;
			}
			else if (mode == 3) {
				alpha = mod(spos.x, 20.0) < 10.0 ? 0.5 : 0.0;
			}
		}
		return vec4(0, 0, 0, alpha);
    }
]])

function contrast(r, g, b, a)
    if not g and r then
        a = r
        r, g, b = love.graphics.getColor()
    end
    local d = 0
    local luminance = (0.299 * r + 0.587 * g + 0.114 * b)
    local shade = 1 - math.round(luminance)
    return shade, shade, shade, a
end

local t, ldt = 0, 0
local lastcells = ""

local queue = {}
local csin  = love.thread.getChannel("stream-in")
local csout = love.thread.getChannel("stream-out")
local lthread = love.thread.newThread([[
    image = require "love.image"
    local csin  = love.thread.getChannel("stream-in")
    local csout = love.thread.getChannel("stream-out")
    local jobs = {}
    
    while true do
        local texes = #jobs == 0 and csin:demand() or csin:pop() -- to not kill the cpu
        jobs[#jobs+1] = texes

        if jobs[1] then
            local job = jobs[1][1]
            if job then
                local data
                pcall(function()
                    data = image.newImageData("textures/"..job.val..".png")
                end)
                if data then csout:push{key = job.key, val = data} end
                table.remove(jobs[1], 1)
            else table.remove(jobs, 1) end
        end
    end
]])
lthread:start()

function NewTex(val,key)
    if tex[key] then tex[key]:release() end
	table.insert(queue, {key = key, val = val})
end

function MakeTextures()
	NewTex("bg",0)
	NewTex("wall",1)
	NewTex("mover",2)
	NewTex("generator",3)
	NewTex("push",4)
	NewTex("slide",5)
	NewTex("onedirectional",6)
	NewTex("twodirectional",7)
	NewTex("threedirectional",8)
	NewTex("rotator_cw",9)
	NewTex("rotator_ccw",10)
	NewTex("rotator_180",11)
	NewTex("trash",12)
	NewTex("enemy",13)
	NewTex("puller",14)
	NewTex("mirror",15)
	NewTex("diverger",16)
	NewTex("redirector",17)
	NewTex("gear_cw",18)
	NewTex("gear_ccw",19)
	NewTex("ungeneratable",20)
	NewTex("repulsor",21)
	NewTex("weight",22)
	NewTex("crossgenerator",23)
	NewTex("strongenemy",24)
	NewTex("freezer",25)
	NewTex("cwgenerator",26)
	NewTex("ccwgenerator",27)
	NewTex("advancer",28)
	NewTex("impulsor",29)
	NewTex("flipper",30)
	NewTex("bidiverger",31)
	NewTex("gate_or",32)
	NewTex("gate_and",33)
	NewTex("gate_xor",34)
	NewTex("gate_nor",35)
	NewTex("gate_nand",36)
	NewTex("gate_xnor",37)
	NewTex("straightdiverger",38)
	NewTex("crossdiverger",39)
	NewTex("twistgenerator",40)
	NewTex("ghost",41)
	NewTex("bias",42)
	NewTex("shield",43)
	NewTex("intaker",44)
	NewTex("replicator",45)
	NewTex("crossreplicator",46)
	NewTex("fungal",47)
	NewTex("forker",48)
	NewTex("triforker",49)
	NewTex("superrepulsor",50)
	NewTex("demolisher",51)
	NewTex("opposition",52)
	NewTex("crossopposition",53)
	NewTex("slideopposition",54)
	NewTex("supergenerator",55)
	NewTex("crossmirror",56)
	NewTex("birotator",57)
	NewTex("driller",58)
	NewTex("auger",59)
	NewTex("corkscrew",60)
	NewTex("bringer",61)
	NewTex("outdirector",62)
	NewTex("indirector",63)
	NewTex("cw-director",64)
	NewTex("ccw-director",65)
	NewTex("semirotator_cw",66)
	NewTex("semirotator_ccw",67)
	NewTex("semirotator_180",68)
	NewTex("toughslide",69)
	NewTex("pararotator",70)
	NewTex("grabber",71)
	NewTex("heaver",72)
	NewTex("lugger",73)
	NewTex("hoister",74)
	NewTex("raker",75)
	NewTex("borer",76)
	NewTex("carrier",77)
	NewTex("omnipower",78)
	NewTex("ice",79)
	NewTex("octomirror",80)
	NewTex("grapulsor_cw",81)
	NewTex("grapulsor_ccw",82)
	NewTex("bivalvediverger",83)	--these come before the normal valves because i had ideas here that didnt work out and i didnt wanna shift more ids so i just replaced them
	NewTex("paravalvediverger_cw",84)
	NewTex("paravalvediverger_ccw",85)
	NewTex("bivalvedisplacer",86)
	NewTex("paravalvedisplacer_cw",87)
	NewTex("paravalvedisplacer_ccw",88)
	NewTex("semiflipper_h",89)
	NewTex("semiflipper_v",90)
	NewTex("displacer",91)
	NewTex("bidisplacer",92)
	NewTex("valvediverger_cw",93)
	NewTex("valvediverger_ccw",94)
	NewTex("valvedisplacer_cw",95)
	NewTex("valvedisplacer_ccw",96)
	NewTex("cwforker",97)
	NewTex("ccwforker",98)
	NewTex("divider",99)
	NewTex("tridivider",100)
	NewTex("cwdivider",101)
	NewTex("ccwdivider",102)
	NewTex("conditional",103)
	NewTex("antiweight",104)
	NewTex("transmitter",105)
	NewTex("shifter",106)
	NewTex("crossshifter",107)
	NewTex("minigear_cw",108)
	NewTex("minigear_ccw",109)
	NewTex("cwcloner",110)
	NewTex("ccwcloner",111)
	NewTex("locker",112)
	NewTex("redirectgenerator",113)
	NewTex("nudger",114)
	NewTex("slicer",115)
	NewTex("marker",116)
	NewTex("marker_X",117)
	NewTex("marker_warn",118)
	NewTex("marker_check",119)
	NewTex("marker_question",120)
	NewTex("marker_arrow",121)
	NewTex("marker_darrow",122)
	NewTex("crimson",123)
	NewTex("warped",124)
	NewTex("corruption",125)
	NewTex("hallow",126)
	NewTex("cancer",127)
	NewTex("bacteria",128)
	NewTex("bioweapon",129)
	NewTex("prion",130)
	NewTex("greygoo",131)
	NewTex("virus",132)
	NewTex("tumor",133)
	NewTex("infection",134)
	NewTex("pathogen",135)
	NewTex("pushclamper",136)
	NewTex("pullclamper",137)
	NewTex("grabclamper",138)
	NewTex("swapclamper",139)
	NewTex("toughtwodirectional",140)
	NewTex("megademolisher",141)
	NewTex("resistance",142)
	NewTex("tentative",143)
	NewTex("restrictor",144)
	NewTex("megashield",145)
	NewTex("timewarper",146)
	NewTex("timegenerator",147)
	NewTex("crosstimewarper",148)
	NewTex("life",149)
	NewTex("spinnercw",150)
	NewTex("spinnerccw",151)
	NewTex("spinner180",152)
	NewTex("key",153)
	NewTex("door",154)
	NewTex("crossintaker",155)
	NewTex("magnet",156)
	NewTex("toughonedirectional",157)
	NewTex("toughthreedirectional",158)
	NewTex("toughpush",159)
	NewTex("missile",160)
	NewTex("lifemissile",161)
	NewTex("staller",162)
	NewTex("bulkenemy",163)
	NewTex("swivelenemy",164)
	NewTex("storage",165)
	NewTex("memory",166)
	NewTex("trigenerator",167)
	NewTex("bigenerator",168)
	NewTex("cwdigenerator",169)
	NewTex("ccwdigenerator",170)
	NewTex("tricloner",171)
	NewTex("bicloner",172)
	NewTex("cwdicloner",173)
	NewTex("ccwdicloner",174)
	NewTex("transporter",175)
	NewTex("tainter",176)
	NewTex("superreplicator",177)
	NewTex("scissor",178)
	NewTex("triscissor",179)
	NewTex("multiplier",180)
	NewTex("trimultiplier",181)
	NewTex("cwscissor",182)
	NewTex("ccwscissor",183)
	NewTex("cwmultiplier",184)
	NewTex("ccwmultiplier",185)
	NewTex("spooner",186)
	NewTex("trispooner",187)
	NewTex("cwspooner",188)
	NewTex("ccwspooner",189)
	NewTex("compounder",190)
	NewTex("tricompounder",191)
	NewTex("cwcompounder",192)
	NewTex("ccwcompounder",193)
	NewTex("gate_imply",194)
	NewTex("gate_conimply",195)
	NewTex("gate_nimply",196)
	NewTex("gate_connimply",197)
	NewTex("converter",198)
	NewTex("truemover",199)
	NewTex("truepuller",200)
	NewTex("truedriller",201)
	NewTex("truemirror",202)
	NewTex("truegear_cw",203)
	NewTex("truegear_ccw",204)
	NewTex("phantom",205)
	NewTex("lluea/move",206)
	NewTex("bar",207)
	NewTex("diodediverger",208)
	NewTex("crossdiodediverger",209)
	NewTex("twistdiverger",210)
	NewTex("glunkisource",211)
	NewTex("glunki",212)
	NewTex("toughmover",213)
	NewTex("spiritpush",214)
	NewTex("spiritslide",215)
	NewTex("spiritonedirectional",216)
	NewTex("spirittwodirectional",217)
	NewTex("spiritthreedirectional",218)
	NewTex("superacid",219)
	NewTex("acid",220)
	NewTex("portal",221)
	NewTex("timerepulsor",222)
	NewTex("coin",223)
	NewTex("coindiverger",224)
	NewTex("toughtrash",225)
	NewTex("semitrash",226)
	NewTex("conveyorgrapulsor",227)
	NewTex("crossconveyorgrapulsor",228)
	NewTex("constructor",229)
	NewTex("coinextractor",230)
	NewTex("silicon",231)
	NewTex("gravitizer",232)
	NewTex("filter",233)
	NewTex("rfire",234)
	NewTex("creator",235)
	NewTex("transformer",237)
	NewTex("crosstransformer",238)
	NewTex("player",239)
	NewTex("fire",240)
	NewTex("megafire",241)
	NewTex("fireball",242)
	NewTex("megafireball",243)
	NewTex("superenemy",244)
	NewTex("megarotator_cw",245)
	NewTex("megarotator_ccw",246)
	NewTex("megarotator_180",247)
	NewTex("superimpulsor",248)
	NewTex("semisilicon",249)
	NewTex("biintaker",250)
	NewTex("tetraintaker",251)
	NewTex("slime",252)
	NewTex("scissorclamper",253)
	NewTex("cwshifter",254)
	NewTex("ccwshifter",255)
	NewTex("bishifter",256)
	NewTex("trishifter",257)
	NewTex("ccwdishifter",258)
	NewTex("cwdishifter",259)
	NewTex("cwrelocator",260)
	NewTex("ccwrelocator",261)
	NewTex("birelocator",262)
	NewTex("trirelocator",263)
	NewTex("ccwdirelocator",264)
	NewTex("cwdirelocator",265)
	NewTex("degravitizer",266)
	NewTex("transmutator",267)
	NewTex("crosstransmutator",268)
	NewTex("crasher",269)
	NewTex("tugger",270)
	NewTex("yanker",271)
	NewTex("lifter",272)
	NewTex("hauler",273)
	NewTex("dragger",274)
	NewTex("mincer",275)
	NewTex("cutter",276)
	NewTex("screwdriver",277)
	NewTex("piercer",278)
	NewTex("slasher",279)
	NewTex("chiseler",280)
	NewTex("lacerator",281)
	NewTex("carver",282)
	NewTex("apeiropower",283)
	NewTex("supermover",284)
	NewTex("thawer",285)
	NewTex("megafreezer",286)
	NewTex("semifreezer",287)
	NewTex("fragileplayer",288)
	NewTex("pullplayer",289)
	NewTex("grabplayer",290)
	NewTex("drillplayer",291)
	NewTex("nudgeplayer",292)
	NewTex("fragilepullplayer",293)
	NewTex("fragilegrabplayer",294)
	NewTex("fragiledrillplayer",295)
	NewTex("fragilenudgeplayer",296)
	NewTex("sliceplayer",297)
	NewTex("fragilesliceplayer",298)
	NewTex("quantumenemy",299)
	NewTex("trashdiode",300)
	NewTex("brokengenerator",301)
	NewTex("brokenreplicator",302)
	NewTex("remover",303)
	NewTex("brokenmover",304)
	NewTex("brokenpuller",305)
	NewTex("termite_cw",306)
	NewTex("termite_ccw",307)
	NewTex("minishield",308)
	NewTex("microshield",309)
	NewTex("immobilizer",310)
	NewTex("inclusiveadvancer",311)
	NewTex("balloon",312)
	NewTex("supermirror",313)
	NewTex("crosssupermirror",314)
	NewTex("diagonalmirror",315)
	NewTex("crossdiagonalmirror",316)
	NewTex("triintaker",317)
	NewTex("sentry",318)
	NewTex("seeker",319) 
	NewTex("turret",320)
	NewTex("decoy",321)
	NewTex("cog_cw",322)
	NewTex("cog_ccw",323)
	NewTex("minicog_cw",324)
	NewTex("minicog_ccw",325)
	NewTex("junk",326)
	NewTex("builder",327)
	NewTex("crossbuilder",328)
	NewTex("cwbuilder",329)
	NewTex("ccwbuilder",330)
	NewTex("bibuilder",331)
	NewTex("tribuilder",332)
	NewTex("cwdibuilder",333)
	NewTex("ccwdibuilder",334)
	NewTex("cwsmith",335)
	NewTex("ccwsmith",336)
	NewTex("bismith",337)
	NewTex("trismith",338)
	NewTex("cwdismith",339)
	NewTex("ccwdismith",340)
	NewTex("memoryreplicator",341)
	NewTex("physicalgenerator",342)
	NewTex("physicalreplicator",343)
	NewTex("chainsaw_cw",344)
	NewTex("chainsaw_ccw",345)
	NewTex("repulsemover",346)
	NewTex("jumptrash",347)
	NewTex("squishtrash",348)
	NewTex("jumpphantom",349)
	NewTex("squishphantom",350)
	NewTex("omnicell",351)
	NewTex("adjustablemover",352)
	NewTex("adjustablepuller",353)
	NewTex("adjustablegrabber",354)
	NewTex("adjustabledriller",355)
	NewTex("adjustableslicer",356)
	NewTex("adjustablenudger",357)
	NewTex("strongmissile",358)
	NewTex("supermissile",359)
	NewTex("explosiveenemy",360)
	NewTex("megaexplosiveenemy",361)
	NewTex("collider",362)
	NewTex("paragenerator",363)
	NewTex("tetragenerator",364)
	NewTex("stronggenerator",365)
	NewTex("weakgenerator",366)
	NewTex("explosivemissile",367)
	NewTex("megaexplosivemissile",368)
	NewTex("vine",369)
	NewTex("deadvine",370)
	NewTex("delta",371)
	NewTex("deaddelta",372)
	NewTex("toxic",373)
	NewTex("deadtoxic",374)
	NewTex("chorus",375)
	NewTex("deadchorus",376)
	NewTex("gamma",377)
	NewTex("deadgamma",378)
	NewTex("poison",379)
	NewTex("deadpoison",380)
	NewTex("slope",381)
	NewTex("cwslope",382)
	NewTex("ccwslope",383)
	NewTex("parabole",384)
	NewTex("biparabole",385)
	NewTex("arc",386)
	NewTex("biarc",387)
	NewTex("cwparabole",388)
	NewTex("ccwparabole",389)
	NewTex("stair",390)
	NewTex("cwstair",391)
	NewTex("ccwstair",392)
	NewTex("backgenerator",393)
	NewTex("backreplicator",394)
	NewTex("physicalbackgenerator",395)
	NewTex("physicalbackreplicator",396)
	NewTex("bireplicator",397)
	NewTex("trireplicator",398)
	NewTex("tetrareplicator",399)
	NewTex("strongheaver",400)
	NewTex("inversion",401)
	NewTex("spring",402)
	NewTex("crystal",403)
	NewTex("semicrystal",404)
	NewTex("quasicrystal",405)
	NewTex("hemicrystal",406)
	NewTex("henacrystal",407)
	NewTex("semirepulsor",408)
	NewTex("quasirepulsor",409)
	NewTex("hemirepulsor",410)
	NewTex("henarepulsor",411)
	NewTex("recursor",412)
	NewTex("semiimpulsor",413)
	NewTex("quasiimpulsor",414)
	NewTex("hemiimpulsor",415)
	NewTex("henaimpulsor",416)
	NewTex("fan",417)
	NewTex("semifan",418)
	NewTex("quasifan",419)
	NewTex("hemifan",420)
	NewTex("henafan",421)
	NewTex("lockpick",422)
	NewTex("superalkali",423)
	NewTex("graviton",424)
	NewTex("tetramidas",425)
	NewTex("tetradirectionalmidas",426)
	NewTex("directionalcreator",427)
	NewTex("wrap",428)
	NewTex("cwdiverger",429)
	NewTex("ccwdiverger",430)
	NewTex("cwdisplacer",431)
	NewTex("ccwdisplacer",432)
	NewTex("divalvediverger",433)
	NewTex("divalvedisplacer",434)
	NewTex("superfan",435)
	NewTex("dumpster",436)
	NewTex("crossdumpster",437)
	NewTex("dodgetrash",438)
	NewTex("dodgephantom",439)
	NewTex("evadetrash",440)
	NewTex("evadephantom",441)
	NewTex("superrotator_cw",442)
	NewTex("superrotator_ccw",443)
	NewTex("superrotator_180",444)
	NewTex("reflector",445)
	NewTex("crossreflector",446)
	NewTex("anchor",447)
	NewTex("hypergenerator",448)
	NewTex("gear_180",449)
	NewTex("minigear_180",450)
	NewTex("cog_180",451)
	NewTex("minicog_180",452)
	NewTex("friendlysentry",453)
	NewTex("friendlyseeker",454)
	NewTex("friendlyturret",455)
	NewTex("friendlymissile",456) 
	NewTex("crosssupergenerator",457)
	NewTex("cwsupergenerator",458)
	NewTex("ccwsupergenerator",459)
	NewTex("cwsupercloner",460)
	NewTex("ccwsupercloner",461)
	NewTex("pin",462)
	NewTex("directionaltrash",463)
	NewTex("pull_extension",464)
	NewTex("sapper",465)
	NewTex("push_extension",466)
	NewTex("megasapper",467)
	NewTex("minisapper",468)
	NewTex("fastgear_cw",469)
	NewTex("fastgear_ccw",470)
	NewTex("fastcog_cw",471)
	NewTex("fastcog_ccw",472)
	NewTex("fastergear_cw",473)
	NewTex("fastergear_ccw",474)
	NewTex("fastercog_cw",475)
	NewTex("fastercog_ccw",476)
	NewTex("grab_extension",477)
	NewTex("megamirror",478)
	NewTex("megareflector",479)
	NewTex("superreflector",480)
	NewTex("crosssuperreflector",481)
	NewTex("skewgear_cw",482)
	NewTex("skewgear_ccw",483)
	NewTex("skewgear_180",484)
	NewTex("skewcog_cw",485)
	NewTex("skewcog_ccw",486)
	NewTex("skewcog_180",487)
	for i=0,11 do
		NewTex("rotatordiverger/"..i,"rotatordiverger"..i)
	end
	NewTex("bimirror",489)
	NewTex("dimirror",490)
	NewTex("trimirror",491)
	NewTex("termirror",492)
	NewTex("amethyst",493)
	NewTex("semiamethyst",494)
	NewTex("quasiamethyst",495)
	NewTex("hemiamethyst",496)
	NewTex("henaamethyst",497)
	NewTex("diagonalcrystal",498)
	NewTex("diagonalsemicrystal",499)
	for i=1,8 do
		NewTex("confetti/confetti_"..i,"confetti"..i)
	end
	NewTex("diagonalquasicrystal",501)
	NewTex("diagonalhemicrystal",502)
	NewTex("diagonalhenacrystal",503)
	NewTex("octocrystal",504)
	NewTex("cwtransformer",505)
	NewTex("ccwtransformer",506)
	NewTex("cwtransfigurer",507)
	NewTex("ccwtransfigurer",508)
	NewTex("cwtransmutator",509)
	NewTex("ccwtransmutator",510)
	NewTex("cwtransmogrifier",511)
	NewTex("ccwtransmogrifier",512)
	NewTex("crosssuperreplicator",513)
	NewTex("bisuperreplicator",514)
	NewTex("trisuperreplicator",515)
	NewTex("tetrasuperreplicator",516)
	NewTex("superintaker",517)
	NewTex("supercrossintaker",518)
	NewTex("superbiintaker",519)
	NewTex("supertriintaker",520)
	NewTex("supertetraintaker",521)
	NewTex("perpetualrotator_cw",522)
	NewTex("perpetualrotator_ccw",523)
	NewTex("perpetualrotator_180",524)
	NewTex("perpetualrotator_stop",525)
	NewTex("maker",526)
	NewTex("crossmaker",527)
	NewTex("bimaker",528)
	NewTex("trimaker",529)
	NewTex("tetramaker",530)
	NewTex("directionalcrossmaker",531)
	NewTex("directionalbimaker",532)
	NewTex("directionaltrimaker",533)
	NewTex("directionaltetramaker",534)
	NewTex("perpetualflipper",535)
	NewTex("bitransformer",536)
	NewTex("tritransformer",537)
	NewTex("cwditransformer",538)
	NewTex("ccwditransformer",539)
	NewTex("bitransfigurer",540)
	NewTex("tritransfigurer",541)
	NewTex("cwditransfigurer",542)
	NewTex("ccwditransfigurer",543)
	NewTex("bitransmutator",544)
	NewTex("tritransmutator",545)
	NewTex("cwditransmutator",546)
	NewTex("ccwditransmutator",547)
	NewTex("bitransmogrifier",548)
	NewTex("tritransmogrifier",549)
	NewTex("cwditransmogrifier",550)
	NewTex("ccwditransmogrifier",551)
	NewTex("apeirocell",552)
	NewTex("oneway_wall",553)
	NewTex("crossway_wall",554)
	NewTex("biway_wall",555)
	NewTex("triway_wall",556)
	NewTex("tetraway_wall",557)
	NewTex("oneway_trash",558)
	NewTex("crossway_trash",559)
	NewTex("biway_trash",560)
	NewTex("triway_trash",561)
	NewTex("tetraway_trash",562)
	NewTex("switch_off",563)
	NewTex("switch_on","switch_on")
	NewTex("switch_door",564)
	NewTex("switch_gate",565)
	NewTex("regenerativestaller",566)
	NewTex("brokenstaller","brokenstaller")
	NewTex("customlife",567)
	NewTex("deadcustomlife",568)
	NewTex("orientator",569)
	NewTex("crossorientator",570)
	NewTex("cworientator",571)
	NewTex("ccworientator",572)
	NewTex("biorientator",573)
	NewTex("triorientator",574)
	NewTex("cwdiorientator",575)
	NewTex("ccwdiorientator",576)
	NewTex("cwaligner",577)
	NewTex("ccwaligner",578)
	NewTex("bialigner",579)
	NewTex("trialigner",580)
	NewTex("cwdialigner",581)
	NewTex("ccwdialigner",582)
	NewTex("wirelesstransmitter",583)
	NewTex("superkey",584)
	NewTex("cwturner",585)
	NewTex("ccwturner",586)
	NewTex("180turner",587)
	NewTex("rotatablegravitizer",588)
	NewTex("strongsentry",589)
	NewTex("supersentry",590)
	NewTex("explosivesentry",591)
	NewTex("megaexplosivesentry",592)
	NewTex("friendlystrongsentry",593)
	NewTex("friendlysupersentry",594)
	NewTex("friendlyexplosivesentry",595)
	NewTex("friendlymegaexplosivesentry",596)
	NewTex("friendlystrongmissile",597)
	NewTex("friendlysupermissile",598)
	NewTex("friendlyexplosivemissile",599)
	NewTex("friendlymegaexplosivemissile",600)
	NewTex("antifilter",601)
	NewTex("skewfire",602)
	NewTex("skewfireball",603)
	NewTex("customLtL",604)
	NewTex("deadcustomLtL",605)
	NewTex("bisupergenerator",606)
	NewTex("trisupergenerator",607)
	NewTex("cwdisupergenerator",608)
	NewTex("ccwdisupergenerator",609)
	NewTex("bisupercloner",610)
	NewTex("trisupercloner",611)
	NewTex("cwdisupercloner",612)
	NewTex("ccwdisupercloner",613)
	NewTex("platformerplayer",614)
	NewTex("bitimewarper",615)
	NewTex("tritimewarper",616)
	NewTex("tetratimewarper",617)
	NewTex("brokenpush",618)
	NewTex("armorer",619)
	NewTex("brokenslide",620)
	NewTex("brokenonedirectional",621)
	NewTex("brokentwodirectional",622)
	NewTex("brokenthreedirectional",623)
	NewTex("rutzice",624)
	NewTex("cwcycler",625)
	NewTex("ccwcycler",626)
	NewTex("cwcrosscycler",627)
	NewTex("ccwcrosscycler",628)
	NewTex("curvedmirror",629)
	NewTex("bicurvedmirror",630)
	NewTex("constrictor",631)
	NewTex("cwbicycler",632)
	NewTex("ccwbicycler",633)
	NewTex("cwtricycler",634)
	NewTex("ccwtricycler",635)
	NewTex("cwtetracycler",636)
	NewTex("ccwtetracycler",637)
	NewTex("impeder",638)
	NewTex("restrainer",639)
	NewTex("megaflipper",640)
	NewTex("superflipper",641)
	NewTex("paracycler",642)
	NewTex("monogeneratable",643)
	NewTex("x-generatable",644)
	NewTex("metageneratable",645)
	NewTex("snipergenerator",646)
	NewTex("semislime",647)
	NewTex("quasislime",648)
	NewTex("honey",649)
	NewTex("semihoney",650)
	NewTex("quasihoney",651)
	NewTex("convertgenerator",652)
	NewTex("convertshifter",653)
	NewTex("diagonalflipper",654)
	NewTex("semidiagonalflipper_h",655)
	NewTex("semidiagonalflipper_v",656)
	NewTex("tricurvedmirror",657)
	NewTex("diagonalreflector",658)
	NewTex("crossdiagonalreflector",659)
	NewTex("octoreflector",660)
	NewTex("bireflector",661)
	NewTex("direflector",662)
	NewTex("trireflector",663)
	NewTex("terreflector",664)
	NewTex("physicalshifter",665)
	NewTex("physicalbackshifter",666)
	NewTex("backshifter",667)
	NewTex("adjustableweight",668)
	NewTex("adjustableresistance",669)
	NewTex("phantomdemolisher",670)
	NewTex("phantommegademolisher",671)
	NewTex("chainsaw_180",672)
	NewTex("physicalsupergenerator",673)
	NewTex("physicalsuperbackgenerator",674)
	NewTex("superbackgenerator",675)
	NewTex("physicalsuperreplicator",676)
	NewTex("physicalsuperbackreplicator",677)
	NewTex("superbackreplicator",678)
	NewTex("twistshifter",679)
	NewTex("marker_exclamation",680)
	NewTex("marker_stop",681)
	NewTex("marker_like",682)
	NewTex("marker_dislike",683)
	NewTex("ceiling",684)
	NewTex("ghostceiling",686)
	NewTex("trashceiling",688)
	NewTex("phantomceiling",690)
	NewTex("pushceiling",692)
	NewTex("attacktrash",694)
	NewTex("attackphantom",695)
	NewTex("unpushable",696)
	NewTex("unpullable",697)
	NewTex("ungrabbable",698)
	NewTex("unswappable",699)
	NewTex("bendmover",700)
	NewTex("bendgenerator",701)
	NewTex("flipflopdiverger",702)
	NewTex("flipflopdisplacer",703)
	NewTex("trailer",704)
	NewTex("togglekey",705)
	NewTex("toggledoor",706)
	NewTex("togglegate",707)
	NewTex("label",708)
	NewTex("flipspinner",709)
	NewTex("diagonalflipspinner",710)
	NewTex("flipturner",711)
	NewTex("diagonalflipturner",712)
	NewTex("diagonalmegaflipper",713)
	NewTex("diagonalsuperflipper",714)
	NewTex("diagonalperpetualflipper",715)
	NewTex("supersquishacid",716)
	NewTex("squishacid",717)
	NewTex("rowmover",718)
	NewTex("rowpuller",719)
	NewTex("rowadvancer",720)
	NewTex("semisuperrepulsor",721)
	NewTex("quasisuperrepulsor",722)
	NewTex("hemisuperrepulsor",723)
	NewTex("henasuperrepulsor",724)
	NewTex("semisuperfan",725)
	NewTex("quasisuperfan",726)
	NewTex("hemisuperfan",727)
	NewTex("henasuperfan",728)
	NewTex("semisuperimpulsor",729)
	NewTex("quasisuperimpulsor",730)
	NewTex("hemisuperimpulsor",731)
	NewTex("henasuperimpulsor",732)
	NewTex("bulktrash",733)
	NewTex("bulkphantom",734)
	NewTex("chainsaw_blade",735)
	NewTex("petrifier",736)
	NewTex("midas",737)
	NewTex("crossmidas",738)
	NewTex("bimidas",739)
	NewTex("trimidas",740)
	NewTex("megaredirector",741)
	NewTex("crossdirectionalmidas",742)
	NewTex("bidirectionalmidas",743)
	NewTex("tridirectionalmidas",744)
	NewTex("painter",745)
	NewTex("antiwrap",746)
	NewTex("warp",747)
	NewTex("crosswarp",748)
	NewTex("cwphysicalgenerator",749)
	NewTex("ccwphysicalgenerator",750)
	NewTex("cwphysicalcloner",751)
	NewTex("ccwphysicalcloner",752)
	NewTex("cwphysicalbackgenerator",753)
	NewTex("ccwphysicalbackgenerator",754)
	NewTex("cwphysicalbackcloner",755)
	NewTex("ccwphysicalbackcloner",756)
	NewTex("cwbackgenerator",757)
	NewTex("ccwbackgenerator",758)
	NewTex("cwbackcloner",759)
	NewTex("ccwbackcloner",760)
	NewTex("memorytransformer",761)
	NewTex("memorytransmutator",762)
	NewTex("rowrepulsor",763)
	NewTex("semirowrepulsor",764)
	NewTex("quasirowrepulsor",765)
	NewTex("hemirowrepulsor",766)
	NewTex("henarowrepulsor",767)
	NewTex("ally",768)
	NewTex("supercwphysicalgenerator",769)
	NewTex("superccwphysicalgenerator",770)
	NewTex("supercwphysicalcloner",771)
	NewTex("superccwphysicalcloner",772)
	NewTex("supercwphysicalbackgenerator",773)
	NewTex("superccwphysicalbackgenerator",774)
	NewTex("supercwphysicalbackcloner",775)
	NewTex("superccwphysicalbackcloner",776)
	NewTex("supercwbackgenerator",777)
	NewTex("superccwbackgenerator",778)
	NewTex("supercwbackcloner",779)
	NewTex("superccwbackcloner",780)
	NewTex("seizer",781)
	NewTex("biforker",782)
	NewTex("bidivider",783)
	NewTex("paraforker",784)
	NewTex("paradivider",785)
	NewTex("cwneutrino",786)
	NewTex("ccwneutrino",787)
	NewTex("hemislime",788)
	NewTex("henaslime",789)
	NewTex("hemihoney",790)
	NewTex("henahoney",791)
	NewTex("strongseeker",792)
	NewTex("superseeker",793)
	NewTex("explosiveseeker",794)
	NewTex("megaexplosiveseeker",795)
	NewTex("strongturret",796)
	NewTex("superturret",797)
	NewTex("explosiveturret",798)
	NewTex("megaexplosiveturret",799)
	NewTex("friendlystrongseeker",800)
	NewTex("friendlysuperseeker",801)
	NewTex("friendlyexplosiveseeker",802)
	NewTex("friendlymegaexplosiveseeker",803)
	NewTex("friendlystrongturret",804)
	NewTex("friendlysuperturret",805)
	NewTex("friendlyexplosiveturret",806)
	NewTex("friendlymegaexplosiveturret",807)
	NewTex("distortion",808)
	NewTex("rust",809)
	NewTex("algae",810)
	NewTex("alteration",811)
	NewTex("silvergoo",812)
	NewTex("mold",813)
	NewTex("chainsaw_still",814)
	NewTex("spikes",815)
	NewTex("centerspike",816)
	NewTex("singlespike",817)
	NewTex("laser_off",818)
	NewTex("laser",819)
	NewTex("stapler",820)
	NewTex("dispenser",821)
	NewTex("dropoff",822)
	NewTex("dropper",823)
	NewTex("settlecompel",824)
	NewTex("motocompel",825)
	NewTex("decompel",826)
	NewTex("angryenemy",827)
	NewTex("megaangryenemy",828)
	NewTex("advancerplayer",829)
	NewTex("fragileadvancerplayer",830)
	NewTex("cracker",831)
	NewTex("superspring",832)
	NewTex("supertimewarper",833)
	NewTex("supercrosstimewarper",834)
	NewTex("superbitimewarper",835)
	NewTex("supertritimewarper",836)
	NewTex("supertetratimewarper",837)
	NewTex("angrysuperenemy",838)
	NewTex("megaangrysuperenemy",839)
	NewTex("superpush",840)
	NewTex("superslide",841)
	NewTex("superonedirectional",842)
	NewTex("supertwodirectional",843)
	NewTex("superthreedirectional",844)
	NewTex("armedplayer",845)
	NewTex("spy",846)
	NewTex("snipershifter",847)
	NewTex("jumpdemolisher",848)
	NewTex("jumpmegademolisher",849)
	NewTex("dodgedemolisher",850)
	NewTex("dodgemegademolisher",851)
	NewTex("evadedemolisher",852)
	NewTex("evademegademolisher",853)
	NewTex("attackdemolisher",854)
	NewTex("attackmegademolisher",855)
	NewTex("directionalphantom",856)
	NewTex("directionaldemolisher",857)
	NewTex("directionalmegademolisher",858)
	NewTex("squishdemolisher",859)
	NewTex("squishmegademolisher",860)
	NewTex("bulkdemolisher",861)
	NewTex("bulkmegademolisher",862)
	NewTex("alkali",863)
	NewTex("supersquishalkali",864)
	NewTex("squishalkali",865)
	NewTex("crossphysicalreplicator",866)
	NewTex("crossphysicalbackreplicator",867)
	NewTex("crossbackreplicator",868)
	NewTex("physicalbireplicator",869)
	NewTex("physicalbibackreplicator",870)
	NewTex("bibackreplicator",871)
	NewTex("physicaltrireplicator",872)
	NewTex("physicaltribackreplicator",873)
	NewTex("tribackreplicator",874)
	NewTex("physicaltetrareplicator",875)
	NewTex("physicaltetrabackreplicator",876)
	NewTex("tetrabackreplicator",877)
	NewTex("supercrossphysicalreplicator",878)
	NewTex("supercrossphysicalbackreplicator",879)
	NewTex("supercrossbackreplicator",880)
	NewTex("superphysicalbireplicator",881)
	NewTex("superphysicalbibackreplicator",882)
	NewTex("superbibackreplicator",883)
	NewTex("superphysicaltrireplicator",884)
	NewTex("superphysicaltribackreplicator",885)
	NewTex("supertribackreplicator",886)
	NewTex("superphysicaltetrareplicator",887)
	NewTex("superphysicaltetrabackreplicator",888)
	NewTex("supertetrabackreplicator",889)
	NewTex("physicaltrash",890)
	NewTex("physicalphantom",891)
	NewTex("dextrophysicaltrash",892)
	NewTex("dextrophysicalphantom",893)
	NewTex("levophysicaltrash",894)
	NewTex("levophysicalphantom",895)
	NewTex("gooer",896)
	NewTex("physicaldemolisher",897)
	NewTex("physicalmegademolisher",898)
	NewTex("dextrophysicaldemolisher",899)
	NewTex("dextrophysicalmegademolisher",900)
	NewTex("levophysicaldemolisher",901)
	NewTex("levophysicalmegademolisher",902)
	NewTex("tunneller",903)
	NewTex("digger",904)
	NewTex("impacter",905)
	NewTex("neutrino",906)
	NewTex("neutral",907)
	NewTex("victoryswitch",908)
	NewTex("victoryswitch_on","victoryswitch_on")
	NewTex("failureswitch",909)
	NewTex("failureswitch_on","failureswitch_on")
	NewTex("inputpush",910)
	NewTex("inputslide",911)
	NewTex("inputonedirectional",912)
	NewTex("inputtwodirectional",913)
	NewTex("inputthreedirectional",914)
	NewTex("inputenemy",915)
	NewTex("inputdoor",916)
	NewTex("inputgate",917)
	NewTex("inputstorage",918)
	NewTex("sapphire",919)
	NewTex("semisapphire",920)
	NewTex("quasisapphire",921)
	NewTex("hemisapphire",922)
	NewTex("henasapphire",923)
	NewTex("tourmaline",924)
	NewTex("semitourmaline",925)
	NewTex("quasitourmaline",926)
	NewTex("hemitourmaline",927)
	NewTex("henatourmaline",928)
	NewTex("wall_grass",929)
	NewTex("wall_dirt",930)
	NewTex("wall_cobble",931)
	NewTex("wall_sand",932)
	NewTex("wall_magma",933)
	NewTex("wall_wood",934)
	NewTex("tunnelclamper",935)
	NewTex("unscissorable",936)
	NewTex("untunnellable",937)
	NewTex("wall_mossystone",938)
	NewTex("wall_copper",939)
	NewTex("wall_silver",940)
	NewTex("wall_gold",941)
	NewTex("diamond",942)
	NewTex("semidiamond",943)
	NewTex("quasidiamond",944)
	NewTex("hemidiamond",945)
	NewTex("henadiamond",946)
	NewTex("emerald",947)
	NewTex("semiemerald",948)
	NewTex("quasiemerald",949)
	NewTex("hemiemerald",950)
	NewTex("henaemerald",951)
	NewTex("topaz",952)
	NewTex("semitopaz",953)
	NewTex("quasitopaz",954)
	NewTex("hemitopaz",955)
	NewTex("henatopaz",956)
	NewTex("skewrotator_cw",957)
	NewTex("skewrotator_ccw",958)
	NewTex("skewrotator_180",959)
	NewTex("rotator_rng",960)
	NewTex("semirotator_rng",961)
	NewTex("megarotator_rng",962)
	NewTex("skewrotator_rng",963)
	NewTex("superrotator_rng",964)
	NewTex("spinnerrng",965)
	NewTex("rngturner",966)
	NewTex("perpetualrotator_rng",967)
	NewTex("gear_rng",968)
	NewTex("fastgear_rng",969)
	NewTex("fastergear_rng",970)
	NewTex("minigear_rng",971)
	NewTex("skewgear_rng",972)
	NewTex("cog_rng",973)
	NewTex("fastcog_rng",974)
	NewTex("fastercog_rng",975)
	NewTex("minicog_rng",976)
	NewTex("skewcog_rng",977)
	NewTex("rngslope",978)
	NewTex("rngstair",979)
	NewTex("rngdiverger",980)
	NewTex("rngdisplacer",981)
	NewTex("edgerngdiverger",982)
	NewTex("edgerngdisplacer",983)
	NewTex("randulsor",984)
	NewTex("semirandulsor",985)
	NewTex("quasirandulsor",986)
	NewTex("hemirandulsor",987)
	NewTex("henarandulsor",988)
	NewTex("rngredirector",989)
	NewTex("rngsemiredirector",990)
	NewTex("rngquasiredirector",991)
	NewTex("rnghemiredirector",992)
	NewTex("rnghenaredirector",993)
	NewTex("quasirotator_cw",994)
	NewTex("quasirotator_ccw",995)
	NewTex("quasirotator_180",996)
	NewTex("quasirotator_rng",997)
	NewTex("hemirotator_cw",998)
	NewTex("hemirotator_ccw",999)
	NewTex("fireworkenemy",1000)
	NewTex("hemirotator_180",1001)
	NewTex("hemirotator_rng",1002)
	NewTex("henarotator_cw",1003)
	NewTex("henarotator_ccw",1004)
	NewTex("henarotator_180",1005)
	NewTex("henarotator_rng",1006)
	NewTex("vacuum",1007)
	NewTex("semivacuum",1008)
	NewTex("quasivacuum",1009)
	NewTex("hemivacuum",1010)
	NewTex("henavacuum",1011)
	NewTex("rowimpulsor",1012)
	NewTex("semirowimpulsor",1013)
	NewTex("quasirowimpulsor",1014)
	NewTex("hemirowimpulsor",1015)
	NewTex("henarowimpulsor",1016)
	NewTex("slant",1017)
	NewTex("cwslant",1018)
	NewTex("ccwslant",1019)
	NewTex("rngslant",1020)
	NewTex("gear_flip",1021)
	NewTex("gear_dflip",1022)
	NewTex("minigear_flip",1023)
	NewTex("minigear_dflip",1024)
	NewTex("skewgear_flip",1025)
	NewTex("skewgear_dflip",1026)
	NewTex("cog_flip",1027)
	NewTex("cog_dflip",1028)
	NewTex("minicog_flip",1029)
	NewTex("minicog_dflip",1030)
	NewTex("skewcog_flip",1031)
	NewTex("skewcog_dflip",1032)
	NewTex("deleter",1033)
	NewTex("crossdeleter",1034)
	NewTex("bideleter",1035)
	NewTex("trideleter",1036)
	NewTex("tetradeleter",1037)
	NewTex("superdeleter",1038)
	NewTex("supercrossdeleter",1039)
	NewTex("superbideleter",1040)
	NewTex("supertrideleter",1041)
	NewTex("supertetradeleter",1042)
	NewTex("injector",1043)
	NewTex("skewredirector",1044)
	NewTex("superredirector",1045)
	NewTex("spinnerredirect",1046)
	NewTex("redirectturner",1047)
	NewTex("skewflipper",1048)
	NewTex("diagonalskewflipper",1049)
	NewTex("physicalmaker",1050)
	NewTex("physicalcrossmaker",1051)
	NewTex("physicalbimaker",1052)
	NewTex("physicaltrimaker",1053)
	NewTex("physicaltetramaker",1054)
	NewTex("physicaldirectionalcrossmaker",1055)
	NewTex("physicaldirectionalbimaker",1056)
	NewTex("physicaldirectionaltrimaker",1057)
	NewTex("physicaldirectionaltetramaker",1058)
	NewTex("physicalbackmaker",1059)
	NewTex("physicalbackcrossmaker",1060)
	NewTex("physicalbackbimaker",1061)
	NewTex("physicalbacktrimaker",1062)
	NewTex("physicalbacktetramaker",1063)
	NewTex("physicalbackdirectionalcrossmaker",1064)
	NewTex("physicalbackdirectionalbimaker",1065)
	NewTex("physicalbackdirectionaltrimaker",1066)
	NewTex("physicalbackdirectionaltetramaker",1067)
	NewTex("backmaker",1068)
	NewTex("backcrossmaker",1069)
	NewTex("backbimaker",1070)
	NewTex("backtrimaker",1071)
	NewTex("backtetramaker",1072)
	NewTex("backdirectionalcrossmaker",1073)
	NewTex("backdirectionalbimaker",1074)
	NewTex("backdirectionaltrimaker",1075)
	NewTex("backdirectionaltetramaker",1076)
	NewTex("worm",1077)
	NewTex("cwworm",1078)
	NewTex("ccwworm",1079)
	NewTex("180worm",1080)
	NewTex("flipcwworm",1081)
	NewTex("flipccwworm",1082)
	NewTex("partialconverter",1083)
	NewTex("multdiverger",1084)
	NewTex("divdiverger",1085)
	NewTex("cwslicer",1086)
	NewTex("ccwslicer",1087)
	NewTex("convertconstructor",1088)
	NewTex("brokensupergenerator",1089)
	NewTex("brokensuperreplicator",1090)
	NewTex("adjustableslope",1091)
	NewTex("adjustablecwslope",1092)
	NewTex("adjustableccwslope",1093)
	NewTex("adjustablerngslope",1094)
	NewTex("adjustablegem",1095)
	NewTex("adjustablesemigem",1096)
	NewTex("adjustablequasigem",1097)
	NewTex("adjustablehemigem",1098)
	NewTex("adjustablehenagem",1099)
	NewTex("semitimerepulsor",1100)
	NewTex("quasitimerepulsor",1101)
	NewTex("hemitimerepulsor",1102)
	NewTex("henatimerepulsor",1103)
	NewTex("timeimpulsor",1104)
	NewTex("semitimeimpulsor",1105)
	NewTex("quasitimeimpulsor",1106)
	NewTex("hemitimeimpulsor",1107)
	NewTex("henatimeimpulsor",1108)
	NewTex("flower",1109)
	NewTex("deadflower",1110)
	NewTex("epsilon",1111)
	NewTex("deadepsilon",1112)
	NewTex("cyanide",1113)
	NewTex("deadcyanide",1114)
	NewTex("supragenerator",1115)
	NewTex("sawblade_0","sawblade0")
	NewTex("sawblade_1","sawblade1")
	NewTex("sawblademover",1117)
	NewTex("zone_cw",1118)
	NewTex("zone_ccw",1119)
	NewTex("zone_180",1120)
	NewTex("zone_rng",1121)
	NewTex("zone_redirect",1122)
	NewTex("zone_timewarp",1123)
	NewTex("zone_conveyor",1124)
	NewTex("custominfector",1125)
	NewTex("twirler_cw",1126)
	NewTex("twirler_ccw",1127)
	NewTex("twirler_180",1128)
	NewTex("twirler_rng",1129)
	NewTex("twirler_flip",1130)
	NewTex("twirler_dflip",1131)
	NewTex("twirler_redirect",1132)
	NewTex("particles/proton",1133)
	NewTex("particles/antiproton",1134)
	NewTex("particles/neutron",1135)
	NewTex("particles/antineutron",1136)
	NewTex("particles/electron",1137)
	NewTex("particles/antielectron",1138)
	NewTex("particles/muon",1139)
	NewTex("particles/antimuon",1140)
	NewTex("particles/tau",1141)
	NewTex("particles/antitau",1142)
	NewTex("particles/graviton",1143)
	NewTex("particles/exoticon",1144)
	NewTex("particles/pion",1145)
	NewTex("particles/antipion",1146)
	NewTex("particles/strangelet",1147)
	NewTex("particles/antistrangelet",1148)
	NewTex("particles/wboson",1149)
	NewTex("settlestorage",1150)
	NewTex("motostorage",1151)
	NewTex("reshifter",1152)
	NewTex("crossreshifter",1153)
	NewTex("metafungal",1154)
	NewTex("icicle",1155)
	NewTex("wall_snow",1156)
	NewTex("observer",1157)
	NewTex("friendlyobserver",1158)
	NewTex("springboard",1159)
	NewTex("crusher",1160)
	NewTex("supercrusher",1161)
	NewTex("trespasser",1162)
	for i=0,9 do
		NewTex("dashblock_"..i,"dashblock"..i)
	end
	NewTex("activator",1164)
	NewTex("superally",1165)
	NewTex("superneutral",1166)
	NewTex("chaser",1167)
	NewTex("superchaser",1168)
	NewTex("friendlychaser",1169)
	NewTex("friendlysuperchaser",1170)
	NewTex("wall_ice",1171)
	NewTex("fearfulenemy",1172)
	NewTex("fearfulally",1173)
	NewTex("wall_wool",1174)
	NewTex("crushrepulsor",1175)
	NewTex("crushsemirepulsor",1176)
	NewTex("crushquasirepulsor",1177)
	NewTex("crushhemirepulsor",1178)
	NewTex("crushhenarepulsor",1179)
	for i=1,8 do
		NewTex("keys/"..i,"keycollectable"..i)
		NewTex("keys/d"..i,"keydoor"..i)
	end
	NewTex("imaginaryweight",1182)
	NewTex("imaginaryantiweight",1183)
	NewTex("imaginarybias",1184)
	NewTex("imaginaryresistance",1185)
	NewTex("wall_stone",1186)
	NewTex("coil",1187)
	NewTex("adjustablecoil",1188)
	NewTex("capacitor",1189)
	NewTex("adjustablecapacitor",1190)
	NewTex("conductance",1191)
	NewTex("superconductance",1192)
	NewTex("adjustableconductance",1193)
	NewTex("superresistance",1194)
	NewTex("inhibation",1195)
	NewTex("imaginaryconductance",1196)
	NewTex("inductor",1197)
	NewTex("adjustableinductor",1198)
	NewTex("bolter",1199)
	NewTex("script",1200)
	NewTex("placeable","placeable")
	NewTex("placeableW","placeableW")
	NewTex("placeableR","placeableR")
	NewTex("placeableO","placeableO")
	NewTex("placeableY","placeableY")
	NewTex("placeableG","placeableG")
	NewTex("placeableC","placeableC")
	NewTex("placeableB","placeableB")
	NewTex("placeableP","placeableP")
	NewTex("rotatable","rotatable")
	NewTex("180_rotatable","rotatable180")
	NewTex("h_flippable","hflippable")
	NewTex("v_flippable","vflippable")
	NewTex("du_flippable","duflippable")
	NewTex("dd_flippable","ddflippable")
	NewTex("bggrass","bggrass")
	NewTex("bgdirt","bgdirt")
	NewTex("bgstone","bgstone")
	NewTex("bgcobble","bgcobble")
	NewTex("bgsand","bgsand")
	NewTex("bgsnow","bgsnow")
	NewTex("bgice","bgice")
	NewTex("bgmagma","bgmagma")
	NewTex("bgwood","bgwood")
	NewTex("bgwool","bgwool")
	NewTex("bgplate","bgplate")
	NewTex("bgmossystone","bgmossystone")
	NewTex("bgcopper","bgcopper")
	NewTex("bgsilver","bgsilver")
	NewTex("bggold","bggold")
	NewTex("bgspace","bgspace")
	NewTex("bgmatrix","bgmatrix")
	NewTex("bgvoid","bgvoid")
	NewTex("lluea/move","lluea0")
	NewTex("lluea/grab","lluea1")
	NewTex("lluea/pull","lluea2")
	NewTex("lluea/drill","lluea3")
	NewTex("lluea/slice","lluea4")
	NewTex("lluea/moveR","lluea0r")
	NewTex("lluea/grabR","lluea1r")
	NewTex("lluea/pullR","lluea2r")
	NewTex("lluea/drillR","lluea3r")
	NewTex("lluea/sliceR","lluea4r")
	NewTex("lluea/moveL","lluea0l")
	NewTex("lluea/grabL","lluea1l")
	NewTex("lluea/pullL","lluea2l")
	NewTex("lluea/drillL","lluea3l")
	NewTex("lluea/sliceL","lluea4l")
	NewTex("omnicell/base","omnicellbase")
	for i=1,23 do
		NewTex("omnicell/u"..i,"omnicell_u"..i)
		NewTex("omnicell/r"..i,"omnicell_r"..i)
		NewTex("omnicell/d"..i,"omnicell_d"..i)
		NewTex("omnicell/l"..i,"omnicell_l"..i)
	end
	NewTex("omnicell/movebase","omnicellmovebase")
	NewTex("omnicell/controlledbase","omnicellcontrolledbase")
	for i=1,6 do
		NewTex("omnicell/ul"..i,"omnicell_ul"..i)
		NewTex("omnicell/ur"..i,"omnicell_ur"..i)
		NewTex("omnicell/dr"..i,"omnicell_dr"..i)
		NewTex("omnicell/dl"..i,"omnicell_dl"..i)
	end
	NewTex("omnicell/move_u1","omnicell_move_u1")
	NewTex("omnicell/move_r1","omnicell_move_r1")
	NewTex("omnicell/move_d1","omnicell_move_d1")
	NewTex("omnicell/move_l1","omnicell_move_l1")
	for i=1,4 do
		NewTex("omnicell/rot_"..i,"omnicell_rot"..i)
	end
	NewTex("omnicell/nudge","omnicell_nudge")
	NewTex("omnicell/push","omnicell_push")
	NewTex("omnicell/pull","omnicell_pull")
	NewTex("omnicell/grab","omnicell_grab")
	NewTex("omnicell/shove","omnicell_shove")
	NewTex("omnicell/drill","omnicell_drill")
	NewTex("omnicell/slice","omnicell_slice")
	NewTex("laser_charge","laser_charge")
	NewTex("laser_on","laser_on")
	NewTex("laser","laser")
	NewTex("laser_white","laser_white")
	NewTex("laser_colorable","laser_colorable")
	NewTex("laser_invertcolorable","laser_invertcolorable")
	NewTex("laser_cross","laser_cross")
	NewTex("laser_white_cross","laser_white_cross")
	NewTex("laser_colorable_cross","laser_colorable_cross")
	NewTex("laser_invertcolorable_cross","laser_invertcolorable_cross")
	NewTex("spyoverlay","spyoverlay")
	NewTex("particles/neutral","particle_neutral")
	NewTex("particles/red","particle_red")
	NewTex("particles/green","particle_green")
	NewTex("particles/blue","particle_blue")
	NewTex("particles/cyan","particle_cyan")
	NewTex("particles/purple","particle_purple")
	NewTex("particles/yellow","particle_yellow")
	NewTex("particles/orange","particle_orange")
	NewTex("particles/lime","particle_lime")
	NewTex("particles/redoverlay","particle_redoverlay")
	NewTex("particles/greenoverlay","particle_greenoverlay")
	NewTex("particles/blueoverlay","particle_blueoverlay")
	NewTex("pixel","pix")
	NewTex("sparkle","sparkle")
	NewTex("firework_white","firework_white")
	NewTex("firework_glow","firework_glow")
	NewTex("smoke","smoke")
	NewTex("eraser","eraser")
	NewTex("nonexistant","X")
	NewTex("nonexistant_bg","Xbg")
	NewTex("effects/frozen","frozen")
	NewTex("effects/protected","protected")
	NewTex("effects/armored","armored")
	NewTex("effects/locked","locked")
	NewTex("effects/bolted","bolted")
	NewTex("effects/clamp-push","clamp-push")
	NewTex("effects/clamp-pull","clamp-pull")
	NewTex("effects/clamp-grab","clamp-grab")
	NewTex("effects/clamp-swap","clamp-swap")
	NewTex("effects/clamp-scissor","clamp-scissor")
	NewTex("effects/clamp-tunnel","clamp-tunnel")
	NewTex("effects/permaclamp-push","permaclamp-push")
	NewTex("effects/permaclamp-pull","permaclamp-pull")
	NewTex("effects/permaclamp-grab","permaclamp-grab")
	NewTex("effects/permaclamp-swap","permaclamp-swap")
	NewTex("effects/permaclamp-scissor","permaclamp-scissor")
	NewTex("effects/permaclamp-tunnel","permaclamp-tunnel")
	NewTex("effects/sticky","sticky")
	NewTex("effects/viscous","viscous")
	NewTex("effects/thawed","thawed")
	NewTex("effects/coins","coins")
	NewTex("effects/timerep_r","timerep_r")
	NewTex("effects/timerep_l","timerep_l")
	NewTex("effects/timerep_u","timerep_u")
	NewTex("effects/timerep_d","timerep_d")
	NewTex("effects/timeimp_r","timeimp_r")
	NewTex("effects/timeimp_l","timeimp_l")
	NewTex("effects/timeimp_u","timeimp_u")
	NewTex("effects/timeimp_d","timeimp_d")
	for i=0,7 do
		NewTex("effects/grav"..i,"grav"..i)
	end
	NewTex("effects/perpetualrotate_-1","perpetualrot-1")
	for i=1,7 do
		NewTex("effects/perpetualrotate_"..i,"perpetualrot"..i)
	end
	NewTex("effects/compel_settle","compelled1")
	NewTex("effects/compel_moto","compelled2")
	NewTex("cover","spiked")
	NewTex("effects/tag_enemy","tag_enemy")
	NewTex("effects/tag_ally","tag_ally")
	NewTex("effects/tag_player","tag_player")
	NewTex("effects/ghostified","ghostified")
	NewTex("effects/ungeneratable","ungeneratable")
	NewTex("effects/petrified","petrified")
	NewTex("effects/gooey","gooey")
	NewTex("effects/input","inputfrozen")
	NewTex("effects/inputclicked","inputclicked")
	NewTex("menubar","menubar")
	NewTex("effects/invalidrot","invalidrot")
	NewTex("effects/placeableoverlay","placeable_overlay")
	NewTex("effects/placeableWoverlay","placeableW_overlay")
	NewTex("effects/placeableRoverlay","placeableR_overlay")
	NewTex("effects/placeableOoverlay","placeableO_overlay")
	NewTex("effects/placeableYoverlay","placeableY_overlay")
	NewTex("effects/placeableGoverlay","placeableG_overlay")
	NewTex("effects/placeableCoverlay","placeableC_overlay")
	NewTex("effects/placeableBoverlay","placeableB_overlay")
	NewTex("effects/placeablePoverlay","placeableP_overlay")
	NewTex("effects/rotatableoverlay","rotatable_overlay")
	NewTex("effects/180rotatableoverlay","rotatable180_overlay")
	NewTex("effects/hflipoverlay","hflippable_overlay")
	NewTex("effects/vflipoverlay","vflippable_overlay")
	NewTex("effects/duflipoverlay","duflippable_overlay")
	NewTex("effects/ddflipoverlay","ddflippable_overlay")
	NewTex("difficulty/easier","difficulty1")
	NewTex("difficulty/easy","difficulty2")
	NewTex("difficulty/medium","difficulty3")
	NewTex("difficulty/hard","difficulty4")
	NewTex("difficulty/harder","difficulty5")
	NewTex("difficulty/extreme","difficulty6")
	NewTex("difficulty/easiersuper","difficulty7")
	NewTex("difficulty/easysuper","difficulty8")
	NewTex("difficulty/mediumsuper","difficulty9")
	NewTex("difficulty/hardsuper","difficulty10")
	NewTex("difficulty/hardersuper","difficulty11")
	NewTex("difficulty/extremesuper","difficulty12")
	NewTex("copy","copy")
	NewTex("cut","cut")
	NewTex("paste","paste")
	NewTex("folder","folder")
	NewTex("fill","fill")
	NewTex("bigui","bigui")
	NewTex("popups","popups")
	NewTex("debug","debug")
	NewTex("fancy","fancy")
	NewTex("subtick","subtick")
	NewTex("delete","delete")
	NewTex("checkoff","checkoff")
	NewTex("checkon","checkon")
	NewTex("playerlevel","playerlevel")
	NewTex("zoomin","zoomin")
	NewTex("zoomout","zoomout")
	NewTex("menu","menu")
	NewTex("pencil","pencil")
	NewTex("edit_all","edit_all")
	NewTex("edit_or","edit_or")
	NewTex("edit_and","edit_and")
	NewTex("shape_square","shape_square")
	NewTex("shape_circle","shape_circle")
	NewTex("randrot","randrot")
	NewTex("music","music")
	NewTex("select","select")
	NewTex("add","add")
	NewTex("subtract","subtract")
	NewTex("puzzle","puzzle")
	NewTex("brushup","brushup")
	NewTex("brushdown","brushdown")
	NewTex("playercam","playercam")
	NewTex("paint","paint")
	NewTex("invertcolorpaint","invertcolorpaint")
	NewTex("invertpaint","invertpaint")
	NewTex("invispaint","invispaint")
	NewTex("HSV","hsvpaint")
	NewTex("invertHSV","inverthsvpaint")
	NewTex("shadowpaint","shadowpaint")
	NewTex("blendmode","blendmode")
	NewTex("timerepulsor","timerep_tool")
	NewTex("gravitizer","grav_tool")
	NewTex("perpetualrotator_cw","prot_tool")
	NewTex("armorer","armor_tool")
	NewTex("bolter","bolt_tool")
	NewTex("coin","coin_tool")
	NewTex("enemy","tag_tool")
	NewTex("cover","spikes_tool")
	NewTex("petrifier","petrify_tool")
	NewTex("gooer","goo_tool")
	NewTex("settlecompel","compel_tool")
	NewTex("quantumenemy","entangle_tool")
	NewTex("inputgate","input_tool")
	NewTex("permaclamp_icon","permaclamp_tool")
	NewTex("spiritpush","ghost_tool")
	NewTex("scatter","scatter")
	NewTex("action","action")
	NewTex("stamp","stamp")
	NewTex("addstamp","addstamp")
	NewTex("favorite","favorite")
	NewTex("search","search")
	NewTex("joystick","joystick")
	NewTex("joystickbg","joystickbg")
	NewTex("logo","logo")
	NewTex("base","base")
end
MakeTextures()

cat = {}
cat.paints = {name = "Paints",max=4,"paint","invertcolorpaint","invertpaint","invispaint","shadowpaint","hsvpaint","inverthsvpaint","blendmode"}
cat.tool_effects = {name = "Effects",max=4,"timerep_tool","grav_tool","armor_tool","bolt_tool","permaclamp_tool","prot_tool","petrify_tool","goo_tool","compel_tool","spikes_tool","tag_tool","ghost_tool","entangle_tool","input_tool","coin_tool"}

cat.walls = {name = "Walls",max=6,1,41,126,154,229,1088,150,151,152,965,709,710,1046,1117,162,566,564,565,706,707,916,917,351,552}
cat.pushables = {name = "Pushables",max=5,4,5,6,7,8,159,69,157,140,158,214,215,216,217,218,618,620,621,622,623,840,841,842,843,844,910,911,912,913,914}
cat.oppositions = {name = "Oppositions",max=6,696,697,698,699,936,937,52,53,54}
cat.weights = {name = "Weights",max=4,22,103,144,104,1182,1183,668,42,631,638,639,1184,142,143,1194,1185,1191,1195,1192,1196,669,1193,1187,1188,1189,1190,1197,1198,351,552}
cat.sticky = {name = "Sticky",max=5,252,647,648,788,789,649,650,651,790,791,207,231,249}
cat.extensions = {name = "Extensions",max=4,466,464,477}
cat.input = {name = "Input",max=5,910,911,912,913,914,915,916,917,918}
cat.decorative = {name = "Decorative",max=11,116,117,118,119,120,121,122,680,681,682,683,684,685,686,687,688,689,690,691,692,693,708,929,930,1186,931,932,1156,1171,933,934,1174,938,939,940,941}

cat.pushers = {name = "Pushers",max=4,2,28,72,74,59,60,76,78,269,271,273,275,277,279,281,283,213,284,346,304,311,303,400,206,781,700,718,720,863,423,865,864,904,905,1160,1161,352,552}
cat.pullers = {name = "Pullers",max=4,14,28,73,74,61,60,77,78,270,271,274,275,278,279,282,283,305,311,719,720,353,552}
cat.grabbers = {name = "Grabbers",max=4,71,72,73,74,75,76,77,78,272,273,274,275,280,281,282,283,400,354,552}
cat.drillers = {name = "Drillers",max=4,58,59,61,60,75,76,77,78,276,277,278,279,280,281,282,283,1162,355,552}
cat.slicers = {name = "Slicers",max=4,115,269,270,271,272,273,274,275,276,277,278,279,280,281,282,283,1086,1087,906,786,787,356,552}
cat.scissors = {name = "Scissors",max=4,178,179,182,183,180,181,184,185}
cat.missiles = {name = "Missiles",max=5,160,358,359,367,368,319,792,793,794,795,456,597,598,599,600,454,800,801,802,803}
cat.movers_other = {name = "Other",max=8,114,357,161,424,175,821,822,823,362,905,704,820,903,904,306,307,242,243,603,500,1167,1168,1169,1170,552}
cat.players = {name = "Players",max=7,239,829,289,290,291,297,292,288,830,293,294,295,298,296,614,845,846,321,552}
cat.particles = {name = "Particles",max=9,236,1133,1135,1145,1137,1139,1141,1143,1147,1149,1134,1136,1146,1138,1140,1142,1144,1148}

cat.generators = {name = "Generators",max=4,3,23,26,27,168,167,169,170,363,364,110,111,172,171,173,174,40,113,365,366,147,301,166,652,646,701}
cat.physicalgenerators = {name = "Physical Generators",max=10,342,749,750,751,752,673,769,770,771,772,395,753,754,755,756,674,773,774,775,776,393,757,758,759,760,675,777,778,779,780}
cat.supergenerators = {name = "Super Generators",max=4,55,457,458,459,606,607,608,609,460,461,610,611,612,613,1089,1115,448}
cat.replicators = {name = "Replicators",max=10,{45,46,397,398,399,177,513,514,515,516},{343,866,869,872,875,676,878,881,884,887},{396,867,870,873,876,677,879,882,885,888},{394,868,871,874,877,678,880,883,886,889},302,1090,341}
cat.builders = {name = "Builders",max=4,327,328,329,330,331,332,333,334,335,336,337,338,339,340,229,1088}
cat.makers = {name = "Makers",max=9,{526,527,528,529,530,531,532,533,534},{1050,1051,1052,1053,1054,1055,1056,1057,1058},{1059,1060,1061,1062,1063,1064,1065,1066,1067},{1068,1069,1070,1071,1072,1073,1074,1075,1076},235,427}
cat.gates = {name = "Gates",max=5,32,33,34,194,195,35,36,37,196,197}
cat.sentries = {name = "Sentries",max=5,318,589,590,591,592,320,796,797,798,799,453,593,594,595,596,455,804,805,806,807}
cat.generators_other = {name = "Other",max=4,412}

cat.rotators = {name = "Rotators",max=8,{9,10,11,960,66,67,68,961},{994,995,996,997,998,999,1001,1002},{1003,1004,1005,1006,245,246,247,962},{957,958,959,963,442,443,444,964},{150,151,152,965,585,586,587,966},{1126,1127,1128,1129,522,523,524,967},57,70,552}
cat.flippers = {name = "Flippers",max=5,{30,89,90,640,1048},{641,709,711,1130,535},{654,655,656,713,1049},{714,710,712,1131,715}}
cat.redirectors = {name = "Redirectors",max=5,17,62,63,64,65,741,1044,1045,1046,1047,1132,989,990,991,992,993}
cat.orientators = {name = "Orientators",max=4,569,570,571,572,573,574,575,576,577,578,579,580,581,582}
cat.rotators_other = {name = "Other",max=4,105,583,447,462}

cat.repulsors = {name = "Repulsors",max=5,{21,408,409,410,411},{763,764,765,766,767},{50,721,722,723,724},{222,1100,1101,1102,1103},{417,418,419,420,421},{435,725,726,727,728},{984,985,986,987,988},{1175,1176,1177,1178,1179}}
cat.impulsors = {name = "Impulsors",max=5,{29,413,414,415,416},{1012,1013,1014,1015,1016},{248,729,730,731,732},{1104,1105,1106,1107,1108},{1007,1008,1009,1010,1011},{984,985,986,987,988}}
cat.grapulsors = {name = "Grapulsors",max=4,81,82,227,228}
cat.mirrors = {name = "Mirrors",max=5,{15,56,80,315,316},{489,490,491,492,478},{629,630,657,313,314},{445,446,660,658,659},{661,662,663,664,479},480,481}
cat.crystals = {name = "Crystals",max=5,{403,404,405,406,407},{498,499,501,502,503},504}
cat.gems = {name = "Gems",max=5,{493,494,495,496,497},{919,920,921,922,923},{924,925,926,927,928},{942,943,944,945,946},{947,948,949,950,951},{952,953,954,955,956},{1095,1096,1097,1098,1099}}
cat.cyclers = {name = "Cyclers",max=5,{625,627,632,634,636},{626,628,633,635,637},642}
cat.gears = {name = "Gears",max=5,{18,469,473,108,482},{322,471,475,324,485},{19,470,474,109,483},{323,472,476,325,486},{968,969,970,971,972},{973,974,975,976,977},{449,450,484,451,452,487},{1021,1022,1023,1024,1025,1026},{1027,1028,1029,1030,1031,1032}}
cat.intakers = {name = "Intakers",max=5,{44,155,250,317,251},{517,518,519,520,521}}
cat.shifters = {name = "Shifters",max=4,106,107,254,255,256,257,259,258,260,261,262,263,265,264,679,847,653,665,666,667,1152,1153}
cat.forcers_other = {name = "Other",max=5,156}

cat.divergers = {name = "Divergers",max=8,16,31,429,430,38,39,208,209,93,94,83,433,84,85,91,92,431,432,95,96,86,434,87,88,300,210,233,601,488,224,702,703,980,982,981,983,1084,1085,351,552}
cat.forkers = {name = "Forkers",max=6,48,49,97,98,782,784,99,100,101,102,783,785}
cat.spooners = {name = "Spooners",max=4,186,187,188,189,190,191,192,193}
cat.slopes = {name = "Slopes",max=4,381,382,383,978,390,391,392,979,1017,1018,1019,1020,1091,1092,1093,1094}
cat.paraboles = {name = "Paraboles",max=4,384,385,388,389,386,387}
cat.divergers_other = {name = "Other",max=5,221,428,746,747,748,79}

cat.trashes = {name = "Trashes",max=4,12,225,226,205,347,349,694,695,438,439,440,441,348,350,733,734,463,856,890,891,892,893,894,895,436,437,176,300,563,908,909,351,552}
cat.demolishers = {name = "Demolishers",max=4,51,141,670,671,848,849,854,855,850,851,852,853,859,860,861,862,857,858,897,898,899,900,901,902}
cat.enemies = {name = "Enemies",max=4,13,24,163,164,360,361,244,299,827,828,838,839,1172,768,1165,1173,907,1166,915,1000,1167,1168,1169,1170,326,831,351,552}
cat.acids = {name = "Acids",max=4,220,219,717,716,863,423,865,864,351,552}
cat.fire = {name = "Fire",max=4,240,241,602,234,242,243,603}
cat.deleters = {name = "Deleters",max=5,1033,1034,1035,1036,1037,1038,1039,1040,1041,1042}
cat.sappers = {name = "Sappers",max=3,465,467,468}

cat.transformers = {name="Transformers",max=4,237,238,505,506,536,537,538,539,507,508,540,541,542,543,761}
cat.transmutators = {name="Transmutators",max=4,267,268,509,510,544,545,546,547,511,512,548,549,550,551,762}
cat.midases = {name="Midases",max=5,737,738,739,740,425,{742,743,744,426}}
cat.worms = {name="Worms",max=4,1077,1078,1079,1080,1081,1082}
cat.timewarpers = {name="Timewarpers",max=5,146,148,615,616,617,833,834,835,836,837}

cat.generation = {name="Generation",max=4,20,643,644,645}
cat.effects = {name="Effect Givers",max=5,25,286,287,1164,285,43,145,308,309,619,112,1199,136,137,138,139,253,935,310,522,523,524,967,535,715,525,232,588,266,424,252,647,648,788,789,649,650,651,790,791,824,825,826,736,896,745,105,583}
cat.infectious = {name="Infectious",max=6,47,126,176,149,161,211,123,127,128,124,129,130,125,131,132,134,135,133,808,809,810,811,812,813,371,373,369,377,379,375,1111,1113,1109,567,604,1125,1154}
cat.unlocking = {name="Unlocking",max=3,153,584,154,705,706,707,563,564,565}
cat.storage = {name="Storage",max=4,165,362,905,704,175,821,822,823,198,1043,831,645,1154,1150,1151,1083,918}
cat.ai = {name="AI",max=3,206,211,624}
cat.gizmos = {name = "Gizmos",max=5,344,345,672,814,818,815,817,816,1155,1116,1117,1159,1163,1157,1158}
cat.misc_other = {name = "Other",max=4,312,422,402,832,401,351,552}
cat.oneways = {name = "One-ways",max=5,553,554,555,556,557,558,559,560,561,562}
cat.zones = {name = "Zones",max=4,1118,1119,1120,1121,1122,1123,1124}
cat.collectable = {name="Collectable",max=3,223,224,230,1180,1181}

cat.placeables = {name="Placeables",max=3,"placeable","placeableW","placeableR","placeableO","placeableY","placeableG","placeableC","placeableB","placeableP"}
cat.rotatables = {name="Rotatables",max=4,{"rotatable","rotatable180"},{"hflippable","vflippable","duflippable","ddflippable"}}
cat.decorative_bg = {name="Decorative",max=4,"bggrass","bgdirt","bgstone","bgcobble","bgsand","bgsnow","bgice","bgmagma","bgwood","bgwool","bgplate","bgmossystone","bgcopper","bgsilver","bggold","bgspace","bgmatrix","bgvoid"}

cat.truecells = {name="True Cells",max=3,199,200,201,202,203,204}

lists = {}
lists[0] = {name = "Tools", cells = {max=99,"eraser",cat.paints,cat.tool_effects}, desc = "They aren't cells, but they do modify the world.", icon = "eraser"}
lists[1] = {name = "Basic", cells = {max=4,cat.walls,cat.pushables,cat.oppositions,cat.weights,cat.sticky,cat.extensions,cat.input,cat.decorative}, desc = "'Basic' cells.", icon = 4}
lists[2] = {name = "Movers", cells = {max=4,cat.pushers,cat.pullers,cat.grabbers,cat.drillers,cat.slicers,cat.scissors,cat.missiles,cat.movers_other,cat.players,cat.particles}, desc = "Can move on their own, usually with a certain type of force.", icon = 2}
lists[3] = {name = "Generators", cells = {max=4,cat.generators,cat.supergenerators,cat.physicalgenerators,cat.replicators,cat.builders,cat.makers,cat.gates,cat.generators_other}, desc = "Create or duplicate cells.", icon = 3}
lists[4] = {name = "Rotators", cells = {max=3,cat.rotators,cat.flippers,cat.redirectors,cat.orientators,cat.gears,cat.rotators_other}, desc = "Rotate other cells.", icon = 9}
lists[5] = {name = "Forcers", cells = {max=5,cat.repulsors,cat.impulsors,cat.grapulsors,cat.mirrors,cat.crystals,cat.gems,cat.cyclers,cat.gears,cat.intakers,cat.shifters,cat.forcers_other}, desc = "Still cells that generate a force.", icon = 21}
lists[6] = {name = "Divergers", cells  = {max=4,cat.divergers,cat.forkers,cat.spooners,cat.slopes,cat.paraboles,cat.divergers_other}, desc = "Causes whatever comes in to diverge to a different path.", icon = 16}
lists[7] = {name = "Destroyers", cells = {max=4,cat.trashes,cat.demolishers,cat.enemies,cat.missiles,cat.sentries,cat.acids,cat.fire,cat.deleters,cat.intakers,cat.sappers}, desc = "Destroy other cells.", icon = 12}
lists[8] = {name = "Transformers", cells = {max=4,cat.transformers,cat.transmutators,cat.midases,cat.worms,cat.timewarpers}, desc = "Transform cells into other cells.", icon = 237}
lists[9] = {name = "Miscellaneous", cells = {max=4,cat.generation,cat.infectious,cat.effects,cat.unlocking,cat.storage,cat.ai,cat.gizmos,cat.misc_other,cat.oneways,cat.zones,cat.collectable}, desc = "The ones that don't fit into another category.", icon = 20}
lists[10] = {name = "Backgrounds", cells = {max=3,cat.placeables,cat.rotatables,cat.decorative_bg}, desc = "Backgrounds that go behind cells. Usually used for Puzzle Mode.", icon = "placeableW"}
lists[11] = {name = "Cheats", cells = {max=99,cat.truecells,1200,"nonexistant","base"}, desc = "Cells that should not be used for making or breaking vaults.\nUse of these cells might cause bugs, so be careful.", icon = 199}

function clean()
	listcur = 0
	catcur = 0
	cellcur = nil
	for i,v in pairs(palettes) do
		for _ in pairs(v.edge) do goto continue end
		for _ in pairs(v.fill) do goto continue end
		for _ in pairs(v.highlight) do goto continue end
		for _ in pairs(v.foreign) do goto continue end
		palettes[i] = nil
		::continue::
	end
end
function listcolors(t)
	local s = ""
	for i,v in pairs(t) do
		s = s..string.format(
			"#%02x%02x%02x ",
			v[1]*255, v[2]*255, v[3]*255
		)
	end
	return s:sub(1, -2)
end
function thisthing(pre,t)
	local s = ""
	local order = {}
	for i,v in pairs(t) do
		if (v[1] ~= 1 or v[2] ~= 1 or v[3] ~= 1)
		and (v[1] ~= 0 or v[2] ~= 0 or v[3] ~= 0) then
			table.insert(order, v)
		end
	end
	table.sort(order, function(a, b)
		return luma(a) < luma(b)
	end)
	for i,v in ipairs(order) do
		s = s..pre..i..": "..string.format(
			"#%02x%02x%02x ",
			v[1]*255, v[2]*255, v[3]*255
		)..";\n"
	end
	return s
end
function thisthing2(t)
	local s = ""
	local order = {}
	for i,v in pairs(t) do
		if (v[1] ~= 1 or v[2] ~= 1 or v[3] ~= 1)
		and (v[1] ~= 0 or v[2] ~= 0 or v[3] ~= 0) then
			table.insert(order, v)
		end
	end
	table.sort(order, function(a, b)
		return luma(a) < luma(b)
	end)
	for i,v in ipairs(order) do
		local cr = contrast(v[1], v[2], v[3])
		s = s..string.format('|style="background:#%02x%02x%02x;color:%s;"|#%02x%02x%02x\n',
			v[1]*255, v[2]*255, v[3]*255,
			cr == 1 and "#fff" or "#000",
			v[1]*255, v[2]*255, v[3]*255
		)
	end
	return s, #order
end

local autosavetimer = 300
local debug = ""
function love.update(dt)
    window:refresh()
    keyboard:refresh()
    mouse:refresh()

	t = t + dt
	ldt = dt

    lastcells = ""
    repeat
        local image = csout:pop()
        if image then
            tex[image.key] = {data = image.val, image = love.graphics.newImage(image.val)}
            lastcells = lastcells..", "..image.key
        end
    until not image
    if queue[1] then csin:push(queue) queue = {} end

	if keyboard.p.clicked or t > autosavetimer then
		clean()
		local out = ""
		for i,v in pairs(palettes) do
			out = out.."["..i.."]"
				     .."{edge}"..listcolors(v.edge)
				     .."{fill}"..listcolors(v.fill)
				     .."{highlight}"..listcolors(v.highlight)
				     .."{foreign}"..listcolors(v.foreign)
				     .."\n"
		end
		love.filesystem.write(t > autosavetimer and "out_autosave.qta" or "out.qta", out)
		debug = (t > autosavetimer and "auto" or "").."saved data to out.qta"
		if t > autosavetimer then autosavetimer = t + 300 end
	end
	if keyboard.o.clicked then
		clean()
		local out = ":root {\n"
		for i,v in pairs(palettes) do
			local name = (cellinfo[i] or {}).name or i
			local pre = "\t--"..(name..""):lower():gsub("%s", "-").."-"
			out = out..thisthing(pre.."edge-", v.edge)
					 ..thisthing(pre.."fill-", v.fill)
					 ..thisthing(pre.."highlight-", v.highlight)
					 ..thisthing(pre.."foreign-", v.foreign)
					 .."\t\n"
		end
		love.filesystem.write("out.css", out.."}")
		debug = "saved variables to out.css"
	end
	if keyboard.i.clicked then
		clean()
		local out = [[{|class="wikitable mw-collapsible mw-collapsed"
|+Cell palettes
!Cell!!Groups!!Colors
|-
]]
		local max = 0
		for i,v in pairs(palettes) do
			local name = cellinfo[i] and cellinfo[i].name and "{{Cell|"..cellinfo[i].name.."}}" or i
			local tt2edge, tt2edgecount = thisthing2(v.edge)
			local tt2fill, tt2fillcount = thisthing2(v.fill)
			local tt2highlight, tt2highlightcount = thisthing2(v.highlight)
			local tt2foreign, tt2foreigncount = thisthing2(v.foreign)
			max = math.max(max, tt2edgecount, tt2fillcount, tt2highlightcount, tt2foreigncount)
			add = "!rowspan="..(
				(tt2edgecount > 0 and 1 or 0) +
				(tt2fillcount > 0 and 1 or 0) +
				(tt2highlightcount > 0 and 1 or 0) +
				(tt2foreigncount > 0 and 1 or 0)
			).."|"..name.."\n"
				..(tt2edgecount > 0 and "!Edges\n"..tt2edge.."|-\n" or "")
				..(tt2fillcount > 0 and "!Infills\n"..tt2fill.."|-\n" or "")
				..(tt2highlightcount > 0 and "!Highlights\n"..tt2highlight.."|-\n" or "")
				..(tt2foreigncount > 0 and "!Miscellaneous\n"..tt2foreign or "").."|-\n"
			out = out..add
		end
		love.filesystem.write("out.mw", out:sub(1, -4):gsub("!!Colors","!!colspan="..max.."|Colors"):gsub("|%-\n|%-", "|-").."|}")
		debug = "saved table to out.mw"
	end
	if keyboard.m.clicked then
		local data
		local succ, err = pcall(function() data = Quanta.parse(love.system.getClipboardText()) end)
		if not succ then debug = err
		else pcall(function()
			local palettesnew = {}
			love.filesystem.write("debug.txt", dump(data))
			for _,v in pairs(data) do
				local i = getmetatable(v).__type
				palettesnew[tonumber(i) or i] = v
				for o,b in pairs(v) do
					if type(b[1]) == "number" then
						v[o] = {b}
						b = v[o]
					end
					for p,n in pairs(b) do
						n[4] = nil
						b[p] = nil
						b[key(n[1],n[2],n[3])] = n
					end
				end
				v.edge = v.edge or {}
				v.fill = v.fill or {}
				v.highlight = v.highlight or {}
				v.foreign = v.foreign or {}
				v.colors = {}
			end
			debug = dump(palettesnew)
			palettes = palettesnew
		end) end
	end

    if not cellcur then return end
    local palette = palettes[cellcur] or {edge = {}, fill = {}, highlight = {}, foreign = {}, colors = {}}
    palettes[cellcur] = palette
    if #palette.colors == 0 then
		local seen = {}
		for x=0, 19 do for y=0, 19 do
			local r, g, b, a = getraw(cellcur):getPixel(x, y)
			if a > 0 and not seen[key(r,g,b)] then
				table.insert(palette.colors, {r, g, b})
				seen[key(r,g,b)] = true
			end
		end end
		table.sort(palette.colors, function(a, b)
			return luma(a) < luma(b)
		end)
	end
	if inside(Vector2.new(window.width/2-150, window.height/2-150), Vector2.new(300, 300)) then
		local relpos = (Vector2.new(window.width/2-150+7.5-mouse.x, window.height/2-150+7.5-mouse.y) / -15):round()
		local r, g, b, a = getraw(cellcur):getPixel(math.clamp(relpos.x, 0, 19), math.clamp(relpos.y, 0, 19))
		debug = relpos.."\n"..key(r,g,b,a)
		local k = key(r,g,b)
		if keyboard.e.clicked
		or keyboard.f.clicked
		or keyboard.h.clicked
		or keyboard.x.clicked
		or keyboard.space.clicked then
			palette.edge[k]      = nil
			palette.fill[k]      = nil
			palette.highlight[k] = nil
			palette.foreign[k]   = nil
		end
		if a == 0 then
		elseif keyboard.e.clicked then palette.edge[k]      = {r,g,b} 
		elseif keyboard.f.clicked then palette.fill[k]      = {r,g,b} 
		elseif keyboard.h.clicked then palette.highlight[k] = {r,g,b} 
		elseif keyboard.x.clicked then palette.foreign[k]   = {r,g,b} 
		end
	end
end

function highlight(palette, group, mode, label)
	local order = {}
	for i,v in pairs(group) do
		love.graphics.setShader(highlightShader)
		highlightShader:send("target", v)
		highlightShader:send("mode", mode)
		love.graphics.draw(gettex(cellcur), window.width/2, window.height/2, 0, 15, 15, 10, 10)
		love.graphics.setShader()
		table.insert(order, v)
	end
	table.sort(order, function(a, b)
		return luma(a) < luma(b)
	end)
	for i,v in ipairs(order) do
		order[key(v[1],v[2],v[3])] = label..i
	end
	return order
end
function colorstring(v)
	return string.format(
		"%d, %d, %d (#%02x%02x%02x)",
		v[1]*255, v[2]*255, v[3]*255,
		v[1]*255, v[2]*255, v[3]*255
	)
end
function love.draw()
    if #lastcells > 0 then love.graphics.printf("Loaded: "..lastcells:sub(3), 20, 20, window.width - 40, "left") end
    love.graphics.printf(debug, 20, 20, window.width - 40, "left")

	if cellcur then
		local palette = palettes[cellcur]
		love.graphics.setColor(1, 1, 1)
		love.graphics.draw(gettex(cellcur), window.width/2, window.height/2, 0, 15, 15, 10, 10)
		highlightShader:send("offset", {t*10, -t*15})
		love.graphics.printf("Colors:", -20, 20, window.width, "right")
		local ordere = highlight(palette, palette.edge, 0, "e")
		local orderf = highlight(palette, palette.fill, 1, "f")
		local orderh = highlight(palette, palette.highlight, 2, "h")
		local orderx = highlight(palette, palette.foreign, 3, "x")
		for i,v in ipairs(palette.colors) do
			local k = key(v[1],v[2],v[3])
			love.graphics.setColor(1, 1, 1)
			love.graphics.printf(colorstring(v), -50, 30*i+10, window.width, "right")
			love.graphics.rectangle("line", window.width-40, 30*i+10, 20, 20)
			love.graphics.setColor(v)
			love.graphics.rectangle("fill", window.width-40, 30*i+10, 20, 20)
			love.graphics.setColor(contrast(1))
			love.graphics.printf(ordere[k] or orderf[k] or orderh[k] or orderx[k] or "", window.width-40, 30*i+10, 20, "center")
		end
	end

    for i,v in ipairs(lists) do -- HAHAHAHA NESTED FOR LOOPS HAHAHAHAHAHAHAHAHAHAHA
        -- could probably abstract this but like that's too much work. because then I need to generalize. blehhhhhhhhh,. only used thrice smh
        local pos = Vector2.new(50*i-40, window.height-50)
        local first = v.cells[1][1]
        local hit = inside(pos, Vector2.new(40, 40))
        love.graphics.setColor(1, 1, 1, (hit and not mouse.lmb.pressed) and 1 or 0.5)
        love.graphics.draw(gettex(type(first) == "table" and first[1] or first), pos.x, pos.y, 0, 2, 2, 0, 0)
        if hit and mouse.lmb.released then
            listcur = listcur == i and 0 or i
            catcur = 0
        end
        if listcur == i then for o,b in ipairs(v.cells) do
            local cpos = pos + Vector2.new(10, -20*o-10)
            local first = type(b) == "table" and (type(b[1]) == "table" and b[1][1] or b[1]) or b
            local hit = inside(cpos, Vector2.new(20, 20))
            love.graphics.setColor(1, 1, 1, (hit and not mouse.lmb.pressed) and 1 or 0.5)
            love.graphics.draw(gettex(first), cpos.x, cpos.y)
            if hit and mouse.lmb.released then
                listcur = first == b and 0 or listcur
                catcur = first == b or catcur == o and 0 or o
                cellcur = first == b and b or cellcur
            end
            local wpos = Vector2.new(0, 0)
            if catcur == o then for p,n in ipairs(b) do
                local function thisone(a)
                    local rpos = cpos + wpos + Vector2.new(20, 0)
                    local hit = inside(rpos, Vector2.new(20, 20))
                    love.graphics.setColor(1, 1, 1, (hit and not mouse.lmb.pressed) and 1 or 0.5)
                    love.graphics.draw(gettex(a), rpos.x, rpos.y)
                    if hit and mouse.lmb.released then
                        listcur = 0
                        catcur = 0
                        cellcur = a
                    end
                end
                if type(n) == "table" then
                    for q,m in ipairs(n) do thisone(m) wpos.x = wpos.x + 20 end
                    wpos = Vector2.new(-20, wpos.y - 20)
                else thisone(n) end
                wpos.x = wpos.x + 20
                if wpos.x >= b.max * 20 then
                    wpos = Vector2.new(0, wpos.y - 20)
                end
            end end
        end end
    end
    love.graphics.circle("fill", mouse.x, mouse.y, 5)
end