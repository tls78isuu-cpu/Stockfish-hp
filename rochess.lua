local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")

local player = Players.LocalPlayer

-- 1. Siapkan layar transparan untuk panah oranye
local gui = Instance.new("ScreenGui")
gui.Name = "RochessAutoArrow"
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.Parent = CoreGui

-- 2. Fungsi menggambar garis panah oranye + kepala panah
local function gambarPanah(petakAsal, petakTujuan)
    for _, v in ipairs(gui:GetChildren()) do
        if v.Name == "PanahOranye" then v:Destroy() end
    end
    if not petakAsal or not petakTujuan then return end

    local awal = petakAsal.AbsolutePosition + (petakAsal.AbsoluteSize / 2)
    local akhir = petakTujuan.AbsolutePosition + (petakTujuan.AbsoluteSize / 2)
    local jarak = (akhir - awal).Magnitude
    local tengah = (awal + akhir) / 2
    local sudut = math.deg(math.atan2(akhir.Y - awal.Y, akhir.X - awal.X))

    local garis = Instance.new("Frame")
    garis.Name = "PanahOranye"
    garis.AnchorPoint = Vector2.new(0.5, 0.5)
    garis.Position = UDim2.new(0, tengah.X, 0, tengah.Y)
    garis.Size = UDim2.new(0, jarak, 0, 10)
    garis.Rotation = sudut
    garis.BackgroundColor3 = Color3.fromRGB(255, 140, 0)
    garis.BorderSizePixel = 0
    garis.ZIndex = 10
    garis.Parent = gui

    -- Ujung penanda petak tujuan
    local ujung = Instance.new("Frame")
    ujung.Name = "PanahOranye"
    ujung.AnchorPoint = Vector2.new(0.5, 0.5)
    ujung.Position = UDim2.new(0, akhir.X, 0, akhir.Y)
    ujung.Size = UDim2.new(0, 18, 0, 18)
    ujung.Rotation = 45
    ujung.BackgroundColor3 = Color3.fromRGB(255, 140, 0)
    ujung.BorderSizePixel = 0
    ujung.ZIndex = 11
    ujung.Parent = gui
end

-- 3. Fungsi meminta langkah terbaik dari API Stockfish 19
local function mintaLangkah(fenString)
    local reqFunc = (syn and syn.request) or (http and http.request) or http_request or request
    if not reqFunc then return nil end

    local endpoint = "https://" .. "chess-api" .. ".com/v1"
    local ok, res = pcall(function()
        return reqFunc({
            Url = endpoint,
            Method = "POST",
            Headers = { ["Content-Type"] = "application/json" },
            Body = HttpService:JSONEncode({ fen = fenString, depth = 12 })
        })
    end)

    if ok and res and res.StatusCode == 200 then
        local data = HttpService:JSONDecode(res.Body)
        return data.move
    end
    return nil
end

-- 4. Pencari papan catur otomatis (mencari container yang punya 64 petak)
local function cariPapan()
    for _, obj in ipairs(player.PlayerGui:GetDescendants()) do
        if obj:IsA("GuiObject") and #obj:GetChildren() >= 64 then
            if obj:FindFirstChild("a1") or obj:FindFirstChild("e2") or obj:FindFirstChild("1") then
                return obj
            end
        end
    end
    return nil
end

-- 5. Pembaca isi bidak pada satu petak (sesuaikan dengan nama objek bidak di Rochess)
local kodeBidak = {
    pawn = "p", knight = "n", bishop = "b",
    rook = "r", queen = "q", king = "k"
}

local function bacaPetak(petakObj)
    for _, child in ipairs(petakObj:GetDescendants()) do
        local nama = child.Name:lower()
        for kunci, huruf in pairs(kodeBidak) do
            if nama:find(kunci) then
                -- Cek apakah bidak Putih (huruf besar) atau Hitam (huruf kecil)
                local isPutih = nama:find("white") or nama:find("w_")
                if child:IsA("ImageLabel") and child.ImageColor3.R > 0.7 then
                    isPutih = true
                end
                return isPutih and huruf:upper() or huruf
            end
        end
    end
    return nil
end

-- 6. Menyusun 64 petak menjadi teks FEN
local kolom = {"a", "b", "c", "d", "e", "f", "g", "h"}
local function buatFEN(papan, giliran)
    local barisList = {}
    for baris = 8, 1, -1 do
        local strBaris = ""
        local kosong = 0
        for _, kol in ipairs(kolom) do
            local namaPetak = kol .. tostring(baris)
            local objPetak = papan:FindFirstChild(namaPetak)
            local simbol = objPetak and bacaPetak(objPetak) or nil
            if simbol then
                if kosong > 0 then strBaris = strBaris .. tostring(kosong); kosong = 0 end
                strBaris = strBaris .. simbol
            else
                kosong = kosong + 1
            end
        end
        if kosong > 0 then strBaris = strBaris .. tostring(kosong) end
        table.insert(barisList, strBaris)
    end
    return table.concat(barisList, "/") .. " " .. giliran .. " KQkq - 0 1"
end

-- 7. Loop utama otomatis saat duduk di kursi Rochess
task.spawn(function()
    local fenTerakhir = ""
    while task.wait(0.8) do
        local papan = cariPapan()
        if papan then
            -- Coba deteksi giliran putih ("w") atau hitam ("b")
            local fenSekarang = buatFEN(papan, "w")
            if fenSekarang ~= fenTerakhir then
                fenTerakhir = fenSekarang
                local move = mintaLangkah(fenSekarang)
                if move and #move >= 4 then
                    local asal = papan:FindFirstChild(move:sub(1, 2))
                    local tujuan = papan:FindFirstChild(move:sub(3, 4))
                    gambarPanah(asal, tujuan)
                end
            end
        end
    end
end)
