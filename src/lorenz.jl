# | Atrator de Lorenz: o sistema caótico clássico.
#
# dx/dt = σ(y-x), dy/dt = x(ρ-z)-y, dz/dt = xy-βz, com
# σ = 10, ρ = 28, β = 8/3. Integrado por RK4 de passo fixo.
# Duas condições iniciais que diferem em 1e-9 divergem para
# distância > 1 por volta de t = 33.5 — o efeito borboleta.

const LORENZ_SIGMA = 10.0
const LORENZ_RHO = 28.0
const LORENZ_BETA = 8.0 / 3.0

# Campo vetorial de Lorenz num estado (x, y, z).
function lorenz_rhs(s::NTuple{3,Float64})
    x, y, z = s
    return (LORENZ_SIGMA * (y - x),
            x * (LORENZ_RHO - z) - y,
            x * y - LORENZ_BETA * z)
end

# Um passo de Runge-Kutta 4 (f genérica, estado tupla, passo dt).
function rk4_step(f, s::NTuple{3,Float64}, dt::Float64)
    k1 = f(s)
    s2 = (s[1] + dt / 2 * k1[1], s[2] + dt / 2 * k1[2], s[3] + dt / 2 * k1[3])
    k2 = f(s2)
    s3 = (s[1] + dt / 2 * k2[1], s[2] + dt / 2 * k2[2], s[3] + dt / 2 * k2[3])
    k3 = f(s3)
    s4 = (s[1] + dt * k3[1], s[2] + dt * k3[2], s[3] + dt * k3[3])
    k4 = f(s4)
    return (s[1] + dt / 6 * (k1[1] + 2 * k2[1] + 2 * k3[1] + k4[1]),
            s[2] + dt / 6 * (k1[2] + 2 * k2[2] + 2 * k3[2] + k4[2]),
            s[3] + dt / 6 * (k1[3] + 2 * k2[3] + 2 * k3[3] + k4[3]))
end

# Trajetória de Lorenz por t unidades de tempo (passo dt),
# a partir de s0. Devolve a lista de estados, incluindo s0.
function lorenz_trajectory(t::Float64, dt::Float64,
                           s0::NTuple{3,Float64}=(1.0, 1.0, 1.0))
    n = round(Int, t / dt)
    traj = Vector{NTuple{3,Float64}}(undef, n + 1)
    traj[1] = s0
    s = s0
    for i in 1:n
        s = rk4_step(lorenz_rhs, s, dt)
        traj[i + 1] = s
    end
    return traj
end

# Tempo até duas trajetórias (s0 e s0 + delta em x) divergirem
# para distância euclidiana > 1; -1.0 se não divergir até tmax.
function divergence_time(s0::NTuple{3,Float64}, delta::Float64,
                         tmax::Float64; dt::Float64=0.01)
    s1 = s0
    s2 = (s0[1] + delta, s0[2], s0[3])
    n = round(Int, tmax / dt)
    for i in 1:n
        s1 = rk4_step(lorenz_rhs, s1, dt)
        s2 = rk4_step(lorenz_rhs, s2, dt)
        d = sqrt((s1[1] - s2[1])^2 + (s1[2] - s2[2])^2 +
                 (s1[3] - s2[3])^2)
        if d > 1.0
            return i * dt
        end
    end
    return -1.0
end
