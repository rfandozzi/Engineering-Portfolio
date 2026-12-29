module top(
    output logic tm_strobe,      // TM1638 Strobe
    output logic tm_clock,       // TM1638 Clock
    inout  logic tm_dio          // TM1638 Data
);

    // ! ***** Leave the part below alone (setup)
    // 6MHz clock
    /**/    logic clock;
    /**/    SB_HFOSC #(.CLKHF_DIV("0b11")) inthosc(.CLKHFPU(1'b1), .CLKHFEN(1'b1), .CLKHF(clock));
    /**/
    /**/    // Startup reset for one clock
    /**/    logic reset = 1;
    /**/    always_ff @(posedge clock) begin
    /**/        reset = 0;
    /**/    end
    // ! ***** Leave the part above alone (setup)

    logic [7:0] display0, display1, display2, display3, display4, display5, display6, display7, leds;
    logic [7:0] keys;

    //    +-a-+
    //    |   |
    //    f   b
    //    |   |
    //    +-g-+
    //    |   |
    //    e   c
    //    |   |
    //    +-d-+ h
    //
    logic Start, Reset, Player1, Player2;

    assign Player1=keys[0];
    assign Player2=keys[7];
    assign Start=keys[4];
    assign Reset=reset||keys[3];

    //turn off
    assign leds=8'b00000000;

    // // ************************************************
    ledandkey ledAndKey(.clock(clock), .reset(reset),
                        .tm_strobe(tm_strobe), .tm_clock(tm_clock), .tm_dio(tm_dio),
                        .display0(display0),
                        .display1(display1),
                        .display2(display2),
                        .display3(display3),
                        .display4(display4),
                        .display5(display5),
                        .display6(display6),
                        .display7(display7),
                        .leds(leds),
                        .keys(keys));

fastReact myGame(
    .Clock(clock),
    .Start(Start),
    .Reset(Reset),
    .Player1(Player1),
    .Player2(Player2),
    .Display1(display7),
    .Display2(display6),
    .Display3(display5),
    .Display4(display4),
    .Display5(display3),
    .Display6(display2),
    .Display7(display1),
    .Display8(display0)
);

endmodule
