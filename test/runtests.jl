# | Testes do ARA 324 — stdlib Test, sem framework externo.
#
# Escolhas de API documentadas:
# * /api/mandelbrot, /api/mandelbrot.svg e /api/julia.svg usam
#   parâmetros com padrões (xmin=-2 etc.); só devolvem 400 para
#   valores inválidos.
# * /api/logistica exige o parâmetro r (sem r -> 400).
using Test
using ARA324

@testset "Mandelbrot" begin
    @test escape_time(0.0 + 0.0im, 100) == 100
    @test escape_time(2.0 + 0.0im, 100) == 2
    @test escape_time(1.0 + 0.0im, 100) == 3
    @test escape_time(-1.0 + 0.0im, 100) == 100
    @test escape_time(0.25 + 0.0im, 100) == 100
    @test escape_time(-0.75 + 0.0im, 100) == 100
    @test smooth_escape(2.0 + 0.0im, 100) > 2.0
    @test smooth_escape(2.0 + 0.0im, 100) < 3.0
    grid = mandelbrot_grid(-2.0, 1.0, -1.5, 1.5, 80, 40, 100)
    @test size(grid) == (40, 80)
    @test all(1 .<= grid .<= 100)
    # O centro (c ≈ 0) nunca escapa; os cantos escapam rápido.
    @test grid[20, 54] == 100
    @test grid[1, 1] < 5
end

@testset "Conjunto de Julia" begin
    @test julia_escape(0.0 + 0.0im, 0.0 + 0.0im, 100) == 100
    # z0=2, c=0: z1 = 4 já escapa (|z1| > 2) — iteração 1, não 2:
    # no Mandelbrot c=2 escapa em 2 porque z começa em 0.
    @test julia_escape(2.0 + 0.0im, 0.0 + 0.0im, 100) == 1
    @test julia_escape(0.0 + 0.0im, -0.8 + 0.156im, 100) == 100
    grid = julia_grid(-0.8 + 0.156im, -1.5, 1.5, -1.5, 1.5, 60, 30, 100)
    @test size(grid) == (30, 60)
    @test all(1 .<= grid .<= 100)
end

@testset "Mapa logístico" begin
    # r = 2: converge para o ponto fixo 0.5.
    xs = orbit(2.0, 0.3, 200)
    @test abs(xs[end] - 0.5) < 1e-6
    # r = 3.2: órbita de período 2 (valores pela fórmula).
    xs = orbit(3.2, 0.3, 500)
    a, b = xs[end - 1], xs[end]
    @test abs(a - 0.7994554904673701) < 1e-9 ||
          abs(a - 0.5130445095326298) < 1e-9
    @test abs(b - 0.7994554904673701) < 1e-9 ||
          abs(b - 0.5130445095326298) < 1e-9
    @test abs(a - b) > 0.1
    # r = 4, x0 = 0.2: iterações exatas.
    xs = orbit(4.0, 0.2, 3)
    @test abs(xs[1] - 0.64) < 1e-12
    @test abs(xs[2] - 0.9216) < 1e-12
    @test abs(xs[3] - 0.28901376) < 1e-12
    # Período detectado.
    @test period_at(2.5) == 1
    @test period_at(3.2) == 2
    @test period_at(3.5) == 4
    # Feigenbaum (bifurcações medidas por varredura de período).
    r2, r3, r4 = find_bifurcations()
    @test abs(r2 - 3.4494897) < 0.01
    @test abs(r3 - 3.5440903) < 0.01
    @test abs(r4 - 3.5644073) < 0.01
    delta = (r3 - r2) / (r4 - r3)
    @test abs(delta - 4.6692016) < 0.05
    @test abs(feigenbaum_delta() - 4.6692016) < 0.05
    # Lyapunov.
    @test abs(lyapunov(4.0, 0.2, 100_000) - log(2.0)) < 0.05
    @test lyapunov(2.0, 0.3, 100_000) < 0.0
    # Bifurcação: estrutura e intervalos.
    rs, pontos = bifurcation(2.8, 4.0, 10, 50, 5)
    @test length(rs) == 10
    @test length(pontos) == 50
    @test all(2.8 <= p[1] <= 4.0 for p in pontos)
    @test all(0.0 <= p[2] <= 1.0 for p in pontos)
end

@testset "Lorenz" begin
    traj = lorenz_trajectory(25.0, 0.01)
    @test length(traj) == 2501
    @test traj[1] == (1.0, 1.0, 1.0)
    @test all(abs(s[1]) < 30.0 for s in traj)
    @test all(abs(s[2]) < 30.0 for s in traj)
    @test all(0.0 < s[3] < 60.0 for s in traj)
    # RK4: um passo pequeno a partir de (1,1,1) é quase linear.
    s1 = rk4_step(lorenz_rhs, (1.0, 1.0, 1.0), 0.001)
    @test abs(s1[1] - 1.0) < 0.01
    # Efeito borboleta: diverge entre t=30 e t=40 (medido: 33.48).
    tdiv = divergence_time((1.0, 1.0, 1.0), 1e-9, 40.0)
    @test tdiv > 30.0
    @test tdiv < 40.0
    @test divergence_time((1.0, 1.0, 1.0), 0.0, 10.0) == -1.0
