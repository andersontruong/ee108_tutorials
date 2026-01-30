`timescale 1ns/1ps

module timer
#(parameter COUNTDOWN_TIME=1, SNOOZE_TIME=1)
(
  input clk,
  input rst,
  input snooze,
  output wire alarm
);
  // `localparam` is local internally to this module
  // It cannot be overwritten or viewed externally
  localparam LOG2_BITW = $clog2(COUNTDOWN_TIME) + 1;
  localparam COUNT_BITW = LOG2_BITW > 1 ? LOG2_BITW : 2;

  localparam SNOOZE_LOG2_BITW = $clog2(SNOOZE_TIME) + 1;
  localparam SNOOZE_COUNT_BITW = SNOOZE_LOG2_BITW > 1 ? SNOOZE_LOG2_BITW : 2;

  wire [COUNT_BITW-1:0] count;
  wire [COUNT_BITW-1:0] next_count;

  wire [SNOOZE_COUNT_BITW-1:0] snooze_count;
  wire [SNOOZE_COUNT_BITW-1:0] next_snooze_count;

  `define IDLE 0
  `define SNOOZED 1
  reg  next_snooze_state;
  wire snooze_state;

  // Ringing, ignoring snoozing
  wire ringing;

  // Combinational logic for alarm output/intermediates
  assign ringing = (count == COUNTDOWN_TIME);
  assign alarm = (snooze_state != `SNOOZED) && ringing;

  // Combinational logic for both counters
  assign next_count = !ringing ? count + 1'b1 : COUNTDOWN_TIME;
  assign next_snooze_count = (snooze_state == `SNOOZED && snooze_count < SNOOZE_TIME) ? snooze_count + 1'b1 : 0;

  // Next state logic
  // Ideally, does not control anything else other than state
  // Think of this as purely a Mealy machine
  //
  // TODO: CONSIDER BLOCKING VS. NON-BLOCKING IN SIMULATION?
  always @(*) begin
    case (snooze_state)
      `IDLE: begin
          if (snooze && ringing)
            next_snooze_state <= `SNOOZED;
          else
            next_snooze_state <= `IDLE;
        end
        `SNOOZED: begin
          if (snooze_count == SNOOZE_TIME)
            next_snooze_state <= `IDLE;
          else
            next_snooze_state <= `SNOOZED;
        end
    endcase
  end

  dffr dff_snooze_state(
    .clk,
    .r(rst),
    .d(next_snooze_state),
    .q(snooze_state)
  );

  dffr #(.WIDTH(COUNT_BITW)) dff_count(
    .clk,
    .r(rst),
    .d(next_count),
    .q(count)
  );

  dffr #(.WIDTH(SNOOZE_COUNT_BITW)) dff_snooze_count(
    .clk,
    .r(rst),
    .d(next_snooze_count),
    .q(snooze_count)
  );

endmodule // counter
