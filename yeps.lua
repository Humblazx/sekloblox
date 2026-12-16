-- PNG Hub · Stage 1 Bootstrap (X25519 + Ed25519 Authenticated Loader)
do
  local _type, _pcall, _tostring = type, pcall, tostring
  local _schar, _sbyte, _tcat = string.char, string.byte, table.concat
  local _clock, _time, _gc = os and os.clock, os and os.time, collectgarbage

  local function failClosed()
    _pcall(function()
      if game ~= nil then
        game:GetService("StarterGui"):SetCore("SendNotification", {
          Title = "PNG Hub", Text = "E_LOAD", Duration = 4,
        })
      end
    end)
    return nil
  end

  local function rebuildStr(segs)
    local out = {}
    for s = 1, #segs do
      local seg = segs[s]
      local k, step, arr = seg[1], seg[2], seg[3]
      for i = 1, #arr do
        out[#out + 1] = _schar((arr[i] - k - i * step) % 256)
      end
    end
    return _tcat(out)
  end

  local HS_URL = rebuildStr({{93,13,{210,235,248,1,216,218,231,246,7,19,26}},{50,21,{121,141,166,180,204,228,243,11,36,56,83}},{128,19,{203,214,241,252,14,83,117,129,90,180,130}},{208,11,{10,78,82,106,107,133,133,137,158,163}}})
  local LD_URL = rebuildStr({{90,11,{205,228,239,246,203,203,214,227,242,252}},{204,22,{16,42,63,89,104,129,154,170,195,221}},{128,18,{198,222,238,248,18,28,45,113,146,157}},{211,14,{16,101,46,58,133,150,150,167,182,209}}})
  local ED_PUB = rebuildStr({{90,5,{197,154,202,207,169,173,178,179,184,241,197,251,209,212,215,12}},{132,11,{191,211,220,233,237,247,6,13,73,88,50,56,119,127,142,150}},{69,15,{141,200,167,178,198,208,227,32,45,11,33,47,107,124,140,103}},{85,15,{156,165,232,200,3,223,239,255,66,32,49,110,126,90,155,118}}})
  local REQ_SCRIPT = rebuildStr({{31,9,{}},{134,23,{}}})

  local ENVS = {}
  do
    local seen = {}
    local function push(t)
      if _type(t) == "table" and not seen[t] then
        seen[t] = true
        ENVS[#ENVS + 1] = t
      end
    end
    _pcall(function() push(getgenv and getgenv()) end)
    _pcall(function() push(getfenv and getfenv(1)) end)
    _pcall(function() push(getfenv and getfenv(0)) end)
    push(_G)
  end

  local function G(name)
    for i = 1, #ENVS do
      local ok, v = _pcall(rawget, ENVS[i], name)
      if ok and v ~= nil then return v end
      local ok2, v2 = _pcall(function() return ENVS[i][name] end)
      if ok2 and v2 ~= nil then return v2 end
    end
    return nil
  end


local function verifyRuntimeEnvironment(includeTiming)
  local _type, _pcall, _tostring, _raweq = type, pcall, tostring, rawequal
  local _schar, _sbyte, _sfmt, _tcat = string.char, string.byte, string.format, table.concat
  local _clock = os and os.clock

  local checks = {
    -- Luau typeof and core Roblox Instance userdata checks
    function()
      if _type(typeof) ~= "function" then return false end
      if game == nil or workspace == nil then return false end
      if _type(game) ~= "userdata" or typeof(game) ~= "Instance" then return false end
      if typeof(workspace) ~= "Instance" then return false end
      local okC, cn = _pcall(function() return game.ClassName end)
      if not okC or cn ~= "DataModel" then return false end
      return true
    end,
    -- Real Instance userdata creation + destruction
    function()
      if _type(Instance) ~= "table" and _type(Instance) ~= "userdata" then return false end
      local ok, obj = _pcall(Instance.new, "Folder")
      if not ok or obj == nil or _type(obj) ~= "userdata" or typeof(obj) ~= "Instance" then return false end
      local okC, cn = _pcall(function() return obj.ClassName end)
      _pcall(function() obj:Destroy() end)
      return okC and cn == "Folder"
    end,
    -- Roblox value types (EnumItem, UDim2, Vector3)
    function()
      if Enum == nil or UDim2 == nil or Vector3 == nil then return false end
      local okE, e = _pcall(function() return Enum.Font.Gotham end)
      if not okE or typeof(e) ~= "EnumItem" then return false end
      local okU, u = _pcall(UDim2.new, 0, 1, 0, 2)
      if not okU or typeof(u) ~= "UDim2" then return false end
      local okV, v = _pcall(Vector3.new, 1, 2, 3)
      if not okV or typeof(v) ~= "Vector3" then return false end
      local okM, mag = _pcall(function() return v.Magnitude end)
      return okM and _type(mag) == "number" and mag > 3.7 and mag < 3.8
    end,
    -- Luau-specific stdlib tables & functions
    function()
      if _type(string.split) ~= "function" then return false end
      local parts = string.split("a,b", ",")
      if _type(parts) ~= "table" or parts[2] ~= "b" then return false end
      if _type(table.freeze) ~= "function" then return false end
      if _type(utf8) ~= "table" then return false end
      if _type(debug) == "table" and debug.info ~= nil and _type(debug.info) ~= "function" then return false end
      if buffer ~= nil then
        if _type(buffer) ~= "table" or _type(buffer.create) ~= "function" then return false end
        local okB, b = _pcall(buffer.create, 4)
        if not okB or b == nil then return false end
      end
      return true
    end,
    -- Active Players service & LocalPlayer Instance (brief wait for autoexec)
    function()
      local okS, plrs = _pcall(function() return game:GetService("Players") end)
      if not okS or typeof(plrs) ~= "Instance" then return false end
      local okL, lp = _pcall(function() return plrs.LocalPlayer end)
      if (not okL or lp == nil) and includeTiming and _type(task) == "table" and _type(task.wait) == "function" then
        for _ = 1, 20 do
          task.wait(0.1)
          okL, lp = _pcall(function() return plrs.LocalPlayer end)
          if okL and lp ~= nil then break end
        end
      end
      if not okL or typeof(lp) ~= "Instance" then return false end
      local okId, uid = _pcall(function() return lp.UserId end)
      return okId and _type(uid) == "number"
    end,
    -- Behavioral stdlib & function identity checks
    function()
      if _schar(65, 66) ~= "AB" then return false end
      if _sbyte("Z") ~= 90 then return false end
      if _tostring(42) ~= "42" then return false end
      if _sfmt("%d", 7) ~= "7" then return false end
      if _tcat({ "p", "n", "g" }) ~= "png" then return false end
      if not _raweq(string.char, string.char) then return false end
      local ps = _tostring(print)
      if _type(ps) ~= "string" or ps:sub(1, 10) ~= "function: " or ps:find("builtin", 1, true) then return false end
      local okE, errMsg = _pcall(function() error("x") end)
      if okE ~= false or _type(errMsg) ~= "string" or not errMsg:find("x", 1, true) then return false end
      return true
    end,
    -- Luau coroutine yield across pcall boundary
    function()
      local co = coroutine.create(function()
        local ok = _pcall(function() coroutine.yield("ok") end)
        return ok
      end)
      local r1, v1 = coroutine.resume(co)
      if not r1 or v1 ~= "ok" then return false end
      local r2, v2 = coroutine.resume(co)
      return r2 == true and v2 == true
    end,
    -- Benign decoy check (always true)
    function()
      local s = 0
      for i = 1, 5 do s = s + i end
      return s == 15
    end,
  }

  if includeTiming then
    checks[#checks + 1] = function()
      if _type(task) ~= "table" or _type(task.wait) ~= "function" or _type(_clock) ~= "function" then
        return false
      end
      local t0 = _clock()
      task.wait(0.05)
      local dt = _clock() - t0
      return _type(dt) == "number" and dt >= 0.03 and dt <= 5.0
    end
  end

  -- Randomize check order (Fisher-Yates)
  local seed = math.floor(((_clock and _clock() or 1) * 100000) % 2147483647)
  for i = #checks, 2, -1 do
    seed = (seed * 1103515245 + 12345) % 2147483648
    local j = (seed % i) + 1
    checks[i], checks[j] = checks[j], checks[i]
  end

  for i = 1, #checks do
    local ok, pass = _pcall(checks[i])
    if not ok or pass ~= true then
      return false
    end
  end
  return true
end


  if not verifyRuntimeEnvironment(true) then
    return failClosed()
  end


local B32 = bit32
if not B32 then
  local function bx2(a, b)
    a = a % 4294967296; b = b % 4294967296
    local r, p = 0, 1
    while a > 0 or b > 0 do
      local x, y = a % 2, b % 2
      if x ~= y then r = r + p end
      a = (a - x) / 2; b = (b - y) / 2; p = p * 2
    end
    return r
  end
  local function ba2(a, b)
    a = a % 4294967296; b = b % 4294967296
    local r, p = 0, 1
    while a > 0 and b > 0 do
      local x, y = a % 2, b % 2
      if x == 1 and y == 1 then r = r + p end
      a = (a - x) / 2; b = (b - y) / 2; p = p * 2
    end
    return r
  end
  local function bo2(a, b)
    a = a % 4294967296; b = b % 4294967296
    local r, p = 0, 1
    while a > 0 or b > 0 do
      local x, y = a % 2, b % 2
      if x == 1 or y == 1 then r = r + p end
      a = (a - x) / 2; b = (b - y) / 2; p = p * 2
    end
    return r
  end
  local function fold(fn)
    return function(...)
      local t = { ... }
      local acc = (t[1] or 0) % 4294967296
      for i = 2, #t do acc = fn(acc, t[i]) end
      return acc
    end
  end
  B32 = {
    bxor = fold(bx2), band = fold(ba2), bor = fold(bo2),
    bnot = function(a) return 4294967295 - (a % 4294967296) end,
    rshift = function(a, n) return math.floor((a % 4294967296) / (2 ^ n)) end,
    lshift = function(a, n) return ((a % 4294967296) * (2 ^ n)) % 4294967296 end,
    rrotate = function(a, n)
      a = a % 4294967296
      local r = math.floor(a / (2 ^ n))
      local l = (a * (2 ^ (32 - n))) % 4294967296
      return (r + l) % 4294967296
    end,
  }
end

local SHA256_K = {
  0x428a2f98,0x71374491,0xb5c0fbcf,0xe9b5dba5,0x3956c25b,0x59f111f1,0x923f82a4,0xab1c5ed5,
  0xd807aa98,0x12835b01,0x243185be,0x550c7dc3,0x72be5d74,0x80deb1fe,0x9bdc06a7,0xc19bf174,
  0xe49b69c1,0xefbe4786,0x0fc19dc6,0x240ca1cc,0x2de92c6f,0x4a7484aa,0x5cb0a9dc,0x76f988da,
  0x983e5152,0xa831c66d,0xb00327c8,0xbf597fc7,0xc6e00bf3,0xd5a79147,0x06ca6351,0x14292967,
  0x27b70a85,0x2e1b2138,0x4d2c6dfc,0x53380d13,0x650a7354,0x766a0abb,0x81c2c92e,0x92722c85,
  0xa2bfe8a1,0xa81a664b,0xc24b8b70,0xc76c51a3,0xd192e819,0xd6990624,0xf40e3585,0x106aa070,
  0x19a4c116,0x1e376c08,0x2748774c,0x34b0bcb5,0x391c0cb3,0x4ed8aa4a,0x5b9cca4f,0x682e6ff3,
  0x748f82ee,0x78a5636f,0x84c87814,0x8cc70208,0x90befffa,0xa4506ceb,0xbef9a3f7,0xc67178f2,
}

local function sha256Raw(msg)
  local band, bxor, bnot, rrot, rsh = B32.band, B32.bxor, B32.bnot, B32.rrotate, B32.rshift
  local len = #msg
  local bitLen = len * 8
  local rem = (len + 9) % 64
  local padLen = rem == 0 and 0 or (64 - rem)
  local hi = math.floor(bitLen / 4294967296)
  local lo = bitLen % 4294967296
  local data = msg .. "\128" .. string.rep("\0", padLen) .. string.char(
    math.floor(hi / 16777216) % 256, math.floor(hi / 65536) % 256, math.floor(hi / 256) % 256, hi % 256,
    math.floor(lo / 16777216) % 256, math.floor(lo / 65536) % 256, math.floor(lo / 256) % 256, lo % 256
  )
  local h0,h1,h2,h3,h4,h5,h6,h7 =
    0x6a09e667,0xbb67ae85,0x3c6ef372,0xa54ff53a,0x510e527f,0x9b05688c,0x1f83d9ab,0x5be0cd19
  local W = {}
  for off = 1, #data, 64 do
    for i = 0, 15 do
      local b1,b2,b3,b4 = string.byte(data, off + i*4, off + i*4 + 3)
      W[i + 1] = b1 * 16777216 + b2 * 65536 + b3 * 256 + b4
    end
    for i = 17, 64 do
      local x, y = W[i - 15], W[i - 2]
      local s0 = bxor(rrot(x, 7), rrot(x, 18), rsh(x, 3))
      local s1 = bxor(rrot(y, 17), rrot(y, 19), rsh(y, 10))
      W[i] = (W[i - 16] + s0 + W[i - 7] + s1) % 4294967296
    end
    local a,b,c,d,e,f,g,h = h0,h1,h2,h3,h4,h5,h6,h7
    for i = 1, 64 do
      local S1 = bxor(rrot(e, 6), rrot(e, 11), rrot(e, 25))
      local ch = bxor(band(e, f), band(bnot(e), g))
      local t1 = (h + S1 + ch + SHA256_K[i] + W[i]) % 4294967296
      local S0 = bxor(rrot(a, 2), rrot(a, 13), rrot(a, 22))
      local maj = bxor(band(a, b), band(a, c), band(b, c))
      local t2 = (S0 + maj) % 4294967296
      h = g; g = f; f = e; e = (d + t1) % 4294967296
      d = c; c = b; b = a; a = (t1 + t2) % 4294967296
    end
    h0 = (h0 + a) % 4294967296; h1 = (h1 + b) % 4294967296
    h2 = (h2 + c) % 4294967296; h3 = (h3 + d) % 4294967296
    h4 = (h4 + e) % 4294967296; h5 = (h5 + f) % 4294967296
    h6 = (h6 + g) % 4294967296; h7 = (h7 + h) % 4294967296
  end
  local out = {}
  for _, v in ipairs({ h0,h1,h2,h3,h4,h5,h6,h7 }) do
    out[#out + 1] = string.char(
      math.floor(v / 16777216) % 256,
      math.floor(v / 65536) % 256,
      math.floor(v / 256) % 256,
      v % 256
    )
  end
  return table.concat(out)
end

local function toHex(raw)
  return (raw:gsub(".", function(c) return string.format("%02x", string.byte(c)) end))
end

local function fromHex(hexStr)
  if type(hexStr) ~= "string" or (#hexStr % 2) ~= 0 then return nil end
  local out = {}
  for i = 1, #hexStr, 2 do
    local b = tonumber(hexStr:sub(i, i + 1), 16)
    if not b then return nil end
    out[#out + 1] = string.char(b)
  end
  return table.concat(out)
end

local function hmacSha256Raw(keyStr, msgStr)
  local k = #keyStr > 64 and sha256Raw(keyStr) or keyStr
  if #k < 64 then k = k .. string.rep("\0", 64 - #k) end
  local ipad, opad = {}, {}
  for i = 1, 64 do
    local b = string.byte(k, i)
    ipad[i] = string.char(B32.bxor(b, 0x36))
    opad[i] = string.char(B32.bxor(b, 0x5c))
  end
  return sha256Raw(table.concat(opad) .. sha256Raw(table.concat(ipad) .. msgStr))
end

local function hmacSha256Hex(keyStr, msgStr)
  return toHex(hmacSha256Raw(keyStr, msgStr))
end

local B64_ALPHA = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local B64_LUT = {}
for i = 1, 64 do B64_LUT[string.byte(B64_ALPHA, i)] = i - 1 end
local function b64Decode(s)
  local res, n = {}, 0
  for i = 1, #s, 4 do
    local a = B64_LUT[string.byte(s, i)] or 0
    local b = B64_LUT[string.byte(s, i + 1)] or 0
    local c = B64_LUT[string.byte(s, i + 2)]
    local d = B64_LUT[string.byte(s, i + 3)]
    n = n + 1
    res[n] = string.char(B32.band(B32.lshift(a, 2) + B32.rshift(b, 4), 255))
    if c ~= nil then
      n = n + 1
      res[n] = string.char(B32.band(B32.lshift(b, 4) + B32.rshift(c, 2), 255))
    end
    if d ~= nil then
      n = n + 1
      res[n] = string.char(B32.band(B32.lshift(c, 6) + d, 255))
    end
  end
  return table.concat(res)
end

local function decryptSha256Ctr(cipherRaw, keyRaw)
  local out = {}
  local blockIdx = 0
  local n = #cipherRaw
  local pos = 1
  while pos <= n do
    local ctr = string.char(
      math.floor(blockIdx / 16777216) % 256,
      math.floor(blockIdx / 65536) % 256,
      math.floor(blockIdx / 256) % 256,
      blockIdx % 256
    )
    local ks = sha256Raw(keyRaw .. ctr)
    local take = math.min(32, n - pos + 1)
    local chunk = {}
    for i = 1, take do
      chunk[i] = string.char(B32.bxor(string.byte(cipherRaw, pos + i - 1), string.byte(ks, i)))
    end
    out[#out + 1] = table.concat(chunk)
    pos = pos + take
    blockIdx = blockIdx + 1
    if blockIdx % 4096 == 0 and type(task) == "table" and type(task.wait) == "function" then
      pcall(task.wait)
    end
  end
  return table.concat(out)
end


-- Pure Lua RFC 7748 X25519 + RFC 8032 Ed25519 Verify (16-limb TweetNaCl GF(2^255-19) + SHA-512)
local x25519, x25519Base, ed25519VerifyHex
do
  local floor = math.floor
  local bxor, band, bor, bnot, rsh, lsh = B32.bxor, B32.band, B32.bor, B32.bnot, B32.rshift, B32.lshift
  local sbyte, schar, tconcat = string.byte, string.char, table.concat

  -- ── GF(2^255 - 19) using 16 x 16-bit limbs (1-indexed) ──
  local function gf(init)
    local r = {0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0}
    if init then for i = 1, #init do r[i] = init[i] end end
    return r
  end

  local gf0 = gf()
  local gf1 = gf({1})
  local _121665 = gf({0xdb41, 1})
  local D  = gf({0x78a3,0x1359,0x4dca,0x75eb,0xd8ab,0x4141,0x0a4d,0x0070,0xe898,0x7779,0x4079,0x8cc7,0xfe73,0x2b6f,0x6cee,0x5203})
  local D2 = gf({0xf159,0x26b2,0x9b94,0xebd6,0xb156,0x8283,0x149a,0x00e0,0xd130,0xeef3,0x80f2,0x198e,0xfce7,0x56df,0xd9dc,0x2406})
  local X_BASE = gf({0xd51a,0x8f25,0x2d60,0xc956,0xa7b2,0x9525,0xc760,0x692c,0xdc5c,0xfdd6,0xe231,0xc0a4,0x53fe,0xcd6e,0x36d3,0x2169})
  local Y_BASE = gf({0x6658,0x6666,0x6666,0x6666,0x6666,0x6666,0x6666,0x6666,0x6666,0x6666,0x6666,0x6666,0x6666,0x6666,0x6666,0x6666})
  local I_SQRT = gf({0xa0b0,0x4a0e,0x1b27,0xc4ee,0xe478,0xad2f,0x1806,0x2f43,0xd7a7,0x3dfb,0x0099,0x2b4d,0xdf0b,0x4fc1,0x2480,0x2b83})

  local function car25519(o)
    for i = 1, 16 do
      o[i] = o[i] + 65536
      local c = floor(o[i] / 65536)
      if i < 16 then
        o[i + 1] = o[i + 1] + (c - 1)
      else
        o[1] = o[1] + 38 * (c - 1)
      end
      o[i] = o[i] - c * 65536
    end
  end

  local function sel25519(p, q, b)
    if b == 1 then
      for i = 1, 16 do
        local t = p[i]; p[i] = q[i]; q[i] = t
      end
    end
  end

  local function A(o, a, b)
    for i = 1, 16 do o[i] = a[i] + b[i] end
  end
  local function Z(o, a, b)
    for i = 1, 16 do o[i] = a[i] - b[i] end
  end
  local function M(o, a, b)
    local t = {}
    for i = 1, 31 do t[i] = 0 end
    for i = 1, 16 do
      local ai = a[i]
      for j = 1, 16 do
        local idx = i + j - 1
        t[idx] = t[idx] + ai * b[j]
      end
    end
    for i = 1, 15 do t[i] = t[i] + 38 * t[i + 16] end
    for i = 1, 16 do o[i] = t[i] end
    car25519(o)
    car25519(o)
  end
  local function S(o, a) M(o, a, a) end

  local function inv25519(o, i_in)
    local c = gf(i_in)
    for a = 253, 0, -1 do
      S(c, c)
      if a ~= 2 and a ~= 4 then M(c, c, i_in) end
    end
    for i = 1, 16 do o[i] = c[i] end
  end

  local function pow2523(o, i_in)
    local c = gf(i_in)
    for a = 250, 0, -1 do
      S(c, c)
      if a ~= 1 then M(c, c, i_in) end
    end
    for i = 1, 16 do o[i] = c[i] end
  end

  local function unpack25519(o, nBytes)
    for i = 1, 16 do
      o[i] = nBytes[2*i - 1] + nBytes[2*i] * 256
    end
    o[16] = band(o[16], 0x7fff)
  end

  local function pack25519(n_in)
    local t = gf(n_in)
    car25519(t); car25519(t); car25519(t)
    local m = gf()
    for _ = 1, 2 do
      m[1] = t[1] - 0xffed
      for i = 2, 15 do
        local b = (m[i - 1] < 0) and 1 or 0
        m[i - 1] = m[i - 1] % 65536
        m[i] = t[i] - 0xffff - b
      end
      local b15 = (m[15] < 0) and 1 or 0
      m[15] = m[15] % 65536
      m[16] = t[16] - 0x7fff - b15
      local borrow = (m[16] < 0) and 1 or 0
      sel25519(t, m, 1 - borrow)
    end
    local out = {}
    for i = 1, 16 do
      out[2*i - 1] = band(t[i], 0xff)
      out[2*i] = band(floor(t[i] / 256), 0xff)
    end
    return out
  end

  -- ── X25519 (RFC 7748) ──
  function x25519(scalarStr, pointStr)
    if type(scalarStr) ~= "string" or #scalarStr ~= 32 then return nil end
    if type(pointStr) ~= "string" or #pointStr ~= 32 then return nil end
    local z = {}
    for i = 1, 32 do z[i] = sbyte(scalarStr, i) end
    z[1] = band(z[1], 248)
    z[32] = bor(band(z[32], 127), 64)
    local p = {}
    for i = 1, 32 do p[i] = sbyte(pointStr, i) end
    local x = gf()
    unpack25519(x, p)
    local a, b, c, d = gf({1}), gf(x), gf(), gf({1})
    local e, f = gf(), gf()
    for i = 254, 0, -1 do
      local bit = band(rsh(z[floor(i / 8) + 1], i % 8), 1)
      sel25519(a, b, bit); sel25519(c, d, bit)
      A(e, a, c); Z(a, a, c); A(c, b, d); Z(b, b, d)
      S(d, e); S(f, a); M(a, c, a); M(c, b, e)
      A(e, a, c); Z(a, a, c); S(b, a); Z(c, d, f)
      M(a, c, _121665); A(a, a, d); M(c, c, a); M(a, d, f)
      M(d, b, x); S(b, e)
      sel25519(a, b, bit); sel25519(c, d, bit)
    end
    inv25519(c, c)
    M(a, a, c)
    local outBytes = pack25519(a)
    local chars = {}
    for i = 1, 32 do chars[i] = schar(outBytes[i]) end
    return tconcat(chars)
  end

  local X25519_BASEPOINT = schar(9) .. string.rep("\0", 31)
  function x25519Base(scalarStr)
    return x25519(scalarStr, X25519_BASEPOINT)
  end

  -- ── SHA-512 using (hi32, lo32) pairs ──
  local SHA512_KH = {
    0x428a2f98,0x71374491,0xb5c0fbcf,0xe9b5dba5,0x3956c25b,0x59f111f1,0x923f82a4,0xab1c5ed5,
    0xd807aa98,0x12835b01,0x243185be,0x550c7dc3,0x72be5d74,0x80deb1fe,0x9bdc06a7,0xc19bf174,
    0xe49b69c1,0xefbe4786,0x0fc19dc6,0x240ca1cc,0x2de92c6f,0x4a7484aa,0x5cb0a9dc,0x76f988da,
    0x983e5152,0xa831c66d,0xb00327c8,0xbf597fc7,0xc6e00bf3,0xd5a79147,0x06ca6351,0x14292967,
    0x27b70a85,0x2e1b2138,0x4d2c6dfc,0x53380d13,0x650a7354,0x766a0abb,0x81c2c92e,0x92722c85,
    0xa2bfe8a1,0xa81a664b,0xc24b8b70,0xc76c51a3,0xd192e819,0xd6990624,0xf40e3585,0x106aa070,
    0x19a4c116,0x1e376c08,0x2748774c,0x34b0bcb5,0x391c0cb3,0x4ed8aa4a,0x5b9cca4f,0x682e6ff3,
    0x748f82ee,0x78a5636f,0x84c87814,0x8cc70208,0x90befffa,0xa4506ceb,0xbef9a3f7,0xc67178f2,
    0xca273ece,0xd186b8c7,0xeada7dd6,0xf57d4f7f,0x06f067aa,0x0a637dc5,0x113f9804,0x1b710b35,
    0x28db77f5,0x32caab7b,0x3c9ebe0a,0x431d67c4,0x4cc5d4be,0x597f299c,0x5fcb6fab,0x6c44198c,
  }
  local SHA512_KL = {
    0xd728ae22,0x23ef65cd,0xec4d3b2f,0x8189dbbc,0xf348b538,0xb605d019,0xaf194f9b,0xda6d8118,
    0xa3030242,0x45706fbe,0x4ee4b28c,0xd5ffb4e2,0xf27b896f,0x3b1696b1,0x25c71235,0xcf692694,
    0x9ef14ad2,0x384f25e3,0x8b8cd5b5,0x77ac9c65,0x592b0275,0x6ea6e483,0xbd41fbd4,0x831153b5,
    0xee66dfab,0x2db43210,0x98fb213f,0xbeef0ee4,0x3da88fc2,0x930aa725,0xe003826f,0x0a0e6e70,
    0x46d22ffc,0x5c26c926,0x5ac42aed,0x9d95b3df,0x8baf63de,0x3c77b2a8,0x47edaee6,0x1482353b,
    0x4cf10364,0xbc423001,0xd0f89791,0x0654be30,0xd6ef5218,0x5565a910,0x5771202a,0x32bbd1b8,
    0xb8d2d0c8,0x5141ab53,0xdf8eeb99,0xe19b48a8,0xc5c95a63,0xe3418acb,0x7763e373,0xd6b2b8a3,
    0x5defb2fc,0x43172f60,0xa1f0ab72,0x1a6439ec,0x23631e28,0xde82bde9,0xb2c67915,0xe372532b,
    0xea26619c,0x21c0c207,0xcde0eb1e,0xee6ed178,0x72176fba,0xa2c898a6,0xbef90dae,0x131c471b,
    0x23047d84,0x40c72493,0x15c9bebc,0x9c100d4c,0xcb3e42b6,0xfc657e2a,0x3ad6faec,0x4a475817,
  }

  local function add64(ah, al, bh, bl)
    local sl = al + bl
    local c = sl >= 4294967296 and 1 or 0
    return (ah + bh + c) % 4294967296, sl % 4294967296
  end
  local function rotr64(h, l, n)
    if n < 32 then
      return bor(rsh(h, n), lsh(l, 32 - n)), bor(rsh(l, n), lsh(h, 32 - n))
    elseif n == 32 then
      return l, h
    else
      local m = n - 32
      return bor(rsh(l, m), lsh(h, 32 - m)), bor(rsh(h, m), lsh(l, 32 - m))
    end
  end
  local function shr64(h, l, n)
    return rsh(h, n), bor(rsh(l, n), lsh(h, 32 - n))
  end

  local function sha512Bytes(msg)
    local len = #msg
    local bitLen = len * 8
    local rem = (len + 17) % 128
    local padLen = rem == 0 and 0 or (128 - rem)
    local hi = floor(bitLen / 4294967296)
    local lo = bitLen % 4294967296
    local data = msg .. "\128" .. string.rep("\0", padLen + 8) .. schar(
      floor(hi / 16777216) % 256, floor(hi / 65536) % 256, floor(hi / 256) % 256, hi % 256,
      floor(lo / 16777216) % 256, floor(lo / 65536) % 256, floor(lo / 256) % 256, lo % 256
    )
    local Hh = { 0x6a09e667,0xbb67ae85,0x3c6ef372,0xa54ff53a,0x510e527f,0x9b05688c,0x1f83d9ab,0x5be0cd19 }
    local Hl = { 0xf3bcc908,0x84caa73b,0xfe94f82b,0x5f1d36f1,0xade682d1,0x2b3e6c1f,0xfb41bd6b,0x137e2179 }
    local Wh, Wl = {}, {}
    for off = 1, #data, 128 do
      for i = 0, 15 do
        local p = off + i * 8
        local b1,b2,b3,b4,b5,b6,b7,b8 = sbyte(data, p, p + 7)
        Wh[i + 1] = b1 * 16777216 + b2 * 65536 + b3 * 256 + b4
        Wl[i + 1] = b5 * 16777216 + b6 * 65536 + b7 * 256 + b8
      end
      for i = 17, 80 do
        local xh, xl = Wh[i - 15], Wl[i - 15]
        local yh, yl = Wh[i - 2], Wl[i - 2]
        local r1h, r1l = rotr64(xh, xl, 1)
        local r8h, r8l = rotr64(xh, xl, 8)
        local s7h, s7l = shr64(xh, xl, 7)
        local s0h, s0l = bxor(bxor(r1h, r8h), s7h), bxor(bxor(r1l, r8l), s7l)
        local r19h, r19l = rotr64(yh, yl, 19)
        local r61h, r61l = rotr64(yh, yl, 61)
        local s6h, s6l = shr64(yh, yl, 6)
        local s1h, s1l = bxor(bxor(r19h, r61h), s6h), bxor(bxor(r19l, r61l), s6l)
        local th, tl = add64(Wh[i - 16], Wl[i - 16], s0h, s0l)
        th, tl = add64(th, tl, Wh[i - 7], Wl[i - 7])
        Wh[i], Wl[i] = add64(th, tl, s1h, s1l)
      end
      local ah, al = Hh[1], Hl[1]; local bh, bl = Hh[2], Hl[2]
      local ch, cl = Hh[3], Hl[3]; local dh, dl = Hh[4], Hl[4]
      local eh, el = Hh[5], Hl[5]; local fh, fl = Hh[6], Hl[6]
      local gh, gl = Hh[7], Hl[7]; local hh, hl = Hh[8], Hl[8]
      for i = 1, 80 do
        local e14h, e14l = rotr64(eh, el, 14)
        local e18h, e18l = rotr64(eh, el, 18)
        local e41h, e41l = rotr64(eh, el, 41)
        local S1h, S1l = bxor(bxor(e14h, e18h), e41h), bxor(bxor(e14l, e18l), e41l)
        local chh = bxor(band(eh, fh), band(bnot(eh), gh))
        local chl = bxor(band(el, fl), band(bnot(el), gl))
        local t1h, t1l = add64(hh, hl, S1h, S1l)
        t1h, t1l = add64(t1h, t1l, chh, chl)
        t1h, t1l = add64(t1h, t1l, SHA512_KH[i], SHA512_KL[i])
        t1h, t1l = add64(t1h, t1l, Wh[i], Wl[i])
        local a28h, a28l = rotr64(ah, al, 28)
        local a34h, a34l = rotr64(ah, al, 34)
        local a39h, a39l = rotr64(ah, al, 39)
        local S0h, S0l = bxor(bxor(a28h, a34h), a39h), bxor(bxor(a28l, a34l), a39l)
        local majh = bxor(bxor(band(ah, bh), band(ah, ch)), band(bh, ch))
        local majl = bxor(bxor(band(al, bl), band(al, cl)), band(bl, cl))
        local t2h, t2l = add64(S0h, S0l, majh, majl)
        hh, hl = gh, gl; gh, gl = fh, fl; fh, fl = eh, el
        eh, el = add64(dh, dl, t1h, t1l)
        dh, dl = ch, cl; ch, cl = bh, bl; bh, bl = ah, al
        ah, al = add64(t1h, t1l, t2h, t2l)
      end
      Hh[1], Hl[1] = add64(Hh[1], Hl[1], ah, al); Hh[2], Hl[2] = add64(Hh[2], Hl[2], bh, bl)
      Hh[3], Hl[3] = add64(Hh[3], Hl[3], ch, cl); Hh[4], Hl[4] = add64(Hh[4], Hl[4], dh, dl)
      Hh[5], Hl[5] = add64(Hh[5], Hl[5], eh, el); Hh[6], Hl[6] = add64(Hh[6], Hl[6], fh, fl)
      Hh[7], Hl[7] = add64(Hh[7], Hl[7], gh, gl); Hh[8], Hl[8] = add64(Hh[8], Hl[8], hh, hl)
    end
    local out = {}
    for i = 1, 8 do
      local h, l = Hh[i], Hl[i]
      out[#out + 1] = floor(h / 16777216) % 256; out[#out + 1] = floor(h / 65536) % 256
      out[#out + 1] = floor(h / 256) % 256; out[#out + 1] = h % 256
      out[#out + 1] = floor(l / 16777216) % 256; out[#out + 1] = floor(l / 65536) % 256
      out[#out + 1] = floor(l / 256) % 256; out[#out + 1] = l % 256
    end
    return out
  end

  -- ── Edwards25519 Point Arithmetic + Ed25519 Verify (TweetNaCl) ──
  local ED_L = {
    0xed,0xd3,0xf5,0x5c,0x1a,0x63,0x12,0x58,0xd6,0x9c,0xf7,0xa2,0xde,0xf9,0xde,0x14,
    0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0x10
  }

  local function modL(x)
    for i = 64, 33, -1 do
      local carry = 0
      local j = i - 32
      while j < i - 12 do
        x[j] = x[j] + carry - 16 * x[i] * ED_L[j - (i - 32) + 1]
        carry = floor((x[j] + 128) / 256)
        x[j] = x[j] - carry * 256
        j = j + 1
      end
      x[j] = x[j] + carry
      x[i] = 0
    end
    local carry = 0
    local q = floor(x[32] / 16)
    for j = 1, 32 do
      x[j] = x[j] + carry - q * ED_L[j]
      carry = floor(x[j] / 256)
      x[j] = x[j] - carry * 256
    end
    for j = 1, 32 do x[j] = x[j] - carry * ED_L[j] end
    local r = {}
    for i = 1, 32 do
      x[i + 1] = (x[i + 1] or 0) + floor(x[i] / 256)
      r[i] = x[i] % 256
    end
    return r
  end

  local function reduce512(hBytes)
    local x = {}
    for i = 1, 64 do x[i] = hBytes[i] end
    return modL(x)
  end

  local function neq25519(a, b)
    local c = pack25519(a)
    local d = pack25519(b)
    local diff = 0
    for i = 1, 32 do diff = bor(diff, bxor(c[i], d[i])) end
    return diff ~= 0
  end

  local function par25519(a)
    local d = pack25519(a)
    return band(d[1], 1)
  end

  local function edAdd(p, q)
    local a, b, c, d, t, e, f, g, h = gf(), gf(), gf(), gf(), gf(), gf(), gf(), gf(), gf()
    Z(a, p[2], p[1]); Z(t, q[2], q[1]); M(a, a, t)
    A(b, p[1], p[2]); A(t, q[1], q[2]); M(b, b, t)
    M(c, p[4], q[4]); M(c, c, D2)
    M(d, p[3], q[3]); A(d, d, d)
    Z(e, b, a); Z(f, d, c); A(g, d, c); A(h, b, a)
    M(p[1], e, f); M(p[2], h, g); M(p[3], g, f); M(p[4], e, h)
  end

  local function cswap(p, q, b)
    if b == 1 then
      for i = 1, 4 do sel25519(p[i], q[i], 1) end
    end
  end

  local function scalarmult(q_in, sBytes)
    local p = { gf(), gf({1}), gf({1}), gf() }
    local q = { gf(q_in[1]), gf(q_in[2]), gf(q_in[3]), gf(q_in[4]) }
    for i = 255, 0, -1 do
      local b = band(rsh(sBytes[floor(i / 8) + 1], i % 8), 1)
      cswap(p, q, b)
      edAdd(q, p)
      edAdd(p, p)
      cswap(p, q, b)
    end
    return p
  end

  local function scalarbase(sBytes)
    local q = { gf(X_BASE), gf(Y_BASE), gf({1}), gf() }
    M(q[4], X_BASE, Y_BASE)
    return scalarmult(q, sBytes)
  end

  local function packPoint(q)
    local tx, ty, zi = gf(), gf(), gf()
    inv25519(zi, q[3])
    M(tx, q[1], zi)
    M(ty, q[2], zi)
    local r = pack25519(ty)
    r[32] = bxor(r[32], lsh(par25519(tx), 7))
    return r
  end

  local function unpackneg(pBytes)
    local t, chk, num, den, den2, den4, den6 = gf(), gf(), gf(), gf(), gf(), gf(), gf()
    local r = { gf(), gf(), gf({1}), gf() }
    unpack25519(r[2], pBytes)
    S(num, r[2])
    M(den, num, D)
    Z(num, num, r[3])
    A(den, r[3], den)
    S(den2, den)
    S(den4, den2)
    M(den6, den4, den2)
    M(t, den6, num)
    M(t, t, den)
    pow2523(t, t)
    M(t, t, num)
    M(t, t, den)
    M(t, t, den)
    M(r[1], t, den)
    S(chk, r[1])
    M(chk, chk, den)
    if neq25519(chk, num) then M(r[1], r[1], I_SQRT) end
    S(chk, r[1])
    M(chk, chk, den)
    if neq25519(chk, num) then return nil end
    if par25519(r[1]) == rsh(pBytes[32], 7) then Z(r[1], gf0, r[1]) end
    M(r[4], r[1], r[2])
    return r
  end

  -- Canonical scalar check: S < L
  local function isCanonicalS(sBytes)
    for i = 32, 1, -1 do
      if sBytes[i] < ED_L[i] then return true end
      if sBytes[i] > ED_L[i] then return false end
    end
    return false
  end

  function ed25519VerifyHex(pubHex, msg, sigHex)
    if type(pubHex) ~= "string" or #pubHex ~= 64 then return false end
    if type(sigHex) ~= "string" or #sigHex ~= 128 then return false end
    if type(msg) ~= "string" then return false end
    local pubRaw = fromHex(pubHex)
    local sigRaw = fromHex(sigHex)
    if not pubRaw or not sigRaw then return false end
    local pubBytes, rBytes, sBytes = {}, {}, {}
    for i = 1, 32 do
      pubBytes[i] = sbyte(pubRaw, i)
      rBytes[i] = sbyte(sigRaw, i)
      sBytes[i] = sbyte(sigRaw, i + 32)
    end
    if not isCanonicalS(sBytes) then return false end
    local A_neg = unpackneg(pubBytes)
    if not A_neg then return false end
    local hBytes = sha512Bytes(sigRaw:sub(1, 32) .. pubRaw .. msg)
    local hRed = reduce512(hBytes)
    local p = scalarmult(A_neg, hRed)
    local q = scalarbase(sBytes)
    edAdd(p, q)
    local R_check = packPoint(p)
    local diff = 0
    for i = 1, 32 do diff = bor(diff, bxor(R_check[i], rBytes[i])) end
    return diff == 0
  end
end


  local _clone = G("clonefunction")
  if _type(_clone) == "function" then
    local okT, cf = _pcall(_clone, function() return 7 end)
    if not okT or _type(cf) ~= "function" then _clone = nil end
  end
  local function safeClone(fn)
    if _type(fn) ~= "function" then return nil end
    if _type(_clone) == "function" then
      local ok, c = _pcall(_clone, fn)
      if ok and _type(c) == "function" then return c end
    end
    return fn
  end

  local function intStr(v)
    local n = tonumber(v)
    if n ~= nil then return string.format("%.0f", n) end
    return _tostring(v or "")
  end

  local rawLoadDirect = G("loadstring") or G("load")
  local rawLoad = safeClone(rawLoadDirect)
  if _type(rawLoad) == "function" and rawLoad ~= rawLoadDirect then
    local okT, tf = _pcall(rawLoad, "return 9")
    local okR, rv = false, nil
    if okT and _type(tf) == "function" then okR, rv = _pcall(tf) end
    if not okR or rv ~= 9 then rawLoad = rawLoadDirect end
  end
  if _type(rawLoad) ~= "function" then return failClosed() end

  local function resolveHttp()
    for _, n in ipairs({ "request", "http_request", "httprequest", "request_async", "performrequest" }) do
      local direct = G(n)
      if _type(direct) == "function" then return safeClone(direct), direct end
    end
    for _, n in ipairs({ "syn", "http", "krnl", "fluxus", "wearedevs" }) do
      local t = G(n)
      if _type(t) == "table" and _type(t.request) == "function" then
        return safeClone(t.request), t.request
      end
    end
    return nil, nil
  end

  local httpFn, httpDirect = resolveHttp()
  if _type(httpFn) ~= "function" then return failClosed() end

  local HttpService = game:GetService("HttpService")
  local function jsonEncode(tbl)
    local j = G("json")
    if _type(j) == "table" and _type(j.encode) == "function" then
      local ok, s = _pcall(j.encode, tbl)
      if ok and _type(s) == "string" then return s end
    end
    return HttpService:JSONEncode(tbl)
  end
  local function jsonDecode(str)
    if _type(str) ~= "string" or #str == 0 then return nil end
    local j = G("json")
    if _type(j) == "table" and _type(j.decode) == "function" then
      local ok, t = _pcall(j.decode, str)
      if ok and _type(t) == "table" then return t end
    end
    local ok, t = _pcall(function() return HttpService:JSONDecode(str) end)
    return ok and _type(t) == "table" and t or nil
  end

  local function postJson(url, payload)
    local reqOpts = {
      Url = url, Method = "POST",
      Headers = { ["Content-Type"] = "application/json", ["Accept"] = "application/json" },
      Body = jsonEncode(payload),
    }
    local ok, r = _pcall(httpFn, reqOpts)
    if (not ok or _type(r) ~= "table") and httpDirect and httpDirect ~= httpFn then
      ok, r = _pcall(httpDirect, reqOpts)
      if ok and _type(r) == "table" then httpFn = httpDirect end
    end
    if not ok or _type(r) ~= "table" then return nil end
    local body = r.Body or r.body or r.content
    if _type(body) ~= "string" or #body == 0 then return nil end
    return jsonDecode(body)
  end

  local function randomScalar32()
    local g1, g2 = "", ""
    _pcall(function() g1 = HttpService:GenerateGUID(false) end)
    _pcall(function() g2 = HttpService:GenerateGUID(false) end)
    local ent = _tostring(g1) .. "|" .. _tostring(g2) .. "|" .. _tostring(_clock and _clock() or 0)
      .. "|" .. _tostring(_time and _time() or 0) .. "|" .. _tostring(math.random(1, 1000000000))
      .. "|" .. _tostring(game and game.JobId or "")
    return sha256Raw(ent)
  end

  local pid = ""
  _pcall(function()
    if game and game.PlaceId then pid = intStr(game.PlaceId) end
  end)

  local rawExec, rawCid, uid = "", "", ""
  _pcall(function()
    local gh = G("gethwid")
    if _type(gh) == "function" then
      local ok, v = _pcall(gh)
      if ok and _type(v) == "string" then
        v = v:gsub("%s+", "")
        if #v >= 8 then rawExec = v end
      end
    end
  end)
  _pcall(function()
    local cid = game:GetService("RbxAnalyticsService"):GetClientId()
    if _type(cid) == "string" then
      cid = cid:gsub("%s+", "")
      if #cid >= 8 then rawCid = cid end
    end
  end)
  _pcall(function()
    local lp = game:GetService("Players").LocalPlayer
    if lp and lp.UserId then uid = intStr(lp.UserId) end
  end)
  local fp = toHex(sha256Raw("pnghub:fp:v2|" .. rawExec .. "|" .. rawCid .. "|" .. uid)):sub(1, 32)

  -- 1. Authenticated ephemeral X25519 handshake
  local privA = randomScalar32()
  local pubAHex = toHex(x25519Base(privA))
  local hs = postJson(HS_URL, {
    purpose = "loader",
    c_pub = pubAHex,
    fp = fp,
    place_id = pid,
  })
  if _type(hs) ~= "table" or hs.ok ~= true then
    privA = nil
    return failClosed()
  end

  local hsSigInput = "hs|" .. _tostring(hs.token or "") .. "|" .. _tostring(hs.nonce or "")
    .. "|" .. _tostring(hs.s_pub or "") .. "|" .. pid .. "|" .. intStr(hs.ts)
  if not ed25519VerifyHex(ED_PUB, hsSigInput, _tostring(hs.sig or "")) then
    privA = nil
    return failClosed()
  end

  local srvPubRaw = fromHex(_tostring(hs.s_pub or ""))
  if not srvPubRaw or #srvPubRaw ~= 32 then
    privA = nil
    return failClosed()
  end
  local sharedRaw = x25519(privA, srvPubRaw)
  privA = nil
  if not sharedRaw or #sharedRaw ~= 32 then
    return failClosed()
  end
  local sharedHex = toHex(sharedRaw)

  -- 2. Redeem one-time handshake token for encrypted & signed Stage 2
  local ld = postJson(LD_URL, {
    token = hs.token,
    nonce = hs.nonce,
    fp = fp,
    place_id = pid,
    script = REQ_SCRIPT,
  })
  if _type(ld) ~= "table" or ld.ok ~= true or _type(ld.cipher) ~= "string" then
    sharedRaw, sharedHex = nil, nil
    return failClosed()
  end

  local salt = _tostring(ld.salt or "")
  local nonce = _tostring(hs.nonce or "")
  local padLen = tonumber(ld.pad) or 0
  local plainLen = tonumber(ld.plen) or 0

  -- Verify Ed25519 signature + HMAC-SHA256 before decryption
  local s2SigInput = "s2|" .. _tostring(ld.hmac or "") .. "|" .. salt .. "|" .. nonce .. "|" .. pid
  if not ed25519VerifyHex(ED_PUB, s2SigInput, _tostring(ld.sig or "")) then
    sharedRaw, sharedHex = nil, nil
    return failClosed()
  end

  local macKey = sha256Raw("s2mac:" .. sharedHex .. ":" .. nonce .. ":" .. pid .. ":" .. fp .. ":" .. salt)
  local macInput = ld.cipher .. "|" .. salt .. "|" .. nonce .. "|" .. pid .. "|" .. intStr(padLen) .. "|" .. intStr(plainLen)
  if hmacSha256Hex(macKey, macInput) ~= _tostring(ld.hmac or "") then
    sharedRaw, sharedHex, macKey = nil, nil, nil
    return failClosed()
  end
  macKey = nil

  local encKey = sha256Raw("s2enc:" .. sharedHex .. ":" .. nonce .. ":" .. pid .. ":" .. fp .. ":" .. salt)
  local framed = decryptSha256Ctr(b64Decode(ld.cipher), encKey)
  encKey = nil
  ld = nil

  if _type(framed) ~= "string" or plainLen <= 0 or (padLen + plainLen) > #framed then
    sharedRaw, sharedHex, framed = nil, nil, nil
    return failClosed()
  end
  local stage2Code = framed:sub(padLen + 1, padLen + plainLen)
  framed = nil

  local stageToken = hmacSha256Hex(sharedRaw, "stage-chain:" .. nonce .. ":" .. fp .. ":" .. pid):sub(1, 32)
  sharedRaw, sharedHex = nil, nil

  local okC, fn = _pcall(rawLoad, stage2Code)
  stage2Code = nil
  if _type(_gc) == "function" then _pcall(_gc, "step", 1) end
  if not okC or _type(fn) ~= "function" then
    return failClosed()
  end

  -- Private stage-chaining context passed as argument (zero _G exposure)
  local okR = _pcall(fn, { st = stageToken, ed = ED_PUB, fp = fp })
  fn = nil
  if _type(_gc) == "function" then _pcall(_gc, "step", 1) end
  if not okR then
    return failClosed()
  end
end
