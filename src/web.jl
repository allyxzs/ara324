# | Servidor web local (só a biblioteca padrão + Sockets).
#
# Rotas:
# * GET / — página HTML com Mandelbrot, Julia, logística e Lorenz
# * GET /api/mandelbrot?xmin=-2&xmax=1&ymin=-1.5&ymax=1.5&w=80&h=40&maxiter=100
# * GET /api/mandelbrot.svg?... — Mandelbrot em SVG
# * GET /api/julia.svg?cre=-0.8&cim=0.156&w=80&h=40&maxiter=100
# * GET /api/bifurcacao.svg — diagrama de bifurcação em SVG
# * GET /api/lorenz.svg?t=25 — atrator de Lorenz em SVG
# * GET /api/logistica?r=3.9&n=20 — órbita do mapa logístico em JSON
#
# `handle_request` é pura e testável; o loop de accept vive em `serve`.
using Sockets

const INDEX_HTML = """
<!doctype html>
<html lang="pt-BR">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>ARA 324 · Caos e fractais</title>
<style>
*{box-sizing:border-box}
body{margin:0;background:#14101f;color:#e9e2f5;font-family:Inter,ui-sans-serif,system-ui,Arial,sans-serif}
header{padding:28px 32px 0}
header small{color:#a78bfa;letter-spacing:2px;font-weight:800;font-size:11px}
h1{font-family:Georgia,serif;font-size:40px;margin:8px 0 4px}
h1 em{color:#c9a9e9;font-style:normal}
p.sub{color:#9e8db2;margin:0 0 24px}
main{padding:0 32px 32px;max-width:1100px}
.card{background:#1e1830;border:1px solid #352b4d;border-radius:16px;padding:20px;margin-bottom:18px}
.card h2{margin:0 0 12px;font-size:18px;color:#d8c8f5}
button{background:#7c4dff;color:#fff;border:0;border-radius:9px;padding:11px 16px;font-weight:700;cursor:pointer}
button:hover{background:#6a3df0}
button.secondary{background:#2e2547;color:#d8c8f5}
select,input{background:#14101f;border:1px solid #453a5e;color:#e9e2f5;border-radius:9px;padding:10px 12px}
pre{background:#100c1a;border:1px solid #352b4d;border-radius:12px;padding:16px;overflow:auto;font-size:13px;line-height:1.5;min-height:60px}
img.graph{width:100%;max-width:640px;border-radius:12px}
footer{color:#6b5f80;font-size:12px;padding:0 32px 28px}
</style>
</head>
<body>
<header>
<small>ARA 324 · CHAOS AGENT · 1.0</small>
<h1>O caos também tem <em>ordem.</em></h1>
<p class="sub">Mandelbrot, Julia, o mapa logístico e o atrator de Lorenz: a ordem escondida dentro do caos.</p>
</header>
<main>
<section class="card">
<h2>Conjunto de Mandelbrot</h2>
<p>
<label>xmin <input id="xmin" type="number" value="-2" step="0.1" style="width:70px"></label>
<label>xmax <input id="xmax" type="number" value="1" step="0.1" style="width:70px"></label>
<label>ymin <input id="ymin" type="number" value="-1.5" step="0.1" style="width:70px"></label>
<label>ymax <input id="ymax" type="number" value="1.5" step="0.1" style="width:70px"></label>
<label>maxiter <input id="maxiter" type="number" value="100" step="10" style="width:70px"></label>
<button onclick="mandelbrot()">Desenhar</button>
</p>
<img class="graph" id="grafico" src="/api/mandelbrot.svg?xmin=-2&amp;xmax=1&amp;ymin=-1.5&amp;ymax=1.5&amp;w=80&amp;h=40&amp;maxiter=100" alt="Conjunto de Mandelbrot">
</section>
<section class="card">
<h2>Conjunto de Julia</h2>
<p>
<label>cre <input id="cre" type="number" value="-0.8" step="0.01" style="width:80px"></label>
<label>cim <input id="cim" type="number" value="0.156" step="0.01" style="width:80px"></label>
<button onclick="juliaSet()">Desenhar Julia</button>
<button class="secondary" onclick="bifurcacao()">Bifurcação</button>
<button class="secondary" onclick="lorenz()">Lorenz</button>
</p>
</section>
<section class="card">
<h2>Resultado (JSON)</h2>
<pre id="out">Clique em "Desenhar" para ver os números.</pre>
</section>
<section class="card">
<h2>API</h2>
<pre>GET /api/mandelbrot?xmin=-2&amp;xmax=1&amp;ymin=-1.5&amp;ymax=1.5&amp;w=80&amp;h=40&amp;maxiter=100
GET /api/mandelbrot.svg?xmin=-2&amp;xmax=1&amp;ymin=-1.5&amp;ymax=1.5&amp;w=80&amp;h=40&amp;maxiter=100
GET /api/julia.svg?cre=-0.8&amp;cim=0.156&amp;w=80&amp;h=40&amp;maxiter=100
GET /api/bifurcacao.svg
GET /api/lorenz.svg?t=25
GET /api/logistica?r=3.9&amp;n=20</pre>
</section>
</main>
<footer>ARA 324 · caos e fractais em Julia · rode local: ./bin/ara324 serve</footer>
<script>
function q(){return 'xmin='+document.getElementById('xmin').value+'&xmax='+document.getElementById('xmax').value+'&ymin='+document.getElementById('ymin').value+'&ymax='+document.getElementById('ymax').value+'&w=80&h=40&maxiter='+document.getElementById('maxiter').value;}
async function mandelbrot(){
  document.getElementById('grafico').src='/api/mandelbrot.svg?'+q();
  const r=await fetch('/api/mandelbrot?'+q());
  document.getElementById('out').textContent=await r.text();
}
function juliaSet(){
  document.getElementById('grafico').src='/api/julia.svg?cre='+document.getElementById('cre').value+'&cim='+document.getElementById('cim').value+'&w=80&h=40&maxiter=100';
}
function bifurcacao(){
  document.getElementById('grafico').src='/api/bifurcacao.svg';
}
function lorenz(){
  document.getElementById('grafico').src='/api/lorenz.svg?t=25';
}
</script>
</body>
</html>
"""

