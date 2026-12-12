local HttpService = game:GetService("HttpService")
local CoreGui = game:GetService("CoreGui")

local function dapatkanLangkahTerbaik(fenString)
    local reqFunc = (syn and syn.request) or (http and http.request) or http_request or request
    if not reqFunc then
        return "Executor tidak mendukung HTTP"
    end

    local response = reqFunc({
        Url = "https://chess-api.com" .. "/v1",
            
        Method = "POST",
        Headers = {
            ["Content-Type"] = "application/json"
        },
        Body = HttpService:JSONEncode({
            fen = fenString,
            depth = 12
        })
    })

    if response and response.StatusCode == 200 then
        local data = HttpService:JSONDecode(response.Body)
        return data.move or "Tidak ditemukan"
    end
    return "Gagal terhubung"
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "RochessAssistTest"
screenGui.Parent = CoreGui

local label = Instance.new("TextLabel")
label.Size = UDim2.new(0, 220, 0, 50)
label.Position = UDim2.new(0.5, -110, 0.1, 0)
label.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
label.TextColor3 = Color3.fromRGB(255, 255, 255)
label.TextScaled = true
label.Text = "Menghitung langkah..."
label.Parent = screenGui

local hasil = dapatkanLangkahTerbaik("rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq - 0 1")
label.Text = "Langkah Terbaik: " .. tostring(hasil)
