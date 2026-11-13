// Library unit wr_ctrl (flow/wrapper_units.py): flow/rtl/wrapper/wr_ctrl.v with no parameters.
// Region wrapper sub-unit (README.md): call control, the fixed registers, the head of the request
// chain, and the circuit's own start, end and return tokens.
//
// Registers (flow/gen_wrapper.py has the whole map): 0x00 BUILD_ID, 0x04 CTRL, 0x08 RETURN,
// 0x0c CYCLES, 0x10 NUM_BUFS, 0x14 MEM_LOADS, 0x18 MEM_STORES, 0x1c RO_STORES.
// The kernel's constants are inputs, tied by the wrapper: build_id, num_bufs, has_ret.
`default_nettype none
module wr_ctrl (
    input  wire        clk,
    input  wire        rst,
    // the region's bus port: strobes, address and data held until the ack
    input  wire        re,
    input  wire        we,
    input  wire [19:0] addr,
    input  wire [31:0] wdata,
    // the request chain, to the next unit
    output reg         tok_o = 1'b0,
    output reg         wr_o = 1'b0,
    output reg  [31:0] rd_o = 32'd0,
    // the kernel's constants
    input  wire [31:0] build_id,
    input  wire [3:0]  num_bufs,
    input  wire        has_ret,
    // to the other units
    output reg         core_rst = 1'b1,
    output reg         go = 1'b0,
    output wire        running,
    output reg         stop_req = 1'b0,
    output reg         call = 1'b0,
    // the end of the finish chain
    input  wire        fin_i,
    // the circuit's start, end and return tokens
    output wire        start_valid,
    input  wire        start_ready,
    input  wire        end_valid,
    input  wire        ret_valid,
    input  wire [31:0] ret_data,
    // memory argument n's load and store enables (unused ones tied low); ro_st: stores to
    // read-only arguments
    input  wire [7:0]  ld,
    input  wire [7:0]  st,
    input  wire [7:0]  ro_st
);
    localparam S_IDLE = 2'd0, S_WARM = 2'd1, S_RUN = 2'd2;
    reg  [1:0]  state = S_IDLE;
    reg  [2:0]  warm = 3'd0;
    reg         done = 1'b0, got_ret = 1'b0;
    reg         give = 1'b0, taken = 1'b0, seen = 1'b0;
    reg  [31:0] ret = 32'd0, cycles = 32'd0, mem_loads = 32'd0, mem_stores = 32'd0, ro_stores = 32'd0;
    assign running     = state == S_RUN;
    assign start_valid = give;

    function [3:0] count(input [7:0] v);
        integer i;
        begin
            count = 4'd0;
            for (i = 0; i < 8; i = i + 1) count = count + v[i];
        end
    endfunction

    wire ctrl_wr = we && addr == 20'h00004;
    always @(posedge clk) begin
        go   <= 1'b0;
        call <= 1'b0;
        if (rst) begin
            state    <= S_IDLE;
            done     <= 1'b0;
            stop_req <= 1'b0;
            core_rst <= 1'b1;
            give     <= 1'b0;
        end else begin
            if (state != S_IDLE) cycles <= cycles + 32'd1;
            if (running) begin
                if (give && start_ready) begin give <= 1'b0; taken <= 1'b1; end
                if (end_valid) seen <= 1'b1;
                if (ret_valid && !got_ret) begin ret <= ret_data; got_ret <= 1'b1; end
                mem_loads  <= mem_loads + count(ld);
                mem_stores <= mem_stores + count(st);
                ro_stores  <= ro_stores + count(ro_st);
            end
            if (ctrl_wr && wdata[4] && state != S_IDLE) stop_req <= 1'b1;
            case (state)
                S_IDLE:
                    if (ctrl_wr && wdata[0]) begin
                        core_rst   <= 1'b0;
                        call       <= 1'b1;
                        done       <= 1'b0;
                        stop_req   <= 1'b0;
                        got_ret    <= 1'b0;
                        taken      <= 1'b0;
                        seen       <= 1'b0;
                        ret        <= 32'd0;
                        cycles     <= 32'd0;
                        mem_loads  <= 32'd0;
                        mem_stores <= 32'd0;
                        ro_stores  <= 32'd0;
                        warm       <= 3'd0;
                        state      <= S_WARM;
                    end
                S_WARM: begin
                    // let the circuit's reset release settle, then hand out the start tokens
                    warm <= warm + 3'd1;
                    if (warm == 3'd7) begin
                        go    <= 1'b1;
                        give  <= 1'b1;
                        state <= S_RUN;
                    end
                end
                S_RUN:
                    if (taken && seen && fin_i && (got_ret || !has_ret)) begin
                        done     <= 1'b1;
                        core_rst <= 1'b1;
                        state    <= S_IDLE;
                    end
                default: state <= S_IDLE;
            endcase
            if (ctrl_wr && wdata[3] && state != S_IDLE) begin
                core_rst <= 1'b1;
                give     <= 1'b0;
                state    <= S_IDLE;
            end
        end
    end

    // ---- the request chain's head: every strobe becomes a token one cycle later ----
    always @(posedge clk) begin
        tok_o <= 1'b0;
        if (!rst && (re || we)) begin
            tok_o <= 1'b1;
            wr_o  <= we;
            rd_o  <= 32'd0;
            if (re)
                case (addr)
                    20'h00000: rd_o <= build_id;
                    20'h00004: rd_o <= {27'd0, stop_req, 1'b0, state == S_IDLE, done, state != S_IDLE};
                    20'h00008: rd_o <= ret;
                    20'h0000c: rd_o <= cycles;
                    20'h00010: rd_o <= {28'd0, num_bufs};
                    20'h00014: rd_o <= mem_loads;
                    20'h00018: rd_o <= mem_stores;
                    20'h0001c: rd_o <= ro_stores;
                    default:   rd_o <= 32'd0;
                endcase
        end
    end
endmodule
`default_nettype wire
