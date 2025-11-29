#!/usr/bin/env julia

function solve(text)
    sum(split(text, '\n', keepempty=false)) do line
        n, t = length(line), sizeof(line)
        (n <= 140 && t <= 160) ? 13 :
            (n <= 140) ? 7 :
            (t <= 160) ? 11 : 0
    end
end


function @main(args)
    data = raw"""
    néztek bele az „ártatlan lapocskába“, mint ahogy belenézetlen mondták ki rá a halálos itéletet a sajtó csupa 20–30 éves birái s egyben hóhérai.
    livres, et la Columbiad Rodman ne dépense que cent soixante livres de poudre pour envoyer à six milles son boulet d'une demi-tonne.  Ces
    Люди должны были тамъ и сямъ жить въ палаткахъ, да и мы не были помѣщены въ посольскомъ дворѣ, который также сгорѣлъ, а въ двухъ деревянныхъ
    Han hade icke träffat Märta sedan Arvidsons middag, och det hade gått nära en vecka sedan dess. Han hade dagligen promenerat på de gator, där
    """
    @assert solve(data) == 31

    data = readchomp("day1.in")
    println(solve(data))
    return 0
end
