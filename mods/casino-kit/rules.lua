local function build(strips, starters, words)
    words = words or {}
    assert(#starters == 3, "expected three picture names")
    for _, mode in ipairs({"normal", "bonus"}) do
        local strip = assert(strips[mode], "missing " .. mode .. " reels")
        for i = 1, 3 do
            assert(#strip[i] == 21, "expected 21 symbols per reel")
            for j = 1, 21 do
                local symbol = strip[i][j]
                assert(math.type(symbol) == "integer" and symbol >= 0 and
                    symbol <= (mode == "normal" and 5 or 33), "invalid reel symbol")
            end
        end
    end
    local rules = {
        lines = {{0,0,0}, {-1,-1,-1}, {1,1,1}, {-1,0,1}, {1,0,-1}},
        payouts = {[0]=0, 15, 10, 2, 100, 100},
        starters = starters,
    }

    function rules.symbol(col, position, bonus)
        local strip = bonus and strips.bonus or strips.normal
        local id = strip[col][position%21+1]
        if id<=6 then return id end
        -- The picture cells are stored down each column, the reel table across rows.
        local j = (id-7)%9
        return id-j+j%3*3+j//3
    end

    function rules.score(stops, bet, extra)
        local total, wins, jackpot, replay = 0, {}, nil, false
        local apricorn = false
        for i=1,bet*2-1 do
            local line = rules.lines[i]
            local a = rules.symbol(1,stops[1]+line[1])
            local b = rules.symbol(2,stops[2]+line[2])
            local c = rules.symbol(3,stops[3]+line[3])
            if a==3 then
                if not apricorn then total,wins[i],apricorn = total+2,1,true end
            elseif a==b and b==c then
                wins[i] = 3
                if a==0 then replay = true
                elseif a>=4 then
                    jackpot = math.max(jackpot or 0,a)
                    total = total+100+(a-3)*(extra or 0)
                else total = total+rules.payouts[a] end
            end
        end
        return total, wins, jackpot, replay
    end

    -- The target is the center of the three consecutive picture cells.
    function rules.target(starter)
        return (3-starter)*7+1
    end

    function rules.bonusPrize(bonus)
        return 20+bonus.speed*(bonus.successes//2)
    end

    function rules.bonusScore(stops, bonus)
        local target = rules.target(bonus.starter)
        for i=1,3 do if stops[i]~=target then return 0 end end
        return rules.bonusPrize(bonus)
    end

    -- A small forward slip can favour the pair indicated by the painter.
    -- Keep the same physical stop for scoring and display.
    function rules.stop(col, position, s)
        local nearest = ((position+12)//24)%21
        if s.bonus then
            local target = rules.target(s.bonus.starter)
            if (target-nearest)%21 <= 3-s.bonus.speed then return target end
        elseif s.paint~=0 and math.random(4)==1 then
            for distance=0,3 do
                local symbol = rules.symbol(col,nearest+distance)
                if (s.paint==1 and symbol>=4) or (s.paint==2 and (symbol==1 or symbol==2)) then
                    return (nearest+distance)%21
                end
            end
        end
        return nearest
    end

    function rules.finish(s)
        s.wins,s.win,s.replay = {},0,false
        if s.bonus then
            local b = s.bonus
            s.win = rules.bonusScore(s.stops,b)
            if s.win>0 then
                s.wins = {3,3,3}
                b.successes = b.successes+1
            end
            b.left = b.left-1
            if b.left==0 then
                s.paint,s.mood,s.extra,s.bonus = 1,-b.successes,0,nil
                s.notice = (words.bonus and words.bonus(b.successes) or "Bonus: "..b.successes.." matched")
            else s.notice = s.win>0 and (words.complete or "Picture complete!") or (words.retry or "Try again!") end
            return
        end
        local jackpot
        s.win,s.wins,jackpot,s.replay = rules.score(s.stops,s.bet,s.extra)
        if jackpot then
            s.pending = {left=jackpot==5 and 15 or 8,successes=0,speed=math.min(3,s.chain+1)}
            s.replay = false
            s.notice = (words.jackpot and words.jackpot(s.pending.left) or "Jackpot! "..s.pending.left.." rounds")
            return
        end
        s.notes = next(s.wins) and math.random(0,3) or 0
        s.extra = math.min(99,s.extra+2*s.notes)
        if s.win>0 then
            s.notice = (words.won and words.won(s.win) or "Won "..s.win.." coins!")
        else s.notice = s.replay and (words.replay or "Replay!") or (words.retry or "Try again!") end
        if s.replay then s.notice = (words.freeReplay or "Free replay!") end
        if s.mood<=0 and not next(s.wins) then
            s.mood = s.mood+1
        elseif s.mood>0 then
            for i=1,s.bet*2-1 do
                local line = rules.lines[i]
                local a = rules.symbol(1,s.stops[1]+line[1])
                if a>=4 and a==rules.symbol(2,s.stops[2]+line[2]) then
                    s.mood = s.mood+math.random(4)
                end
            end
            if math.random(16)<=s.mood then
                s.paint = (s.paint+math.random(2))%3
                s.mood = -math.random(15)
                if s.paint~=1 then s.chain=0 end
            end
        end
    end
    return rules
end

return build --[[@as BuildCasinoRules]]
