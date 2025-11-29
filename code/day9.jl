#!/usr/bin/env julia
using Dates


const dfs = ["yy-mm-dd", "yy-dd-mm", "mm-dd-yy", "dd-mm-yy"] .|> DateFormat


function solve(text)
    notes = [Dict(k[1]=>[m[1]])
        for m in eachmatch(r"([\d-]+): (.*)", text)
        for k in eachmatch(r"([a-z]+)"i, m[2])
        ] |> splat(mergewith(append!))
    res = String[]
    for (k, vs) in notes
        for df in dfs
            ts = tryparse.(Date, vs, df)
            if all(!isnothing, ts)
                Date(1, 9, 11) in ts && push!(res, k)
                break
            end
        end
    end
    join(sort(res), ' ')
end


function @main(args)
    data = raw"""
    16-05-18: Margot, Frank
    02-17-04: Peter, Elise
    06-02-29: Peter, Margot
    31-09-11: Elise, Frank
    09-11-01: Peter, Frank, Elise
    11-09-01: Margot, Frank
    """
    @assert solve(data) == "Margot Peter"

    data = readchomp("day9.in")
    println(solve(data))
    return 0
end
