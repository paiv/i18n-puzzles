#!/usr/bin/env julia
using Dates
using TimeZones


function _tzparse(s)
    _, t, d = split(s, limit=3)
    a = DateTime(strip(d), dateformat"u dd, yyyy, HH:MM")
    b = TimeZone(t, TimeZones.Class(:ALL))
    ZonedDateTime(a, b)
end


function solve(text)
    t = map(_tzparse, split(text, '\n', keepempty=false))
    s = sum(t[2:2:end] .- t[1:2:end])
    Minute(s).value
end


function @main(args)
    data = raw"""
    Departure: Europe/London                  Mar 04, 2020, 10:00
    Arrival:   Europe/Paris                   Mar 04, 2020, 11:59

    Departure: Europe/Paris                   Mar 05, 2020, 10:42
    Arrival:   Australia/Adelaide             Mar 06, 2020, 16:09

    Departure: Australia/Adelaide             Mar 06, 2020, 19:54
    Arrival:   America/Argentina/Buenos_Aires Mar 06, 2020, 19:10

    Departure: America/Argentina/Buenos_Aires Mar 07, 2020, 06:06
    Arrival:   America/Toronto                Mar 07, 2020, 14:43

    Departure: America/Toronto                Mar 08, 2020, 04:48
    Arrival:   Europe/London                  Mar 08, 2020, 16:52
    """
    @assert solve(data) == 3143

    data = readchomp("day4.in")
    println(solve(data))
    return 0
end
