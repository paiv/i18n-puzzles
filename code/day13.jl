#!/usr/bin/env julia
import StringEncodings: decode


function decrypt(s)
    v = hex2bytes(s)
    if v[1:2] == [0xfe, 0xff]
        decode(v[3:end], "UTF-16BE")
    elseif v[1:2] == [0xff, 0xfe]
        decode(v[3:end], "UTF-16LE")
    elseif v[1:3] == [0xef, 0xbb, 0xbf]
        decode(v[4:end], "UTF-8")
    elseif v[1:1] == [0x00]
        decode(v, "UTF-16BE")
    elseif v[2:2] == [0x00]
        decode(v, "UTF-16LE")
    else
        try
            return decode(v, "UTF-8")
        catch InvalidSequenceError
        end
        decode(v, "LATIN1")
    end
end


function solve(text)
    ws, ts = split(text, "\n\n", keepempty=false) .|> split
    ws = decrypt.(ws)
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
    data = raw"""
    616e77c3a4686c65
    796c74e46de47373e4
    efbbbf73796b6b696dc3a46bc3b6
    0070006f00eb0065006d
    feff0069007400e4007000e400e4006800e4006e
    61757373e46774
    626c6173c3a9
    637261776cc3a9
    6c00e20063006800e2007400
    64657370656e68e1
    6c6964e172656973
    fffe6700e20063006800e9006500
    6500700069007400e100660069006f00
    feff007300fc006e006400650072006e
    fffe7200f600730074006900

       ..s....
      ...w..
     ....i
    .....f..
        .t.......
    """
    @assert solve(data) == 47

    data = readchomp("day13.in")
    println(solve(data))
    return 0
end
