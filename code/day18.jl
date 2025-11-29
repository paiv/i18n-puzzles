#!/usr/bin/env julia

function meval(s)
    replace(s, '/'=>"//") |> (eval∘Meta.parse)
end


function bidi(s)
    swaparen = Dict('('=>')', ')'=>'(')
    function inner(t, ltr)
        r = Char[]
        for c in t
            if c == '\u2066'
                q = inner(t, true)
                ltr ? append!(r, q) : prepend!(r, q)
            elseif c == '\u2067'
                q = inner(t, false)
                ltr ? append!(r, q) : prepend!(r, q)
            elseif c == '\u2069'
                break
            elseif isdigit(c)
                q = num(t, [c])
                ltr ? append!(r, q) : prepend!(r, q)
            else
                !ltr && (c = get(swaparen, c, c))
                ltr ? push!(r, c) : pushfirst!(r, c)
            end
        end
        return join(r)
    end
    function num(t, r)
        while true
            if isdigit(peek(t))
                push!(r, popfirst!(t))
            else
                break
            end
        end
        return join(r)
    end
    inner(Iterators.Stateful(s), true)
end


function solve(text)
    sum(split(text, '\n', keepempty=false)) do s
        rex = replace(s, r"[\u2066-\u2069]"=>"") |> meval
        lnx = bidi(s) |> meval
        abs(rex - lnx)
    end |> Int
end


function @main(args)
    data = readchomp("day18-test.in")
    @assert solve(data) == 19282

    data = readchomp("day18.in")
    println(solve(data))
    return 0
end
