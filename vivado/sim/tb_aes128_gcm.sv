`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Testbench: tb_aes128_gcm
// Target   : Xilinx KV260 (xck26-sfvc784-2LV-c)
// DUT      : test (Vitis HLS AES-128-GCM Encrypt IP, user.org:hls:test:1.0)
//
// Features:
//   - 100 MHz clock (10 ns period) & active-low reset (ap_rst_n)
//   - AXI4-Lite control driver for s_axi_control (ap_ctrl_chain)
//   - Full AXI4-Stream drivers & monitors (little-endian byte packing per Vitis HLS)
//   - 4 standard AES-128-GCM test cases verified against NIST SP 800-38D / OpenSSL
//   - Cycle-count & latency measurement + automatic PASS/FAIL report
//////////////////////////////////////////////////////////////////////////////////

module tb_aes128_gcm;

    // -------------------------------------------------------------------------
    // Parameters
    // -------------------------------------------------------------------------
    localparam real CLK_PERIOD = 10.0; // 100 MHz

    // AXI4-Lite Register Map (s_axi_control)
    localparam logic [3:0] ADDR_AP_CTRL = 4'h0;
    localparam logic [3:0] ADDR_GIE     = 4'h4;
    localparam logic [3:0] ADDR_IER     = 4'h8;
    localparam logic [3:0] ADDR_ISR     = 4'hc;

    // -------------------------------------------------------------------------
    // Clock & Reset
    // -------------------------------------------------------------------------
    logic ap_clk   = 1'b0;
    logic ap_rst_n = 1'b0;

    always #(CLK_PERIOD / 2.0) ap_clk = ~ap_clk;

    // -------------------------------------------------------------------------
    // DUT Interfaces
    // -------------------------------------------------------------------------
    // Input AXI4-Stream
    logic [127:0] plaintext_TDATA        = '0;
    logic         plaintext_TVALID       = 1'b0;
    logic         plaintext_TREADY;

    logic [127:0] cipherkey_TDATA        = '0;
    logic         cipherkey_TVALID       = 1'b0;
    logic         cipherkey_TREADY;

    logic [95:0]  IV_TDATA               = '0;
    logic         IV_TVALID              = 1'b0;
    logic         IV_TREADY;

    logic [127:0] AAD_TDATA              = '0;
    logic         AAD_TVALID             = 1'b0;
    logic         AAD_TREADY;

    logic [63:0]  AAD_length_TDATA       = '0;
    logic         AAD_length_TVALID      = 1'b0;
    logic         AAD_length_TREADY;

    logic [63:0]  plaintext_length_TDATA = '0;
    logic         plaintext_length_TVALID= 1'b0;
    logic         plaintext_length_TREADY;

    logic [7:0]   end_length_TDATA       = '0;
    logic         end_length_TVALID      = 1'b0;
    logic         end_length_TREADY;

    // Output AXI4-Stream
    logic [127:0] ciphertext_TDATA;
    logic         ciphertext_TVALID;
    logic         ciphertext_TREADY      = 1'b1;

    logic [63:0]  ciphertext_length_TDATA;
    logic         ciphertext_length_TVALID;
    logic         ciphertext_length_TREADY = 1'b1;

    logic [127:0] tag_TDATA;
    logic         tag_TVALID;
    logic         tag_TREADY             = 1'b1;

    logic [7:0]   end_tag_TDATA;
    logic         end_tag_TVALID;
    logic         end_tag_TREADY         = 1'b1;

    // AXI4-Lite Control
    logic         s_axi_control_AWVALID  = 1'b0;
    logic         s_axi_control_AWREADY;
    logic [3:0]   s_axi_control_AWADDR   = '0;
    logic         s_axi_control_WVALID   = 1'b0;
    logic         s_axi_control_WREADY;
    logic [31:0]  s_axi_control_WDATA    = '0;
    logic [3:0]   s_axi_control_WSTRB    = 4'hF;
    logic         s_axi_control_ARVALID  = 1'b0;
    logic         s_axi_control_ARREADY;
    logic [3:0]   s_axi_control_ARADDR   = '0;
    logic         s_axi_control_RVALID;
    logic         s_axi_control_RREADY   = 1'b0;
    logic [31:0]  s_axi_control_RDATA;
    logic [1:0]   s_axi_control_RRESP;
    logic         s_axi_control_BVALID;
    logic         s_axi_control_BREADY   = 1'b0;
    logic [1:0]   s_axi_control_BRESP;
    logic         interrupt;

    // -------------------------------------------------------------------------
    // DUT Instantiation
    // -------------------------------------------------------------------------
    test dut (
        .ap_clk                  (ap_clk),
        .ap_rst_n                (ap_rst_n),
        .plaintext_TDATA         (plaintext_TDATA),
        .plaintext_TVALID        (plaintext_TVALID),
        .plaintext_TREADY        (plaintext_TREADY),
        .cipherkey_TDATA         (cipherkey_TDATA),
        .cipherkey_TVALID        (cipherkey_TVALID),
        .cipherkey_TREADY        (cipherkey_TREADY),
        .IV_TDATA                (IV_TDATA),
        .IV_TVALID               (IV_TVALID),
        .IV_TREADY               (IV_TREADY),
        .AAD_TDATA               (AAD_TDATA),
        .AAD_TVALID              (AAD_TVALID),
        .AAD_TREADY              (AAD_TREADY),
        .AAD_length_TDATA        (AAD_length_TDATA),
        .AAD_length_TVALID       (AAD_length_TVALID),
        .AAD_length_TREADY       (AAD_length_TREADY),
        .plaintext_length_TDATA  (plaintext_length_TDATA),
        .plaintext_length_TVALID (plaintext_length_TVALID),
        .plaintext_length_TREADY (plaintext_length_TREADY),
        .end_length_TDATA        (end_length_TDATA),
        .end_length_TVALID       (end_length_TVALID),
        .end_length_TREADY       (end_length_TREADY),
        .ciphertext_TDATA        (ciphertext_TDATA),
        .ciphertext_TVALID       (ciphertext_TVALID),
        .ciphertext_TREADY       (ciphertext_TREADY),
        .ciphertext_length_TDATA (ciphertext_length_TDATA),
        .ciphertext_length_TVALID(ciphertext_length_TVALID),
        .ciphertext_length_TREADY(ciphertext_length_TREADY),
        .tag_TDATA               (tag_TDATA),
        .tag_TVALID              (tag_TVALID),
        .tag_TREADY              (tag_TREADY),
        .end_tag_TDATA           (end_tag_TDATA),
        .end_tag_TVALID          (end_tag_TVALID),
        .end_tag_TREADY          (end_tag_TREADY),
        .s_axi_control_AWVALID   (s_axi_control_AWVALID),
        .s_axi_control_AWREADY   (s_axi_control_AWREADY),
        .s_axi_control_AWADDR    (s_axi_control_AWADDR),
        .s_axi_control_WVALID    (s_axi_control_WVALID),
        .s_axi_control_WREADY    (s_axi_control_WREADY),
        .s_axi_control_WDATA     (s_axi_control_WDATA),
        .s_axi_control_WSTRB     (s_axi_control_WSTRB),
        .s_axi_control_ARVALID   (s_axi_control_ARVALID),
        .s_axi_control_ARREADY   (s_axi_control_ARREADY),
        .s_axi_control_ARADDR    (s_axi_control_ARADDR),
        .s_axi_control_RVALID    (s_axi_control_RVALID),
        .s_axi_control_RREADY    (s_axi_control_RREADY),
        .s_axi_control_RDATA     (s_axi_control_RDATA),
        .s_axi_control_RRESP     (s_axi_control_RRESP),
        .s_axi_control_BVALID    (s_axi_control_BVALID),
        .s_axi_control_BREADY    (s_axi_control_BREADY),
        .s_axi_control_BRESP     (s_axi_control_BRESP),
        .interrupt               (interrupt)
    );

    // -------------------------------------------------------------------------
    // Status & Debug Signals (easy to inspect in XSIM Waveform)
    // -------------------------------------------------------------------------
    integer cycle_count = 0;
    integer start_cycle = 0;
    integer total_errors = 0;
    integer total_passed = 0;

    // Convenience mirrors for testbench waveform readability
    wire [3:0] top_fsm_state   = dut.ap_CS_fsm;
    wire       top_ap_start    = dut.ap_start;
    wire       top_ap_done     = dut.ap_done;
    wire       top_ap_ready    = dut.ap_ready;
    wire       top_ap_idle     = dut.ap_idle;
    wire       gctr_ap_start   = dut.grp_aesGcmEncrypt_128u_s_fu_56.aesGctrEncrypt_128u_U0_ap_start;
    wire       gctr_ap_done    = dut.grp_aesGcmEncrypt_128u_s_fu_56.aesGctrEncrypt_128u_U0_ap_done;
    wire       gctr_ap_idle    = dut.grp_aesGcmEncrypt_128u_s_fu_56.aesGctrEncrypt_128u_U0_ap_idle;
    wire       gmac_ap_start   = dut.grp_aesGcmEncrypt_128u_s_fu_56.genGMAC_U0_ap_start;
    wire       gmac_ap_done    = dut.grp_aesGcmEncrypt_128u_s_fu_56.genGMAC_U0_ap_done;
    wire       gmac_ap_idle    = dut.grp_aesGcmEncrypt_128u_s_fu_56.genGMAC_U0_ap_idle;

    always @(posedge ap_clk) begin
        if (!ap_rst_n)
            cycle_count <= 0;
        else
            cycle_count <= cycle_count + 1;
    end

    // -------------------------------------------------------------------------
    // Test Vector Definition
    // (All 128-bit/96-bit vectors packed little-endian per Vitis HLS:
    //  byte[0] in [7:0], ..., byte[15] in [127:120])
    // -------------------------------------------------------------------------
    localparam int NUM_TC = 4;

    string      tc_name   [NUM_TC];
    logic [127:0] tc_key  [NUM_TC];
    logic [95:0]  tc_iv   [NUM_TC];
    int           tc_aad_bytes [NUM_TC];
    int           tc_pt_bytes  [NUM_TC];
    int           tc_aad_blks  [NUM_TC];
    int           tc_pt_blks   [NUM_TC];
    logic [127:0] tc_aad  [NUM_TC][4];
    logic [127:0] tc_pt   [NUM_TC][4];
    logic [127:0] tc_ct   [NUM_TC][4];
    logic [127:0] tc_tag  [NUM_TC];

    initial begin
        // TC0: Single 128-bit block + 128-bit AAD (NIST key/IV/PT0/AAD0)
        tc_name[0]      = "TC0_128b_PT_128b_AAD";
        tc_key[0]       = 128'h08833067948f6a6d1c73658692e9fffe;
        tc_iv[0]        = 96'h88f8cadeaddbcefabebafeca;
        tc_aad_bytes[0] = 16; tc_aad_blks[0] = 1;
        tc_pt_bytes[0]  = 16; tc_pt_blks[0]  = 1;
        tc_aad[0][0]    = 128'hefbeaddecefaedfeefbeaddecefaedfe;
        tc_pt[0][0]     = 128'h9a26f5afc50959a5e50684f8253231d9;
        tc_ct[0][0]     = 128'h9cd4d084b721724b24747721c21e8342;
        tc_tag[0]       = 128'h0515f43cf120e9d7cb1b289e70173a80;

        // TC1: NIST SP 800-38D Test Case 2 (0B AAD, 16B all-zero PT, Key=0, IV=0)
        tc_name[1]      = "TC1_NIST_TC2_ZeroVec";
        tc_key[1]       = 128'h00000000000000000000000000000000;
        tc_iv[1]        = 96'h000000000000000000000000;
        tc_aad_bytes[1] = 0;  tc_aad_blks[1] = 0;
        tc_pt_bytes[1]  = 16; tc_pt_blks[1]  = 1;
        tc_pt[1][0]     = 128'h00000000000000000000000000000000;
        tc_ct[1][0]     = 128'h78feb271b9c228f392a3b660ceda8803;
        tc_tag[1]       = 128'hdfbd5712b2673af5bd13ec2cd4476eab;

        // TC2: NIST SP 800-38D Test Case 3 (0B AAD, 64B PT)
        tc_name[2]      = "TC2_NIST_TC3_64B_PT";
        tc_key[2]       = 128'h08833067948f6a6d1c73658692e9fffe;
        tc_iv[2]        = 96'h88f8cadeaddbcefabebafeca;
        tc_aad_bytes[2] = 0;  tc_aad_blks[2] = 0;
        tc_pt_bytes[2]  = 64; tc_pt_blks[2]  = 4;
        tc_pt[2][0]     = 128'h9a26f5afc50959a5e50684f8253231d9;
        tc_pt[2][1]     = 128'h728a318a3d304c2edaf7341553a9a786;
        tc_pt[2][2]     = 128'h25b5a649240ecf2f53096895950c3c1c;
        tc_pt[2][3]     = 128'h55d2af1a397b63ba57e60daaf5ed6ab1;
        tc_ct[2][0]     = 128'h9cd4d084b721724b24747721c21e8342;
        tc_ct[2][1]     = 128'h2ea1ac29237ec135e0a4022c2f21aae3;
        tc_ct[2][2]     = 128'h05aa84ac5a6a8f7d1c936654b214d521;
        tc_ct[2][3]     = 128'h85593f4791e0583d97ac0a6a390ba31b;
        tc_tag[2]       = 128'hb4faa62bbd5af32ca664cd27f32a5c4d;

        // TC3: NIST SP 800-38D Test Case 4 (20B AAD partial, 60B PT partial)
        tc_name[3]      = "TC3_NIST_TC4_Partial";
        tc_key[3]       = 128'h08833067948f6a6d1c73658692e9fffe;
        tc_iv[3]        = 96'h88f8cadeaddbcefabebafeca;
        tc_aad_bytes[3] = 20; tc_aad_blks[3] = 2;
        tc_pt_bytes[3]  = 60; tc_pt_blks[3]  = 4;
        tc_aad[3][0]    = 128'hefbeaddecefaedfeefbeaddecefaedfe;
        tc_aad[3][1]    = 128'h000000000000000000000000d2daadab;
        tc_pt[3][0]     = 128'h9a26f5afc50959a5e50684f8253231d9;
        tc_pt[3][1]     = 128'h728a318a3d304c2edaf7341553a9a786;
        tc_pt[3][2]     = 128'h25b5a649240ecf2f53096895950c3c1c;
        tc_pt[3][3]     = 128'h00000000397b63ba57e60daaf5ed6ab1;
        tc_ct[3][0]     = 128'h9cd4d084b721724b24747721c21e8342;
        tc_ct[3][1]     = 128'h2ea1ac29237ec135e0a4022c2f21aae3;
        tc_ct[3][2]     = 128'h05aa84ac5a6a8f7d1c936654b214d521;
        tc_ct[3][3]     = 128'h0000000091e0583d97ac0a6a390ba31b;
        tc_tag[3]       = 128'h471a12e75ae9fa94dba52132bc4fc95b;
    end

    // -------------------------------------------------------------------------
    // Helper Tasks: AXI4-Lite Read/Write
    // -------------------------------------------------------------------------
    task automatic axil_write(input logic [3:0] addr, input logic [31:0] data);
        @(posedge ap_clk);
        s_axi_control_AWADDR  <= addr;
        s_axi_control_AWVALID <= 1'b1;
        s_axi_control_WDATA   <= data;
        s_axi_control_WSTRB   <= 4'hF;
        s_axi_control_WVALID  <= 1'b1;
        s_axi_control_BREADY  <= 1'b1;

        wait (s_axi_control_AWREADY);
        @(posedge ap_clk);
        s_axi_control_AWVALID <= 1'b0;

        wait (s_axi_control_WREADY);
        @(posedge ap_clk);
        s_axi_control_WVALID  <= 1'b0;

        wait (s_axi_control_BVALID);
        @(posedge ap_clk);
        s_axi_control_BREADY  <= 1'b0;
    endtask

    task automatic axil_read(input logic [3:0] addr, output logic [31:0] data);
        @(posedge ap_clk);
        s_axi_control_ARADDR  <= addr;
        s_axi_control_ARVALID <= 1'b1;
        s_axi_control_RREADY  <= 1'b1;

        wait (s_axi_control_ARREADY);
        @(posedge ap_clk);
        s_axi_control_ARVALID <= 1'b0;

        wait (s_axi_control_RVALID);
        data = s_axi_control_RDATA;
        @(posedge ap_clk);
        s_axi_control_RREADY  <= 1'b0;
    endtask

    // -------------------------------------------------------------------------
    // Helper Tasks: AXI4-Stream Send
    // -------------------------------------------------------------------------
    task automatic send_key(input logic [127:0] d);
        @(posedge ap_clk);
        cipherkey_TDATA  <= d;
        cipherkey_TVALID <= 1'b1;
        do @(posedge ap_clk); while (!cipherkey_TREADY);
        cipherkey_TVALID <= 1'b0;
    endtask

    task automatic send_iv(input logic [95:0] d);
        @(posedge ap_clk);
        IV_TDATA  <= d;
        IV_TVALID <= 1'b1;
        do @(posedge ap_clk); while (!IV_TREADY);
        IV_TVALID <= 1'b0;
    endtask

    task automatic send_aad(input logic [127:0] d);
        @(posedge ap_clk);
        AAD_TDATA  <= d;
        AAD_TVALID <= 1'b1;
        do @(posedge ap_clk); while (!AAD_TREADY);
        AAD_TVALID <= 1'b0;
    endtask

    task automatic send_aad_len(input logic [63:0] d);
        @(posedge ap_clk);
        AAD_length_TDATA  <= d;
        AAD_length_TVALID <= 1'b1;
        do @(posedge ap_clk); while (!AAD_length_TREADY);
        AAD_length_TVALID <= 1'b0;
    endtask

    task automatic send_pt_len(input logic [63:0] d);
        @(posedge ap_clk);
        plaintext_length_TDATA  <= d;
        plaintext_length_TVALID <= 1'b1;
        do @(posedge ap_clk); while (!plaintext_length_TREADY);
        plaintext_length_TVALID <= 1'b0;
    endtask

    task automatic send_end_len(input logic [7:0] d);
        @(posedge ap_clk);
        end_length_TDATA  <= d;
        end_length_TVALID <= 1'b1;
        do @(posedge ap_clk); while (!end_length_TREADY);
        end_length_TVALID <= 1'b0;
    endtask

    task automatic send_pt(input logic [127:0] d);
        @(posedge ap_clk);
        plaintext_TDATA  <= d;
        plaintext_TVALID <= 1'b1;
        do @(posedge ap_clk); while (!plaintext_TREADY);
        plaintext_TVALID <= 1'b0;
    endtask

    // -------------------------------------------------------------------------
    // Helper Functions: Byte-mask & Endianness Swap (LE <-> NIST Standard BE)
    // -------------------------------------------------------------------------
    function automatic logic [127:0] byte_mask(input int valid_bytes);
        logic [127:0] m;
        if (valid_bytes >= 16)
            m = {128{1'b1}};
        else if (valid_bytes <= 0)
            m = 128'd0;
        else
            m = (128'd1 << (valid_bytes * 8)) - 128'd1;
        return m;
    endfunction

    function automatic logic [127:0] swap_bytes_128(input logic [127:0] d);
        logic [127:0] r;
        for (int i = 0; i < 16; i++)
            r[i*8 +: 8] = d[(15-i)*8 +: 8];
        return r;
    endfunction

    function automatic logic [95:0] swap_bytes_96(input logic [95:0] d);
        logic [95:0] r;
        for (int i = 0; i < 12; i++)
            r[i*8 +: 8] = d[(11-i)*8 +: 8];
        return r;
    endfunction

    // -------------------------------------------------------------------------
    // Independent Output Stream Capture Queues (never miss parallel TVALID)
    // -------------------------------------------------------------------------
    logic [7:0]   q_end_tag   [$];
    logic [63:0]  q_ct_len    [$];
    logic [127:0] q_ct        [$];
    logic [127:0] q_tag       [$];
    int           q_tag_cycle [$];

    always @(posedge ap_clk) begin
        if (!ap_rst_n) begin
            q_end_tag.delete();
            q_ct_len.delete();
            q_ct.delete();
            q_tag.delete();
            q_tag_cycle.delete();
        end else begin
            if (end_tag_TVALID && end_tag_TREADY)
                q_end_tag.push_back(end_tag_TDATA);
            if (ciphertext_length_TVALID && ciphertext_length_TREADY)
                q_ct_len.push_back(ciphertext_length_TDATA);
            if (ciphertext_TVALID && ciphertext_TREADY)
                q_ct.push_back(ciphertext_TDATA);
            if (tag_TVALID && tag_TREADY) begin
                q_tag.push_back(tag_TDATA);
                q_tag_cycle.push_back(cycle_count);
            end
        end
    end

    // -------------------------------------------------------------------------
    // Main Verification Sequence
    // -------------------------------------------------------------------------
    initial begin
        logic [31:0] ctrl_val;
        int batch_start_cyc;
        int prev_tag_cyc;
        $timeformat(-9, 1, " ns", 0);

        $display("==================================================================");
        $display("  KV260 AES-128-GCM Encrypt IP - Vivado XSIM Verification");
        $display("==================================================================");

        // Reset sequence
        ap_rst_n = 1'b0;
        repeat (10) @(posedge ap_clk);
        ap_rst_n = 1'b1;
        repeat (5) @(posedge ap_clk);

        // Enable global & ap_done interrupt on AXI-Lite
        axil_write(ADDR_GIE, 32'h0000_0001);
        axil_write(ADDR_IER, 32'h0000_0001);
        axil_read(ADDR_AP_CTRL, ctrl_val);
        $display("[%0t] Initial s_axi_control CTRL = 0x%08h (ap_idle=%0b)",
                 $time, ctrl_val, ctrl_val[2]);

        // Start IP via AXI-Lite (ap_start = 1)
        batch_start_cyc = cycle_count;
        start_cycle     = cycle_count;
        prev_tag_cyc    = cycle_count;
        axil_write(ADDR_AP_CTRL, 32'h0000_0001);
        $display("[%0t] Asserted ap_start via s_axi_control (cycle %0d)",
                 $time, cycle_count);

        // Fork parallel sender threads (all input AXI4-Stream channels)
        fork
            // 1. Key sender
            begin : key_drv
                for (int t = 0; t < NUM_TC; t++) begin
                    send_key(tc_key[t]);
                end
                $display("[%0t] key_drv done", $time);
            end

            // 2. IV sender
            begin : iv_drv
                for (int t = 0; t < NUM_TC; t++) begin
                    send_iv(tc_iv[t]);
                end
                $display("[%0t] iv_drv done", $time);
            end

            // 3. AAD sender
            begin : aad_drv
                for (int t = 0; t < NUM_TC; t++) begin
                    for (int b = 0; b < tc_aad_blks[t]; b++) begin
                        send_aad(tc_aad[t][b]);
                    end
                end
                $display("[%0t] aad_drv done", $time);
            end

            // 4. AAD_length sender (in BITS)
            begin : aad_len_drv
                for (int t = 0; t < NUM_TC; t++) begin
                    send_aad_len(tc_aad_bytes[t] * 8);
                end
                $display("[%0t] aad_len_drv done", $time);
            end

            // 5. plaintext_length sender (in BITS)
            begin : pt_len_drv
                for (int t = 0; t < NUM_TC; t++) begin
                    send_pt_len(tc_pt_bytes[t] * 8);
                end
                $display("[%0t] pt_len_drv done", $time);
            end

            // 6. end_length sender (false per TC, then true to finish batch)
            begin : end_len_drv
                for (int t = 0; t < NUM_TC; t++) begin
                    send_end_len(8'h00);
                end
                send_end_len(8'h01);
                $display("[%0t] end_len_drv done", $time);
            end

            // 7. Plaintext sender
            begin : pt_drv
                for (int t = 0; t < NUM_TC; t++) begin
                    for (int b = 0; b < tc_pt_blks[t]; b++) begin
                        send_pt(tc_pt[t][b]);
                    end
                end
                $display("[%0t] pt_drv done", $time);
            end
        join

        // Wait until ap_done interrupt or all outputs captured
        fork
            begin : wait_done
                wait (top_ap_done || interrupt);
                repeat (10) @(posedge ap_clk);
            end
            begin : wait_timeout
                repeat (50000) @(posedge ap_clk);
                $display("[WARN] Timed out waiting for ap_done after inputs finished.");
            end
        join_any
        disable wait_done;
        disable wait_timeout;

        $display("[%0t] Captured beats: end_tag=%0d, ct_len=%0d, ct=%0d, tag=%0d",
                 $time, q_end_tag.size(), q_ct_len.size(), q_ct.size(), q_tag.size());

        // Check all captured outputs against golden vectors
        begin
            logic [7:0]   got_end;
            logic [63:0]  got_ct_len;
            logic [127:0] got_ct;
            logic [127:0] got_tag;
            logic [127:0] mask;
            int           valid_b;
            int           tc_err;
            int           tag_cyc;

            for (int t = 0; t < NUM_TC; t++) begin
                tc_err = 0;
                $display("------------------------------------------------------------------");
                $display("  [%s]  PT=%0d B, AAD=%0d B  (Standard Big-Endian Hex)",
                         tc_name[t], tc_pt_bytes[t], tc_aad_bytes[t]);
                $display("  Key : %032h  |  IV : %024h",
                         swap_bytes_128(tc_key[t]), swap_bytes_96(tc_iv[t]));
                for (int a = 0; a < tc_aad_blks[t]; a++) begin
                    $display("  AAD[%0d] : %032h", a, swap_bytes_128(tc_aad[t][a]));
                end

                if (q_end_tag.size() == 0) begin
                    $display("  [FAIL] %s: missing end_tag beat", tc_name[t]);
                    tc_err++;
                end else begin
                    got_end = q_end_tag.pop_front();
                    if (got_end !== 8'h00) begin
                        $display("  [FAIL] %s: expected end_tag=0, got %02h", tc_name[t], got_end);
                        tc_err++;
                    end
                end

                if (q_ct_len.size() == 0) begin
                    $display("  [FAIL] %s: missing ciphertext_length beat", tc_name[t]);
                    tc_err++;
                end else begin
                    got_ct_len = q_ct_len.pop_front();
                    if (got_ct_len !== 64'(tc_pt_bytes[t] * 8)) begin
                        $display("  [FAIL] %s: CT_len bits expected %0d, got %0d",
                                 tc_name[t], tc_pt_bytes[t] * 8, got_ct_len);
                        tc_err++;
                    end
                end

                for (int b = 0; b < tc_pt_blks[t]; b++) begin
                    if (q_ct.size() == 0) begin
                        $display("  [FAIL] %s: missing CT[%0d] beat", tc_name[t], b);
                        tc_err++;
                    end else begin
                        got_ct = q_ct.pop_front();
                        if (b == tc_pt_blks[t] - 1 && (tc_pt_bytes[t] % 16) != 0)
                            valid_b = tc_pt_bytes[t] % 16;
                        else
                            valid_b = 16;
                        mask = byte_mask(valid_b);
                        $display("  Blk[%0d] (%2dB) PT     : %032h", b, valid_b, swap_bytes_128(tc_pt[t][b] & mask));
                        $display("  Blk[%0d] (%2dB) CT Exp : %032h", b, valid_b, swap_bytes_128(tc_ct[t][b] & mask));
                        $display("  Blk[%0d] (%2dB) CT Got : %032h  [%s]", b, valid_b,
                                 swap_bytes_128(got_ct & mask),
                                 ((got_ct & mask) === (tc_ct[t][b] & mask)) ? "MATCH" : "MISMATCH");
                        if ((got_ct & mask) !== (tc_ct[t][b] & mask)) begin
                            tc_err++;
                        end
                    end
                end

                if (q_tag.size() == 0) begin
                    $display("  [FAIL] %s: missing TAG beat", tc_name[t]);
                    tc_err++;
                    tag_cyc = -1;
                end else begin
                    got_tag = q_tag.pop_front();
                    tag_cyc = q_tag_cycle.pop_front();
                    $display("  TAG Exp : %032h", swap_bytes_128(tc_tag[t]));
                    $display("  TAG Got : %032h  [%s]",
                             swap_bytes_128(got_tag),
                             (got_tag === tc_tag[t]) ? "MATCH" : "MISMATCH");
                    if (got_tag !== tc_tag[t]) begin
                        tc_err++;
                    end
                end

                if (tc_err == 0) begin
                    total_passed++;
                    $display("  => [PASS] %s | done @ cycle %0d (+%0d)",
                             tc_name[t], tag_cyc, tag_cyc - prev_tag_cyc);
                    prev_tag_cyc = tag_cyc;
                end else begin
                    total_errors += tc_err;
                    $display("  => [FAIL] %s (%0d error(s))", tc_name[t], tc_err);
                end
            end

            // Final end_tag terminator (must be 1)
            if (q_end_tag.size() == 0) begin
                $display("[FAIL] Missing final end_tag=0x01 terminator");
                total_errors++;
            end else begin
                got_end = q_end_tag.pop_front();
                if (got_end !== 8'h01) begin
                    $display("[FAIL] Final end_tag expected 01, got %02h", got_end);
                    total_errors++;
                end else begin
                    $display("[%0t] Received final end_tag=0x01 (batch end flag OK)", $time);
                end
            end
        end

        // Read AXI-Lite status & acknowledge
        axil_read(ADDR_AP_CTRL, ctrl_val);
        $display("[%0t] Post-batch s_axi_control CTRL = 0x%08h (ap_done=%0b, ap_idle=%0b, ap_ready=%0b, int=%0b)",
                 $time, ctrl_val, ctrl_val[1], ctrl_val[2], ctrl_val[3], interrupt);

        // Send ap_continue to complete ap_ctrl_chain handshake cleanly
        axil_write(ADDR_AP_CTRL, 32'h0000_0010);
        repeat (10) @(posedge ap_clk);

        $display("==================================================================");
        $display("  SUMMARY: %0d/%0d PASSED, %0d ERROR(S) | Total Cycles: %0d (%0.2f us @ 100MHz)",
                 total_passed, NUM_TC, total_errors,
                 cycle_count - batch_start_cyc,
                 (cycle_count - batch_start_cyc) * CLK_PERIOD / 1000.0);
        $display("==================================================================");

        if (total_errors == 0)
            $display("SIMULATION RESULT: ALL TESTS PASSED");
        else
            $display("SIMULATION RESULT: FAILED (%0d errors)", total_errors);

        $finish;
    end

    // Safety timeout
    initial begin
        #2_000_000; // 2 ms timeout (200,000 cycles @ 100 MHz)
        $display("[ERROR] Simulation timeout reached @ %0t ns!", $time);
        $finish;
    end

endmodule

