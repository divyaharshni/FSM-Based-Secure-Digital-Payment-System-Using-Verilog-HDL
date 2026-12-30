module tb_digital_payment;

reg clk,reset;
reg card,pin_submit,pin_correct;
reg amount_submit,balance_ok,ack;

wire payment_done,payment_error;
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

always #5 clk=~clk;

initial
begin
    clk=0;
    reset=1;
    card=0;
    pin_submit=0;
    pin_correct=0;
    amount_submit=0;
    balance_ok=0;
    ack=0;

    $monitor("Time=%0t State=%b Done=%b Error=%b",
    $time,state_led,payment_done,payment_error);

    @(negedge clk);
    reset=0;
  
    card=1;
    @(negedge clk);
    card=0;

    pin_submit=1;
    pin_correct=1;
    @(negedge clk);
    pin_submit=0;

    amount_submit=1;
    @(negedge clk);
    amount_submit=0;
    balance_ok=1;

    @(negedge clk);
    ack=1;
    @(negedge clk);
    ack=0;

    card=1;
    @(negedge clk);
    card=0;

    pin_submit=1;
    pin_correct=0;
    @(negedge clk);
    pin_submit=0;

    @(negedge clk);
    ack=1;
    @(negedge clk);
    ack=0;

    card=1;
    @(negedge clk);
    card=0;

    pin_submit=1;
    pin_correct=1;
    @(negedge clk);
    pin_submit=0;

    amount_submit=1;
    @(negedge clk);
    amount_submit=0;
    balance_ok=0;

    @(negedge clk);
    ack=1;
    @(negedge clk);
    ack=0;

    #20 $finish;
end
endmodule
