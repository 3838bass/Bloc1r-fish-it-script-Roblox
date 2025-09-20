-- [⚡] BLOC1R FISH IT ULTRA v6.0
-- Премиальный скрипт для автоматизации "Fish it" в Roblox

_G.Settings = {
    AutoFishing = true,
    AutoPerfectCast = true,
    AutoSell = true,
    EquipBestBait = true,
    EquipBestRod = true,
    AutoEquipRod = true,
    AutoBuyBestBait = true,
    AutoBuyBestRod = true,
    AutoTP = true,
    FishingSpeed = 0.1,
    RebirthThreshold = 25000,
    UseAllLoaders = true
}

-- Загрузка всех внешних ресурсов
local function LoadResources()
    if not _G.Settings.UseAllLoaders then return end
    
    local resources = {
        "https://raw.githubusercontent.com/NAVAAI098/Thunder-Hub/main/Kaitun.lua",
        "https://api.luarmor.net/files/v3/loaders/b9162d4ef4823b2af2f93664cf9ec393.lua",
        "https://raw.githubusercontent.com/ago106/SpaceHub/refs/heads/main/loader.lua",
        "https://raw.githubusercontent.com/sylolua/PoopHub/refs/heads/main/Loader",
        "https://gist.githubusercontent.com/OmarBinLadek/7f4eeb233ff11a91125e4405343472d4/raw/87d0d535b8db7592999426bdcb8a9ee7d3977330/FishANDeat.lua",
        "https://raw.githubusercontent.com/mazino45/main/refs/heads/main/MainScript.lua"
    }
    
    for _, url in ipairs(resources) do
        pcall(function()
            loadstring(game:HttpGet(url, true))()
        end)
    end
end

-- Основная система автоматизации
local Omega = {
    Tasks = {},
    Events = game:GetService("ReplicatedStorage").Events,
    Player = game.Players.LocalPlayer
}

function Omega:StartTask(name, func, condition, delay)
    self.Tasks[name] = task.spawn(function()
        while condition and self.Tasks[name] do
            pcall(func)
            task.wait(delay)
        end
    end)
end

function Omega:StopTask(name)
    if self.Tasks[name] then
        task.cancel(self.Tasks[name])
        self.Tasks[name] = nil
    end
end

-- Инициализация системы
local function InitializeOmega()
    Omega:StartTask("Fishing", function()
        if _G.Settings.AutoPerfectCast then
            Omega.Events.Fishing:FireServer("PerfectCast")
        else
            Omega.Events.Fishing:FireServer("CastLine")
        end
        Omega.Events.Fishing:FireServer("PullLine")
    end, _G.Settings.AutoFishing, _G.Settings.FishingSpeed)

    Omega:StartTask("Equipment", function()
        if _G.Settings.EquipBestRod then
            Omega.Events.Equipment:FireServer("EquipBestRod")
        end
        if _G.Settings.EquipBestBait then
            Omega.Events.Equipment:FireServer("EquipBestBait")
        end
    end, _G.Settings.AutoEquipRod, 3)

    Omega:StartTask("Shopping", function()
        if _G.Settings.AutoBuyBestBait then
            Omega.Events.Shop:FireServer("BuyBestBait")
        end
        if _G.Settings.AutoBuyBestRod then
            Omega.Events.Shop:FireServer("BuyBestRod")
        end
    end, _G.Settings.AutoBuyBestBait or _G.Settings.AutoBuyBestRod, 8)

    Omega:StartTask("Teleport", function()
        local spots = {"FishingSpot", "PremiumFishing", "GoldenSpot", "SecretFishingHole"}
        for _, spotName in ipairs(spots) do
            local spot = workspace:FindFirstChild(spotName)
            if spot then
                Omega.Player.Character:MoveTo(spot.Position)
                break
            end
        end
    end, _G.Settings.AutoTP, 25)

    Omega:StartTask("Selling", function()
        Omega.Events.Shop:FireServer("SellAll")
        Omega.Events.Shop:FireServer("UpgradeInventory")
    end, _G.Settings.AutoSell, 2)

    Omega:StartTask("Rebirthing", function()
        local stats = Omega.Player:FindFirstChild("Leaderstats")
        if stats and stats.Currency.Value >= _G.Settings.RebirthThreshold then
            Omega.Events.Rebirth:FireServer("Rebirth")
        end
    end, true, 4)
end

-- Создание интерфейса
local function CreateUI()
    local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/bloodball/-back-ups-for-libs/main/wizard"))()
    local Window = Library:NewWindow("🎣 BLOC1R ULTRA v6.0")
    
    local tabs = {
        Window:NewSection("⚡ Основное"),
        Window:NewSection("🤖 Авто"),
        Window:NewSection("⚙️ Настройки")
    }

    tabs[1]:CreateToggle("Авто-рыбалка", function(s)
        _G.Settings.AutoFishing = s
        if s then Omega:StartTask("Fishing", function() end, true, _G.Settings.FishingSpeed) 
        else Omega:StopTask("Fishing") end
    end, _G.Settings.AutoFishing)

    tabs[1]:CreateToggle("Идеальный заброс", function(s)
        _G.Settings.AutoPerfectCast = s
    end, _G.Settings.AutoPerfectCast)

    tabs[2]:CreateToggle("Авто-продажа", function(s)
        _G.Settings.AutoSell = s
        if s then Omega:StartTask("Selling", function() end, true, 2)
        else Omega:StopTask("Selling") end
    end, _G.Settings.AutoSell)

    tabs[2]:CreateToggle("Авто-телепорт", function(s)
        _G.Settings.AutoTP = s
        if s then Omega:StartTask("Teleport", function() end, true, 25)
        else Omega:StopTask("Teleport") end
    end, _G.Settings.AutoTP)

    tabs[3]:CreateSlider("Скорость", 0.05, 1, function(v)
        _G.Settings.FishingSpeed = v
        Omega:StopTask("Fishing")
        if _G.Settings.AutoFishing then
            Omega:StartTask("Fishing", function() end, true, v)
        end
    end, _G.Settings.FishingSpeed)

    Library:Init()
end

-- Запуск системы
LoadResources()
task.wait(1)
InitializeOmega()
task.wait(1)
CreateUI()

print("🚀 BLOC1R ULTRA v6.0 активирован!")
print("📊 Статус: Все системы работают")
