#!/usr/bin/env julia

function solve(text)
    g = stack(split(text, '\n', keepempty=false), dims=1)
    h,w = size(g)
    count(1:h) do y
        x = mod(2y-1, 1:w)
        g[y,x] == '💩'
    end
end


function @main(args)
    data = readchomp("day5-test.in")
    @assert solve(data) == 2

    data = readchomp("day5.in")
    println(solve(data))
    return 0
end
