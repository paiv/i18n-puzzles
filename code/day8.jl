#!/usr/bin/env julia
import DataStructures: counter
import Unicode: normalize


const vow = ['a', 'e', 'i', 'o', 'u']
const con = setdiff('a':'z', vow)


function checkpass(s)
    t = normalize(s, stripmark=true, casefold=true)
    4 <= length(s) <= 12 &&
        any(isdigit, t) &&
        any(∈(vow), t) &&
        any(∈(con), t) &&
        all(==(1)∘last, counter(t))
end


function solve(text)
    count(checkpass, split(text))
end


function @main(args)
    data = raw"""
    iS0
    V8AeC1S7KhP4Ļu
    pD9Ĉ*jXh
    E1-0
    ĕnz2cymE
    tqd~üō
    IgwQúPtd9
    k2lp79ąqV
    """
    @assert solve(data) == 2

    data = readchomp("day8.in")
    println(solve(data))
    return 0
end