# ------------------------------------------------------- utilidades
function _url_decode(s::AbstractString)
    out = IOBuffer()
    i = 1
    while i <= length(s)
        c = s[i]
        if c == '%' && i + 2 <= length(s)
            h = tryparse(Int, s[i+1:i+2], base=16)
            if h !== nothing
                write(out, Char(h))
                i += 3
                continue
            end
        elseif c == '+'
            write(out, ' ')
            i += 1
            continue
        end
        write(out, c)
        i += 1
    end
    return String(take!(out))
end

function _parse_query(qs::AbstractString)
    params = Dict{String,String}()
    for pair in split(qs, '&'; keepempty=false)
        kv = split(pair, '='; limit=2)
        k = _url_decode(kv[1])
        v = length(kv) == 2 ? _url_decode(kv[2]) : ""
        params[k] = v
    end
    return params
end

function _parse_path(raw::String)
    parts = split(raw, '?'; limit=2)
    path = String(parts[1])
    params = length(parts) == 2 ? _parse_query(parts[2]) : Dict{String,String}()
    return (path, params)
end

function _read_double(params::Dict{String,String}, key::String,
                      default::Float64)
    if !haskey(params, key)
        return (default, nothing)
    end
    v = tryparse(Float64, params[key])
    if v === nothing
        return (default, "$key inválido")
    end
    return (v, nothing)
end

function _read_int(params::Dict{String,String}, key::String, default::Int)
    if !haskey(params, key)
        return (default, nothing)
    end
    v = tryparse(Int, params[key])
    if v === nothing
        return (default, "$key inválido")
    end
    return (v, nothing)
end

