#!/usr/bin/env julia


const hi = "ΑΒΓΔΕΖΗΘΙΚΛΜΝΞΟΠΡΣΤΥΦΧΨΩ" |> collect
const lo = "αβγδεζηθικλμνξοπρστυφχψω" |> collect

function caesar(k)
    k %= length(lo)
    k == 0 && return identity
    tr = [hi[k+1:end]; hi[1:k]; lo[k+1:end]; lo[1:k]]
    rs = [a=>b for (a,b) in zip([hi;lo], tr)]
    i = findfirst(==('σ'), lo)
    j = mod(i+k, 1:length(lo))
    push!(rs, 'ς'=>lo[j])
    return s -> replace(replace(s, rs...), r"σ\b"=>"ς")
end


function solve(text)
    ods = split("Οδυσσευς Οδυσσεως Οδυσσει Οδυσσεα Οδυσσευ")
    rws = r"\b([Α-Ω][α-ω]{6,7})\b"
    cs = [caesar(k) for k in 0:length(lo)]
    mapreduce(+, split(text, '\n')) do s
        t = join(m[1] for m in eachmatch(rws, s))
        for k in 1:length(lo)
            any(contains.(cs[k](t), ods)) && return (k-1)
        end
        return 0
    end
end


function @main(args)
    data = raw"""
    σζμ γ' ωοωλδθαξλδμξρ οπξρδυζ οξκτλζσθρ Ξγτρρδτρ.
    αφτ κ' λαλψφτ ωπφχλρφτ δξησηρζαλψφτ φελο, Φκβωωλβ.
    γ βρφαγζ ωνψν ωγφ πγχρρφ δρδαθωραγζ ρφανφ.
    """
    @assert solve(data) == 19

    data = readchomp("day11.in")
    println(solve(data))
    return 0
end
