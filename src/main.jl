# | ARA 324 — agente de caos e fractais em Julia.
#
# CLI sem dependências externas:
# * ara324 --version — imprime a versão
# * ara324 ou ara324 demo — relatório completo
# * ara324 mandelbrot [--xmin -2 --xmax 1 --ymin -1.5 --ymax 1.5 --w 80 --h 40 --maxiter 100]
# * ara324 julia-set --cre -0.8 --cim 0.156
# * ara324 logistica [--r 3.9 --n 20]
# * ara324 lorenz [--t 25 --dt 0.01]
# * ara324 serve [--port 3240] — servidor web local
include(joinpath(@__DIR__, "ARA324.jl"))

using .ARA324
using Printf

const VERSION = "1.0.0"

# Formata um número: inteiro sem casas, até 6 casas decimais,
# notação científica para valores muito pequenos.
function fmt(x::Float64)
    if x == round(x) && abs(x) < 1e15
        return string(Int64(round(x)))
    end
    if abs(x) >= 1e-6 && abs(x) < 1e15
        s = @sprintf("%.6f", x)
        s = rstrip(s, '0')
        s = rstrip(s, '.')
        return s
    end
    return fmt_num(x)
end
fmt(x::Int) = string(x)

const ASCII_GRADIENT = " .:-=+*#%@"

# Grade de iterações como arte ASCII.
function ascii_art(grid::Matrix{Int}, maxiter::Int)
    rows, cols = size(grid)
    buf = IOBuffer()
    for row in 1:rows
        for col in 1:cols
            it = grid[row, col]
            idx = it >= maxiter ? length(ASCII_GRADIENT) :
                  clamp(floor(Int, it / maxiter * 9) + 1, 1, 9)
            write(buf, ASCII_GRADIENT[idx])
        end
        write(buf, '\n')
    end
    return String(take!(buf))
end

function usage()
    return """
    ARA 324 $VERSION — agente de caos e fractais

    Uso:
      ara324                  relatório demo (padrão)
      ara324 demo             relatório completo
      ara324 mandelbrot [--xmin -2 --xmax 1 --ymin -1.5 --ymax 1.5 --w 80 --h 40 --maxiter 100]
      ara324 julia-set --cre -0.8 --cim 0.156
      ara324 logistica [--r 3.9 --n 20]
      ara324 lorenz [--t 25 --dt 0.01]
      ara324 serve [--port 3240]    servidor web em 127.0.0.1
      ara324 --version        imprime a versão
      ara324 --help           esta ajuda
    """
end

function parse_flags(args::Vector{String})
    flags = Dict{String,String}()
    i = 1
    while i + 1 <= length(args)
        if startswith(args[i], "--")
            flags[args[i][3:end]] = args[i + 1]
            i += 2
        else
            i += 1
        end
    end
    return flags
end

function flag_double(flags, key, default)
    haskey(flags, key) || return default
    v = tryparse(Float64, flags[key])
    v === nothing && throw(ArgumentError("$key inválido"))
    return v
end

function flag_int(flags, key, default)
    haskey(flags, key) || return default
    v = tryparse(Int, flags[key])
    v === nothing && throw(ArgumentError("$key inválido"))
    return v
end

fail(msg) = (println("erro: $msg"); 2)

