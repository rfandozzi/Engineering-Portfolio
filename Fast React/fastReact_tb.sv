
module fastReact_tb();
    logic Clock, Start, Reset, Player1, Player2;

    logic [7:0] Display1, Display2, Display3, Display4, Display5, Display6, Display7, Display8;
    logic [7:0] ex_Display1, ex_Display2, ex_Display3, ex_Display4, ex_Display5, ex_Display6, ex_Display7, ex_Display8;


    fastReact #(.CYCLES_PER_MS(1)) dut(
        .Clock(Clock),
        .Start(Start),
        .Reset(Reset),
        .Player1(Player1),
        .Player2(Player2),
        .Display1(Display1),
        .Display2(Display2),
        .Display3(Display3),
        .Display4(Display4),
        .Display5(Display5),
        .Display6(Display6),
        .Display7(Display7),
        .Display8(Display8)
    );



    integer fd;
    integer steps_in_test;
    integer i;
    integer j;
    integer cycles;
    integer lines;
    integer ret;
    string desc;
    logic error;
    integer total_tests;
    integer error_count;
    integer test_count;

    initial begin
        $dumpfile("fastReact_tb.vcd");
        $dumpvars(0, fastReact_tb);
        fd = $fopen("../fastReact_tb_in.txt", "r");
        if (fd == 0) begin
            $error("Error opening input file");
        end
        total_tests = 0;
        error_count = 0;
        error = 0;
        test_count = 0;
        lines = 0;

        // While there's more in the file
        while (!$feof(fd)) begin
            // Reset the DUT
            Clock = 0; Reset = 1; Start=0; Player1=0; Player2=0;
            error = 0;
            #20
            Clock=1; //reset sampled
            #20;
            Clock=0;
            Reset=0;
            #20 //settle before checking outputs
            // Test that it's ready for a test case (at least that it indicate's it is idle)
            total_tests = total_tests + 1;
            assert(Display1===8'h3F && Display8 === 8'h3F); //displays necessary for 0
            else begin
                $error("Incorrect scores following reset!");
                error_count = error_count + 1;
                // Blip the error flag
                error = 1;
                #20;
            end

            // Read in the number of lines (m) and description for a test case
            ret = $fscanf(fd, "%d%s", steps_in_test, desc);

            if(ret == 2) begin
                lines = lines + 1;
                // Display details about the test
                $display("Test %0d (%0d): %s", test_count, steps_in_test, desc);
                test_count = test_count + 1;
                // Iterate through each step of the test
                for (i=0; i<steps_in_test; i=i+1) begin
                    total_tests = total_tests + 1;
                    // Indicate no error prior to test
                    error = 0;
                    // Clock = 0
                    Clock = 0; #10;
                    // Read and apply the inputs for this step
                    ret = $fscanf(fd,
                        "%d %b %b %b %h %h %h %h %h %h %h %h",
                        cycles, Start, Player1, Player2,
                        ex_Display1, ex_Display2,
                        ex_Display3, ex_Display4,
                        ex_Display5, ex_Display6,
                        ex_Display7, ex_Display8);

                    if(ret != 12) begin
                        $error("Error reading step %0d of test %0d (line %0d)", i+1, test_count, lines);
                        $finish;
                    end
                    lines = lines + 1;
                    // Apply the clock

                    for (j=0;j<cycles;j=j+1) begin
                        Clock=0;
                        #20
                        Clock=1;
                        #20
                        Clock=0;
                    end




                    #10;

                    // Check the outputs against reference
                    assert(
                        Display1 === ex_Display1 &&
                        Display2 === ex_Display2 &&
                        Display3 === ex_Display3 &&
                        Display4 === ex_Display4 &&
                        Display5 === ex_Display5 &&
                        Display6 === ex_Display6 &&
                        Display7 === ex_Display7 &&
                        Display8 === ex_Display8
                    )
                    else begin
                        $error("Error in test %0d (%s), step %0d", test_count, desc, i+1);
                        if(Display1 !== ex_Display1)
                            $error("Display1 was %h; expected %h",
                                   Display1, ex_Display1);

                        if(Display2 !== ex_Display2)
                            $error("Display2 was %h; expected %h",
                                   Display2, ex_Display2);

                        if(Display3 !== ex_Display3)
                            $error("Display3 was %h; expected %h",
                                   Display3, ex_Display3);

                        if(Display4 !== ex_Display4)
                            $error("Display4 was %h; expected %h",
                                   Display4, ex_Display4);

                        if(Display5 !== ex_Display5)
                            $error("Display5 was %h; expected %h",
                                   Display5, ex_Display5);

                        if(Display6 !== ex_Display6)
                            $error("Display6 was %h; expected %h",
                                   Display6, ex_Display6);

                        if(Display7 !== ex_Display7)
                            $error("Display7 was %h; expected %h",
                                   Display7, ex_Display7);

                        if(Display8 !== ex_Display8)
                            $error("Display8 was %h; expected %h",
                                   Display8, ex_Display8);

                        error_count = error_count + 1;
                        error = 1;
                        #10;
                    end // assertion else
                end // for i loop
            end // if ret == 2
            else if(ret == 1 || !$feof(fd)) begin
                $error("Error reading test description");
                $finish;
            end
        end // while loop

        if(error_count !== 0) begin
            $error("*** %d of %d tests failed! -- 'PROBLEMS' tab shows the first error. Others can be seen where 'error' is true in the signal trace. ***",
                   error_count, total_tests);
        end
        else begin
            $display("All tests passed!");
        end

        $fclose(fd);
        $finish;
    end // initial
endmodule
