#!/usr/bin/env julia


const sk = 10//33
const shaku = Dict(
    '尺'=>sk,
    '間'=>6sk,
    '丈'=>10sk,
    '町'=>360sk,
    '里'=>12960sk,
    '寸'=>sk/10,
    '分'=>sk/100,
    '厘'=>sk/1000,
    '毛'=>sk/10000,
)

const nums = Dict(
    '一'=>1,
    '二'=>2,
    '三'=>3,
    '四'=>4,
    '五'=>5,
    '六'=>6,
    '七'=>7,
    '八'=>8,
    '九'=>9,
    '十'=>10,
)

const pnums = Dict(
    '十'=>10,
    '百'=>100,
    '千'=>1000,
    '万'=>10000,
    '億'=>100000000,
)


function jpnum(s)
    x = u = n = 0
    state = 0
    for c in s
        if c == '億' || c == '万'
            x += max(1, u + n) * pnums[c]
            u = n = 0
            state = 0
        elseif c == '千' || c == '百'
            u += max(1, n) * pnums[c]
            n = 0
            state = 0
        elseif c == '十'
            if n > 0
                u += n * pnums[c]
                n = 0
            else
                n = 10
                state = 1
            end
        else
            if state == 1
                u += n
                state = 0
            end
            n = nums[c]
        end
    end
    r = x + u + n
end


function jpval(s)
    cs = collect(strip(s))
    a,b = shaku[cs[end]], jpnum(cs[1:end-1])
    shaku[cs[end]] * jpnum(cs[1:end-1])
end


function parsemul(s)
    prod(jpval.(split(s, '×')))
end


function solve(text)
    sum(parsemul, split(text, '\n', keepempty=false)) |> Int
end


function @main(args)
    @assert jpnum("三百") == 300
    @assert jpnum("四千") == 4000
    @assert jpnum("五万") == 50000
    @assert jpnum("三百二十一") == 321
    @assert jpnum("六百十二") == 612
    @assert jpnum("四十二万四十二") == 420042
    @assert jpnum("九万九千九百九十九") == 99999
    @assert jpnum("七百四十四万千五百") == 7441500
    @assert jpnum("九億八千七百六十五万四千三百二十一") == 987654321
    @assert jpval("二百四十二町") == 242 * 360sk

    data = raw"""
    二百四十二町 × 三百五十一丈
    七十八寸 × 二十一万七千八百厘
    七万二千三百五十八町 × 六百十二分
    六寸 × 三十万七千九十八尺
    九間 × 三万三千百五十四里
    六百毛 × 七百四十四万千五百厘
    七十八億二千八十三万五千毛 × 二十八万八千六百毛
    三百七十四万二千五百三十厘 × 六百七十一万七千厘
    """
    @assert solve(data) == 2177741195

    data = readchomp("day14.in")
    println(solve(data))
    return 0
end