# ------------------------------------------------------------ demo
function cmd_demo()
    println("ARA 324 — Caos e fractais (demo)")
    println("Mandelbrot, Julia, mapa logístico, Lorenz, Sierpinski, Koch\n")

    # Mandelbrot 80x40.
    maxiter = 100
    grid = mandelbrot_grid(-2.0, 1.0, -1.5, 1.5, 80, 40, maxiter)
    println("Conjunto de Mandelbrot (x: -2..1, y: -1.5..1.5, 80x40):")
    print(ascii_art(grid, maxiter))
    media = sum(grid) / length(grid)
    escapada = count(x -> x < maxiter, grid) / length(grid)
    println("  iterações: min $(minimum(grid)), max $(maximum(grid)), " *
            "média $(fmt(media)), escapada $(fmt(escapada * 100))%\n")

    # Julia c = -0.8 + 0.156im.
    c = -0.8 + 0.156im
    jgrid = julia_grid(c, -1.5, 1.5, -1.5, 1.5, 60, 30, maxiter)
    println("Conjunto de Julia (c = -0.8 + 0.156i, 60x30):")
    print(ascii_art(jgrid, maxiter))
    jmedia = sum(jgrid) / length(jgrid)
    println("  média de iterações: $(fmt(jmedia))\n")

    # Mapa logístico r = 3.9.
    xs = orbit(3.9, 0.2, 20)
    println("Mapa logístico (r = 3.9, x0 = 0.2):")
    println("  órbita: " * join([fmt(v) for v in xs[1:10]], ", ") * ", ...")
    println("  Lyapunov r=4.0: $(fmt(lyapunov(4.0, 0.2, 100_000))) " *
            "(ln 2 = $(fmt(log(2.0))))")
    println("  Lyapunov r=2.0: $(fmt(lyapunov(2.0, 0.3, 100_000))) " *
            "(negativo: órbita estável)\n")

    # Feigenbaum.
    r2, r3, r4 = find_bifurcations()
    delta = (r3 - r2) / (r4 - r3)
    println("Bifurcações do mapa logístico:")
    println("  r2 = $(fmt(r2)), r3 = $(fmt(r3)), r4 = $(fmt(r4))")
    println("  δ de Feigenbaum = $(fmt(delta)) " *
            "(teórico 4.669202)\n")

    # Lorenz.
    traj = lorenz_trajectory(25.0, 0.01)
    fin = traj[end]
    tdiv = divergence_time((1.0, 1.0, 1.0), 1e-9, 40.0)
    println("Atrator de Lorenz (t = 25, dt = 0.01):")
    println("  estado final: ($(fmt(fin[1])), $(fmt(fin[2])), " *
            "$(fmt(fin[3])))")
    println("  divergência (1e-9 em x): t = $(fmt(tdiv)) " *
            "(efeito borboleta)\n")

    # Dimensões fractais.
    pts = sierpinski_chaos_game(50_000, 42)
    d_sierp = box_counting_dimension(pts, [2, 4, 8, 16, 32, 64])
    segs = koch_snowflake(5)
    kpts = koch_sample_points(segs)
    d_koch = box_counting_dimension(kpts, [27, 81, 243])
    println("Dimensão fractal (box-counting):")
    println("  Sierpinski: $(fmt(d_sierp)) (teórico log3/log2 = " *
            "$(fmt(log(3.0) / log(2.0))))")
    println("  Koch: $(fmt(d_koch)) (teórico log4/log3 = " *
            "$(fmt(log(4.0) / log(3.0))))")
    println("  Koch: $(length(segs)) segmentos, perímetro " *
            "$(fmt(koch_perimeter(segs)))\n")

    println("Web: ./bin/ara324 serve  (http://127.0.0.1:3240)")
    return 0
end

# -------------------------------------------------------- mandelbrot
function cmd_mandelbrot(args::Vector{String})
    flags = parse_flags(args)
    xmin = flag_double(flags, "xmin", -2.0)
    xmax = flag_double(flags, "xmax", 1.0)
    ymin = flag_double(flags, "ymin", -1.5)
    ymax = flag_double(flags, "ymax", 1.5)
    w = flag_int(flags, "w", 80)
    h = flag_int(flags, "h", 40)
    maxiter = flag_int(flags, "maxiter", 100)
    (xmin >= xmax || ymin >= ymax) && return fail("intervalo inválido")
    (w < 1 || h < 1) && return fail("w e h devem ser positivos")
    grid = mandelbrot_grid(xmin, xmax, ymin, ymax, w, h, maxiter)
    println("ARA 324 — Mandelbrot (x: $xmin..$xmax, y: $ymin..$ymax, " *
            "$(w)x$(h), maxiter $maxiter)")
    print(ascii_art(grid, maxiter))
    media = sum(grid) / length(grid)
    escapada = count(x -> x < maxiter, grid) / length(grid)
    println("min $(minimum(grid)), max $(maximum(grid)), " *
            "média $(fmt(media)), escapada $(fmt(escapada * 100))%")
    return 0
