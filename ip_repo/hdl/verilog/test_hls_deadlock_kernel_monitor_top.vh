
wire kernel_monitor_reset;
wire kernel_monitor_clock;
wire kernel_monitor_report;
assign kernel_monitor_reset = ~ap_rst_n;
assign kernel_monitor_clock = ap_clk;
assign kernel_monitor_report = 1'b0;
wire [11:0] axis_block_sigs;
wire [7:0] inst_idle_sigs;
wire [1:0] inst_block_sigs;
wire kernel_block;

assign axis_block_sigs[0] = ~grp_aesGcmEncrypt_128u_s_fu_56.aesGctrEncrypt_128u_U0.plaintext_length_TDATA_blk_n;
assign axis_block_sigs[1] = ~grp_aesGcmEncrypt_128u_s_fu_56.aesGctrEncrypt_128u_U0.end_length_TDATA_blk_n;
assign axis_block_sigs[2] = ~grp_aesGcmEncrypt_128u_s_fu_56.aesGctrEncrypt_128u_U0.cipherkey_TDATA_blk_n;
assign axis_block_sigs[3] = ~grp_aesGcmEncrypt_128u_s_fu_56.aesGctrEncrypt_128u_U0.IV_TDATA_blk_n;
assign axis_block_sigs[4] = ~grp_aesGcmEncrypt_128u_s_fu_56.aesGctrEncrypt_128u_U0.ciphertext_length_TDATA_blk_n;
assign axis_block_sigs[5] = ~grp_aesGcmEncrypt_128u_s_fu_56.aesGctrEncrypt_128u_U0.grp_aesGctrEncrypt_128u_Pipeline_LOOP_GEN_CIPHER_fu_223.plaintext_TDATA_blk_n;
assign axis_block_sigs[6] = ~grp_aesGcmEncrypt_128u_s_fu_56.aesGctrEncrypt_128u_U0.grp_aesGctrEncrypt_128u_Pipeline_LOOP_GEN_CIPHER_fu_223.ciphertext_TDATA_blk_n;
assign axis_block_sigs[7] = ~grp_aesGcmEncrypt_128u_s_fu_56.genGMAC_U0.AAD_TDATA_blk_n;
assign axis_block_sigs[8] = ~grp_aesGcmEncrypt_128u_s_fu_56.genGMAC_U0.AAD_length_TDATA_blk_n;
assign axis_block_sigs[9] = ~grp_aesGcmEncrypt_128u_s_fu_56.genGMAC_U0.tag_TDATA_blk_n;
assign axis_block_sigs[10] = ~grp_aesGcmEncrypt_128u_s_fu_56.genGMAC_U0.end_tag_TDATA_blk_n;
assign axis_block_sigs[11] = ~grp_aesGcmEncrypt_128u_s_fu_56.genGMAC_U0.grp_genGMAC_Pipeline_LOOP_FIRST_HALF_fu_846.AAD_TDATA_blk_n;

assign inst_idle_sigs[0] = grp_aesGcmEncrypt_128u_s_fu_56.aesGctrEncrypt_128u_U0.ap_idle;
assign inst_block_sigs[0] = (grp_aesGcmEncrypt_128u_s_fu_56.aesGctrEncrypt_128u_U0.ap_done & ~grp_aesGcmEncrypt_128u_s_fu_56.aesGctrEncrypt_128u_U0.ap_continue) | ~grp_aesGcmEncrypt_128u_s_fu_56.aesGctrEncrypt_128u_U0.grp_aesGctrEncrypt_128u_Pipeline_LOOP_GEN_CIPHER_fu_223.H_strm_blk_n | ~grp_aesGcmEncrypt_128u_s_fu_56.aesGctrEncrypt_128u_U0.grp_aesGctrEncrypt_128u_Pipeline_LOOP_GEN_CIPHER_fu_223.E_K_Y0_strm_blk_n | ~grp_aesGcmEncrypt_128u_s_fu_56.aesGctrEncrypt_128u_U0.end_length_strm_blk_n | ~grp_aesGcmEncrypt_128u_s_fu_56.aesGctrEncrypt_128u_U0.grp_aesGctrEncrypt_128u_Pipeline_LOOP_GEN_CIPHER_fu_223.ciphertext_strm_blk_n | ~grp_aesGcmEncrypt_128u_s_fu_56.aesGctrEncrypt_128u_U0.ciphertext_length_strm_blk_n;
assign inst_idle_sigs[1] = grp_aesGcmEncrypt_128u_s_fu_56.genGMAC_U0.ap_idle;
assign inst_block_sigs[1] = (grp_aesGcmEncrypt_128u_s_fu_56.genGMAC_U0.ap_done & ~grp_aesGcmEncrypt_128u_s_fu_56.genGMAC_U0.ap_continue) | ~grp_aesGcmEncrypt_128u_s_fu_56.genGMAC_U0.ciphertext_strm_blk_n | ~grp_aesGcmEncrypt_128u_s_fu_56.genGMAC_U0.grp_genGMAC_Pipeline_LOOP_SECOND_HALF_fu_1117.ciphertext_strm_blk_n | ~grp_aesGcmEncrypt_128u_s_fu_56.genGMAC_U0.ciphertext_length_strm_blk_n | ~grp_aesGcmEncrypt_128u_s_fu_56.genGMAC_U0.H_strm_blk_n | ~grp_aesGcmEncrypt_128u_s_fu_56.genGMAC_U0.E_K_Y0_strm_blk_n | ~grp_aesGcmEncrypt_128u_s_fu_56.genGMAC_U0.end_length_strm_blk_n;

assign inst_idle_sigs[2] = 1'b0;
assign inst_idle_sigs[3] = grp_aesGcmEncrypt_128u_s_fu_56.ap_idle;
assign inst_idle_sigs[4] = grp_aesGcmEncrypt_128u_s_fu_56.aesGctrEncrypt_128u_U0.ap_idle;
assign inst_idle_sigs[5] = grp_aesGcmEncrypt_128u_s_fu_56.aesGctrEncrypt_128u_U0.grp_aesGctrEncrypt_128u_Pipeline_LOOP_GEN_CIPHER_fu_223.ap_idle;
assign inst_idle_sigs[6] = grp_aesGcmEncrypt_128u_s_fu_56.genGMAC_U0.ap_idle;
assign inst_idle_sigs[7] = grp_aesGcmEncrypt_128u_s_fu_56.genGMAC_U0.grp_genGMAC_Pipeline_LOOP_FIRST_HALF_fu_846.ap_idle;

test_hls_deadlock_idx0_monitor test_hls_deadlock_idx0_monitor_U (
    .clock(kernel_monitor_clock),
    .reset(kernel_monitor_reset),
    .axis_block_sigs(axis_block_sigs),
    .inst_idle_sigs(inst_idle_sigs),
    .inst_block_sigs(inst_block_sigs),
    .block(kernel_block)
);


always @ (kernel_block or kernel_monitor_reset) begin
    if (kernel_block == 1'b1 && kernel_monitor_reset == 1'b0) begin
        find_kernel_block = 1'b1;
    end
    else begin
        find_kernel_block = 1'b0;
    end
end
