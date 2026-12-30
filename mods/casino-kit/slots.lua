local Economy = require("mods.shop-kit.economy")
local function build(config)
    local words = config.words or {}
    local G, slots = Mod.Game, {}
    local rules, screen, zone = config.rules, config.screen, assert(config.zone)
    local retry, sound, music = config.retry, config.sound, config.music
    local coins, setCoins = config.wallet.balance, config.wallet.set
    local price, pack = config.price, config.pack
    assert(math.type(price) == "integer" and price > 0, "invalid coin price")
    assert(math.type(pack) == "integer" and pack > 0 and pack <= math.maxinteger // price, "invalid pack size")
    local cost = tostring(pack*price):reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
    local offer = (words.offer and words.offer(pack, cost) or pack .. " coins for " .. cost .. "?")

    function slots.buy(n)
        assert(math.type(n) == "integer" and n > 0 and n <= math.maxinteger // price, "invalid coin amount")
        local paid = Economy.exchange(Economy.money, n*price, config.wallet, n)
        G.PlaySound(paid and sound.cash or sound.empty)
        return paid
    end

    local function spin(s, offsets)
        s.spinning,s.next,s.wins,s.win,s.notice = true,1,{},0,nil
        assert(setCoins(s.coins-s.cost), "coin debit refused")
        s.notes,s.payIn = 0,nil
        if s.pending then
            s.bonus,s.chain,s.pending = s.pending,s.pending.speed,nil
        end
        if s.bonus then s.bonus.starter = math.random(3) end
        s.showBonus,s.replay = s.bonus~=nil,false
        s.stops,s.brakes = {},{}
        for col=1,3 do offsets[col] = math.random(21)*24%504 end
        if s.bonus then
            local locked = math.max(0,2-s.bonus.successes//3-(s.bonus.speed-1))
            for col=1,locked do
                s.stops[col] = rules.target(s.bonus.starter)
                offsets[col] = s.stops[col]*24
                s.brakes[col] = {t=8}
            end
            s.next = locked+1
        end
        G.PlaySound(sound.spin)
    end

    local function step(s, offsets, stop)
        if stop and s.next<=3 then
            local col = s.next
            local target = rules.stop(col,offsets[col],s)
            s.brakes[col] = {start=offsets[col],travel=(target*24-offsets[col]+12)%504-12,t=0}
            s.stops[col],s.next = target,col+1
            G.PlaySound(s.brakes[col].travel>12 and sound.slide or sound.stop)
        end
        for col=1,3 do
            local brake = s.brakes[col]
            if not brake then
                offsets[col] = (offsets[col]+(s.bonus and 1+s.bonus.speed or 4))%504
            elseif brake.t<8 then
                brake.t = brake.t+1
                offsets[col] = math.floor(brake.start+brake.travel*(1-(1-brake.t/8)^2)+.5)%504
            end
        end
        if s.next==4 and s.brakes[3].t==8 then
            s.spinning = false
            rules.finish(s)
            assert(Economy.credit(config.wallet, s.win), "coin payout refused")
            if s.win>0 then s.payIn = 22 end
            G.PlaySound(s.pending and sound.jackpot or s.replay and sound.replay
                or s.win>=20 and sound.bonus or s.win>0 and sound.win or sound.miss)
        end
    end

    function slots.play()
        local original = G.FieldMusic()
        local render = screen()
        local s = {offer=offer,bet=1,wins={},win=0,paint=0,mood=0,extra=0,chain=0}
        local offsets = {24,96,48}
        local previous, tick, track = 0xfff,0,original
        local function leave()
            if track~=original and G.Zone()==zone then retry(G.ChangeMusic,original,8,8) end
        end
        while G.Zone()==zone do
            local wanted = s.bonus and music.bonus or music.game
            if original and wanted~=track and G.ChangeMusic(wanted,8,8) then track=wanted end
            if s.payIn then
                s.payIn = s.payIn-1
                if s.payIn==0 then
                    G.PlaySound(s.win>=100 and sound.pay or sound.coin)
                    s.payIn = nil
                end
            end
            s.coins = coins()
            s.cost = s.replay and 0 or (s.pending or s.bonus) and 1 or s.bet
            local held,x,y = G.PixelScreen(384,216,render(s,offsets,tick))
            if not held then return leave() end
            local key = held & ~previous
            previous,tick = held,tick+1
            local function hit(l,t,r,b) return x>=l and x<r and y>=t and y<b end
            local back = key&2~=0 or hit(301,192,384,216)
            local accept = key&1~=0 or hit(0,192,131,216) or hit(44,32,212,140)
            local buy = key&1024~=0 or hit(225,192,301,216)
            if s.spinning then
                step(s,offsets,accept)
            elseif s.buying then
                if back or accept then
                    s.buying,s.notice = false,nil
                    if accept and not back then
                        s.notice = slots.buy(pack) and (words.added and words.added(pack) or pack.." coins added!") or (words.funds or "Not enough money")
                    end
                end
            elseif s.leaving then
                if accept then
                    -- Do not let the same A press interact with the cabinet again.
                    while held and held&1~=0 and G.Zone()==zone do
                        coroutine.yield()
                        held = G.PixelScreen(384,216,render(s,offsets,tick))
                    end
                    return leave()
                end
                if back then s.leaving=false end
            elseif back then
                if s.bonus or s.pending or s.replay then s.leaving=true else return leave() end
            elseif buy or ((accept or key&128~=0) and s.coins<s.cost) then
                G.PlaySound(sound.open)
                s.buying,s.notice = true,nil
            elseif (key&112~=0 or hit(131,192,225,216)) and not (s.replay or s.bonus or s.pending) then
                s.bet = (s.bet-1+((key&32~=0 or hit(131,192,178,216)) and -1 or 1))%3+1
                s.notice,s.win,s.wins = nil,0,{}
                G.PlaySound(sound.bet)
            elseif accept or key&128~=0 then
                spin(s, offsets)
            end
            coroutine.yield()
        end
    end
    return slots
end

return build --[[@as BuildCasinoSlots]]
