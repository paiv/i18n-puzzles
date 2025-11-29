#!/usr/bin/env julia
using Dates
using TimeZones


function solve(text)
    df = dateformat"yyyy-mm-dd HH:MM:SS"
    dbv = ["2018c", "2018g", "2021b", "2023d"]
    lines = split(text, '\n', keepempty=false)
    names = Set(strip(last(split(s, ';'))) for s in lines)
    data = Dict(s=>ZonedDateTime[] for s in names)
    for (i,v) in pairs(dbv)
        TimeZones.build(v)
        for s in lines
            t,k = strip.(split(s, ';'))
            try
                d = ZonedDateTime(DateTime(t, df), TimeZone(k))
                push!(data[k], astimezone(d, tz"UTC"))
            catch AmbiguousTimeError
            end
        end
    end
    intersect(values(data)...) |> only |> string
end


function @main(args)
    data = raw"""
    2024-04-09 18:49:00; Africa/Casablanca
    2024-04-10 02:19:00; Asia/Pyongyang
    2024-04-10 04:49:00; Antarctica/Casey
    2024-04-12 12:13:00; Asia/Pyongyang
    2024-04-12 15:54:00; Africa/Casablanca
    2024-04-12 16:43:00; Africa/Casablanca
    2024-04-13 00:24:00; Asia/Pyongyang
    2024-04-13 01:54:00; Antarctica/Casey
    2024-04-13 07:43:00; Antarctica/Casey
    """
    @assert solve(data) == "2024-04-09T17:49:00+00:00"

    data = readchomp("day19.in")
    println(solve(data))
    return 0
end
