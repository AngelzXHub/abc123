repeat task.wait() until game:IsLoaded()

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")

local Chess = ReplicatedStorage:WaitForChild("Chess", 10)
local ChessClient = ReplicatedStorage:WaitForChild("ChessClient", 10)
if not Chess or not ChessClient then return end

local Engine = require(Chess:WaitForChild("Engine"))
local App = require(ChessClient:WaitForChild("App"))

local function getStockfish(fen, depth)
    local url = "https://stockfish.online/api/s/v2.php?fen=" .. HttpService:UrlEncode(fen) .. "&depth=" .. tostring(depth or 15)
    local ok, res = pcall(function() return game:HttpGet(url) end)
    if not ok or not res then return nil end
    local success, data = pcall(function() return HttpService:JSONDecode(res) end)
    if not success or not data or data.success ~= true then return nil end
    local best = data.bestmove and (data.bestmove:match("bestmove%s+([a-h][1-8][a-h][1-8][qrbn]?)") or data.bestmove:match("^([a-h][1-8][a-h][1-8][qrbn]?)$"))
    return best
end

task.spawn(function()
    while true do
        local session = App.session
        if session and session.engine and session.myColor and session.engine.side == session.myColor and not session.over then
            local fen = session.engine:getFen()
            local bestUci = getStockfish(fen, 15)
            if bestUci then
                local from = Engine.algToIndex64(bestUci:sub(1,2))
                local to = Engine.algToIndex64(bestUci:sub(3,4))
                if from and to then
                    print(pcall(function() App.onBoardMove(from, to, 0, false) end))
                    task.wait(1.5)
                end
            end
        end
        task.wait(math.random(0.5, 1))
    end
end)

queueonteleport(game:HttpGet("https://raw.githubusercontent.com/AngelzXHub/abc123/refs/heads/main/RoChess.luau"))