function _json_error(status::Int, msg::String)
    return (status, "application/json",
            "{\"error\":" * json_escape(msg) * "}")
end

# Parâmetros de grade (Mandelbrot/Julia), com padrões.
function _grid_params(params::Dict{String,String})
    xmin, e = _read_double(params, "xmin", -2.0)
    e !== nothing && return (nothing, e)
    xmax, e = _read_double(params, "xmax", 1.0)
    e !== nothing && return (nothing, e)
    ymin, e = _read_double(params, "ymin", -1.5)
    e !== nothing && return (nothing, e)
    ymax, e = _read_double(params, "ymax", 1.5)
    e !== nothing && return (nothing, e)
    w, e = _read_int(params, "w", 80)
    e !== nothing && return (nothing, e)
    h, e = _read_int(params, "h", 40)
    e !== nothing && return (nothing, e)
    maxiter, e = _read_int(params, "maxiter", 100)
    e !== nothing && return (nothing, e)
    if xmin >= xmax || ymin >= ymax
        return (nothing, "intervalo inválido")
    end
    if w < 1 || w > 400 || h < 1 || h > 400
        return (nothing, "w e h devem estar entre 1 e 400")
    end
    if maxiter < 1 || maxiter > 1000
        return (nothing, "maxiter deve estar entre 1 e 1000")
    end
    return ((xmin, xmax, ymin, ymax, w, h, maxiter), nothing)
end

# ------------------------------------------------------------ rotas
function _mandelbrot_route(params::Dict{String,String})
    gp, err = _grid_params(params)
    err !== nothing && return _json_error(400, err)
    xmin, xmax, ymin, ymax, w, h, maxiter = gp
    grid = mandelbrot_grid(xmin, xmax, ymin, ymax, w, h, maxiter)
    mn, mx = minimum(grid), maximum(grid)
    media = sum(grid) / length(grid)
    escapada = count(x -> x < maxiter, grid) / length(grid)
    body = "{\"xmin\":" * fmt_num(xmin) *
           ",\"xmax\":" * fmt_num(xmax) *
           ",\"ymin\":" * fmt_num(ymin) *
           ",\"ymax\":" * fmt_num(ymax) *
           ",\"w\":" * string(w) *
           ",\"h\":" * string(h) *
           ",\"maxiter\":" * string(maxiter) *
           ",\"min_iter\":" * string(mn) *
           ",\"max_iter\":" * string(mx) *
           ",\"media\":" * fmt_num(media) *
           ",\"escapada\":" * fmt_num(escapada) * "}"
    return (200, "application/json", body)
end

function _mandelbrot_svg_route(params::Dict{String,String})
    gp, err = _grid_params(params)
    err !== nothing && return _json_error(400, err)
    xmin, xmax, ymin, ymax, w, h, maxiter = gp
    grid = mandelbrot_grid(xmin, xmax, ymin, ymax, w, h, maxiter)
    return (200, "image/svg+xml", mandelbrot_svg(grid, maxiter))
end

function _julia_svg_route(params::Dict{String,String})
    cre, e = _read_double(params, "cre", -0.8)
    e !== nothing && return _json_error(400, e)
    cim, e = _read_double(params, "cim", 0.156)
    e !== nothing && return _json_error(400, e)
    gp, err = _grid_params(params)
    err !== nothing && return _json_error(400, err)
    _, _, _, _, w, h, maxiter = gp
    xmin = get(params, "xmin", "-1.5") |> x -> tryparse(Float64, x)
    xmax = get(params, "xmax", "1.5") |> x -> tryparse(Float64, x)
    ymin = get(params, "ymin", "-1.5") |> x -> tryparse(Float64, x)
    ymax = get(params, "ymax", "1.5") |> x -> tryparse(Float64, x)
    if xmin === nothing || xmax === nothing ||
       ymin === nothing || ymax === nothing
        return _json_error(400, "intervalo inválido")
    end
    grid = julia_grid(cre + cim * im, xmin, xmax, ymin, ymax,
                      w, h, maxiter)
    return (200, "image/svg+xml", julia_svg(grid, maxiter))
