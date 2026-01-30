compile:
	iverilog -o timer_tb timer_tb.v timer.v ff_lib.v

run: compile
	vvp timer_tb

.PHONY: compile run
