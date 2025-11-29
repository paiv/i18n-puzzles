#!/usr/bin/env julia
import Base64: base64decode
import StringEncodings: decode


function kek8(v::AbstractVector{UInt8})
	res = UInt32[]
	state = 0
	x = n = 0
	for c in v
		if state == 0
			if c == 0xfc
				n = 5
				x = c & 1
				state = 1
			elseif (c & 0xfc) == 0xf8
				n = 4
				x = c & 3
				state = 1
			elseif c == 0xc0
				n = 1
				x = c & 0x1f
				u = (state, c, x, length(res))
				@info u
				state = 3
			elseif c == 0x00
                n = x = 0
				u = (state, c, x, length(res))
				@info u
				state = 3
			else
				error(string(c, base=16))
			end
		elseif state == 1
			@assert (c & 0xc0 == 0x80)
			x = (x << 6) + (c & 0x3f)
			if (n -= 1) == 0
				push!(res, x)
				state = 0
			end
		end
	end
	return res
end


function solve(text)
    a = decode(base64decode(text), "UTF-16")
    b = join(string(Int(x), base=16, pad=5) for x in a)
    c = kek8(hex2bytes(b))
    d = join(string(Int(x), base=16, pad=7) for x in c)
    e = d[1:end-isodd(length(d))]
    r = decode(hex2bytes(e), "UTF-8")
end


function @main(args)
    data = raw"""
    //6y2+rcatqq3nvayN9q2qrebtqv3uLaqt5q2ojcP9mE3Craatws2frfxtmZ3uza+N4i2ijdLNj839rZ
    Wt2n2KbcsttZ3CDbgd532sjfZdmz3TLab98m2rbdEtrv3mDaqt9q2q/e4tq63mraqt5/2o7catqq3mja
    +N4G2mvfK9v839rZCt2Hm7LbWdzt2azeQ9rI32TZpd0i2m/f49qZ39rZWt5/24bcMtoJ3qXa/N7W2Ync
    YNiq37Lbqtxq2rrea9rI32rart5q2qzeqgI=
    """
    @assert solve(data) == "ꪪꪪꪪ This is a secret message. ꪪꪪꪪ Good luck decoding me! ꪪꪪ"

    data = readchomp("day20.in")
    println(solve(data))
    return 0
end
