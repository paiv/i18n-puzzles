#!/usr/bin/env julia
using Dates
using TimeZones


function parserec(s)
    s, t, ws = split(s, '\t', keepempty=false)
    df = dateformat"d U yyyy"
    h = Date.(split(ws, ';', keepempty=false), df)
    return (s, TimeZone(t, TimeZones.Class(:ALL)), h)
end


function parsenotes(text)
    rs = parserec.(split(text, '\n', keepempty=false))
    a = filter(startswith("TOPlap")∘first, rs)
    b = filter(!startswith("TOPlap")∘first, rs)
    return (a, b)
end


function expandrec(rec, Y, office::Bool)
    _, tz, holiday = rec
    hs = Time(8, 30):Minute(1):Time(16, 59, 59)
    se = [DateTime(Y-1, 12, 31), DateTime(Y+1, 1, 2)]
    s, e = astimezone.(ZonedDateTime.(se, tz"UTC"), tz)
    se = s:Minute(1):e
    ts = [t for t in se if dayofweek(t) in 1:5 &&
        Time(t) in hs && Date(t) ∉ holiday]
    q = astimezone.(ts, tz"UTC") .|> DateTime
end


function expandrec(rec, Y)
    _, tz, holiday = rec
    hs = Time(0):Minute(1):Time(23, 59, 59)
    se = [DateTime(Y, 1, 1), DateTime(Y, 12, 31, 23, 59, 59)]
    s, e = astimezone.(ZonedDateTime.(se, tz"UTC"), tz)
    se = s:Minute(1):e
    ts = [t for t in se if dayofweek(t) in 1:5 &&
        Time(t) in hs && Date(t) ∉ holiday]
    q = Set(astimezone.(ts, tz"UTC") .|> DateTime)
end


function solve(text, Y=2022)
    ofs, cus = parsenotes(text)
    rs = mapreduce(union!, ofs) do r
        expandrec(r, Y, true)
    end
    a, b = extrema(cus) do r
        setdiff!(expandrec(r, Y), rs) |> length
    end
    return (b - a)
end


function @main(args)
    data = readchomp("day15-test.in")
    @assert solve(data) == 3030

    data = readchomp("day15.in")
    println(solve(data))
    return 0
end
