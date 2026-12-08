# | Fractais clássicos e dimensão fractal por contagem de caixas.
#
# Triângulo de Sierpinski pelo chaos game (semente fixa),
# floco de Koch por substituição de segmentos e dimensão de
# box-counting por regressão de log N contra log(1/ε).
# Teóricos: Sierpinski log(3)/log(2) ≈ 1.58496;
# Koch log(4)/log(3) ≈ 1.26186.
using Random

const TRIANGLE_H = sqrt(3.0) / 2.0

# Vértices do triângulo unitário.
const TRIANGLE_VERTS = ((0.0, 0.0), (1.0, 0.0), (0.5, TRIANGLE_H))

# Teste baricêntrico: o ponto está dentro do triângulo (a, b, c)?
function point_in_triangle(p::Tuple{Float64,Float64},
                           a::Tuple{Float64,Float64},
                           b::Tuple{Float64,Float64},
                           c::Tuple{Float64,Float64})
    d = (b[2] - c[2]) * (a[1] - c[1]) + (c[1] - b[1]) * (a[2] - c[2])
    l1 = ((b[2] - c[2]) * (p[1] - c[1]) +
          (c[1] - b[1]) * (p[2] - c[2])) / d
    l2 = ((c[2] - a[2]) * (p[1] - c[1]) +
          (a[1] - c[1]) * (p[2] - c[2])) / d
    l3 = 1.0 - l1 - l2
    return l1 >= -1e-9 && l2 >= -1e-9 && l3 >= -1e-9
end

# Chaos game: n pontos do triângulo de Sierpinski (semente fixa).
# Descarta 20 passos de aquecimento para todos os pontos
# estarem dentro do triângulo.
function sierpinski_chaos_game(n::Int, seed::Int=42)
    rng = MersenneTwister(seed)
    p = (rand(rng), rand(rng))
    for _ in 1:20
        v = TRIANGLE_VERTS[rand(rng, 1:3)]
        p = ((p[1] + v[1]) / 2, (p[2] + v[2]) / 2)
    end
    pts = Vector{Tuple{Float64,Float64}}(undef, n)
    for i in 1:n
        v = TRIANGLE_VERTS[rand(rng, 1:3)]
        p = ((p[1] + v[1]) / 2, (p[2] + v[2]) / 2)
        pts[i] = p
    end
    return pts
end

# Em qual dos 3 subtriângulos (vértice 1, 2 ou 3) está o ponto?
function sierpinski_subtriangle(p::Tuple{Float64,Float64})
    a, b, c = TRIANGLE_VERTS
    m_ab = ((a[1] + b[1]) / 2, (a[2] + b[2]) / 2)
    m_bc = ((b[1] + c[1]) / 2, (b[2] + c[2]) / 2)
    m_ca = ((c[1] + a[1]) / 2, (c[2] + a[2]) / 2)
    if point_in_triangle(p, a, m_ab, m_ca)
        return 1
    elseif point_in_triangle(p, b, m_ab, m_bc)
        return 2
    else
        return 3
    end
end

# Floco de Koch: lista de segmentos após `iterations` iterações,
# partindo do triângulo unitário (perímetro 3).
function koch_snowflake(iterations::Int)
    segs = [((0.0, 0.0), (1.0, 0.0)),
            ((1.0, 0.0), (0.5, TRIANGLE_H)),
            ((0.5, TRIANGLE_H), (0.0, 0.0))]
    for _ in 1:iterations
        newsegs = Tuple{Tuple{Float64,Float64},Tuple{Float64,Float64}}[]
        for (a, b) in segs
            p1 = (a[1] + (b[1] - a[1]) / 3, a[2] + (b[2] - a[2]) / 3)
            p3 = (a[1] + 2 * (b[1] - a[1]) / 3, a[2] + 2 * (b[2] - a[2]) / 3)
            vx, vy = p3[1] - p1[1], p3[2] - p1[2]
            # Pico: gira o vetor p1->p3 em 60°.
            p2 = (p1[1] + vx * 0.5 - vy * (sqrt(3.0) / 2),
                  p1[2] + vx * (sqrt(3.0) / 2) + vy * 0.5)
            push!(newsegs, (a, p1), (p1, p2), (p2, p3), (p3, b))
        end
        segs = newsegs
    end
    return segs
end

# Perímetro total de uma lista de segmentos.
function koch_perimeter(segs)
    total = 0.0
    for (a, b) in segs
        total += sqrt((b[1] - a[1])^2 + (b[2] - a[2])^2)
    end
    return total
end

# Amostra pontos ao longo dos segmentos (para box-counting).
function koch_sample_points(segs; per_segment::Int=20)
    pts = Tuple{Float64,Float64}[]
    for (a, b) in segs
        for k in 0:(per_segment - 1)
            t = k / per_segment
            push!(pts, (a[1] + t * (b[1] - a[1]),
                        a[2] + t * (b[2] - a[2])))
        end
    end
    return pts
end

# Dimensão por contagem de caixas: regressão de log N(s) contra
# log s, com caixas quadradas (mesma escala nos dois eixos).
function box_counting_dimension(pts::Vector{Tuple{Float64,Float64}},
                                scales::Vector{Int})
    xs = [p[1] for p in pts]
    ys = [p[2] for p in pts]
    xmin, xmax = minimum(xs), maximum(xs)
    ymin, ymax = minimum(ys), maximum(ys)
    side = max(xmax - xmin, ymax - ymin)
    ns = Float64[]
    for s in scales
        boxes = Set{Tuple{Int,Int}}()
        for p in pts
            ix = min(s - 1, floor(Int, (p[1] - xmin) / side * s))
            iy = min(s - 1, floor(Int, (p[2] - ymin) / side * s))
            push!(boxes, (ix, iy))
        end
        push!(ns, length(boxes))
    end
    lx = log.(Float64.(scales))
    ly = log.(ns)
    mx = sum(lx) / length(lx)
    my = sum(ly) / length(ly)
    return sum((lx .- mx) .* (ly .- my)) / sum((lx .- mx) .^ 2)
end
