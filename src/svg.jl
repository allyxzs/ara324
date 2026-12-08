# | Gráficos SVG puros: Mandelbrot, Julia, bifurcação e Lorenz.
#
# As funções só recebem os dados e devolvem o texto do SVG.
# Tema dark roxo/verde.

const SVG_BG = "#1b1829"
const SVG_GRID = "#2b2542"
const SVG_AXIS = "#6b5f80"
const SVG_TEXT = "#c9a9e9"
const SVG_GREEN = "#00c853"
const SVG_PURPLE = "#7c4dff"
const SVG_CYAN = "#00e5ff"

# Paleta de 16 cores para o tempo de escape (fora do conjunto).
const ESCAPE_PALETTE = [
    "#1b1829", "#241b3f", "#2f2156", "#3b276e", "#472d86",
    "#532f9e", "#5f31b6", "#6b33ce", "#7c4dff", "#6f6ff0",
    "#5f8ff0", "#4fb0f0", "#3fd0f0", "#00e5ff", "#00e5a0",
    "#00c853",
]

function escape_color(iter::Int, maxiter::Int)
    if iter >= maxiter
        return "#0d0a18"
    end
    idx = clamp(floor(Int, iter / maxiter * length(ESCAPE_PALETTE)) + 1,
                1, length(ESCAPE_PALETTE))
    return ESCAPE_PALETTE[idx]
end

function _fmt1(x::Float64)
    r = round(x, digits=1)
    return r == round(r) ? string(Int(round(r))) : string(r)
end

function _svg_wrap(w::Int, h::Int, inner::String)
    return "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"$w\" " *
           "height=\"$h\" viewBox=\"0 0 $w $h\" role=\"img\" " *
           "aria-label=\"Grafico\">" *
           "<rect width=\"100%\" height=\"100%\" fill=\"$SVG_BG\"/>" *
           inner * "</svg>"
end

# Grade de iterações como retângulos coloridos.
function _grid_svg(grid::Matrix{Int}, maxiter::Int, w::Int, h::Int)
    rows, cols = size(grid)
    cw = w / cols
    ch = h / rows
    parts = String[]
    for row in 1:rows
        for col in 1:cols
            it = grid[row, col]
            push!(parts, "<rect x=\"$(_fmt1((col - 1) * cw))\" " *
                         "y=\"$(_fmt1((row - 1) * ch))\" " *
                         "width=\"$(_fmt1(cw + 0.5))\" " *
                         "height=\"$(_fmt1(ch + 0.5))\" " *
                         "fill=\"$(escape_color(it, maxiter))\"/>")
        end
    end
    return _svg_wrap(w, h, join(parts, ""))
end

mandelbrot_svg(grid::Matrix{Int}, maxiter::Int) =
    _grid_svg(grid, maxiter, 640, 420)

julia_svg(grid::Matrix{Int}, maxiter::Int) =
    _grid_svg(grid, maxiter, 640, 420)

# Diagrama de bifurcação: pontos (r, x) como círculos pequenos.
function bifurcacao_svg(pontos::Vector{Tuple{Float64,Float64}};
                        rmin::Float64=2.8, rmax::Float64=4.0)
    w, h = 640, 420
    ml, mr, mt, mb = 56.0, 20.0, 20.0, 36.0
    px(r) = ml + (r - rmin) / (rmax - rmin) * (w - ml - mr)
    py(x) = (h - mb) - x * (h - mt - mb)
    parts = String[]
    for (r, x) in pontos
        push!(parts, "<circle cx=\"$(_fmt1(px(r)))\" " *
                     "cy=\"$(_fmt1(py(x)))\" r=\"1.2\" " *
                     "fill=\"$SVG_CYAN\"/>")
    end
    inner = join(parts, "") *
        "<text x=\"$(w / 2)\" y=\"$(h - 8)\" fill=\"$SVG_TEXT\" " *
        "font-family=\"Arial\" font-size=\"13\" " *
        "text-anchor=\"middle\">r</text>" *
        "<text x=\"$(ml - 8)\" y=\"$mt\" fill=\"$SVG_TEXT\" " *
        "font-family=\"Arial\" font-size=\"13\" " *
        "text-anchor=\"end\">1</text>" *
        "<text x=\"$(ml - 8)\" y=\"$(h - mb)\" fill=\"$SVG_TEXT\" " *
        "font-family=\"Arial\" font-size=\"13\" " *
        "text-anchor=\"end\">0</text>"
    return _svg_wrap(w, h, inner)
end

# Atrator de Lorenz: projeção x-z como polyline.
function lorenz_svg(traj::Vector{NTuple{3,Float64}})
    w, h = 640, 420
    ml, mr, mt, mb = 56.0, 20.0, 20.0, 36.0
    xs = [s[1] for s in traj]
    zs = [s[3] for s in traj]
    xmin, xmax = minimum(xs), maximum(xs)
    zmin, zmax = minimum(zs), maximum(zs)
    px(x) = ml + (x - xmin) / (xmax - xmin) * (w - ml - mr)
    py(z) = (h - mb) - (z - zmin) / (zmax - zmin) * (h - mt - mb)
    pts = join(["$(_fmt1(px(s[1]))),$(_fmt1(py(s[3])))" for s in traj], " ")
    inner = "<polyline fill=\"none\" stroke=\"$SVG_GREEN\" " *
            "stroke-width=\"1.5\" points=\"$pts\"/>" *
            "<text x=\"$(w / 2)\" y=\"$(h - 8)\" fill=\"$SVG_TEXT\" " *
            "font-family=\"Arial\" font-size=\"13\" " *
            "text-anchor=\"middle\">x</text>" *
            "<text x=\"$(ml - 8)\" y=\"$mt\" fill=\"$SVG_TEXT\" " *
            "font-family=\"Arial\" font-size=\"13\" " *
            "text-anchor=\"end\">z max</text>"
    return _svg_wrap(w, h, inner)
end
