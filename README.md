<div align="center">
  <img src="assets/logo.svg" width="560" alt="ARA 324 — Chaos Agent">
  <p><strong>🌀 O caos também tem ordem.</strong></p>
  <p>Caos e fractais em Julia 1.10 puro: Mandelbrot, conjuntos de Julia, mapa logístico, atrator de Lorenz, Sierpinski e Koch — com o zoom no infinito desenhado em SVG no navegador.</p>
  <p>
    <img src="https://img.shields.io/badge/vers%C3%A3o-1.0.0-7c4dff?style=flat-square" alt="versão 1.0.0">
    <img src="https://img.shields.io/badge/Julia-1.10-9558B2?style=flat-square&logo=julia&logoColor=white" alt="Julia 1.10">
    <img src="https://img.shields.io/badge/licen%C3%A7a-MIT-00c853?style=flat-square" alt="licença MIT">
    <img src="https://github.com/allyxzs/ara324/actions/workflows/ci.yml/badge.svg" alt="CI">
  </p>
</div>

---

## ✨ O que é o ARA 324?

Um sistema caótico é aquele em que uma diferença minúscula no começo vira um futuro completamente diferente — o famoso **efeito borboleta**. E um fractal é uma forma que se repete dentro de si mesma, infinitamente, como o conjunto de Mandelbrot: por mais que você dê zoom, sempre há mais detalhe. O ARA 324 é um agente que vive nessa fronteira: ele calcula o infinito, mede o caos e desenha a ordem escondida dentro dele.

> 🧭 **Pense nele como um microscópio do infinito:** cada zoom no Mandelbrot revela um novo mundo — e cada órbita do mapa logístico mostra como a ordem vira caos, bifurcação por bifurcação.

![Prévia ilustrativa do conjunto de Mandelbrot](assets/mandelbrot.svg)

Tudo em **Julia 1.10, só a biblioteca padrão** — sem nenhum pacote externo. Os testes conferem cada número contra as fórmulas fechadas e os valores clássicos da literatura.

## 🧮 Fractais e sistemas

| Sistema | O que faz | Onde vive |
| --- | --- | --- |
| **Mandelbrot** | O fractal mais famoso do mundo, por tempo de escape | `src/mandelbrot.jl` |
| **Julia** | Um fractal para cada ponto `c` do plano complexo | `src/julia_set.jl` |
| **Mapa logístico** | Bifurcações, Feigenbaum e Lyapunov | `src/logistic.jl` |
| **Lorenz** | A borboleta do caos, integrada por RK4 | `src/lorenz.jl` |
| **Sierpinski / Koch** | Fractais clássicos e dimensão fractal | `src/fractals.jl` |

Valores que o projeto garante: **o Mandelbrot contém c = 0 e c = -1 para sempre**, **c = 2 escapa na iteração 2**, **a órbita do mapa logístico em r = 4 começa em 0.64, 0.9216, 0.28901376**, **a constante de Feigenbaum medida é 4.6545** (teórico 4.6692), **o expoente de Lyapunov em r = 4 é ln 2**, **duas trajetórias de Lorenz que diferem em 1e-9 divergem em t = 33.48**, **a dimensão de Sierpinski é 1.617** (teórico 1.585) e **a de Koch é 1.300** (teórico 1.262).

## 🔍 O zoom no infinito

Cada quadro aproxima um pouco mais o "seahorse valley" do Mandelbrot — e o detalhe nunca acaba:

![Animação: zoom no conjunto de Mandelbrot](assets/demo.gif)

## 🏗️ Como funciona

```mermaid
flowchart LR
    A[CLI ou Web] --> B[Fractais]
    B --> C[Escape / Órbitas]
    C --> D[Medidas]
    C --> E[SVG]
    D --> F[JSON]
    E --> G[Navegador]
    F --> G
```

1. **Itera:** o Mandelbrot repete z ← z² + c; o mapa logístico repete x ← r·x·(1−x); o Lorenz integra por RK4.
2. **Mede:** tempo de escape, período da órbita, expoente de Lyapunov, dimensão por contagem de caixas.
3. **Mostra:** a CLI imprime o relatório com arte ASCII e o servidor web desenha os fractais em SVG.

## 🦋 O atrator de Lorenz

Duas voltas que nunca se repetem — a borboleta que deu nome ao efeito borboleta:

![Atrator de Lorenz, projeção x-z](assets/print.png)

## 📦 Instalação

