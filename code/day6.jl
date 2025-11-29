#!/usr/bin/env julia
using StringEncodings


function solve(text)
    ws, ts = split(text, "\n\n") .|> split
    for (i,w) in enumerate(ws)
        a,b = mod(i,1:3)==3, mod(i,1:5)==5
        a&b && (w = String(encode(w, "ISO-8859-1")))
        a|b && (ws[i] = String(encode(w, "ISO-8859-1")))
    end
    sum(ts) do q
        n = length(q)
        i = findfirst(!=('.'), collect(q))
        c = q[i]
        findfirst(ws) do w
            length(w)==n && collect(w)[i]==c
        end
    end
end


function @main(args)
    data = readchomp("day6-test.in")
    @assert solve(data) == 50

    data = readchomp("day6.in")
    println(solve(data))
    return 0
end
