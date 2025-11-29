#!/usr/bin/env julia
using Dates
using TimeZones


function solve(text)
    s = split(text)
    u1 = tz"America/Halifax"
    u2 = tz"America/Santiago"
    d = ZonedDateTime.(s[1:3:end])
    i1 = findall(hour.(d) .== hour.(astimezone.(d, u1)))
    i2 = findall(hour.(d) .== hour.(astimezone.(d, u2)))
    setdiff!(i2, i1)
    a = parse.(Int, s[2:3:end]) .|> Minute
    b = parse.(Int, s[3:3:end]) .|> Minute
    mapreduce(+, zip([i1,i2], [u1,u2])) do (ix, u)
        sum(i*hour(astimezone(d[i], u)-b[i]+a[i]) for i in ix)
    end
end


function @main(args)
    data = raw"""
    2012-11-05T09:39:00.000-04:00	969	3358
    2012-05-27T17:38:00.000-04:00	2771	246
    2001-01-15T22:27:00.000-03:00	2186	2222
    2017-05-15T07:23:00.000-04:00	2206	4169
    2005-09-02T06:15:00.000-04:00	1764	794
    2008-03-23T05:02:00.000-03:00	1139	491
    2016-03-11T00:31:00.000-04:00	4175	763
    2015-08-14T12:40:00.000-03:00	3697	568
    2013-11-03T07:56:00.000-04:00	402	3366
    2010-04-16T09:32:00.000-04:00	3344	2605
    """
    @assert solve(data) == 866

    data = readchomp("day7.in")
    println(solve(data))
    return 0
end
