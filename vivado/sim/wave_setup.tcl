# =============================================================================
# Vivado XSIM Waveform Grouping Script for tb_aes128_gcm
# =============================================================================
if {[string equal [current_sim] ""]} {
    puts "ERROR: 尚未開啟模擬！請先點選左側 SIMULATION -> Run Simulation -> Run Behavioral Simulation，等波形視窗出現後再執行此腳本。"
    return
}

if {[string length [current_wave_config]] == 0} {
    create_wave_config
} else {
    # 清空預設雜亂訊號，只保留下面整理好的分組
    catch {remove_wave [get_waves *]}
}

add_wave_divider "Clock & Reset"
add_wave /tb_aes128_gcm/ap_clk
add_wave /tb_aes128_gcm/ap_rst_n
add_wave /tb_aes128_gcm/cycle_count

add_wave_divider "Top Control & Done Flags"
add_wave /tb_aes128_gcm/top_fsm_state
add_wave /tb_aes128_gcm/top_ap_start
add_wave /tb_aes128_gcm/top_ap_done
add_wave /tb_aes128_gcm/top_ap_ready
add_wave /tb_aes128_gcm/top_ap_idle
add_wave /tb_aes128_gcm/interrupt

add_wave_divider "Internal Submodule States (GCTR / GMAC)"
add_wave /tb_aes128_gcm/gctr_ap_start
add_wave /tb_aes128_gcm/gctr_ap_done
add_wave /tb_aes128_gcm/gctr_ap_idle
add_wave /tb_aes128_gcm/gmac_ap_start
add_wave /tb_aes128_gcm/gmac_ap_done
add_wave /tb_aes128_gcm/gmac_ap_idle
add_wave /tb_aes128_gcm/dut/grp_aesGcmEncrypt_128u_s_fu_56/aesGctrEncrypt_128u_U0/ap_CS_fsm
add_wave /tb_aes128_gcm/dut/grp_aesGcmEncrypt_128u_s_fu_56/genGMAC_U0/ap_CS_fsm

add_wave_divider "Input Streams"
add_wave -radix hex /tb_aes128_gcm/cipherkey_TDATA
add_wave /tb_aes128_gcm/cipherkey_TVALID
add_wave /tb_aes128_gcm/cipherkey_TREADY
add_wave -radix hex /tb_aes128_gcm/IV_TDATA
add_wave /tb_aes128_gcm/IV_TVALID
add_wave /tb_aes128_gcm/IV_TREADY
add_wave -radix hex /tb_aes128_gcm/AAD_TDATA
add_wave /tb_aes128_gcm/AAD_TVALID
add_wave /tb_aes128_gcm/AAD_TREADY
add_wave -radix unsigned /tb_aes128_gcm/AAD_length_TDATA
add_wave /tb_aes128_gcm/AAD_length_TVALID
add_wave /tb_aes128_gcm/AAD_length_TREADY
add_wave -radix hex /tb_aes128_gcm/plaintext_TDATA
add_wave /tb_aes128_gcm/plaintext_TVALID
add_wave /tb_aes128_gcm/plaintext_TREADY
add_wave -radix unsigned /tb_aes128_gcm/plaintext_length_TDATA
add_wave /tb_aes128_gcm/plaintext_length_TVALID
add_wave /tb_aes128_gcm/plaintext_length_TREADY
add_wave -radix hex /tb_aes128_gcm/end_length_TDATA
add_wave /tb_aes128_gcm/end_length_TVALID
add_wave /tb_aes128_gcm/end_length_TREADY

add_wave_divider "Output Streams"
add_wave -radix hex /tb_aes128_gcm/ciphertext_TDATA
add_wave /tb_aes128_gcm/ciphertext_TVALID
add_wave /tb_aes128_gcm/ciphertext_TREADY
add_wave -radix unsigned /tb_aes128_gcm/ciphertext_length_TDATA
add_wave /tb_aes128_gcm/ciphertext_length_TVALID
add_wave /tb_aes128_gcm/ciphertext_length_TREADY
add_wave -radix hex /tb_aes128_gcm/tag_TDATA
add_wave /tb_aes128_gcm/tag_TVALID
add_wave /tb_aes128_gcm/tag_TREADY
add_wave -radix hex /tb_aes128_gcm/end_tag_TDATA
add_wave /tb_aes128_gcm/end_tag_TVALID
add_wave /tb_aes128_gcm/end_tag_TREADY

add_wave_divider "AXI4-Lite Control (s_axi_control)"
add_wave -radix hex /tb_aes128_gcm/s_axi_control_AWADDR
add_wave /tb_aes128_gcm/s_axi_control_AWVALID
add_wave /tb_aes128_gcm/s_axi_control_AWREADY
add_wave -radix hex /tb_aes128_gcm/s_axi_control_WDATA
add_wave /tb_aes128_gcm/s_axi_control_WVALID
add_wave /tb_aes128_gcm/s_axi_control_WREADY
add_wave /tb_aes128_gcm/s_axi_control_BVALID
add_wave -radix hex /tb_aes128_gcm/s_axi_control_ARADDR
add_wave /tb_aes128_gcm/s_axi_control_ARVALID
add_wave /tb_aes128_gcm/s_axi_control_ARREADY
add_wave -radix hex /tb_aes128_gcm/s_axi_control_RDATA
add_wave /tb_aes128_gcm/s_axi_control_RVALID
