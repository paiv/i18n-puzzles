#!/usr/bin/env julia
import Unicode: normalize


const bcrypt = "bcrypt/bcrypt.so"

function checkpassword(rec, pw)
    r = @ccall bcrypt.bcrypt_checkpass(pw::Cstring, rec::Cstring)::Cint
    return r == 0
end


function brute(rec, pw)
    cs = normalize(pw, :NFC) |> collect
    ux = [collect(normalize(string(c), :NFD)) for c in cs]
    ix = findall(>(1)∘length, ux)
    n = length(ix)
    for x in 0:2^n-1
        ks = digits(Bool, x, base=2, pad=n)
        js = ix[findall(ks)]
        q = join(i∈js ? join(ux[i]) : c for (i,c) in enumerate(cs))
        checkpassword(rec, q) && return true
    end
    return false
end


function solve(text)
    dbs, lls = split(text, "\n\n", keepempty=false)
    db = Dict(k=>p for s in split(dbs, '\n') for (k,p) in [split(s)])
    lines = split(lls, '\n', keepempty=false)
    Threads.nthreads() < 2 &&
        println(stderr, "warn: rerun with --threads=auto")
    res = Threads.Atomic{Int}()
    total = Threads.Atomic{Int}()
    Threads.@threads for s in lines
        (total[] += 1) % 100 == 0 && println(stderr, "progress: ", total[])
        n, p = split(s)
        brute(db[n], p) && (res[] += 1)
    end
    return res[]
end


function @main(args)
    data = raw"""
    etasche $2b$07$0EBrxS4iHy/aHAhqbX/ao.n7305WlMoEpHd42aGKsG21wlktUQtNu
    mpataki $2b$07$bVWtf3J7xLm5KfxMLOFLiu8Mq64jVhBfsAwPf8/xx4oc5aGBIIHxO
    ssatterfield $2b$07$MhVCvV3kZFr/Fbr/WCzuFOy./qPTyTVXrba/2XErj4EP3gdihyrum
    mvanvliet $2b$07$gf8oQwMqunzdg3aRhktAAeU721ZWgGJ9ZkQToeVw.GbUlJ4rWNBnS
    vbakos $2b$07$UYLaM1I0Hy/aHAhqbX/ao.c.VkkUaUYiKdBJW5PMuYyn5DJvn5C.W
    ltowne $2b$07$4F7o9sxNeaPe..........l1ZfgXdJdYtpfyyUYXN/HQA1lhpuldO

    etasche .pM?XÑ0i7ÈÌ
    mpataki 2ö$p3ÄÌgÁüy
    ltowne 3+sÍkÜLg._
    ltowne 3+sÍkÜLg?_
    mvanvliet *íÀŸä3hñ6À
    ssatterfield 8É2U53N~Ë
    mpataki 2ö$p3ÄÌgÁüy
    mvanvliet *íÀŸä3hñ6À
    etasche .pM?XÑ0i7ÈÌ
    ssatterfield 8É2U53L~Ë
    mpataki 2ö$p3ÄÌgÁüy
    vbakos 1F2£èÓL
    """
    @assert solve(data) == 4

    data = readchomp("day10.in")
    println(solve(data))
    return 0
end
