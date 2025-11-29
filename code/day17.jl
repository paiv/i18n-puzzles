#!/usr/bin/env julia

const Pos = CartesianIndex{2}
const (U,D,L,R) = [(-1,0),(1,0),(0,-1),(0,1)] .|> Pos


function getports(m)
    ms = Dict(Bool[1,1,1]=>3, Bool[1,1,0]=>2,
        Bool[1,0,1]=>1, Bool[1,0,0]=>1)
    h,w = size(m)
    ri = [
        [(y,3) for y in 1:h if (m[y,w] & 0xf8 == 0xf0)]
        [(y,2) for y in 1:h if (m[y,w] & 0xf0 == 0xe0)]
        [(y,1) for y in 1:h if (m[y,w] & 0xe0 == 0xc0)]
        [(y,2) for y in 1:h if (m[y,w-1] & 0xf8 == 0xf0)]
        [(y,1) for y in 1:h if (m[y,w-1] & 0xf0 == 0xe0)]
        [(y,1) for y in 1:h if (m[y,w-2] & 0xf8 == 0xf0)]
        ] |> sort
    li = [(y,x) for y in 1:h
        for q in [m[y,1:3] .& 0xc0 .== 0x80]
        for x in [get(ms, q, 0)]
        if x != 0]
    return (li, ri)
end


function solve(text)
    ts = [stack(hex2bytes.(split(s)), dims=1)
        for s in split(text, "\n\n", keepempty=false)]
    n = gcd(size.(ts, 1))
    blocks = typeof(ts[1])[]
    links = Dict{Tuple{Int,Pos},Int}()
    ports = Tuple{Vector{NTuple{2,Int}},Vector{NTuple{2,Int}}}[]
    for t in ts
        for y in 1:n:size(t,1)
            b = t[y:y+n-1,:]
            l,r = getports(b)
            push!(blocks, b)
            push!(ports, (l,r))
            i = length(blocks)
            if y > 1
                links[(i-1,D)] = i
                links[(i,U)] = i-1
            end
        end
    end
    for (i, t) in pairs(blocks)
        l,r = ports[i]
        if !isempty(l)
            j = findall(==(l)∘last, ports) |> only
            links[(i,L)] = j
        end
        if !isempty(r)
            j = findall(==(r)∘first, ports) |> only
            links[(i,R)] = j
        end
    end

    m = zeros(Int, 100, 100)
    fringe = [(1, Pos(50,50))]
    seen = Set{Pos}()
    for (i, p) in fringe
        p in seen && continue
        push!(seen, p)
        m[p] = i
        for d in [U,D,L,R]
            j = get(links, (i,d), nothing)
            !isnothing(j) && push!(fringe, (j, p+d))
        end
    end
    a,b = extrema(findall(m .!== 0))
    m = m[a:b]

    rs = [blocks[i] for i in m]
    rs = vcat(splat(hcat).(eachrow(rs))...)
    s = stack(String.(eachrow(rs)), dims=1)
    p = findfirst(==('╳'), s)
    res = prod(p.I .- 1)
end


function @main(args)
    data = readchomp("day17-test.in")
    @assert solve(data) == 132

    data = readchomp("day17.in")
    println(solve(data))
    return 0
end
