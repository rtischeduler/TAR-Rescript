local fs = require("@lune/fs")
local roblox = require("@lune/roblox")
local process = require("@lune/process")
local luau = require("@lune/luau")

local inPath = process.args[1]
local outPath = process.args[2]
local reportPath = process.args[3]
local editedDir = process.args[4]
local manifestPath = process.args[5]

local function sanitize(name: string): string
	local s = name:gsub('[<>:"/\\|?*%c]', "_")
	s = s:gsub("^%s+", ""):gsub("%s+$", "")
	if s == "" or s == "." or s == ".." then s = "_" end
	return s
end

local function isScript(i): boolean
	local c = i.ClassName
	return c == "Script" or c == "LocalScript" or c == "ModuleScript"
end

local function hasScriptDescendant(i): boolean
	for _, d in i:GetDescendants() do
		if isScript(d) then return true end
	end
	return false
end

local function namedChildren(inst)
	local taken, map = {}, {}
	for _, child in inst:GetChildren() do
		if not isScript(child) and not hasScriptDescendant(child) then continue end
		local base = sanitize(child.Name)
		local name, n = base, 1
		while taken[name:lower()] do
			n += 1
			name = base .. " (" .. n .. ")"
		end
		taken[name:lower()] = true
		map[name] = child
	end
	return map
end

local function classify(file: string)
	if file:sub(-11) == ".server.lua" then return file:sub(1, -12), "Script" end
	if file:sub(-11) == ".client.lua" then return file:sub(1, -12), "LocalScript" end
	return file:sub(1, -5), "ModuleScript"
end

local place = roblox.deserializePlace(fs.readFile(inPath))
local changed, created, unchanged, problems = {}, {}, {}, {}
local pending = {}

for line in fs.readFile(manifestPath):gmatch("[^\r\n]+") do
	local rel = line:gsub("^%s+", ""):gsub("%s+$", "")
	if rel == "" or rel:sub(-4) ~= ".lua" then continue end

	local source = fs.readFile(editedDir .. "/" .. rel)
	local ok, err = pcall(luau.compile, source)
	if not ok then
		table.insert(problems, rel .. " does not compile: " .. tostring(err))
		continue
	end

	local parts = string.split(rel, "/")
	local name, class = classify(table.remove(parts))
	local parent = place
	for _, part in parts do
		local nextInstance = namedChildren(parent)[part] or parent:FindFirstChild(part)
		if not nextInstance then
			parent = nil
			break
		end
		parent = nextInstance
	end
	if not parent then
		table.insert(problems, rel .. ": parent not found in the game")
		continue
	end

	local target = if name == "init" then parent else (namedChildren(parent)[name] or parent:FindFirstChild(name))
	table.insert(pending, { rel = rel, source = source, parent = parent, target = target, name = name, class = class })
end

for _, item in pending do
	local target = item.target
	if not target then
		target = roblox.Instance.new(item.class)
		target.Name = item.name
		target.Source = item.source
		target.Parent = item.parent
		table.insert(created, item.rel)
	elseif target.ClassName ~= item.class then
		table.insert(problems, item.rel .. ": game has a " .. target.ClassName .. " there")
	elseif target.Source == item.source then
		table.insert(unchanged, item.rel)
	else
		target.Source = item.source
		table.insert(changed, item.rel)
	end
end

local report = { "# Script apply report", "" }
local function section(title: string, list)
	table.insert(report, "## " .. title .. " (" .. #list .. ")")
	for _, entry in list do
		table.insert(report, "- " .. entry)
	end
	table.insert(report, "")
end
section("Changed", changed)
section("Created", created)
section("Unchanged", unchanged)
section("Problems", problems)

fs.writeFile(reportPath, table.concat(report, "\n"))
fs.writeFile(reportPath .. ".result", "changed=" .. (#changed + #created) .. "\n")
print(table.concat(report, "\n"))

if #problems > 0 then
	process.exit(1)
end
fs.writeFile(outPath, roblox.serializePlace(place, false))
