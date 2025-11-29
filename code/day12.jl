#!/usr/bin/env julia
import Unicode: normalize


function eng(s)
    s,t = split(s, ',')
    s = filter(isletter, normalize(s, :NFKD))
    s = replace(uppercase(s), "Æ"=>"AE", 'Ø'=>'O')
    "$s,$t"
end

function swe(s)
    s,t = split(s, ',')
    s = replace(uppercase(s), 'Å'=>'x', 'Ä'=>'y', 'Ö'=>'z',
        'Æ'=>'y', 'Ø'=>'z')
    s = filter(isletter, normalize(s, :NFKD))
    "$s,$t"
end

function nld(s)
    s,t = split(s, ',')
    s = chopprefix(s, r"[^\p{Lu}]+")
    s = filter(isletter, normalize(s, :NFKD))
    s = replace(uppercase(s), "Æ"=>"AE", 'Ø'=>'O')
    "$s,$t"
end


function solve(text)
    lines = split(text, '\n', keepempty=false)
    m = (length(lines)+1) ÷ 2
    a = partialsort!(lines, by=eng, m)
    b = partialsort!(lines, by=swe, m)
    c = partialsort!(lines, by=nld, m)
    r = prod(parse(Int, last(split(s))) for s in [a,b,c])
end


function @main(args)
    data = raw"""
    Ñíguez Peña, María de los Ángeles: 0151605
    Åberg, Rosa-Maria: 0110966
    Özaydın, Zeynep: 0185292
    van den Heyden, Harm: 0168131
    Ämtler, Lorena: 0112717
    Olofsson, Mikael: 0103652
    van Leeuwen, Joke: 0172199
    Vandersteen, Willy: 0120659
    Østergård, Magnus: 0113959
    van Leeuw, Floor: 0144158
    Navarrete Ortiz, Dolores: 0119411
    Aalto, Alvar: 0192872
    Zondervan, Jan Peter: 0103008
    Æbelø, Aurora: 0113267
    O'Neill, Cara: 0109551
    """
    @assert solve(data) == 1885816494308838

    data = readchomp("day12.in")
    println(solve(data))
    return 0
end
