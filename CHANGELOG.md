# Changelog — ARA 324

Todas as mudanças relevantes do projeto, em ordem cronológica inversa.

## 1.0.0 — 2026-12-08

Primeira versão estável: agente de caos e fractais em Julia
1.10, com CLI, servidor web local e gráficos SVG.

### Mandelbrot

- Conjunto de Mandelbrot por tempo de escape, com contagem
  suave de iterações para colorir e grade 2D para ASCII e SVG.

### Julia

- Conjuntos de Julia para qualquer c, incluindo os clássicos
  c = -0.8 + 0.156im (dendrito) e c = -0.7269 + 0.1889im
  (coelho de Douady).

### Logística

- Mapa logístico com órbitas, diagrama de bifurcação,
  detecção de período, pontos de bifurcação por busca
  binária, constante de Feigenbaum e expoente de Lyapunov.

### Lorenz

- Atrator de Lorenz (σ=10, ρ=28, β=8/3) integrado por RK4,
  com tempo de divergência para o efeito borboleta.

### Fractais

- Triângulo de Sierpinski pelo chaos game (semente fixa),
  floco de Koch por substituição de segmentos e dimensão
  fractal por contagem de caixas (box-counting).

### CLI

- `--version`, `demo` (padrão), `mandelbrot`, `julia-set`,
  `logistica`, `lorenz` e `serve [--port 3240]`, sem
  dependências externas, com arte ASCII do Mandelbrot.

### Web

- Servidor HTTP em `127.0.0.1:3240` com Sockets da stdlib.
- Página com Mandelbrot, Julia, bifurcação e Lorenz em SVG.
- API JSON: `/api/mandelbrot`, `/api/mandelbrot.svg`,
  `/api/julia.svg`, `/api/bifurcacao.svg`, `/api/lorenz.svg`,
  `/api/logistica`.

### Testes / CI

- 87 testes: Mandelbrot com valores conhecidos, Julia,
  logística (ponto fixo, período 2, Feigenbaum, Lyapunov),
  Lorenz (limites e divergência), Sierpinski, Koch,
  box-counting, JSON, SVG e a API web rota a rota.
- CI com julia-actions/setup-julia 1.10: `Pkg.instantiate()`,
  testes e smoke test do `demo`.