end

function _bifurcacao_svg_route()
    _, pontos = bifurcation(2.8, 4.0, 200, 200, 40)
    return (200, "image/svg+xml", bifurcacao_svg(pontos))
end

function _lorenz_svg_route(params::Dict{String,String})
    t, e = _read_double(params, "t", 25.0)
    e !== nothing && return _json_error(400, e)
    if t <= 0.0 || t > 100.0
        return _json_error(400, "t deve estar entre 0 e 100")
    end
    traj = lorenz_trajectory(t, 0.01)
    return (200, "image/svg+xml", lorenz_svg(traj))
end

function _logistica_route(params::Dict{String,String})
    if !haskey(params, "r")
        return _json_error(400, "parâmetro 'r' obrigatório")
    end
    r, e = _read_double(params, "r", 0.0)
    e !== nothing && return _json_error(400, e)
    x0, e = _read_double(params, "x0", 0.2)
    e !== nothing && return _json_error(400, e)
    n, e = _read_int(params, "n", 20)
    e !== nothing && return _json_error(400, e)
    if n < 1 || n > 1000
        return _json_error(400, "n deve estar entre 1 e 1000")
    end
    xs = orbit(r, x0, n)
    body = "{\"r\":" * fmt_num(r) *
           ",\"x0\":" * fmt_num(x0) *
           ",\"n\":" * string(n) *
           ",\"orbita\":" * json_doubles(xs) * "}"
    return (200, "application/json", body)
end

function _route(path::String, params::Dict{String,String})
    if path == "/"
        return (200, "text/html; charset=utf-8", INDEX_HTML)
    elseif path == "/api/mandelbrot"
        return _mandelbrot_route(params)
    elseif path == "/api/mandelbrot.svg"
        return _mandelbrot_svg_route(params)
    elseif path == "/api/julia.svg"
        return _julia_svg_route(params)
    elseif path == "/api/bifurcacao.svg"
        return _bifurcacao_svg_route()
    elseif path == "/api/lorenz.svg"
        return _lorenz_svg_route(params)
    elseif path == "/api/logistica"
        return _logistica_route(params)
    end
    return _json_error(404, "rota desconhecida")
end

# Atende uma requisição sem tocar em rede (parte testável).
function handle_request(method::String, raw_path::String)
    if method != "GET"
        return (405, "text/plain; charset=utf-8", "Método não permitido")
    end
    path, params = _parse_path(raw_path)
    return _route(path, params)
end

function _reason(status::Int)
    status == 200 && return "OK"
    status == 400 && return "Bad Request"
    status == 404 && return "Not Found"
    status == 405 && return "Method Not Allowed"
    return "OK"
end

function _handle_connection(sock::TCPSocket)
    try
        header = String(readuntil(sock, "\r\n\r\n"))
        lines = split(header, "\r\n")
        isempty(lines) && return
        parts = split(lines[1], ' ')
        if length(parts) < 2
            status, ctype, body = _json_error(400, "requisição inválida")
        else
            status, ctype, body = handle_request(String(parts[1]),
                                                 String(parts[2]))
        end
        resp = "HTTP/1.1 $status $(_reason(status))\r\n" *
               "Content-Type: $ctype\r\n" *
               "Content-Length: $(sizeof(body))\r\n" *
               "Connection: close\r\n\r\n" * body
        write(sock, resp)
    catch
        # Cliente desconectou antes da resposta: ignora.
    finally
        close(sock)
    end
end

# Sobe o servidor em 127.0.0.1:porta e serve para sempre.
function serve(port::Int=3240)
    server = listen(ip"127.0.0.1", port)
    println("ARA 324 — servidor em http://127.0.0.1:$port")
    println("Pressione Ctrl+C para encerrar.")
    while true
        sock = accept(server)
        @async _handle_connection(sock)
    end
end