Requer Julia **1.10** (tarball oficial, fora do apt) e `make`. Nenhuma dependência externa — só a biblioteca padrão.

```bash
# Baixe o Julia 1.10 em https://julialang.org/downloads/ e coloque no PATH:
tar -xzf julia-1.10.9-linux-x86_64.tar.gz -C ~/
export PATH="$HOME/julia/bin:$PATH"
git clone https://github.com/allyxzs/ara324.git
cd ara324
julia --project=. -e 'using Pkg; Pkg.instantiate()'
```

## 🚀 Uso

```bash
./bin/ara324 --version   # ARA 324 1.0.0
./bin/ara324             # relatório demo (padrão)
./bin/ara324 demo        # o mesmo, explícito
./bin/ara324 mandelbrot --w 40 --h 20
./bin/ara324 julia-set --cre -0.8 --cim 0.156
./bin/ara324 logistica --r 4 --n 5
./bin/ara324 lorenz --t 5
./bin/ara324 serve       # web em http://127.0.0.1:3240
./bin/ara324 serve --port 8080
```

### Relatório demo

O demo imprime a arte ASCII do Mandelbrot (80x40) e do conjunto de Julia (60x30) — omitidas aqui por brevidade; veja as seções abaixo — e depois os números:

```bash
$ ./bin/ara324 demo
ARA 324 — Caos e fractais (demo)
Mandelbrot, Julia, mapa logístico, Lorenz, Sierpinski, Koch

  iterações: min 1, max 100, média 20.264375, escapada 83.5625%

  média de iterações: 14.288889

Mapa logístico (r = 3.9, x0 = 0.2):
  órbita: 0.624, 0.915034, 0.303214, 0.823973, 0.565661, 0.958185, 0.156258, 0.514181, 0.974216, 0.097966, ...
  Lyapunov r=4.0: 0.693131 (ln 2 = 0.693147)
  Lyapunov r=2.0: -36.043653 (negativo: órbita estável)

Bifurcações do mapa logístico:
  r2 = 3.449411, r3 = 3.544063, r4 = 3.564398
  δ de Feigenbaum = 4.654516 (teórico 4.669202)

Atrator de Lorenz (t = 25, dt = 0.01):
  estado final: (-2.307358, -4.189639, 20.938397)
  divergência (1e-9 em x): t = 33.48 (efeito borboleta)

Dimensão fractal (box-counting):
  Sierpinski: 1.61736 (teórico log3/log2 = 1.584963)
  Koch: 1.299611 (teórico log4/log3 = 1.26186)
  Koch: 3072 segmentos, perímetro 12.641975

Web: ./bin/ara324 serve  (http://127.0.0.1:3240)
```

### Mandelbrot em ASCII

```bash
$ ./bin/ara324 mandelbrot --w 40 --h 20
ARA 324 — Mandelbrot (x: -2.0..1.0, y: -1.5..1.5, 40x20, maxiter 100)
                                        
                                        
                                        
                        .               
                       :-.              
                       :@@.             
                   @-@@@@@@@@:@         
                 .@@@@@@@@@@@@@         
           @@@@..@@@@@@@@@@@@@@:        
        ..@@@@@@@@@@@@@@@@@@@@@         
        ..@@@@@@@@@@@@@@@@@@@@@         
           @@@@..@@@@@@@@@@@@@@:        
                 .@@@@@@@@@@@@@         
                   @-@@@@@@@@:@         
                       :@@.             
                       :-.              
                        .               
                                        
                                        
                                        
min 1, max 100, média 19.355, escapada 84%
```

### Julia, logística e Lorenz

```bash
$ ./bin/ara324 julia-set --cre -0.8 --cim 0.156 --w 40 --h 20
ARA 324 — conjunto de Julia (c = -0.8 + 0.156i, 40x20)
                                        
                                        
                                        
                                        
                                        
                  :@:                   
              =*@..@:@ %                
      @*.    :@@#@+=*@+@@               
     #+@@@. %::::-+*@@@@    .#:--       
=:@@:*.-@@..-=@..:-=@@-..@=::@-@@@      
      @@@-@::=@..-@@=-:..@=-..@@-.*:@@:=
       --:#.    @@@@*+-::::% .@@@+#     
               @@+@*=+@#@@:    .*@      
                % @:@..@*=              
                   :@:                  
                                        
                                        
                                        
                                        
                                        
média de iterações: 14.69

$ ./bin/ara324 logistica --r 4 --n 5
ARA 324 — mapa logístico (r = 4, x0 = 0.2)
  x[1] = 0.64
  x[2] = 0.9216
  x[3] = 0.289014
  x[4] = 0.821939
  x[5] = 0.585421

$ ./bin/ara324 lorenz --t 5
ARA 324 — atrator de Lorenz (t = 5, dt = 0.01)
estado final: (-6.512011, -6.97383, 23.924181)
tempo de divergência (1e-9 em x): t = 33.48
```

