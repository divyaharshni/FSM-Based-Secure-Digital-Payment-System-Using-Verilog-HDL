module digital_payment(
input clk,reset,
input card,pin_submit,pin_correct,
input amount_submit,balance_ok,ack,
output reg payment_done,
output reg payment_error,
output reg [2:0] state_led
);

parameter IDLE=3'b000,
CARD=3'b001,
PIN_ENTRY=3'b010,
PIN_VERIFY=3'b011,
AMOUNT=3'b100,
BALANCE_CHECK=3'b101,
SUCCESS=3'b110,
FAILED=3'b111;

reg [2:0] state,next_state;
parameter DIV_COUNT=50000000;

reg [25:0] count;
reg slow_clk;

always @(posedge clk or posedge reset)
begin
    if(reset)
    begin
        count <= 0;
        slow_clk <= 0;
    end
    else
    begin
        if(count == DIV_COUNT-1)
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
    if(reset)
        state <= IDLE;
    else
        state <= next_state;
end

always @(*)
begin
    case(state)

    IDLE:
        if(card)
            next_state = CARD;
        else
            next_state = IDLE;

    CARD:
        next_state = PIN_ENTRY;

    PIN_ENTRY:
        if(pin_submit)
            next_state = PIN_VERIFY;
        else
            next_state = PIN_ENTRY;

    PIN_VERIFY:
        if(pin_correct)
            next_state = AMOUNT;
        else
            next_state = FAILED;

    AMOUNT:
        if(amount_submit)
            next_state = BALANCE_CHECK;
        else
            next_state = AMOUNT;

    BALANCE_CHECK:
        if(balance_ok)
            next_state = SUCCESS;
        else
            next_state = FAILED;

    SUCCESS:
        if(ack)
            next_state = IDLE;
        else
            next_state = SUCCESS;

    FAILED:
        if(ack)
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

    case(state)

    SUCCESS:
        payment_done = 1;

    FAILED:
        payment_error = 1;

    endcase
end

endmodule
