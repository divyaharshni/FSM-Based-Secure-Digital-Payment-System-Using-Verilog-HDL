[README.md](https://github.com/user-attachments/files/37002601/README.md)
# FSM-Based-Secure-Digital-Payment-System-Using-Verilog-HDL
Designed and implemented an 8-state FSM-based digital payment system using Verilog HDL on an FPGA board. The system simulates card detection, PIN verification, amount submission, and balance checking, indicating successful or failed transactions through LEDs.
# FSM-Based Secure Digital Payment System

A Verilog HDL-based digital payment controller implemented on a Boolean
FPGA Development Board. The design uses an 8-state Finite State Machine
(FSM) to control card detection, PIN verification, amount submission,
balance checking, and transaction status indication.

------------------------------------------------------------------------

## 1. Project Overview

The Secure Digital Payment System demonstrates the sequence of a digital
payment transaction using an 8-state FSM. It accepts card detection, PIN
verification, amount submission, and balance status inputs. The
controller then indicates whether the transaction is successful or
failed through FPGA LEDs.

## 2. Problem Statement

A digital payment process involves multiple stages that must take place
in the correct order. This project implements a controller that manages
these stages using an FSM. It checks the PIN status and balance status,
then indicates whether the transaction can be completed or must be
rejected.

## 3. Features

-   Card detection to initiate a transaction.
-   PIN submission and PIN correctness checking.
-   Amount submission control.
-   Balance availability checking.
-   Successful and failed transaction indication.
-   Eight FSM states represented using 3-bit encoding.
-   LED-based display of the current FSM state and transaction result.
-   Acknowledgement input to return to the IDLE state.
-   Clock divider to generate a slower clock for the FSM.

## 4. Tools and Hardware Used

**Software** - Verilog HDL - Synopsys VCS for simulation - Xilinx Vivado
Design Suite for FPGA implementation

**Hardware** - Boolean FPGA Development Board - On-board clock - Input
switches - FPGA LEDs

## 5. Inputs

  ------------------------------------------------------------------------
  Input                                        Width Description
  --------------------- ---------------------------- ---------------------
  `clk`                                        1 bit Input clock signal

  `reset`                                      1 bit Asynchronous
                                                     active-high reset

  `card`                                       1 bit Indicates card
                                                     detection

  `pin_submit`                                 1 bit Indicates PIN
                                                     submission

  `pin_correct`                                1 bit Indicates whether the
                                                     submitted PIN is
                                                     correct

  `amount_submit`                              1 bit Indicates amount
                                                     submission

  `balance_ok`                                 1 bit Indicates whether
                                                     sufficient balance is
                                                     available

  `ack`                                        1 bit Acknowledges the
                                                     result and returns
                                                     the FSM to IDLE
  ------------------------------------------------------------------------

## 6. Outputs

  ------------------------------------------------------------------------
  Output                                       Width Description
  --------------------- ---------------------------- ---------------------
  `payment_done`                               1 bit Goes high when the
                                                     FSM is in the SUCCESS
                                                     state

  `payment_error`                              1 bit Goes high when the
                                                     FSM is in the FAILED
                                                     state

  `state_led`                                 3 bits Displays the current
                                                     FSM state in binary
  ------------------------------------------------------------------------

## 7. FSM States

The digital payment controller consists of eight states.

  State             Binary Encoding   Description
  ----------------- ----------------- -----------------------------------------
  `IDLE`            `000`             Waits for card detection
  `CARD`            `001`             Indicates that a card has been detected
  `PIN_ENTRY`       `010`             Waits for PIN submission
  `PIN_VERIFY`      `011`             Checks the PIN correctness input
  `AMOUNT`          `100`             Waits for amount submission
  `BALANCE_CHECK`   `101`             Checks the balance status input
  `SUCCESS`         `110`             Indicates a successful transaction
  `FAILED`          `111`             Indicates an unsuccessful transaction

## 8. FSM Transition Logic

1.  **IDLE:** Waits for `card=1`. If a card is detected, the FSM moves
    to CARD.
2.  **CARD:** Automatically moves to PIN_ENTRY.
3.  **PIN_ENTRY:** Waits for `pin_submit=1`, then moves to PIN_VERIFY.
4.  **PIN_VERIFY:** If `pin_correct=1`, moves to AMOUNT; otherwise,
    moves to FAILED.
5.  **AMOUNT:** Waits for `amount_submit=1`, then moves to
    BALANCE_CHECK.
6.  **BALANCE_CHECK:** If `balance_ok=1`, moves to SUCCESS; otherwise,
    moves to FAILED.
7.  **SUCCESS:** Sets `payment_done=1` and waits for `ack=1` before
    returning to IDLE.
8.  **FAILED:** Sets `payment_error=1` and waits for `ack=1` before
    returning to IDLE.

## 9. State Diagram

The following image shows the FSM state diagram and the transitions
between the eight states.

![FSM State Diagram](Image/State%20Diagram.png)

## 10. Design Code

The following is the Verilog HDL design for the digital payment
controller. It includes a clock divider and the FSM state-transition and
output logic.

``` verilog
module digital_payment(
    input clk, reset,
    input card, pin_submit, pin_correct,
    input amount_submit, balance_ok, ack,
    output reg payment_done,
    output reg payment_error,
    output reg [2:0] state_led
);

parameter IDLE = 3'b000,
          CARD = 3'b001,
          PIN_ENTRY = 3'b010,
          PIN_VERIFY = 3'b011,
          AMOUNT = 3'b100,
          BALANCE_CHECK = 3'b101,
          SUCCESS = 3'b110,
          FAILED = 3'b111;

reg [2:0] state, next_state;

parameter DIV_COUNT = 50000000;

reg [25:0] count;
reg slow_clk;

always @(posedge clk or posedge reset)
begin
    if (reset)
    begin
        count <= 0;
        slow_clk <= 0;
    end
    else
    begin
        if (count == DIV_COUNT-1)
        begin
            count <= 0;
            slow_clk <= ~slow_clk;
        end
        else
            count <= count + 1;
    end
end

always @(posedge slow_clk or posedge reset)
begin
    if (reset)
        state <= IDLE;
    else
        state <= next_state;
end

always @(*)
begin
    case (state)

        IDLE:
            if (card)
                next_state = CARD;
            else
                next_state = IDLE;

        CARD:
            next_state = PIN_ENTRY;

        PIN_ENTRY:
            if (pin_submit)
                next_state = PIN_VERIFY;
            else
                next_state = PIN_ENTRY;

        PIN_VERIFY:
            if (pin_correct)
                next_state = AMOUNT;
            else
                next_state = FAILED;

        AMOUNT:
            if (amount_submit)
                next_state = BALANCE_CHECK;
            else
                next_state = AMOUNT;

        BALANCE_CHECK:
            if (balance_ok)
                next_state = SUCCESS;
            else
                next_state = FAILED;

        SUCCESS:
            if (ack)
                next_state = IDLE;
            else
                next_state = SUCCESS;

        FAILED:
            if (ack)
                next_state = IDLE;
            else
                next_state = FAILED;

        default:
            next_state = IDLE;

    endcase
end

always @(*)
begin
    payment_done = 0;
    payment_error = 0;
    state_led = state;

    case (state)

        SUCCESS:
            payment_done = 1;

        FAILED:
            payment_error = 1;

    endcase
end

endmodule
```

## 11. Testbench Code

The testbench applies three transaction scenarios: 1. Correct PIN and
sufficient balance. 2. Incorrect PIN. 3. Correct PIN and insufficient
balance.

``` verilog
`timescale 1ns/1ps

module tb_digital_payment;

reg clk, reset;
reg card, pin_submit, pin_correct;
reg amount_submit, balance_ok, ack;

wire payment_done, payment_error;
wire [2:0] state_led;

digital_payment uut(
    .clk(clk),
    .reset(reset),
    .card(card),
    .pin_submit(pin_submit),
    .pin_correct(pin_correct),
    .amount_submit(amount_submit),
    .balance_ok(balance_ok),
    .ack(ack),
    .payment_done(payment_done),
    .payment_error(payment_error),
    .state_led(state_led)
);

always #5 clk = ~clk;

initial
begin
    clk = 0;
    reset = 1;
    card = 0;
    pin_submit = 0;
    pin_correct = 0;
    amount_submit = 0;
    balance_ok = 0;
    ack = 0;

    $monitor("Time=%0t State=%b Done=%b Error=%b",
             $time, state_led, payment_done, payment_error);

    @(negedge clk);
    reset = 0;

    // Scenario 1: Successful payment
    card = 1;
    @(negedge clk);
    card = 0;

    pin_submit = 1;
    pin_correct = 1;
    @(negedge clk);
    pin_submit = 0;

    amount_submit = 1;
    @(negedge clk);
    amount_submit = 0;
    balance_ok = 1;

    @(negedge clk);
    ack = 1;
    @(negedge clk);
    ack = 0;

    // Scenario 2: Incorrect PIN
    card = 1;
    @(negedge clk);
    card = 0;

    pin_submit = 1;
    pin_correct = 0;
    @(negedge clk);
    pin_submit = 0;

    @(negedge clk);
    ack = 1;
    @(negedge clk);
    ack = 0;

    // Scenario 3: Insufficient balance
    card = 1;
    @(negedge clk);
    card = 0;

    pin_submit = 1;
    pin_correct = 1;
    @(negedge clk);
    pin_submit = 0;

    amount_submit = 1;
    @(negedge clk);
    amount_submit = 0;
    balance_ok = 0;

    @(negedge clk);
    ack = 1;
    @(negedge clk);
    ack = 0;

    #20 $finish;
end

endmodule
```

## 12. Simulation

The simulation is intended to verify: - Clock and reset operation. -
Card detection and transaction initiation. - PIN submission and
verification. - Correct and incorrect PIN handling. - Amount submission
and balance checking. - Successful and failed transaction paths. - FSM
state transitions and acknowledgement.

![Simulation Output](Image/Simulation.jpeg)

## 13. Schematic View

The synthesized schematic illustrates the hardware logic generated from
the Verilog RTL design.

![Schematic View](Image/Schematic%20View.jpeg)

## 14. Pin Assignment

The FPGA input and output signals are assigned to the appropriate board
pins using the XDC constraints file.

![Pin Assignment](Image/Pin%20Assignment.jpeg)

## 15. Timing Summary

The timing summary provides information about the timing analysis of the
implemented FPGA design.

![Timing Summary](Image/Timing%20Summary.jpeg)

## 16. Power Summary

The power summary provides the estimated power information for the
implemented design.

![Power Summary](Image/Power%20Summary.jpeg)

## 17. Resource Utilization

The resource utilization report shows the FPGA resources used by the
design, such as lookup tables, flip-flops, and other available device
resources.

![Resource Utilization](Image/Resource%20Utilization.jpeg)

## 18. File Structure

The project files are organized to separate the RTL design, testbench,
constraints, and implementation-related files.

![File Structure](Image/File%20Structure.jpeg)

## 19. FPGA Implementation

The design is implemented on the Boolean FPGA Development Board using
Xilinx Vivado Design Suite.

**Implementation steps:**

1.  RTL design creation.
2.  Behavioral simulation.
3.  Synthesis.
4.  Pin assignment using the XDC constraints file.
5.  Implementation.
6.  Bitstream generation.
7.  FPGA programming.
8.  Hardware verification.

![Project Configuration](Image/Project%20Configuration.jpeg)

## 20. FPGA Hardware Demonstration

The Boolean FPGA Development Board is used to demonstrate the
implemented digital payment controller. Input switches provide the
transaction control signals, while LEDs display the current FSM state
and payment result.

![Boolean FPGA Board](Image/Boolean%20Board.jpeg)

![FPGA Implementation](Image/FPGA%20Implementation.jpeg)

## 21. Final Output

The Secure Digital Payment System demonstrates card detection, PIN
verification, amount submission, and balance checking through an 8-state
FSM implemented on FPGA hardware. The system indicates successful and
failed transactions through LEDs.

## 22. Author

**DIVYA HARSHNI K**\
Second-Year Electronics and Communication Engineering\
Bannari Amman Institute of Technology

**Project:** FSM-Based Secure Digital Payment System\
**Year:** 2026
