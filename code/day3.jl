#!/usr/bin/env julia

function checkpass(s)
    4 <= length(s) <= 12 &&
        any(isdigit, s) &&
        any(isuppercase, s) &&
        any(islowercase, s) &&
        any(!isascii, s)
end


function solve(text)
    count(checkpass, split(text))
end


function @main(args)
    data = raw"""
    d9Ō
    uwI.E9GvrnWļbzO
    ž-2á
    Ģ952W*F4
    ?O6JQf
    xi~Rťfsa
    r_j4XcHŔB
    71äĜ3
    """
    @assert solve(data) == 2

    data = readchomp("day3.in")
    println(solve(data))
    return 0
end
