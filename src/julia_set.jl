# | Conjuntos de Julia: o mesmo tempo de escape do Mandelbrot,
# mas com c fixo e z0 variando pelo plano.
#
# Clássicos: c = -0.8 + 0.156im (dendrito) e
# c = -0.7269 + 0.1889im (coelho de Douady).

# Iteração de escape de z0 para c fixo.
function julia_escape(z0::ComplexF64, c::ComplexF64, maxiter::Int=100)
    z = z0
    for i in 1:maxiter
        z = z * z + c
        if abs2(z) > 4.0
            return i
        end
    end
    return maxiter
end

# Grade de iterações para o conjunto de Julia de c.
function julia_grid(c::ComplexF64,
                    xmin::Float64, xmax::Float64,
                    ymin::Float64, ymax::Float64,
                    w::Int, h::Int, maxiter::Int=100)
    grid = Matrix{Int}(undef, h, w)
    for row in 1:h
        y = ymax - (ymax - ymin) * (row - 1) / max(h - 1, 1)
        for col in 1:w
            x = xmin + (xmax - xmin) * (col - 1) / max(w - 1, 1)
            grid[row, col] = julia_escape(x + y * im, c, maxiter)
        end
    end
    return grid
end
