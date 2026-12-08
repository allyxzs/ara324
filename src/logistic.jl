# | Mapa logístico x <- r*x*(1-x): a porta de entrada do caos.
#
# Bifurcações de duplicação de período em r1 = 3, r2 ≈ 3.4495,
# r3 ≈ 3.5441, r4 ≈ 3.5644; a razão entre os intervalos tende à
# constante de Feigenbaum δ ≈ 4.6692. O expoente de Lyapunov
# mede a divergência de órbitas vizinhas (ln 2 em r = 4).

# Um passo do mapa logístico.
logistic_step(r::Float64, x::Float64) = r * x * (1.0 - x)

# Órbita de n passos a partir de x0 (devolve x1..xn).
function orbit(r::Float64, x0::Float64, n::Int)
    xs = Vector{Float64}(undef, n)
    x = x0
    for i in 1:n
        x = logistic_step(r, x)
        xs[i] = x
    end
    return xs
end

# Número de valores distintos (aglomerados com tolerância) na
# lista de valores — o período da órbita quando ela é periódica.
function detect_period(values::Vector{Float64}; tol::Float64=1e-4)
    centers = Float64[]
    for v in values
        if all(abs(v - c) > tol for c in centers)
            push!(centers, v)
        end
    end
    return length(centers)
end

# Período da órbita em r, após descartar o transiente.
function period_at(r::Float64; ntrans::Int=20000, nkeep::Int=400)
    x = 0.5
    for _ in 1:ntrans
        x = logistic_step(r, x)
    end
    vals = Vector{Float64}(undef, nkeep)
    for i in 1:nkeep
        x = logistic_step(r, x)
        vals[i] = x
    end
    return detect_period(vals)
end

# Diagrama de bifurcação: para cada r, os valores após o
# transiente. Devolve (rs, pontos) com pontos = [(r, x)...].
function bifurcation(rmin::Float64, rmax::Float64, nr::Int,
                     ntrans::Int=200, nkeep::Int=50)
    rs = range(rmin, rmax, length=nr)
    pontos = Tuple{Float64,Float64}[]
    for r in rs
        x = 0.5
        for _ in 1:ntrans
            x = logistic_step(r, x)
        end
        for _ in 1:nkeep
            x = logistic_step(r, x)
            push!(pontos, (r, x))
        end
    end
    return collect(rs), pontos
end

# Ponto de bifurcação entre períodos `from` e o dobro: busca
# binária no intervalo [lo, hi] onde o período muda.
function find_bifurcation(from_period::Int, lo::Float64, hi::Float64;
                           ntrans::Int=20000, nkeep::Int=400,
                           steps::Int=60)
    for _ in 1:steps
        mid = (lo + hi) / 2
        p = period_at(mid; ntrans=ntrans, nkeep=nkeep)
        if p <= from_period
            lo = mid
        else
            hi = mid
        end
    end
    return (lo + hi) / 2
end

# Os três primeiros pontos de duplicação de período após r1 = 3.
function find_bifurcations()
    r2 = find_bifurcation(2, 3.40, 3.50)
    r3 = find_bifurcation(4, 3.50, 3.60)
    r4 = find_bifurcation(8, 3.55, 3.58)
    return (r2, r3, r4)
end

# Estimativa da constante de Feigenbaum δ = (r3-r2)/(r4-r3).
function feigenbaum_delta()
    r2, r3, r4 = find_bifurcations()
    return (r3 - r2) / (r4 - r3)
end

# Expoente de Lyapunov: média de log|r(1-2x)| ao longo da órbita.
# Descarta 100 passos de transiente; a derivada é limitada por
# baixo (1e-300) para não dar -Inf no ponto fixo atrator.
function lyapunov(r::Float64, x0::Float64, n::Int)
    x = x0
    for _ in 1:100
        x = logistic_step(r, x)
    end
    s = 0.0
    for _ in 1:n
        d = abs(r * (1.0 - 2.0 * x))
        s += log(max(d, 1e-300))
        x = logistic_step(r, x)
    end
    return s / n
end
