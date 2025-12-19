module morse #(
    parameter int CYCLES_PER_SECOND = 24_000_000,
    parameter int MS_PER_UNIT       = 120
)(
    input  logic       clk,
    input  logic       reset,          
    input  logic       btn,
    input  logic [1:0] stage,
    input  logic       enter_pressed,            

    output logic       dosh_done,
    output logic       dot_or_dash,
    output logic       letter_done,    
    output logic       word_done,      
    output logic [7:0] morse_letter,
    output logic [31:0] pause_counter,     // counts how long button held
    output logic [31:0] press_counter     // counts pause after release
);

    typedef enum logic [1:0] {
        IDLE,
        PRESS,
        RELEASE,
        GAP
    } state_t;

    state_t state, next_state;


    localparam int TICKS_PER_UNIT = (CYCLES_PER_SECOND / 1000) * MS_PER_UNIT;
    localparam int DOT_DASH_THRESH = 3 * TICKS_PER_UNIT;     
    localparam int LETTER_THRESH   = 5 * TICKS_PER_UNIT;     
    // make word timeout 3× the letter timeout
    localparam int WORD_THRESH     = 3 * LETTER_THRESH;     

    
    
    

   
    logic [4:0] morse_pattern;      // up to 5 morse symbols
    logic [2:0] morse_length;       // how many symbols

    // Edge Detection
    logic btn_prev;
    logic btn_rising;
    logic btn_falling;

    // button press logic
    always_ff @(posedge clk or posedge reset) begin
        if (reset) begin
            btn_prev    <= 0;
            btn_rising  <= 0;
            btn_falling <= 0;
        end else begin
            btn_rising  <= btn & ~btn_prev;
            btn_falling <= ~btn & btn_prev;
            btn_prev    <= btn;
        end
    end

    // state logic
    always_comb begin
        next_state = state;

        case (state)
            IDLE: begin
                if (btn_rising) next_state = PRESS;
            end

            PRESS: begin
                if (btn_falling) next_state = RELEASE;
            end

            RELEASE: begin
                if (btn_rising) next_state = PRESS;
                else if (pause_counter >= LETTER_THRESH && pause_counter < WORD_THRESH) begin
                    if(stage == 1) begin
                        // beginner mode: go to IDLE after word done
                        next_state = IDLE;
                    end if(stage == 2) begin
                        // expert mode: stay in GAP until button pressed
                        next_state = GAP;
                    end
                end
            end

            GAP: begin
                if (btn_rising) next_state = PRESS; 
                else if (pause_counter >= WORD_THRESH) begin
                    if(stage == 1) begin
                        // beginner mode: go to IDLE after word done
                        next_state = IDLE;
                    end if(stage == 2) begin
                        // expert mode: stay in GAP until button pressed
                        next_state = IDLE;
                    end
                end
            end
        endcase
    end

  
    // sequential logic
    always_ff @(posedge clk or posedge reset) begin
        letter_done   <= 0; // pulse
        if (reset) begin
            state         <= IDLE;
            press_counter <= 0;
            pause_counter <= 0;

            morse_pattern <= 0;
            morse_length  <= 0;

            letter_done   <= 0;
            word_done     <= 0;
            morse_letter  <= 0;

        end else begin
            state <= next_state;

            // if currently in PRESS state, increment 
            // press_counter, otherwise set it to 0
            case (state)
                PRESS:    press_counter <= press_counter + 2;
                default:  press_counter <= 0;
            endcase

            // if currently in RELEASE or GAP state, increment 
            // pause_counter, otherwise set it to 0
            case (state)
                RELEASE, GAP: pause_counter <= pause_counter + 2;
                default:       pause_counter <= 0;
            endcase

            // when button is released, classify dot or dash
            if (state == PRESS && btn_falling) begin
                if (press_counter < DOT_DASH_THRESH) begin
                    morse_pattern[morse_length] <= 1'b0;  // dot
                    dot_or_dash <= 1'b0;

                end
                else begin
                    morse_pattern[morse_length] <= 1'b1;  // dash
                    dot_or_dash <= 1'b1;
                end
                morse_length <= morse_length + 1;
                dosh_done    <= 1'b1;
            end
            else begin
                dosh_done <= 1'b0;
            end

            // if pause_counter reaches LETTER_THRESH
            // pack the morse_letter and reset morse letter buffers
            if (state == RELEASE &&
                pause_counter >= LETTER_THRESH &&
                pause_counter < WORD_THRESH)
            begin
                letter_done  <= 1'b1;
                morse_letter <= {morse_length, morse_pattern};

                // reset morse letter buffer
                morse_pattern <= 0;
                morse_length  <= 0;

                if(stage == 1) begin
                    // beginner mode: reset morse letter after each letter
                    
                end
            end

            // if pause_counter reaches WORD_THRESH while in GAP state
            // set the word_done flag to indicate word is done
            if (state == GAP && pause_counter >= WORD_THRESH && stage == 2) begin
                word_done <= 1'b1;
            end


            // if state machine transitions from GAP to IDLE, then
            // reset the morse letter buffers
            if (state == GAP && next_state == IDLE) begin
                morse_pattern <= 0;
                morse_length  <= 0;
            end

            if (btn_rising) begin
                letter_done <= 1'b0;
                word_done   <= 1'b0;
                morse_letter <= 8'd0;
            end

            if(enter_pressed && stage == 1) word_done   <= 1'b1;
        end
    end

endmodule
