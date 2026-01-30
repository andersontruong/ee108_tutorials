`timescale 1ns/1ps

`define ALARM_DURATION 4
`define SNOOZE_DURATION 2

module timer_tb;
  reg clk;
  reg rst;
  reg snooze;
  wire alarm;

  task press_snooze;
    begin
      snooze <= 1;
      #1;
      snooze <= 0;
      #1;
    end
  endtask

  timer #(.COUNTDOWN_TIME(`ALARM_DURATION),
          .SNOOZE_TIME(`SNOOZE_DURATION))
    dut(
      .clk,
      .rst,
      .snooze,
      .alarm
  );

  initial begin
    clk <= 1;
    forever #0.5 clk <= ~clk;
  end

  integer valid = 1;
  integer i;
  initial begin
    $dumpfile("dump.vcd");
    $dumpvars(0, timer_tb);
    $display("Alarm timer testbench");
    rst <= 1;
    snooze <= 0;
    #1;
    rst <= 0;

    // Check if alarm is off before timer
    for (i = 0; i < `ALARM_DURATION; i = i + 1) begin
      valid = valid & ~alarm;
      if (~alarm)
        $display("Alarm did not ring yet");
      else
        $display("ERROR: alarm rang early!");
      #1;
    end

    // Check if alarm works after timer
    for (i = 0; i < 4; i = i + 1) begin
      valid = valid & alarm;
      if (alarm)
        $display("Alarm is ringing");
      else
        $display("ERROR: alarm is not ringing!");
      #1;
    end

    // Press snooze button
    press_snooze();

    // Check if alarm is snoozing
    for (i = 0; i < `SNOOZE_DURATION; i = i + 1) begin
      valid = valid & (~alarm);
      if (~alarm)
        $display("Snoozing worked!");
      else
        $display("ERROR: alarm rang early!");
      #1;
    end

    // Check if alarm turns back on after snoozing
    for (i = 0; i < 10; i = i + 1) begin
      #1;
      valid = valid & alarm;
      if (alarm)
        $display("Alarm is ringing");
      else
        $display("ERROR: alarm is not ringing!");
    end

    // Final check
    if (valid)
      $display("All tests passed!");
    else
      $display("Test failed!");
    $finish;
  end

endmodule // timer_tb
