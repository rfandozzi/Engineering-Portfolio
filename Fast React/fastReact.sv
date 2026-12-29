
module fastReact #(parameter CYCLES_PER_MS=6000)(//parameterized so testbench can run without it taking long
  input logic Clock,
  input logic Start,
  input logic Reset,
  input logic Player1, //rightmost button (S8)
  input logic Player2, //leftmost button (S1)

  output logic [7:0] Display1,
  output logic [7:0] Display2,
  output logic [7:0] Display3,
  output logic [7:0] Display4,
  output logic [7:0] Display5,
  output logic [7:0] Display6,
  output logic [7:0] Display7,
  output logic [7:0] Display8
    );

  logic [2:0] Score1,Score2,RoundNumber; //0-5
  logic [1:0] countdown; //3,2,1,0
  logic [5:0] TopLights,BottomLights;
  logic Flash;
  logic [1:0] Winner;
  logic [23:0] timer;
  logic timerDone, atFinish, prevPlayer1, prevPlayer2, Press1, Press2;
  logic [1:0] FirstPlayer;

  localparam logic [7:0] BLANK = 8'b00000000;
  localparam logic [7:0] TOP = 8'b00000001;
  localparam logic [7:0] BOTTOM = 8'b00001000;

  localparam logic [7:0] LETTER_R = 8'b01010000;
  localparam logic [7:0] LETTER_N = 8'b01010100;
  localparam logic [7:0] LETTER_D = 8'b01011110;
  localparam logic [7:0] LETTER_E = 8'b01111001;

  localparam ANNOUNCE_TIME = 2000*CYCLES_PER_MS;
  localparam COUNTDOWN_TIME = 1000*CYCLES_PER_MS;
  localparam ROUND_END_TIME = 2000*CYCLES_PER_MS;
  localparam TIE_TIME = 30*CYCLES_PER_MS;
  logic [23:0] shiftTime;
  logic [23:0] reactionTime;


typedef enum logic [2:0] {
  IDLE,
  ROUND_ANNOUNCE,
  COUNTDOWN,
  PLAYING,
  ROUND_END,
  GAME_OVER,
  CHECK_TIE
} statetype;

statetype state, nextstate;


//creating a function to display the correct digit for score:

  function automatic logic [7:0] digit(input logic [2:0] num);
      case (num)
          3'd0: digit = 8'b00111111;
          3'd1: digit = 8'b00000110;
          3'd2: digit = 8'b01011011;
          3'd3: digit = 8'b01001111;
          3'd4: digit = 8'b01100110;
          3'd5: digit = 8'b01101101;
          default: digit = BLANK;
      endcase
  endfunction




  always_ff @(posedge Clock, posedge Reset) begin
    if (Reset) begin //reset logic sets everything to base value
      state<=IDLE;
      countdown <=3;
      timer<=0;


      TopLights<=6'b100000;
      BottomLights<=6'b000001;

      Score1<=0;
      Score2<=0;
      RoundNumber<=1;
      FirstPlayer <= 2'b00;

      prevPlayer1<=0;
      prevPlayer2<=0;
    end
    else begin
      state<=nextstate; //next state

