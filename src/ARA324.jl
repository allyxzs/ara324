# | ARA 324 — agente de caos e fractais em Julia.
#
# Módulo principal: inclui todos os submódulos. Só a biblioteca
# padrão (Base + Sockets + Random + Printf + Test nos testes);
# nenhum pacote externo. Julia é a linguagem principal do projeto.
module ARA324

include("mandelbrot.jl")
include("julia_set.jl")
include("logistic.jl")
include("lorenz.jl")
include("fractals.jl")
include("svg.jl")
include("json.jl")
include("web.jl")

export escape_time, smooth_escape, mandelbrot_grid
export julia_escape, julia_grid
export logistic_step, orbit, bifurcation, detect_period, period_at,
    find_bifurcation, find_bifurcations, feigenbaum_delta, lyapunov
export lorenz_rhs, rk4_step, lorenz_trajectory, divergence_time
export sierpinski_chaos_game, koch_snowflake, koch_perimeter,
    koch_sample_points, box_counting_dimension, point_in_triangle,
    sierpinski_subtriangle
export mandelbrot_svg, julia_svg, bifurcacao_svg, lorenz_svg
export json_escape, fmt_num, json_doubles, json_strings
export handle_request, serve

end # module ARA324
