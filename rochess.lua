local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")

local player = Players.LocalPlayer

-- 1. Buat UI status dan wadah panah
local gui = Instance.new("ScreenGui")
gui.Name = "RochessAssistUI"
gui.IgnoreGuiInset = true
gui.Parent = CoreGui

local label = Instance.new("TextLabel")
label.Size = UDim2.new(0, 280, 0, 45)
label.Position = UDim2.new(0.5, -140, 0.03, 0)
label.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
label.TextColor3 = Color3.fromRGB(255, 165, 0)
label.TextScaled = true
label.Text = "Menghubungkan Stockfish..."
label.Parent = gui

-- 2. Fungsi menggambar garis panah oranye di layar
local function gambarPanah(titikAwal, titikAkhir)
    for _, child in ipairs(gui:GetChildren()) do
        if child.Name == "PanahPetunjuk" then child:Destroy() end
    end

    local jarak = (titikAkhir - titikAwal).Magnitude
    local tengah = (titikAwal + titikAkhir) / 2
    local sudut = math.deg(math.atan2(titikAkhir.Y - titikAwal.Y, titikAkhir.X - titikAwal.X))

    local garis = Instance.new("Frame")
    garis.Name = "PanahPetunjuk"
    garis.AnchorPoint = Vector2.new(0.5, 0.5)
    garis.Position = UDim2.new(0, tengah.X, 0, tengah.Y)
    garis.Size = UDim2.new(0, jarak, 0, 10)
    garis.Rotation = sudut
    garis.BackgroundColor3 = Color3.fromRGB(255, 140, 0)
    garis.BorderSizePixel = 0
    garis.Parent = gui
end

-- 3. Tes koneksi ke API Stockfish (memakai URL aman agar tidak terpotong)
task.spawn(function()
    local reqFunc = (syn and syn.request) or (http and http.request) or http_request or request
    if not reqFunc then
        label.Text = "Executor tidak mendukung HTTP"
        return
    end

    local apiUrl = "https://" .. "chess-api" .. ".com/v1"
    local ok, res = pcall(function()
        return reqFunc({
            Url = apiUrl,
            Method = "POST",
            Headers = { ["Content-Type"] = "application/json" },
            Body = HttpService:JSONEncode({
                fen = "rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq - 0 1",
                depth = 10
            })
        })
    end)

    if not ok then
        label.Text = "Error: " .. tostring(res)
    elseif res and res.StatusCode == 200 then
        local data = HttpService:JSONDecode(res.Body)
        local move = tostring(data.move)
        label.Text = "Langkah Terbaik: " .. move
        -- Gambar contoh panah uji coba di tengah layar
        gambarPanah(Vector2.new(300, 200), Vector2.new(400, 300))
    else
        label.Text = "Gagal HTTP: " .. tostring(res and res.StatusCode)
    end
end)

-- 4. Cetak nama folder papan Rochess ke Console (/console)
for _, obj in ipairs(player.PlayerGui:GetDescendants()) do
    if obj.Name:lower():find("board") or obj.Name == "e2" or obj.Name == "e4" then
        print("[ROCHESS UI]:", obj:GetFullName())
    end
end