## 🌐 Servidor web

```bash
./bin/ara324 serve   # http://127.0.0.1:3240
```

A página mostra o Mandelbrot em SVG, com controles para o conjunto de Julia, o diagrama de bifurcação e o atrator de Lorenz:

| Método | Rota | Retorno |
| --- | --- | --- |
| `GET` | `/` | Página com fractais em SVG |
| `GET` | `/api/mandelbrot?xmin=-2&xmax=1&ymin=-1.5&ymax=1.5&w=80&h=40&maxiter=100` | Estatísticas em JSON |
| `GET` | `/api/mandelbrot.svg?xmin=-2&xmax=1&ymin=-1.5&ymax=1.5&w=80&h=40&maxiter=100` | Mandelbrot em SVG |
| `GET` | `/api/julia.svg?cre=-0.8&cim=0.156&w=80&h=40&maxiter=100` | Julia em SVG |
| `GET` | `/api/bifurcacao.svg` | Diagrama de bifurcação em SVG |
| `GET` | `/api/lorenz.svg?t=25` | Lorenz em SVG |
| `GET` | `/api/logistica?r=3.9&n=20` | Órbita em JSON |

```bash
$ curl -s "http://127.0.0.1:3240/api/mandelbrot?xmin=-2&xmax=1&ymin=-1.5&ymax=1.5&w=20&h=10&maxiter=50"
{"xmin":-2,"xmax":1,"ymin":-1.5,"ymax":1.5,"w":20,"h":10,"maxiter":50,"min_iter":1,"max_iter":50,"media":11.13,"escapada":0.83}

$ curl -s "http://127.0.0.1:3240/api/logistica?r=4&n=3"
{"r":4,"x0":0.2,"n":3,"orbita":[0.6400000000000001,0.9215999999999999,0.28901376000000045]}
```

## 🗂️ Estrutura do projeto

```text
Project.toml           pacote ARA324 (Julia 1.10, só stdlib)
src/
  ARA324.jl            módulo principal (inclui os demais)
  mandelbrot.jl        tempo de escape, grade, escape suave
  julia_set.jl         conjuntos de Julia
  logistic.jl          mapa logístico, bifurcação, Feigenbaum, Lyapunov
  lorenz.jl            atrator de Lorenz, RK4, divergência
  fractals.jl          Sierpinski, Koch, box-counting
  svg.jl               Mandelbrot, Julia, bifurcação e Lorenz em SVG
  json.jl              JSON manual (sem biblioteca externa)
  web.jl               servidor HTTP com Sockets + API JSON
  main.jl              CLI: demo, mandelbrot, julia-set,
                       logistica, lorenz, serve, --version
bin/
  ara324               launcher executável (./bin/ara324 demo)
test/
  runtests.jl          87 testes, stdlib Test
assets/                logo.svg, mandelbrot.svg, demo.gif, print.png
tools/make_gifs.py     gera demo.gif, print.png e mandelbrot.svg
LICENSE                licença MIT
CHANGELOG.md           histórico de versões
Makefile               test, run, check
```

## ✅ Testes

```bash
make test
make check
./bin/ara324 demo
```

A suíte cobre o Mandelbrot com valores conhecidos (c = 0, 1, 2, -1, 0.25), o conjunto de Julia, a logística (ponto fixo, período 2, Feigenbaum, Lyapunov), o Lorenz (limites e divergência), o Sierpinski (dentro do triângulo, terços), o Koch (segmentos e perímetro), o box-counting das duas dimensões, JSON, SVG e a API web rota a rota — incluindo 400, 404 e 405.

## 🗺️ Roadmap

- Zoom interativo no Mandelbrot (clique para aproximar)
- Conjunto de Mandelbrot com coloração suave por gradiente
- Mapa de Hénon e outros atratores estranhos
- Expoente de Lyapunov do Lorenz por renormalização

## 📄 Licença

MIT — veja [LICENSE](LICENSE).
