# | Codificação JSON manual (sem biblioteca externa).

# Escapa uma string para JSON (aspas, barra invertida, controles).
function json_escape(s::String)
    out = IOBuffer()
    write(out, '"')
    for c in s
        if c == '"'
            write(out, "\\\"")
        elseif c == '\\'
            write(out, "\\\\")
        elseif c == '\n'
            write(out, "\\n")
        elseif c == '\r'
            write(out, "\\r")
        elseif c == '\t'
            write(out, "\\t")
        elseif c < ' '
            write(out, "\\u00")
            write(out, string(UInt8(c), base=16, pad=2))
        else
            write(out, c)
        end
    end
    write(out, '"')
    return String(take!(out))
end

# Formata um número como JSON: 4 em vez de 4.0 quando inteiro.
function fmt_num(x::Float64)
    if isnan(x) || isinf(x)
        return "null"
    end
    r = round(x)
    if x == r && abs(x) < 1e15
        return string(Int64(r))
    end
    return string(x)
end
fmt_num(x::Int) = string(x)

# Lista de números em JSON.
function json_doubles(xs::Vector{Float64})
    return "[" * join([fmt_num(v) for v in xs], ",") * "]"
end

# Lista de strings em JSON.
function json_strings(xs::Vector{String})
    return "[" * join([json_escape(s) for s in xs], ",") * "]"
end
