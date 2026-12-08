# | Conjunto de Mandelbrot por tempo de escape.
#
# Iteração: z <- z^2 + c, começando em z = 0. O ponto c está no
# conjunto quando a órbita nunca passa de |z| > 2. `escape_time`
# devolve a iteração em que |z| > 2 pela primeira vez (contando
# z1 como iteração 1) ou `maxiter` quando nunca escapa.

# Iteração de escape de c: 1..maxiter, ou maxiter se nunca escapa.
function escape_time(c::ComplexF64, maxiter::Int=100)
    z = 0.0 + 0.0im
    for i in 1:maxiter
        z = z * z + c
        if abs2(z) > 4.0
            return i
        end
    end
    return maxiter
end

# Escape suave (contínuo) para colorir: iteração fracionária.
function smooth_escape(c::ComplexF64, maxiter::Int=100)
    z = 0.0 + 0.0im
    for i in 1:maxiter
        z = z * z + c
        if abs2(z) > 4.0
            r = abs(z)
            return i + 1.0 - log2(log(r))
        end
    end
    return Float64(maxiter)
end

# Grade de iterações: matriz h×w (linha 1 = ymax, última = ymin).
function mandelbrot_grid(xmin::Float64, xmax::Float64,
                         ymin::Float64, ymax::Float64,
                         w::Int, h::Int, maxiter::Int=100)
    grid = Matrix{Int}(undef, h, w)
    for row in 1:h
        y = ymax - (ymax - ymin) * (row - 1) / max(h - 1, 1)
        for col in 1:w
            x = xmin + (xmax - xmin) * (col - 1) / max(w - 1, 1)
            grid[row, col] = escape_time(x + y * im, maxiter)
        end
    end
    return grid
end
