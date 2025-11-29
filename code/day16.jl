#!/usr/bin/env julia
import DataStructures: BinaryMinHeap
import StringEncodings: @enc_str

const Pos = CartesianIndex{2}
const (U,D,L,R) = [(-1,0),(1,0),(0,-1),(0,1)] .|> Pos

const Sprites = Dict(
    # ports: U R D L
    '─'=>[0,1,0,1],
    '═'=>[0,2,0,2],
    '│'=>[1,0,1,0],
    '║'=>[2,0,2,0],
    '┌'=>[0,1,1,0],
    '╔'=>[0,2,2,0],
    '┐'=>[0,0,1,1],
    '╗'=>[0,0,2,2],
    '└'=>[1,1,0,0],
    '╚'=>[2,2,0,0],
    '┘'=>[1,0,0,1],
    '╝'=>[2,0,0,2],
    '├'=>[1,1,1,0],
    '╞'=>[1,2,1,0],
    '╟'=>[2,1,2,0],
    '╠'=>[2,2,2,0],
    '┤'=>[1,0,1,1],
    '╡'=>[1,0,1,2],
    '╢'=>[2,0,2,1],
    '╣'=>[2,0,2,2],
    '┬'=>[0,1,1,1],
    '╤'=>[0,2,1,2],
    '╥'=>[0,1,2,1],
    '╦'=>[0,2,2,2],
    '┴'=>[1,1,0,1],
    '╧'=>[1,2,0,2],
    '╨'=>[2,1,0,1],
    '╩'=>[2,2,0,2],
    '╪'=>[1,2,1,2],
    '╫'=>[2,1,2,1],
    '╬'=>[2,2,2,2],
)

function buildsprites(sprites)
    map(collect(sprites)) do (k,v)
        a = findfirst(==([v[4];v[1:3]]), sprites)
        a == k && return k=>Char[]
        b = findfirst(==([v[3:4];v[1:2]]), sprites)
        b == k && return k=>[a]
        c = findfirst(==([v[2:4];v[1]]), sprites)
        return k=>[a,b,c]
    end |> Dict
end


const u4 = [0,0,0,0]
function ismatch(a, d, b)
    get(Sprites, a, u4)[d] == get(Sprites, b, u4)[mod(d+2,1:4)]
end


function fits(g, p, k)
    u,l = 1, 4
    b = get(g, p+U, '?')
    a = get(g, p+L, '?')
    ismatch(k, u, b) && ismatch(k, l, a)
end


function viz(grid)
    io = IOBuffer()
    for r in eachrow(grid)
        println(io, join(r))
    end
    println(take!(io) |> String)
end


function solve(sprites, text; verbose=false)
    lines = split(text, "\r\n", keepempty=false)
    w = length.(lines) |> maximum
    grid = stack(rpad.(lines, w), dims=1)
    verbose && viz(grid)
    start = findfirst(==('└'), grid)
    goal = findlast(==('│'), grid)
    if w > 20
        start = findnext(==('│'), grid, Pos(1,3))
        goal = findprev(==('│'), grid, Pos(1,w-3))
    end
    verbose && (@show start goal)
    mm = grid[start:goal]
    gr = grid[start:goal]
    mstart = minimum(keys(gr))
    inf = typemax(Int)

    function align(m, p)
        !checkbounds(Bool, m, p) && return (0, m)
        m[p] = k = gr[p]
        if k ∉ keys(sprites)
            !fits(m, p, k) && return (inf, m)
            return align(m, nextind(m, p))
        end
        m = copy(m)
        bestk, best, bestm = k, inf, m
        if fits(m, p, k)
            best, bestm = align(m, nextind(m, p))
        end
        for (w, u) in pairs(sprites[k])
            if fits(m, p, u)
                m[p] = u
                r, rm = align(m, nextind(m, p))
                r == inf && continue
                r += w
                if r < best
                    best = r
                    bestk = u
                    bestm = rm
                end
            end
        end
        m[p] = bestk
        return best, bestm
    end

    res, m = align(mm, nextind(gr, mstart))
    grid[start:goal] .= m
    verbose && viz(grid)
    return res
end


function @main(args)
    verbose = args == ["-v"]
    kb = buildsprites(Sprites)
    data = read("day16-test.in", String, enc"CP437")
    @assert solve(kb, data, verbose=verbose) == 34

    data = read("day16.in", String, enc"CP437")
    println(solve(kb, data, verbose=verbose))
    return 0
end