//timer register
      if (state!=nextstate||timerDone) //resets when state changes/delay finishes
        timer<=0;
      else if(state==IDLE||state==GAME_OVER)
        timer<=0;
      else
        timer<=timer+1;


      if (state!=COUNTDOWN&&nextstate==COUNTDOWN)
        countdown<=3;
      else if (state==COUNTDOWN&&timerDone)
        countdown<=countdown-1;


      if (state!=PLAYING&&nextstate==PLAYING) begin//initialize lights at opp ends when entering state
        TopLights<=6'b100000;
        BottomLights<=6'b000001;
      end
      else if (state==PLAYING&&!atFinish&&timerDone) begin //shifting them moves a digit
        TopLights<=TopLights>>1;
        BottomLights<=BottomLights<<1;
      end

      prevPlayer1<=Player1;
      prevPlayer2<=Player2;

      if(state == CHECK_TIE && nextstate == ROUND_END) begin
        if(FirstPlayer == 2'b01)
            Score1 <= Score1 + 1;
        else if(FirstPlayer == 2'b10)
            Score2 <= Score2 + 1;
      end

      if (state==ROUND_END && nextstate==ROUND_ANNOUNCE)
        RoundNumber<=RoundNumber+1;


      // Remember who pressed first
      if(state == PLAYING && nextstate == CHECK_TIE)
        FirstPlayer <= Winner;
    end
  end




  always_comb begin
    nextstate=state;
    timerDone=0;
    case(state)
      IDLE:
        if (Start)
          nextstate=ROUND_ANNOUNCE;
        else
          nextstate=IDLE;

      ROUND_ANNOUNCE: begin
        timerDone=(timer==ANNOUNCE_TIME-1); //staying in announcement for 2 seconds
        if (timerDone)
          nextstate=COUNTDOWN;
      end


      COUNTDOWN: begin
        timerDone=(timer==COUNTDOWN_TIME-1);
        if (countdown==1&&timerDone)
          nextstate=PLAYING;
      end

      PLAYING: begin
        if (atFinish)
          timerDone=(timer==reactionTime-1); //how long players have to react
        else
          timerDone=(timer==shiftTime-1);
        if (Winner==2'b01||Winner==2'b10)
          nextstate=CHECK_TIE;
        else if (Winner==2'b11)
          nextstate=ROUND_ANNOUNCE;
        else if (atFinish && timerDone)
          nextstate=ROUND_ANNOUNCE;
      end

      CHECK_TIE: begin
        timerDone=(timer==TIE_TIME-1);

        // Check whether the other player also pressed
        if(FirstPlayer == 2'b01 && Press2)
            nextstate = ROUND_ANNOUNCE;

        else if(FirstPlayer == 2'b10 && Press1)
            nextstate = ROUND_ANNOUNCE;

        // Otherwise, award the point
        else if(timerDone)
            nextstate = ROUND_END;
      end


      ROUND_END: begin
        timerDone=(timer==ROUND_END_TIME-1);
        if (timerDone) begin
          if (RoundNumber<5)
            nextstate=ROUND_ANNOUNCE;
          else
            nextstate=GAME_OVER;
        end
      end

      GAME_OVER:
        nextstate=GAME_OVER;

      default: //for unused bits need to have default
        nextstate=IDLE;
    endcase
  end


  // TODO: Procedure(s) / logic for output logic

  always @(*) begin
      //default is that all displays are off
    Display1=BLANK;
    Display2=BLANK;
    Display3=BLANK;
    Display4=BLANK;
    Display5=BLANK;
    Display6=BLANK;
    Display7=BLANK;
    Display8=BLANK;

    case(state)
      IDLE,ROUND_END: begin
        Display1=digit(Score2);
        Display8=digit(Score1);
      end


      ROUND_ANNOUNCE: begin
        if (Flash) begin
          Display3=LETTER_R;
          Display4=LETTER_N;
          Display5=LETTER_D;
          Display6=digit(RoundNumber);
        end
      end


      COUNTDOWN: begin
        Display1=digit({1'b0,countdown});
        Display8=digit({1'b0,countdown});
      end


      PLAYING,CHECK_TIE: begin
        Display2[0]=TopLights[5];
        Display2[3] = BottomLights[5];

        Display3[0] = TopLights[4];
        Display3[3] = BottomLights[4];

        Display4[0] = TopLights[3];
        Display4[3] = BottomLights[3];

        Display5[0] = TopLights[2];
        Display5[3] = BottomLights[2];

        Display6[0] = TopLights[1];
        Display6[3] = BottomLights[1];

        Display7[0] = TopLights[0];
        Display7[3] = BottomLights[0];
      end
      GAME_OVER: begin
        Display1=digit(Score2);
        Display8=digit(Score1);

        Display3=LETTER_E;
        Display4=LETTER_N;
        Display5=LETTER_D;
      end


      default: begin
      end

    endcase
  end


  always_comb begin
    case(RoundNumber)
      3'd1: begin
        shiftTime=500*CYCLES_PER_MS; //0.5s
        reactionTime=600*CYCLES_PER_MS; //0.6s
      end

      3'd2: begin
        shiftTime=400*CYCLES_PER_MS;
        reactionTime=500*CYCLES_PER_MS;
      end

      3'd3: begin
        shiftTime=300*CYCLES_PER_MS;
        reactionTime=400*CYCLES_PER_MS;
      end

      3'd4: begin
        shiftTime=200*CYCLES_PER_MS;
        reactionTime=300*CYCLES_PER_MS;
      end

      3'd5: begin
        shiftTime=100*CYCLES_PER_MS;
        reactionTime=250*CYCLES_PER_MS;
      end

      default: begin
        shiftTime=500*CYCLES_PER_MS;
        reactionTime=600*CYCLES_PER_MS;
      end
    endcase
  end

  always_comb begin
    Winner=2'b00;
      if (state==PLAYING&&atFinish) begin
        if(Press1&&Press2)
          Winner=2'b11;
        else if (Press1)
          Winner=2'b01;
        else if (Press2)
          Winner=2'b10;
      end
  end

  assign Flash=(timer<500*CYCLES_PER_MS)||(timer>=1000*CYCLES_PER_MS&&timer<1500*CYCLES_PER_MS);
  assign atFinish=TopLights[0] && BottomLights[5];
  assign Press1=Player1&&!prevPlayer1;
  assign Press2=Player2&&!prevPlayer2;


endmodule
