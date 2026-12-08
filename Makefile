# ARA 324 — caos e fractais em Julia.
#
# Requer Julia 1.10 (tarball oficial em https://julialang.org —
# descompacte em ~/julia e coloque ~/julia/bin no PATH).
# Nenhuma dependência externa: só a biblioteca padrão.

JULIA ?= julia

test:
	$(JULIA) --project=. test/runtests.jl

run:
	$(JULIA) --project=. src/main.jl demo

check:
	$(JULIA) --project=. -e 'using ARA324'

.PHONY: test run check