end

@testset "Sierpinski (chaos game)" begin
    pts = sierpinski_chaos_game(10_000, 42)
    @test length(pts) == 10_000
    a, b, c = (0.0, 0.0), (1.0, 0.0), (0.5, sqrt(3.0) / 2)
    @test all(point_in_triangle(p, a, b, c) for p in pts)
    counts = [count(p -> sierpinski_subtriangle(p) == k, pts)
              for k in 1:3]
    for k in 1:3
        @test 0.30 < counts[k] / 10_000 < 0.37
    end
    # Reprodutível: mesma semente, mesmos pontos.
    @test sierpinski_chaos_game(100, 42) ==
          sierpinski_chaos_game(100, 42)
end

@testset "Koch" begin
    segs = koch_snowflake(4)
    @test length(segs) == 3 * 4^4
    @test abs(koch_perimeter(segs) - 3 * (4 / 3)^4) < 1e-6
    segs0 = koch_snowflake(0)
    @test length(segs0) == 3
    @test abs(koch_perimeter(segs0) - 3.0) < 1e-12
    segs1 = koch_snowflake(1)
    @test length(segs1) == 12
    @test abs(koch_perimeter(segs1) - 4.0) < 1e-9
end

@testset "Box-counting" begin
    pts = sierpinski_chaos_game(50_000, 42)
    d = box_counting_dimension(pts, [2, 4, 8, 16, 32, 64])
    @test abs(d - log(3.0) / log(2.0)) < 0.1
    segs = koch_snowflake(5)
    kpts = koch_sample_points(segs)
    d2 = box_counting_dimension(kpts, [27, 81, 243])
    @test abs(d2 - log(4.0) / log(3.0)) < 0.1
end

@testset "JSON" begin
    @test json_escape("a\"b") == "\"a\\\"b\""
    @test json_doubles([1.0, 2.5]) == "[1,2.5]"
    @test fmt_num(4.0) == "4"
    @test fmt_num(0.5) == "0.5"
end

@testset "SVG" begin
    grid = mandelbrot_grid(-2.0, 1.0, -1.5, 1.5, 20, 10, 50)
    svg = mandelbrot_svg(grid, 50)
    @test occursin("<svg", svg)
    @test occursin("rect", svg)
    jsvg = julia_svg(grid, 50)
    @test occursin("<svg", jsvg)
    _, pontos = bifurcation(2.8, 4.0, 10, 50, 5)
    bsvg = bifurcacao_svg(pontos)
    @test occursin("<svg", bsvg)
    @test occursin("circle", bsvg)
    traj = lorenz_trajectory(5.0, 0.01)
    lsvg = lorenz_svg(traj)
    @test occursin("<svg", lsvg)
    @test occursin("polyline", lsvg)
end

@testset "Web" begin
    status, _, body = handle_request("GET", "/")
    @test status == 200
    @test occursin("ARA 324", body)
    status, _, _ = handle_request(
        "GET",
        "/api/mandelbrot?xmin=-2&xmax=1&ymin=-1.5&ymax=1.5&w=20&h=10&maxiter=50")
    @test status == 200
    status, _, body = handle_request(
        "GET",
        "/api/mandelbrot?xmin=-2&xmax=1&ymin=-1.5&ymax=1.5&w=20&h=10&maxiter=50")
    @test occursin("escapada", body)
    status, _, _ = handle_request(
        "GET", "/api/mandelbrot.svg?w=20&h=10&maxiter=50")
    @test status == 200
    status, _, body = handle_request(
        "GET", "/api/julia.svg?cre=-0.8&cim=0.156&w=20&h=10&maxiter=50")
    @test status == 200
    @test occursin("<svg", body)
    status, _, _ = handle_request("GET", "/api/bifurcacao.svg")
    @test status == 200
    status, _, _ = handle_request("GET", "/api/lorenz.svg?t=5")
    @test status == 200
    status, _, body = handle_request("GET", "/api/logistica?r=4&n=3")
    @test status == 200
    @test occursin("0.64", body)
    status, _, _ = handle_request("GET", "/api/logistica")
    @test status == 400
    status, _, _ = handle_request("GET", "/api/mandelbrot?w=abc")
    @test status == 400
    status, _, _ = handle_request("GET", "/api/nada")
    @test status == 404
    status, _, _ = handle_request("POST", "/")
    @test status == 405
end