end

# --------------------------------------------------------- julia-set
function cmd_julia_set(args::Vector{String})
    flags = parse_flags(args)
    cre = flag_double(flags, "cre", -0.8)
    cim = flag_double(flags, "cim", 0.156)
    w = flag_int(flags, "w", 60)
    h = flag_int(flags, "h", 30)
    maxiter = flag_int(flags, "maxiter", 100)
    c = cre + cim * im
    grid = julia_grid(c, -1.5, 1.5, -1.5, 1.5, w, h, maxiter)
    println("ARA 324 — conjunto de Julia (c = $cre + $(cim)i, " *
            "$(w)x$(h))")
    print(ascii_art(grid, maxiter))
    println("média de iterações: $(fmt(sum(grid) / length(grid)))")
    return 0
end

# --------------------------------------------------------- logistica
function cmd_logistica(args::Vector{String})
    flags = parse_flags(args)
    r = flag_double(flags, "r", 3.9)
    n = flag_int(flags, "n", 20)
    x0 = flag_double(flags, "x0", 0.2)
    n < 1 && return fail("n deve ser positivo")
    xs = orbit(r, x0, n)
    println("ARA 324 — mapa logístico (r = $(fmt(r)), x0 = $(fmt(x0)))")
    for (i, v) in enumerate(xs)
        println("  x[$i] = $(fmt(v))")
    end
    return 0
end

# ------------------------------------------------------------ lorenz
function cmd_lorenz(args::Vector{String})
    flags = parse_flags(args)
    t = flag_double(flags, "t", 25.0)
    dt = flag_double(flags, "dt", 0.01)
    t <= 0.0 && return fail("t deve ser positivo")
    dt <= 0.0 && return fail("dt deve ser positivo")
    traj = lorenz_trajectory(t, dt)
    fin = traj[end]
    tdiv = divergence_time((1.0, 1.0, 1.0), 1e-9, 40.0)
    println("ARA 324 — atrator de Lorenz (t = $(fmt(t)), dt = $(fmt(dt)))")
    println("estado final: ($(fmt(fin[1])), $(fmt(fin[2])), " *
            "$(fmt(fin[3])))")
    println("tempo de divergência (1e-9 em x): t = $(fmt(tdiv))")
    return 0
end

# ------------------------------------------------------------- serve
function cmd_serve(args::Vector{String})
    port = 3240
    i = 1
    while i <= length(args)
        if args[i] == "--port"
            i + 1 > length(args) && return fail("porta inválida")
            p = tryparse(Int, args[i + 1])
            (p === nothing || p <= 0 || p >= 65536) &&
                return fail("porta inválida")
            port = p
            i += 2
        else
            return fail("argumento desconhecido: $(args[i])")
        end
    end
    return serve(port)
end

function main(args::Vector{String})
    isempty(args) && return cmd_demo()
    cmd = args[1]
    rest = args[2:end]
    if cmd == "--version"
        println("ARA 324 $VERSION")
        return 0
    elseif cmd == "--help" || cmd == "-h"
        print(usage())
        return 0
    elseif cmd == "demo"
        return cmd_demo()
    elseif cmd == "mandelbrot"
        return cmd_mandelbrot(rest)
    elseif cmd == "julia-set"
        return cmd_julia_set(rest)
    elseif cmd == "logistica"
        return cmd_logistica(rest)
    elseif cmd == "lorenz"
        return cmd_lorenz(rest)
    elseif cmd == "serve"
        return cmd_serve(rest)
    end
    println("erro: comando desconhecido: $cmd")
    print(usage())
    return 2
end

try
    exit(main(ARGS))
catch e
    if e isa ArgumentError
        println("erro: $(e.msg)")
        exit(2)
    end
    rethrow()
end
