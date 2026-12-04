

library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity lsq_qtp_P8_E16_W8_X3 is
	port(
		rst : in std_logic;
		clk : in std_logic;
		port_payload_0_o : out std_logic_vector(7 downto 0);
		port_payload_1_o : out std_logic_vector(7 downto 0);
		port_payload_2_o : out std_logic_vector(7 downto 0);
		port_payload_3_o : out std_logic_vector(7 downto 0);
		port_payload_4_o : out std_logic_vector(7 downto 0);
		port_payload_5_o : out std_logic_vector(7 downto 0);
		port_payload_6_o : out std_logic_vector(7 downto 0);
		port_payload_7_o : out std_logic_vector(7 downto 0);
		port_valid_0_o : out std_logic;
		port_valid_1_o : out std_logic;
		port_valid_2_o : out std_logic;
		port_valid_3_o : out std_logic;
		port_valid_4_o : out std_logic;
		port_valid_5_o : out std_logic;
		port_valid_6_o : out std_logic;
		port_valid_7_o : out std_logic;
		port_ready_0_i : in std_logic;
		port_ready_1_i : in std_logic;
		port_ready_2_i : in std_logic;
		port_ready_3_i : in std_logic;
		port_ready_4_i : in std_logic;
		port_ready_5_i : in std_logic;
		port_ready_6_i : in std_logic;
		port_ready_7_i : in std_logic;
		entry_alloc_0_i : in std_logic;
		entry_alloc_1_i : in std_logic;
		entry_alloc_2_i : in std_logic;
		entry_alloc_3_i : in std_logic;
		entry_alloc_4_i : in std_logic;
		entry_alloc_5_i : in std_logic;
		entry_alloc_6_i : in std_logic;
		entry_alloc_7_i : in std_logic;
		entry_alloc_8_i : in std_logic;
		entry_alloc_9_i : in std_logic;
		entry_alloc_10_i : in std_logic;
		entry_alloc_11_i : in std_logic;
		entry_alloc_12_i : in std_logic;
		entry_alloc_13_i : in std_logic;
		entry_alloc_14_i : in std_logic;
		entry_alloc_15_i : in std_logic;
		entry_payload_valid_0_i : in std_logic;
		entry_payload_valid_1_i : in std_logic;
		entry_payload_valid_2_i : in std_logic;
		entry_payload_valid_3_i : in std_logic;
		entry_payload_valid_4_i : in std_logic;
		entry_payload_valid_5_i : in std_logic;
		entry_payload_valid_6_i : in std_logic;
		entry_payload_valid_7_i : in std_logic;
		entry_payload_valid_8_i : in std_logic;
		entry_payload_valid_9_i : in std_logic;
		entry_payload_valid_10_i : in std_logic;
		entry_payload_valid_11_i : in std_logic;
		entry_payload_valid_12_i : in std_logic;
		entry_payload_valid_13_i : in std_logic;
		entry_payload_valid_14_i : in std_logic;
		entry_payload_valid_15_i : in std_logic;
		entry_port_idx_0_i : in std_logic_vector(2 downto 0);
		entry_port_idx_1_i : in std_logic_vector(2 downto 0);
		entry_port_idx_2_i : in std_logic_vector(2 downto 0);
		entry_port_idx_3_i : in std_logic_vector(2 downto 0);
		entry_port_idx_4_i : in std_logic_vector(2 downto 0);
		entry_port_idx_5_i : in std_logic_vector(2 downto 0);
		entry_port_idx_6_i : in std_logic_vector(2 downto 0);
		entry_port_idx_7_i : in std_logic_vector(2 downto 0);
		entry_port_idx_8_i : in std_logic_vector(2 downto 0);
		entry_port_idx_9_i : in std_logic_vector(2 downto 0);
		entry_port_idx_10_i : in std_logic_vector(2 downto 0);
		entry_port_idx_11_i : in std_logic_vector(2 downto 0);
		entry_port_idx_12_i : in std_logic_vector(2 downto 0);
		entry_port_idx_13_i : in std_logic_vector(2 downto 0);
		entry_port_idx_14_i : in std_logic_vector(2 downto 0);
		entry_port_idx_15_i : in std_logic_vector(2 downto 0);
		entry_payload_0_i : in std_logic_vector(7 downto 0);
		entry_payload_1_i : in std_logic_vector(7 downto 0);
		entry_payload_2_i : in std_logic_vector(7 downto 0);
		entry_payload_3_i : in std_logic_vector(7 downto 0);
		entry_payload_4_i : in std_logic_vector(7 downto 0);
		entry_payload_5_i : in std_logic_vector(7 downto 0);
		entry_payload_6_i : in std_logic_vector(7 downto 0);
		entry_payload_7_i : in std_logic_vector(7 downto 0);
		entry_payload_8_i : in std_logic_vector(7 downto 0);
		entry_payload_9_i : in std_logic_vector(7 downto 0);
		entry_payload_10_i : in std_logic_vector(7 downto 0);
		entry_payload_11_i : in std_logic_vector(7 downto 0);
		entry_payload_12_i : in std_logic_vector(7 downto 0);
		entry_payload_13_i : in std_logic_vector(7 downto 0);
		entry_payload_14_i : in std_logic_vector(7 downto 0);
		entry_payload_15_i : in std_logic_vector(7 downto 0);
		entry_reset_0_o : out std_logic;
		entry_reset_1_o : out std_logic;
		entry_reset_2_o : out std_logic;
		entry_reset_3_o : out std_logic;
		entry_reset_4_o : out std_logic;
		entry_reset_5_o : out std_logic;
		entry_reset_6_o : out std_logic;
		entry_reset_7_o : out std_logic;
		entry_reset_8_o : out std_logic;
		entry_reset_9_o : out std_logic;
		entry_reset_10_o : out std_logic;
		entry_reset_11_o : out std_logic;
		entry_reset_12_o : out std_logic;
		entry_reset_13_o : out std_logic;
		entry_reset_14_o : out std_logic;
		entry_reset_15_o : out std_logic;
		queue_head_oh_i : in std_logic_vector(15 downto 0)
	);
end entity;

architecture arch of lsq_qtp_P8_E16_W8_X3 is
	signal entry_port_idx_oh_0 : std_logic_vector(7 downto 0);
	signal entry_port_idx_oh_1 : std_logic_vector(7 downto 0);
	signal entry_port_idx_oh_2 : std_logic_vector(7 downto 0);
	signal entry_port_idx_oh_3 : std_logic_vector(7 downto 0);
	signal entry_port_idx_oh_4 : std_logic_vector(7 downto 0);
	signal entry_port_idx_oh_5 : std_logic_vector(7 downto 0);
	signal entry_port_idx_oh_6 : std_logic_vector(7 downto 0);
	signal entry_port_idx_oh_7 : std_logic_vector(7 downto 0);
	signal entry_port_idx_oh_8 : std_logic_vector(7 downto 0);
	signal entry_port_idx_oh_9 : std_logic_vector(7 downto 0);
	signal entry_port_idx_oh_10 : std_logic_vector(7 downto 0);
	signal entry_port_idx_oh_11 : std_logic_vector(7 downto 0);
	signal entry_port_idx_oh_12 : std_logic_vector(7 downto 0);
	signal entry_port_idx_oh_13 : std_logic_vector(7 downto 0);
	signal entry_port_idx_oh_14 : std_logic_vector(7 downto 0);
	signal entry_port_idx_oh_15 : std_logic_vector(7 downto 0);
	signal entry_allocated_for_port_0 : std_logic_vector(7 downto 0);
	signal entry_allocated_for_port_1 : std_logic_vector(7 downto 0);
	signal entry_allocated_for_port_2 : std_logic_vector(7 downto 0);
	signal entry_allocated_for_port_3 : std_logic_vector(7 downto 0);
	signal entry_allocated_for_port_4 : std_logic_vector(7 downto 0);
	signal entry_allocated_for_port_5 : std_logic_vector(7 downto 0);
	signal entry_allocated_for_port_6 : std_logic_vector(7 downto 0);
	signal entry_allocated_for_port_7 : std_logic_vector(7 downto 0);
	signal entry_allocated_for_port_8 : std_logic_vector(7 downto 0);
	signal entry_allocated_for_port_9 : std_logic_vector(7 downto 0);
	signal entry_allocated_for_port_10 : std_logic_vector(7 downto 0);
	signal entry_allocated_for_port_11 : std_logic_vector(7 downto 0);
	signal entry_allocated_for_port_12 : std_logic_vector(7 downto 0);
	signal entry_allocated_for_port_13 : std_logic_vector(7 downto 0);
	signal entry_allocated_for_port_14 : std_logic_vector(7 downto 0);
	signal entry_allocated_for_port_15 : std_logic_vector(7 downto 0);
	signal oldest_entry_allocated_per_port_0 : std_logic_vector(7 downto 0);
	signal oldest_entry_allocated_per_port_1 : std_logic_vector(7 downto 0);
	signal oldest_entry_allocated_per_port_2 : std_logic_vector(7 downto 0);
	signal oldest_entry_allocated_per_port_3 : std_logic_vector(7 downto 0);
	signal oldest_entry_allocated_per_port_4 : std_logic_vector(7 downto 0);
	signal oldest_entry_allocated_per_port_5 : std_logic_vector(7 downto 0);
	signal oldest_entry_allocated_per_port_6 : std_logic_vector(7 downto 0);
	signal oldest_entry_allocated_per_port_7 : std_logic_vector(7 downto 0);
	signal oldest_entry_allocated_per_port_8 : std_logic_vector(7 downto 0);
	signal oldest_entry_allocated_per_port_9 : std_logic_vector(7 downto 0);
	signal oldest_entry_allocated_per_port_10 : std_logic_vector(7 downto 0);
	signal oldest_entry_allocated_per_port_11 : std_logic_vector(7 downto 0);
	signal oldest_entry_allocated_per_port_12 : std_logic_vector(7 downto 0);
	signal oldest_entry_allocated_per_port_13 : std_logic_vector(7 downto 0);
	signal oldest_entry_allocated_per_port_14 : std_logic_vector(7 downto 0);
	signal oldest_entry_allocated_per_port_15 : std_logic_vector(7 downto 0);
	signal TEMP_1_double_in_0 : std_logic_vector(31 downto 0);
	signal TEMP_1_double_out_0 : std_logic_vector(31 downto 0);
	signal TEMP_1_double_in_1 : std_logic_vector(31 downto 0);
	signal TEMP_1_double_out_1 : std_logic_vector(31 downto 0);
	signal TEMP_1_double_in_2 : std_logic_vector(31 downto 0);
	signal TEMP_1_double_out_2 : std_logic_vector(31 downto 0);
	signal TEMP_1_double_in_3 : std_logic_vector(31 downto 0);
	signal TEMP_1_double_out_3 : std_logic_vector(31 downto 0);
	signal TEMP_1_double_in_4 : std_logic_vector(31 downto 0);
	signal TEMP_1_double_out_4 : std_logic_vector(31 downto 0);
	signal TEMP_1_double_in_5 : std_logic_vector(31 downto 0);
	signal TEMP_1_double_out_5 : std_logic_vector(31 downto 0);
	signal TEMP_1_double_in_6 : std_logic_vector(31 downto 0);
	signal TEMP_1_double_out_6 : std_logic_vector(31 downto 0);
	signal TEMP_1_double_in_7 : std_logic_vector(31 downto 0);
	signal TEMP_1_double_out_7 : std_logic_vector(31 downto 0);
	signal TEMP_2_mux_0 : std_logic_vector(7 downto 0);
	signal TEMP_2_mux_1 : std_logic_vector(7 downto 0);
	signal TEMP_2_mux_2 : std_logic_vector(7 downto 0);
	signal TEMP_2_mux_3 : std_logic_vector(7 downto 0);
	signal TEMP_2_mux_4 : std_logic_vector(7 downto 0);
	signal TEMP_2_mux_5 : std_logic_vector(7 downto 0);
	signal TEMP_2_mux_6 : std_logic_vector(7 downto 0);
	signal TEMP_2_mux_7 : std_logic_vector(7 downto 0);
	signal TEMP_2_mux_8 : std_logic_vector(7 downto 0);
	signal TEMP_2_mux_9 : std_logic_vector(7 downto 0);
	signal TEMP_2_mux_10 : std_logic_vector(7 downto 0);
	signal TEMP_2_mux_11 : std_logic_vector(7 downto 0);
	signal TEMP_2_mux_12 : std_logic_vector(7 downto 0);
	signal TEMP_2_mux_13 : std_logic_vector(7 downto 0);
	signal TEMP_2_mux_14 : std_logic_vector(7 downto 0);
	signal TEMP_2_mux_15 : std_logic_vector(7 downto 0);
	signal TEMP_3_res_0 : std_logic_vector(7 downto 0);
	signal TEMP_3_res_1 : std_logic_vector(7 downto 0);
	signal TEMP_3_res_2 : std_logic_vector(7 downto 0);
	signal TEMP_3_res_3 : std_logic_vector(7 downto 0);
	signal TEMP_3_res_4 : std_logic_vector(7 downto 0);
	signal TEMP_3_res_5 : std_logic_vector(7 downto 0);
	signal TEMP_3_res_6 : std_logic_vector(7 downto 0);
	signal TEMP_3_res_7 : std_logic_vector(7 downto 0);
	signal TEMP_4_res_0 : std_logic_vector(7 downto 0);
	signal TEMP_4_res_1 : std_logic_vector(7 downto 0);
	signal TEMP_4_res_2 : std_logic_vector(7 downto 0);
	signal TEMP_4_res_3 : std_logic_vector(7 downto 0);
	signal TEMP_5_res_0 : std_logic_vector(7 downto 0);
	signal TEMP_5_res_1 : std_logic_vector(7 downto 0);
	signal TEMP_6_mux_0 : std_logic_vector(7 downto 0);
	signal TEMP_6_mux_1 : std_logic_vector(7 downto 0);
	signal TEMP_6_mux_2 : std_logic_vector(7 downto 0);
	signal TEMP_6_mux_3 : std_logic_vector(7 downto 0);
	signal TEMP_6_mux_4 : std_logic_vector(7 downto 0);
	signal TEMP_6_mux_5 : std_logic_vector(7 downto 0);
	signal TEMP_6_mux_6 : std_logic_vector(7 downto 0);
	signal TEMP_6_mux_7 : std_logic_vector(7 downto 0);
	signal TEMP_6_mux_8 : std_logic_vector(7 downto 0);
	signal TEMP_6_mux_9 : std_logic_vector(7 downto 0);
	signal TEMP_6_mux_10 : std_logic_vector(7 downto 0);
	signal TEMP_6_mux_11 : std_logic_vector(7 downto 0);
	signal TEMP_6_mux_12 : std_logic_vector(7 downto 0);
	signal TEMP_6_mux_13 : std_logic_vector(7 downto 0);
	signal TEMP_6_mux_14 : std_logic_vector(7 downto 0);
	signal TEMP_6_mux_15 : std_logic_vector(7 downto 0);
	signal TEMP_7_res_0 : std_logic_vector(7 downto 0);
	signal TEMP_7_res_1 : std_logic_vector(7 downto 0);
	signal TEMP_7_res_2 : std_logic_vector(7 downto 0);
	signal TEMP_7_res_3 : std_logic_vector(7 downto 0);
	signal TEMP_7_res_4 : std_logic_vector(7 downto 0);
	signal TEMP_7_res_5 : std_logic_vector(7 downto 0);
	signal TEMP_7_res_6 : std_logic_vector(7 downto 0);
	signal TEMP_7_res_7 : std_logic_vector(7 downto 0);
	signal TEMP_8_res_0 : std_logic_vector(7 downto 0);
	signal TEMP_8_res_1 : std_logic_vector(7 downto 0);
	signal TEMP_8_res_2 : std_logic_vector(7 downto 0);
	signal TEMP_8_res_3 : std_logic_vector(7 downto 0);
	signal TEMP_9_res_0 : std_logic_vector(7 downto 0);
	signal TEMP_9_res_1 : std_logic_vector(7 downto 0);
	signal TEMP_10_mux_0 : std_logic_vector(7 downto 0);
	signal TEMP_10_mux_1 : std_logic_vector(7 downto 0);
	signal TEMP_10_mux_2 : std_logic_vector(7 downto 0);
	signal TEMP_10_mux_3 : std_logic_vector(7 downto 0);
	signal TEMP_10_mux_4 : std_logic_vector(7 downto 0);
	signal TEMP_10_mux_5 : std_logic_vector(7 downto 0);
	signal TEMP_10_mux_6 : std_logic_vector(7 downto 0);
	signal TEMP_10_mux_7 : std_logic_vector(7 downto 0);
	signal TEMP_10_mux_8 : std_logic_vector(7 downto 0);
	signal TEMP_10_mux_9 : std_logic_vector(7 downto 0);
	signal TEMP_10_mux_10 : std_logic_vector(7 downto 0);
	signal TEMP_10_mux_11 : std_logic_vector(7 downto 0);
	signal TEMP_10_mux_12 : std_logic_vector(7 downto 0);
	signal TEMP_10_mux_13 : std_logic_vector(7 downto 0);
	signal TEMP_10_mux_14 : std_logic_vector(7 downto 0);
	signal TEMP_10_mux_15 : std_logic_vector(7 downto 0);
	signal TEMP_11_res_0 : std_logic_vector(7 downto 0);
	signal TEMP_11_res_1 : std_logic_vector(7 downto 0);
	signal TEMP_11_res_2 : std_logic_vector(7 downto 0);
	signal TEMP_11_res_3 : std_logic_vector(7 downto 0);
	signal TEMP_11_res_4 : std_logic_vector(7 downto 0);
	signal TEMP_11_res_5 : std_logic_vector(7 downto 0);
	signal TEMP_11_res_6 : std_logic_vector(7 downto 0);
	signal TEMP_11_res_7 : std_logic_vector(7 downto 0);
	signal TEMP_12_res_0 : std_logic_vector(7 downto 0);
	signal TEMP_12_res_1 : std_logic_vector(7 downto 0);
	signal TEMP_12_res_2 : std_logic_vector(7 downto 0);
	signal TEMP_12_res_3 : std_logic_vector(7 downto 0);
	signal TEMP_13_res_0 : std_logic_vector(7 downto 0);
	signal TEMP_13_res_1 : std_logic_vector(7 downto 0);
	signal TEMP_14_mux_0 : std_logic_vector(7 downto 0);
	signal TEMP_14_mux_1 : std_logic_vector(7 downto 0);
	signal TEMP_14_mux_2 : std_logic_vector(7 downto 0);
	signal TEMP_14_mux_3 : std_logic_vector(7 downto 0);
	signal TEMP_14_mux_4 : std_logic_vector(7 downto 0);
	signal TEMP_14_mux_5 : std_logic_vector(7 downto 0);
	signal TEMP_14_mux_6 : std_logic_vector(7 downto 0);
	signal TEMP_14_mux_7 : std_logic_vector(7 downto 0);
	signal TEMP_14_mux_8 : std_logic_vector(7 downto 0);
	signal TEMP_14_mux_9 : std_logic_vector(7 downto 0);
	signal TEMP_14_mux_10 : std_logic_vector(7 downto 0);
	signal TEMP_14_mux_11 : std_logic_vector(7 downto 0);
	signal TEMP_14_mux_12 : std_logic_vector(7 downto 0);
	signal TEMP_14_mux_13 : std_logic_vector(7 downto 0);
	signal TEMP_14_mux_14 : std_logic_vector(7 downto 0);
	signal TEMP_14_mux_15 : std_logic_vector(7 downto 0);
	signal TEMP_15_res_0 : std_logic_vector(7 downto 0);
	signal TEMP_15_res_1 : std_logic_vector(7 downto 0);
	signal TEMP_15_res_2 : std_logic_vector(7 downto 0);
	signal TEMP_15_res_3 : std_logic_vector(7 downto 0);
	signal TEMP_15_res_4 : std_logic_vector(7 downto 0);
	signal TEMP_15_res_5 : std_logic_vector(7 downto 0);
	signal TEMP_15_res_6 : std_logic_vector(7 downto 0);
	signal TEMP_15_res_7 : std_logic_vector(7 downto 0);
	signal TEMP_16_res_0 : std_logic_vector(7 downto 0);
	signal TEMP_16_res_1 : std_logic_vector(7 downto 0);
	signal TEMP_16_res_2 : std_logic_vector(7 downto 0);
	signal TEMP_16_res_3 : std_logic_vector(7 downto 0);
	signal TEMP_17_res_0 : std_logic_vector(7 downto 0);
	signal TEMP_17_res_1 : std_logic_vector(7 downto 0);
	signal TEMP_18_mux_0 : std_logic_vector(7 downto 0);
	signal TEMP_18_mux_1 : std_logic_vector(7 downto 0);
	signal TEMP_18_mux_2 : std_logic_vector(7 downto 0);
	signal TEMP_18_mux_3 : std_logic_vector(7 downto 0);
	signal TEMP_18_mux_4 : std_logic_vector(7 downto 0);
	signal TEMP_18_mux_5 : std_logic_vector(7 downto 0);
	signal TEMP_18_mux_6 : std_logic_vector(7 downto 0);
	signal TEMP_18_mux_7 : std_logic_vector(7 downto 0);
	signal TEMP_18_mux_8 : std_logic_vector(7 downto 0);
	signal TEMP_18_mux_9 : std_logic_vector(7 downto 0);
	signal TEMP_18_mux_10 : std_logic_vector(7 downto 0);
	signal TEMP_18_mux_11 : std_logic_vector(7 downto 0);
	signal TEMP_18_mux_12 : std_logic_vector(7 downto 0);
	signal TEMP_18_mux_13 : std_logic_vector(7 downto 0);
	signal TEMP_18_mux_14 : std_logic_vector(7 downto 0);
	signal TEMP_18_mux_15 : std_logic_vector(7 downto 0);
	signal TEMP_19_res_0 : std_logic_vector(7 downto 0);
	signal TEMP_19_res_1 : std_logic_vector(7 downto 0);
	signal TEMP_19_res_2 : std_logic_vector(7 downto 0);
	signal TEMP_19_res_3 : std_logic_vector(7 downto 0);
	signal TEMP_19_res_4 : std_logic_vector(7 downto 0);
	signal TEMP_19_res_5 : std_logic_vector(7 downto 0);
	signal TEMP_19_res_6 : std_logic_vector(7 downto 0);
	signal TEMP_19_res_7 : std_logic_vector(7 downto 0);
	signal TEMP_20_res_0 : std_logic_vector(7 downto 0);
	signal TEMP_20_res_1 : std_logic_vector(7 downto 0);
	signal TEMP_20_res_2 : std_logic_vector(7 downto 0);
	signal TEMP_20_res_3 : std_logic_vector(7 downto 0);
	signal TEMP_21_res_0 : std_logic_vector(7 downto 0);
	signal TEMP_21_res_1 : std_logic_vector(7 downto 0);
	signal TEMP_22_mux_0 : std_logic_vector(7 downto 0);
	signal TEMP_22_mux_1 : std_logic_vector(7 downto 0);
	signal TEMP_22_mux_2 : std_logic_vector(7 downto 0);
	signal TEMP_22_mux_3 : std_logic_vector(7 downto 0);
	signal TEMP_22_mux_4 : std_logic_vector(7 downto 0);
	signal TEMP_22_mux_5 : std_logic_vector(7 downto 0);
	signal TEMP_22_mux_6 : std_logic_vector(7 downto 0);
	signal TEMP_22_mux_7 : std_logic_vector(7 downto 0);
	signal TEMP_22_mux_8 : std_logic_vector(7 downto 0);
	signal TEMP_22_mux_9 : std_logic_vector(7 downto 0);
	signal TEMP_22_mux_10 : std_logic_vector(7 downto 0);
	signal TEMP_22_mux_11 : std_logic_vector(7 downto 0);
	signal TEMP_22_mux_12 : std_logic_vector(7 downto 0);
	signal TEMP_22_mux_13 : std_logic_vector(7 downto 0);
	signal TEMP_22_mux_14 : std_logic_vector(7 downto 0);
	signal TEMP_22_mux_15 : std_logic_vector(7 downto 0);
	signal TEMP_23_res_0 : std_logic_vector(7 downto 0);
	signal TEMP_23_res_1 : std_logic_vector(7 downto 0);
	signal TEMP_23_res_2 : std_logic_vector(7 downto 0);
	signal TEMP_23_res_3 : std_logic_vector(7 downto 0);
	signal TEMP_23_res_4 : std_logic_vector(7 downto 0);
	signal TEMP_23_res_5 : std_logic_vector(7 downto 0);
	signal TEMP_23_res_6 : std_logic_vector(7 downto 0);
	signal TEMP_23_res_7 : std_logic_vector(7 downto 0);
	signal TEMP_24_res_0 : std_logic_vector(7 downto 0);
	signal TEMP_24_res_1 : std_logic_vector(7 downto 0);
	signal TEMP_24_res_2 : std_logic_vector(7 downto 0);
	signal TEMP_24_res_3 : std_logic_vector(7 downto 0);
	signal TEMP_25_res_0 : std_logic_vector(7 downto 0);
	signal TEMP_25_res_1 : std_logic_vector(7 downto 0);
	signal TEMP_26_mux_0 : std_logic_vector(7 downto 0);
	signal TEMP_26_mux_1 : std_logic_vector(7 downto 0);
	signal TEMP_26_mux_2 : std_logic_vector(7 downto 0);
	signal TEMP_26_mux_3 : std_logic_vector(7 downto 0);
	signal TEMP_26_mux_4 : std_logic_vector(7 downto 0);
	signal TEMP_26_mux_5 : std_logic_vector(7 downto 0);
	signal TEMP_26_mux_6 : std_logic_vector(7 downto 0);
	signal TEMP_26_mux_7 : std_logic_vector(7 downto 0);
	signal TEMP_26_mux_8 : std_logic_vector(7 downto 0);
	signal TEMP_26_mux_9 : std_logic_vector(7 downto 0);
	signal TEMP_26_mux_10 : std_logic_vector(7 downto 0);
	signal TEMP_26_mux_11 : std_logic_vector(7 downto 0);
	signal TEMP_26_mux_12 : std_logic_vector(7 downto 0);
	signal TEMP_26_mux_13 : std_logic_vector(7 downto 0);
	signal TEMP_26_mux_14 : std_logic_vector(7 downto 0);
	signal TEMP_26_mux_15 : std_logic_vector(7 downto 0);
	signal TEMP_27_res_0 : std_logic_vector(7 downto 0);
	signal TEMP_27_res_1 : std_logic_vector(7 downto 0);
	signal TEMP_27_res_2 : std_logic_vector(7 downto 0);
	signal TEMP_27_res_3 : std_logic_vector(7 downto 0);
	signal TEMP_27_res_4 : std_logic_vector(7 downto 0);
	signal TEMP_27_res_5 : std_logic_vector(7 downto 0);
	signal TEMP_27_res_6 : std_logic_vector(7 downto 0);
	signal TEMP_27_res_7 : std_logic_vector(7 downto 0);
	signal TEMP_28_res_0 : std_logic_vector(7 downto 0);
	signal TEMP_28_res_1 : std_logic_vector(7 downto 0);
	signal TEMP_28_res_2 : std_logic_vector(7 downto 0);
	signal TEMP_28_res_3 : std_logic_vector(7 downto 0);
	signal TEMP_29_res_0 : std_logic_vector(7 downto 0);
	signal TEMP_29_res_1 : std_logic_vector(7 downto 0);
	signal TEMP_30_mux_0 : std_logic_vector(7 downto 0);
	signal TEMP_30_mux_1 : std_logic_vector(7 downto 0);
	signal TEMP_30_mux_2 : std_logic_vector(7 downto 0);
	signal TEMP_30_mux_3 : std_logic_vector(7 downto 0);
	signal TEMP_30_mux_4 : std_logic_vector(7 downto 0);
	signal TEMP_30_mux_5 : std_logic_vector(7 downto 0);
	signal TEMP_30_mux_6 : std_logic_vector(7 downto 0);
	signal TEMP_30_mux_7 : std_logic_vector(7 downto 0);
	signal TEMP_30_mux_8 : std_logic_vector(7 downto 0);
	signal TEMP_30_mux_9 : std_logic_vector(7 downto 0);
	signal TEMP_30_mux_10 : std_logic_vector(7 downto 0);
	signal TEMP_30_mux_11 : std_logic_vector(7 downto 0);
	signal TEMP_30_mux_12 : std_logic_vector(7 downto 0);
	signal TEMP_30_mux_13 : std_logic_vector(7 downto 0);
	signal TEMP_30_mux_14 : std_logic_vector(7 downto 0);
	signal TEMP_30_mux_15 : std_logic_vector(7 downto 0);
	signal TEMP_31_res_0 : std_logic_vector(7 downto 0);
	signal TEMP_31_res_1 : std_logic_vector(7 downto 0);
	signal TEMP_31_res_2 : std_logic_vector(7 downto 0);
	signal TEMP_31_res_3 : std_logic_vector(7 downto 0);
	signal TEMP_31_res_4 : std_logic_vector(7 downto 0);
	signal TEMP_31_res_5 : std_logic_vector(7 downto 0);
	signal TEMP_31_res_6 : std_logic_vector(7 downto 0);
	signal TEMP_31_res_7 : std_logic_vector(7 downto 0);
	signal TEMP_32_res_0 : std_logic_vector(7 downto 0);
	signal TEMP_32_res_1 : std_logic_vector(7 downto 0);
	signal TEMP_32_res_2 : std_logic_vector(7 downto 0);
	signal TEMP_32_res_3 : std_logic_vector(7 downto 0);
	signal TEMP_33_res_0 : std_logic_vector(7 downto 0);
	signal TEMP_33_res_1 : std_logic_vector(7 downto 0);
	signal entry_waiting_for_port_valid_0 : std_logic_vector(7 downto 0);
	signal entry_waiting_for_port_valid_1 : std_logic_vector(7 downto 0);
	signal entry_waiting_for_port_valid_2 : std_logic_vector(7 downto 0);
	signal entry_waiting_for_port_valid_3 : std_logic_vector(7 downto 0);
	signal entry_waiting_for_port_valid_4 : std_logic_vector(7 downto 0);
	signal entry_waiting_for_port_valid_5 : std_logic_vector(7 downto 0);
	signal entry_waiting_for_port_valid_6 : std_logic_vector(7 downto 0);
	signal entry_waiting_for_port_valid_7 : std_logic_vector(7 downto 0);
	signal entry_waiting_for_port_valid_8 : std_logic_vector(7 downto 0);
	signal entry_waiting_for_port_valid_9 : std_logic_vector(7 downto 0);
	signal entry_waiting_for_port_valid_10 : std_logic_vector(7 downto 0);
	signal entry_waiting_for_port_valid_11 : std_logic_vector(7 downto 0);
	signal entry_waiting_for_port_valid_12 : std_logic_vector(7 downto 0);
	signal entry_waiting_for_port_valid_13 : std_logic_vector(7 downto 0);
	signal entry_waiting_for_port_valid_14 : std_logic_vector(7 downto 0);
	signal entry_waiting_for_port_valid_15 : std_logic_vector(7 downto 0);
	signal port_valid_vec : std_logic_vector(7 downto 0);
	signal TEMP_34_res_0 : std_logic_vector(7 downto 0);
	signal TEMP_34_res_1 : std_logic_vector(7 downto 0);
	signal TEMP_34_res_2 : std_logic_vector(7 downto 0);
	signal TEMP_34_res_3 : std_logic_vector(7 downto 0);
	signal TEMP_34_res_4 : std_logic_vector(7 downto 0);
	signal TEMP_34_res_5 : std_logic_vector(7 downto 0);
	signal TEMP_34_res_6 : std_logic_vector(7 downto 0);
	signal TEMP_34_res_7 : std_logic_vector(7 downto 0);
	signal TEMP_35_res_0 : std_logic_vector(7 downto 0);
	signal TEMP_35_res_1 : std_logic_vector(7 downto 0);
	signal TEMP_35_res_2 : std_logic_vector(7 downto 0);
	signal TEMP_35_res_3 : std_logic_vector(7 downto 0);
	signal TEMP_36_res_0 : std_logic_vector(7 downto 0);
	signal TEMP_36_res_1 : std_logic_vector(7 downto 0);
	signal entry_port_transfer_0 : std_logic_vector(7 downto 0);
	signal entry_port_transfer_1 : std_logic_vector(7 downto 0);
	signal entry_port_transfer_2 : std_logic_vector(7 downto 0);
	signal entry_port_transfer_3 : std_logic_vector(7 downto 0);
	signal entry_port_transfer_4 : std_logic_vector(7 downto 0);
	signal entry_port_transfer_5 : std_logic_vector(7 downto 0);
	signal entry_port_transfer_6 : std_logic_vector(7 downto 0);
	signal entry_port_transfer_7 : std_logic_vector(7 downto 0);
	signal entry_port_transfer_8 : std_logic_vector(7 downto 0);
	signal entry_port_transfer_9 : std_logic_vector(7 downto 0);
	signal entry_port_transfer_10 : std_logic_vector(7 downto 0);
	signal entry_port_transfer_11 : std_logic_vector(7 downto 0);
	signal entry_port_transfer_12 : std_logic_vector(7 downto 0);
	signal entry_port_transfer_13 : std_logic_vector(7 downto 0);
	signal entry_port_transfer_14 : std_logic_vector(7 downto 0);
	signal entry_port_transfer_15 : std_logic_vector(7 downto 0);
	signal TEMP_37_res : std_logic_vector(3 downto 0);
	signal TEMP_38_res : std_logic_vector(1 downto 0);
	signal TEMP_39_res : std_logic_vector(3 downto 0);
	signal TEMP_40_res : std_logic_vector(1 downto 0);
	signal TEMP_41_res : std_logic_vector(3 downto 0);
	signal TEMP_42_res : std_logic_vector(1 downto 0);
	signal TEMP_43_res : std_logic_vector(3 downto 0);
	signal TEMP_44_res : std_logic_vector(1 downto 0);
	signal TEMP_45_res : std_logic_vector(3 downto 0);
	signal TEMP_46_res : std_logic_vector(1 downto 0);
	signal TEMP_47_res : std_logic_vector(3 downto 0);
	signal TEMP_48_res : std_logic_vector(1 downto 0);
	signal TEMP_49_res : std_logic_vector(3 downto 0);
	signal TEMP_50_res : std_logic_vector(1 downto 0);
	signal TEMP_51_res : std_logic_vector(3 downto 0);
	signal TEMP_52_res : std_logic_vector(1 downto 0);
	signal TEMP_53_res : std_logic_vector(3 downto 0);
	signal TEMP_54_res : std_logic_vector(1 downto 0);
	signal TEMP_55_res : std_logic_vector(3 downto 0);
	signal TEMP_56_res : std_logic_vector(1 downto 0);
	signal TEMP_57_res : std_logic_vector(3 downto 0);
	signal TEMP_58_res : std_logic_vector(1 downto 0);
	signal TEMP_59_res : std_logic_vector(3 downto 0);
	signal TEMP_60_res : std_logic_vector(1 downto 0);
	signal TEMP_61_res : std_logic_vector(3 downto 0);
	signal TEMP_62_res : std_logic_vector(1 downto 0);
	signal TEMP_63_res : std_logic_vector(3 downto 0);
	signal TEMP_64_res : std_logic_vector(1 downto 0);
	signal TEMP_65_res : std_logic_vector(3 downto 0);
	signal TEMP_66_res : std_logic_vector(1 downto 0);
	signal TEMP_67_res : std_logic_vector(3 downto 0);
	signal TEMP_68_res : std_logic_vector(1 downto 0);
begin
	-- Bits To One-Hot Begin
	-- BitsToOH(entry_port_idx_oh_0, entry_port_idx_0)
	entry_port_idx_oh_0(0) <= '1' when entry_port_idx_0_i = "000" else '0';
	entry_port_idx_oh_0(1) <= '1' when entry_port_idx_0_i = "001" else '0';
	entry_port_idx_oh_0(2) <= '1' when entry_port_idx_0_i = "010" else '0';
	entry_port_idx_oh_0(3) <= '1' when entry_port_idx_0_i = "011" else '0';
	entry_port_idx_oh_0(4) <= '1' when entry_port_idx_0_i = "100" else '0';
	entry_port_idx_oh_0(5) <= '1' when entry_port_idx_0_i = "101" else '0';
	entry_port_idx_oh_0(6) <= '1' when entry_port_idx_0_i = "110" else '0';
	entry_port_idx_oh_0(7) <= '1' when entry_port_idx_0_i = "111" else '0';
	-- Bits To One-Hot End

	-- Bits To One-Hot Begin
	-- BitsToOH(entry_port_idx_oh_1, entry_port_idx_1)
	entry_port_idx_oh_1(0) <= '1' when entry_port_idx_1_i = "000" else '0';
	entry_port_idx_oh_1(1) <= '1' when entry_port_idx_1_i = "001" else '0';
	entry_port_idx_oh_1(2) <= '1' when entry_port_idx_1_i = "010" else '0';
	entry_port_idx_oh_1(3) <= '1' when entry_port_idx_1_i = "011" else '0';
	entry_port_idx_oh_1(4) <= '1' when entry_port_idx_1_i = "100" else '0';
	entry_port_idx_oh_1(5) <= '1' when entry_port_idx_1_i = "101" else '0';
	entry_port_idx_oh_1(6) <= '1' when entry_port_idx_1_i = "110" else '0';
	entry_port_idx_oh_1(7) <= '1' when entry_port_idx_1_i = "111" else '0';
	-- Bits To One-Hot End

	-- Bits To One-Hot Begin
	-- BitsToOH(entry_port_idx_oh_2, entry_port_idx_2)
	entry_port_idx_oh_2(0) <= '1' when entry_port_idx_2_i = "000" else '0';
	entry_port_idx_oh_2(1) <= '1' when entry_port_idx_2_i = "001" else '0';
	entry_port_idx_oh_2(2) <= '1' when entry_port_idx_2_i = "010" else '0';
	entry_port_idx_oh_2(3) <= '1' when entry_port_idx_2_i = "011" else '0';
	entry_port_idx_oh_2(4) <= '1' when entry_port_idx_2_i = "100" else '0';
	entry_port_idx_oh_2(5) <= '1' when entry_port_idx_2_i = "101" else '0';
	entry_port_idx_oh_2(6) <= '1' when entry_port_idx_2_i = "110" else '0';
	entry_port_idx_oh_2(7) <= '1' when entry_port_idx_2_i = "111" else '0';
	-- Bits To One-Hot End

	-- Bits To One-Hot Begin
	-- BitsToOH(entry_port_idx_oh_3, entry_port_idx_3)
	entry_port_idx_oh_3(0) <= '1' when entry_port_idx_3_i = "000" else '0';
	entry_port_idx_oh_3(1) <= '1' when entry_port_idx_3_i = "001" else '0';
	entry_port_idx_oh_3(2) <= '1' when entry_port_idx_3_i = "010" else '0';
	entry_port_idx_oh_3(3) <= '1' when entry_port_idx_3_i = "011" else '0';
	entry_port_idx_oh_3(4) <= '1' when entry_port_idx_3_i = "100" else '0';
	entry_port_idx_oh_3(5) <= '1' when entry_port_idx_3_i = "101" else '0';
	entry_port_idx_oh_3(6) <= '1' when entry_port_idx_3_i = "110" else '0';
	entry_port_idx_oh_3(7) <= '1' when entry_port_idx_3_i = "111" else '0';
	-- Bits To One-Hot End

	-- Bits To One-Hot Begin
	-- BitsToOH(entry_port_idx_oh_4, entry_port_idx_4)
	entry_port_idx_oh_4(0) <= '1' when entry_port_idx_4_i = "000" else '0';
	entry_port_idx_oh_4(1) <= '1' when entry_port_idx_4_i = "001" else '0';
	entry_port_idx_oh_4(2) <= '1' when entry_port_idx_4_i = "010" else '0';
	entry_port_idx_oh_4(3) <= '1' when entry_port_idx_4_i = "011" else '0';
	entry_port_idx_oh_4(4) <= '1' when entry_port_idx_4_i = "100" else '0';
	entry_port_idx_oh_4(5) <= '1' when entry_port_idx_4_i = "101" else '0';
	entry_port_idx_oh_4(6) <= '1' when entry_port_idx_4_i = "110" else '0';
	entry_port_idx_oh_4(7) <= '1' when entry_port_idx_4_i = "111" else '0';
	-- Bits To One-Hot End

	-- Bits To One-Hot Begin
	-- BitsToOH(entry_port_idx_oh_5, entry_port_idx_5)
	entry_port_idx_oh_5(0) <= '1' when entry_port_idx_5_i = "000" else '0';
	entry_port_idx_oh_5(1) <= '1' when entry_port_idx_5_i = "001" else '0';
	entry_port_idx_oh_5(2) <= '1' when entry_port_idx_5_i = "010" else '0';
	entry_port_idx_oh_5(3) <= '1' when entry_port_idx_5_i = "011" else '0';
	entry_port_idx_oh_5(4) <= '1' when entry_port_idx_5_i = "100" else '0';
	entry_port_idx_oh_5(5) <= '1' when entry_port_idx_5_i = "101" else '0';
	entry_port_idx_oh_5(6) <= '1' when entry_port_idx_5_i = "110" else '0';
	entry_port_idx_oh_5(7) <= '1' when entry_port_idx_5_i = "111" else '0';
	-- Bits To One-Hot End

	-- Bits To One-Hot Begin
	-- BitsToOH(entry_port_idx_oh_6, entry_port_idx_6)
	entry_port_idx_oh_6(0) <= '1' when entry_port_idx_6_i = "000" else '0';
	entry_port_idx_oh_6(1) <= '1' when entry_port_idx_6_i = "001" else '0';
	entry_port_idx_oh_6(2) <= '1' when entry_port_idx_6_i = "010" else '0';
	entry_port_idx_oh_6(3) <= '1' when entry_port_idx_6_i = "011" else '0';
	entry_port_idx_oh_6(4) <= '1' when entry_port_idx_6_i = "100" else '0';
	entry_port_idx_oh_6(5) <= '1' when entry_port_idx_6_i = "101" else '0';
	entry_port_idx_oh_6(6) <= '1' when entry_port_idx_6_i = "110" else '0';
	entry_port_idx_oh_6(7) <= '1' when entry_port_idx_6_i = "111" else '0';
	-- Bits To One-Hot End

	-- Bits To One-Hot Begin
	-- BitsToOH(entry_port_idx_oh_7, entry_port_idx_7)
	entry_port_idx_oh_7(0) <= '1' when entry_port_idx_7_i = "000" else '0';
	entry_port_idx_oh_7(1) <= '1' when entry_port_idx_7_i = "001" else '0';
	entry_port_idx_oh_7(2) <= '1' when entry_port_idx_7_i = "010" else '0';
	entry_port_idx_oh_7(3) <= '1' when entry_port_idx_7_i = "011" else '0';
	entry_port_idx_oh_7(4) <= '1' when entry_port_idx_7_i = "100" else '0';
	entry_port_idx_oh_7(5) <= '1' when entry_port_idx_7_i = "101" else '0';
	entry_port_idx_oh_7(6) <= '1' when entry_port_idx_7_i = "110" else '0';
	entry_port_idx_oh_7(7) <= '1' when entry_port_idx_7_i = "111" else '0';
	-- Bits To One-Hot End

	-- Bits To One-Hot Begin
	-- BitsToOH(entry_port_idx_oh_8, entry_port_idx_8)
	entry_port_idx_oh_8(0) <= '1' when entry_port_idx_8_i = "000" else '0';
	entry_port_idx_oh_8(1) <= '1' when entry_port_idx_8_i = "001" else '0';
	entry_port_idx_oh_8(2) <= '1' when entry_port_idx_8_i = "010" else '0';
	entry_port_idx_oh_8(3) <= '1' when entry_port_idx_8_i = "011" else '0';
	entry_port_idx_oh_8(4) <= '1' when entry_port_idx_8_i = "100" else '0';
	entry_port_idx_oh_8(5) <= '1' when entry_port_idx_8_i = "101" else '0';
	entry_port_idx_oh_8(6) <= '1' when entry_port_idx_8_i = "110" else '0';
	entry_port_idx_oh_8(7) <= '1' when entry_port_idx_8_i = "111" else '0';
	-- Bits To One-Hot End

	-- Bits To One-Hot Begin
	-- BitsToOH(entry_port_idx_oh_9, entry_port_idx_9)
	entry_port_idx_oh_9(0) <= '1' when entry_port_idx_9_i = "000" else '0';
	entry_port_idx_oh_9(1) <= '1' when entry_port_idx_9_i = "001" else '0';
	entry_port_idx_oh_9(2) <= '1' when entry_port_idx_9_i = "010" else '0';
	entry_port_idx_oh_9(3) <= '1' when entry_port_idx_9_i = "011" else '0';
	entry_port_idx_oh_9(4) <= '1' when entry_port_idx_9_i = "100" else '0';
	entry_port_idx_oh_9(5) <= '1' when entry_port_idx_9_i = "101" else '0';
	entry_port_idx_oh_9(6) <= '1' when entry_port_idx_9_i = "110" else '0';
	entry_port_idx_oh_9(7) <= '1' when entry_port_idx_9_i = "111" else '0';
	-- Bits To One-Hot End

	-- Bits To One-Hot Begin
	-- BitsToOH(entry_port_idx_oh_10, entry_port_idx_10)
	entry_port_idx_oh_10(0) <= '1' when entry_port_idx_10_i = "000" else '0';
	entry_port_idx_oh_10(1) <= '1' when entry_port_idx_10_i = "001" else '0';
	entry_port_idx_oh_10(2) <= '1' when entry_port_idx_10_i = "010" else '0';
	entry_port_idx_oh_10(3) <= '1' when entry_port_idx_10_i = "011" else '0';
	entry_port_idx_oh_10(4) <= '1' when entry_port_idx_10_i = "100" else '0';
	entry_port_idx_oh_10(5) <= '1' when entry_port_idx_10_i = "101" else '0';
	entry_port_idx_oh_10(6) <= '1' when entry_port_idx_10_i = "110" else '0';
	entry_port_idx_oh_10(7) <= '1' when entry_port_idx_10_i = "111" else '0';
	-- Bits To One-Hot End

	-- Bits To One-Hot Begin
	-- BitsToOH(entry_port_idx_oh_11, entry_port_idx_11)
	entry_port_idx_oh_11(0) <= '1' when entry_port_idx_11_i = "000" else '0';
	entry_port_idx_oh_11(1) <= '1' when entry_port_idx_11_i = "001" else '0';
	entry_port_idx_oh_11(2) <= '1' when entry_port_idx_11_i = "010" else '0';
	entry_port_idx_oh_11(3) <= '1' when entry_port_idx_11_i = "011" else '0';
	entry_port_idx_oh_11(4) <= '1' when entry_port_idx_11_i = "100" else '0';
	entry_port_idx_oh_11(5) <= '1' when entry_port_idx_11_i = "101" else '0';
	entry_port_idx_oh_11(6) <= '1' when entry_port_idx_11_i = "110" else '0';
	entry_port_idx_oh_11(7) <= '1' when entry_port_idx_11_i = "111" else '0';
	-- Bits To One-Hot End

	-- Bits To One-Hot Begin
	-- BitsToOH(entry_port_idx_oh_12, entry_port_idx_12)
	entry_port_idx_oh_12(0) <= '1' when entry_port_idx_12_i = "000" else '0';
	entry_port_idx_oh_12(1) <= '1' when entry_port_idx_12_i = "001" else '0';
	entry_port_idx_oh_12(2) <= '1' when entry_port_idx_12_i = "010" else '0';
	entry_port_idx_oh_12(3) <= '1' when entry_port_idx_12_i = "011" else '0';
	entry_port_idx_oh_12(4) <= '1' when entry_port_idx_12_i = "100" else '0';
	entry_port_idx_oh_12(5) <= '1' when entry_port_idx_12_i = "101" else '0';
	entry_port_idx_oh_12(6) <= '1' when entry_port_idx_12_i = "110" else '0';
	entry_port_idx_oh_12(7) <= '1' when entry_port_idx_12_i = "111" else '0';
	-- Bits To One-Hot End

	-- Bits To One-Hot Begin
	-- BitsToOH(entry_port_idx_oh_13, entry_port_idx_13)
	entry_port_idx_oh_13(0) <= '1' when entry_port_idx_13_i = "000" else '0';
	entry_port_idx_oh_13(1) <= '1' when entry_port_idx_13_i = "001" else '0';
	entry_port_idx_oh_13(2) <= '1' when entry_port_idx_13_i = "010" else '0';
	entry_port_idx_oh_13(3) <= '1' when entry_port_idx_13_i = "011" else '0';
	entry_port_idx_oh_13(4) <= '1' when entry_port_idx_13_i = "100" else '0';
	entry_port_idx_oh_13(5) <= '1' when entry_port_idx_13_i = "101" else '0';
	entry_port_idx_oh_13(6) <= '1' when entry_port_idx_13_i = "110" else '0';
	entry_port_idx_oh_13(7) <= '1' when entry_port_idx_13_i = "111" else '0';
	-- Bits To One-Hot End

	-- Bits To One-Hot Begin
	-- BitsToOH(entry_port_idx_oh_14, entry_port_idx_14)
	entry_port_idx_oh_14(0) <= '1' when entry_port_idx_14_i = "000" else '0';
	entry_port_idx_oh_14(1) <= '1' when entry_port_idx_14_i = "001" else '0';
	entry_port_idx_oh_14(2) <= '1' when entry_port_idx_14_i = "010" else '0';
	entry_port_idx_oh_14(3) <= '1' when entry_port_idx_14_i = "011" else '0';
	entry_port_idx_oh_14(4) <= '1' when entry_port_idx_14_i = "100" else '0';
	entry_port_idx_oh_14(5) <= '1' when entry_port_idx_14_i = "101" else '0';
	entry_port_idx_oh_14(6) <= '1' when entry_port_idx_14_i = "110" else '0';
	entry_port_idx_oh_14(7) <= '1' when entry_port_idx_14_i = "111" else '0';
	-- Bits To One-Hot End

	-- Bits To One-Hot Begin
	-- BitsToOH(entry_port_idx_oh_15, entry_port_idx_15)
	entry_port_idx_oh_15(0) <= '1' when entry_port_idx_15_i = "000" else '0';
	entry_port_idx_oh_15(1) <= '1' when entry_port_idx_15_i = "001" else '0';
	entry_port_idx_oh_15(2) <= '1' when entry_port_idx_15_i = "010" else '0';
	entry_port_idx_oh_15(3) <= '1' when entry_port_idx_15_i = "011" else '0';
	entry_port_idx_oh_15(4) <= '1' when entry_port_idx_15_i = "100" else '0';
	entry_port_idx_oh_15(5) <= '1' when entry_port_idx_15_i = "101" else '0';
	entry_port_idx_oh_15(6) <= '1' when entry_port_idx_15_i = "110" else '0';
	entry_port_idx_oh_15(7) <= '1' when entry_port_idx_15_i = "111" else '0';
	-- Bits To One-Hot End

	entry_allocated_for_port_0 <= entry_port_idx_oh_0 when entry_alloc_0_i else "00000000";
	entry_allocated_for_port_1 <= entry_port_idx_oh_1 when entry_alloc_1_i else "00000000";
	entry_allocated_for_port_2 <= entry_port_idx_oh_2 when entry_alloc_2_i else "00000000";
	entry_allocated_for_port_3 <= entry_port_idx_oh_3 when entry_alloc_3_i else "00000000";
	entry_allocated_for_port_4 <= entry_port_idx_oh_4 when entry_alloc_4_i else "00000000";
	entry_allocated_for_port_5 <= entry_port_idx_oh_5 when entry_alloc_5_i else "00000000";
	entry_allocated_for_port_6 <= entry_port_idx_oh_6 when entry_alloc_6_i else "00000000";
	entry_allocated_for_port_7 <= entry_port_idx_oh_7 when entry_alloc_7_i else "00000000";
	entry_allocated_for_port_8 <= entry_port_idx_oh_8 when entry_alloc_8_i else "00000000";
	entry_allocated_for_port_9 <= entry_port_idx_oh_9 when entry_alloc_9_i else "00000000";
	entry_allocated_for_port_10 <= entry_port_idx_oh_10 when entry_alloc_10_i else "00000000";
	entry_allocated_for_port_11 <= entry_port_idx_oh_11 when entry_alloc_11_i else "00000000";
	entry_allocated_for_port_12 <= entry_port_idx_oh_12 when entry_alloc_12_i else "00000000";
	entry_allocated_for_port_13 <= entry_port_idx_oh_13 when entry_alloc_13_i else "00000000";
	entry_allocated_for_port_14 <= entry_port_idx_oh_14 when entry_alloc_14_i else "00000000";
	entry_allocated_for_port_15 <= entry_port_idx_oh_15 when entry_alloc_15_i else "00000000";
	-- Priority Masking Begin
	-- CyclicPriorityMask(oldest_entry_allocated_per_port, entry_allocated_for_port, queue_head_oh)
	TEMP_1_double_in_0(0) <= entry_allocated_for_port_0(0);
	TEMP_1_double_in_0(16) <= entry_allocated_for_port_0(0);
	TEMP_1_double_in_0(1) <= entry_allocated_for_port_1(0);
	TEMP_1_double_in_0(17) <= entry_allocated_for_port_1(0);
	TEMP_1_double_in_0(2) <= entry_allocated_for_port_2(0);
	TEMP_1_double_in_0(18) <= entry_allocated_for_port_2(0);
	TEMP_1_double_in_0(3) <= entry_allocated_for_port_3(0);
	TEMP_1_double_in_0(19) <= entry_allocated_for_port_3(0);
	TEMP_1_double_in_0(4) <= entry_allocated_for_port_4(0);
	TEMP_1_double_in_0(20) <= entry_allocated_for_port_4(0);
	TEMP_1_double_in_0(5) <= entry_allocated_for_port_5(0);
	TEMP_1_double_in_0(21) <= entry_allocated_for_port_5(0);
	TEMP_1_double_in_0(6) <= entry_allocated_for_port_6(0);
	TEMP_1_double_in_0(22) <= entry_allocated_for_port_6(0);
	TEMP_1_double_in_0(7) <= entry_allocated_for_port_7(0);
	TEMP_1_double_in_0(23) <= entry_allocated_for_port_7(0);
	TEMP_1_double_in_0(8) <= entry_allocated_for_port_8(0);
	TEMP_1_double_in_0(24) <= entry_allocated_for_port_8(0);
	TEMP_1_double_in_0(9) <= entry_allocated_for_port_9(0);
	TEMP_1_double_in_0(25) <= entry_allocated_for_port_9(0);
	TEMP_1_double_in_0(10) <= entry_allocated_for_port_10(0);
	TEMP_1_double_in_0(26) <= entry_allocated_for_port_10(0);
	TEMP_1_double_in_0(11) <= entry_allocated_for_port_11(0);
	TEMP_1_double_in_0(27) <= entry_allocated_for_port_11(0);
	TEMP_1_double_in_0(12) <= entry_allocated_for_port_12(0);
	TEMP_1_double_in_0(28) <= entry_allocated_for_port_12(0);
	TEMP_1_double_in_0(13) <= entry_allocated_for_port_13(0);
	TEMP_1_double_in_0(29) <= entry_allocated_for_port_13(0);
	TEMP_1_double_in_0(14) <= entry_allocated_for_port_14(0);
	TEMP_1_double_in_0(30) <= entry_allocated_for_port_14(0);
	TEMP_1_double_in_0(15) <= entry_allocated_for_port_15(0);
	TEMP_1_double_in_0(31) <= entry_allocated_for_port_15(0);
	TEMP_1_double_out_0 <= TEMP_1_double_in_0 and not std_logic_vector( unsigned( TEMP_1_double_in_0 ) - unsigned( "0000000000000000" & queue_head_oh_i ) );
	oldest_entry_allocated_per_port_0(0) <= TEMP_1_double_out_0(0) or TEMP_1_double_out_0(16);
	oldest_entry_allocated_per_port_1(0) <= TEMP_1_double_out_0(1) or TEMP_1_double_out_0(17);
	oldest_entry_allocated_per_port_2(0) <= TEMP_1_double_out_0(2) or TEMP_1_double_out_0(18);
	oldest_entry_allocated_per_port_3(0) <= TEMP_1_double_out_0(3) or TEMP_1_double_out_0(19);
	oldest_entry_allocated_per_port_4(0) <= TEMP_1_double_out_0(4) or TEMP_1_double_out_0(20);
	oldest_entry_allocated_per_port_5(0) <= TEMP_1_double_out_0(5) or TEMP_1_double_out_0(21);
	oldest_entry_allocated_per_port_6(0) <= TEMP_1_double_out_0(6) or TEMP_1_double_out_0(22);
	oldest_entry_allocated_per_port_7(0) <= TEMP_1_double_out_0(7) or TEMP_1_double_out_0(23);
	oldest_entry_allocated_per_port_8(0) <= TEMP_1_double_out_0(8) or TEMP_1_double_out_0(24);
	oldest_entry_allocated_per_port_9(0) <= TEMP_1_double_out_0(9) or TEMP_1_double_out_0(25);
	oldest_entry_allocated_per_port_10(0) <= TEMP_1_double_out_0(10) or TEMP_1_double_out_0(26);
	oldest_entry_allocated_per_port_11(0) <= TEMP_1_double_out_0(11) or TEMP_1_double_out_0(27);
	oldest_entry_allocated_per_port_12(0) <= TEMP_1_double_out_0(12) or TEMP_1_double_out_0(28);
	oldest_entry_allocated_per_port_13(0) <= TEMP_1_double_out_0(13) or TEMP_1_double_out_0(29);
	oldest_entry_allocated_per_port_14(0) <= TEMP_1_double_out_0(14) or TEMP_1_double_out_0(30);
	oldest_entry_allocated_per_port_15(0) <= TEMP_1_double_out_0(15) or TEMP_1_double_out_0(31);
	TEMP_1_double_in_1(0) <= entry_allocated_for_port_0(1);
	TEMP_1_double_in_1(16) <= entry_allocated_for_port_0(1);
	TEMP_1_double_in_1(1) <= entry_allocated_for_port_1(1);
	TEMP_1_double_in_1(17) <= entry_allocated_for_port_1(1);
	TEMP_1_double_in_1(2) <= entry_allocated_for_port_2(1);
	TEMP_1_double_in_1(18) <= entry_allocated_for_port_2(1);
	TEMP_1_double_in_1(3) <= entry_allocated_for_port_3(1);
	TEMP_1_double_in_1(19) <= entry_allocated_for_port_3(1);
	TEMP_1_double_in_1(4) <= entry_allocated_for_port_4(1);
	TEMP_1_double_in_1(20) <= entry_allocated_for_port_4(1);
	TEMP_1_double_in_1(5) <= entry_allocated_for_port_5(1);
	TEMP_1_double_in_1(21) <= entry_allocated_for_port_5(1);
	TEMP_1_double_in_1(6) <= entry_allocated_for_port_6(1);
	TEMP_1_double_in_1(22) <= entry_allocated_for_port_6(1);
	TEMP_1_double_in_1(7) <= entry_allocated_for_port_7(1);
	TEMP_1_double_in_1(23) <= entry_allocated_for_port_7(1);
	TEMP_1_double_in_1(8) <= entry_allocated_for_port_8(1);
	TEMP_1_double_in_1(24) <= entry_allocated_for_port_8(1);
	TEMP_1_double_in_1(9) <= entry_allocated_for_port_9(1);
	TEMP_1_double_in_1(25) <= entry_allocated_for_port_9(1);
	TEMP_1_double_in_1(10) <= entry_allocated_for_port_10(1);
	TEMP_1_double_in_1(26) <= entry_allocated_for_port_10(1);
	TEMP_1_double_in_1(11) <= entry_allocated_for_port_11(1);
	TEMP_1_double_in_1(27) <= entry_allocated_for_port_11(1);
	TEMP_1_double_in_1(12) <= entry_allocated_for_port_12(1);
	TEMP_1_double_in_1(28) <= entry_allocated_for_port_12(1);
	TEMP_1_double_in_1(13) <= entry_allocated_for_port_13(1);
	TEMP_1_double_in_1(29) <= entry_allocated_for_port_13(1);
	TEMP_1_double_in_1(14) <= entry_allocated_for_port_14(1);
	TEMP_1_double_in_1(30) <= entry_allocated_for_port_14(1);
	TEMP_1_double_in_1(15) <= entry_allocated_for_port_15(1);
	TEMP_1_double_in_1(31) <= entry_allocated_for_port_15(1);
	TEMP_1_double_out_1 <= TEMP_1_double_in_1 and not std_logic_vector( unsigned( TEMP_1_double_in_1 ) - unsigned( "0000000000000000" & queue_head_oh_i ) );
	oldest_entry_allocated_per_port_0(1) <= TEMP_1_double_out_1(0) or TEMP_1_double_out_1(16);
	oldest_entry_allocated_per_port_1(1) <= TEMP_1_double_out_1(1) or TEMP_1_double_out_1(17);
	oldest_entry_allocated_per_port_2(1) <= TEMP_1_double_out_1(2) or TEMP_1_double_out_1(18);
	oldest_entry_allocated_per_port_3(1) <= TEMP_1_double_out_1(3) or TEMP_1_double_out_1(19);
	oldest_entry_allocated_per_port_4(1) <= TEMP_1_double_out_1(4) or TEMP_1_double_out_1(20);
	oldest_entry_allocated_per_port_5(1) <= TEMP_1_double_out_1(5) or TEMP_1_double_out_1(21);
	oldest_entry_allocated_per_port_6(1) <= TEMP_1_double_out_1(6) or TEMP_1_double_out_1(22);
	oldest_entry_allocated_per_port_7(1) <= TEMP_1_double_out_1(7) or TEMP_1_double_out_1(23);
	oldest_entry_allocated_per_port_8(1) <= TEMP_1_double_out_1(8) or TEMP_1_double_out_1(24);
	oldest_entry_allocated_per_port_9(1) <= TEMP_1_double_out_1(9) or TEMP_1_double_out_1(25);
	oldest_entry_allocated_per_port_10(1) <= TEMP_1_double_out_1(10) or TEMP_1_double_out_1(26);
	oldest_entry_allocated_per_port_11(1) <= TEMP_1_double_out_1(11) or TEMP_1_double_out_1(27);
	oldest_entry_allocated_per_port_12(1) <= TEMP_1_double_out_1(12) or TEMP_1_double_out_1(28);
	oldest_entry_allocated_per_port_13(1) <= TEMP_1_double_out_1(13) or TEMP_1_double_out_1(29);
	oldest_entry_allocated_per_port_14(1) <= TEMP_1_double_out_1(14) or TEMP_1_double_out_1(30);
	oldest_entry_allocated_per_port_15(1) <= TEMP_1_double_out_1(15) or TEMP_1_double_out_1(31);
	TEMP_1_double_in_2(0) <= entry_allocated_for_port_0(2);
	TEMP_1_double_in_2(16) <= entry_allocated_for_port_0(2);
	TEMP_1_double_in_2(1) <= entry_allocated_for_port_1(2);
	TEMP_1_double_in_2(17) <= entry_allocated_for_port_1(2);
	TEMP_1_double_in_2(2) <= entry_allocated_for_port_2(2);
	TEMP_1_double_in_2(18) <= entry_allocated_for_port_2(2);
	TEMP_1_double_in_2(3) <= entry_allocated_for_port_3(2);
	TEMP_1_double_in_2(19) <= entry_allocated_for_port_3(2);
	TEMP_1_double_in_2(4) <= entry_allocated_for_port_4(2);
	TEMP_1_double_in_2(20) <= entry_allocated_for_port_4(2);
	TEMP_1_double_in_2(5) <= entry_allocated_for_port_5(2);
	TEMP_1_double_in_2(21) <= entry_allocated_for_port_5(2);
	TEMP_1_double_in_2(6) <= entry_allocated_for_port_6(2);
	TEMP_1_double_in_2(22) <= entry_allocated_for_port_6(2);
	TEMP_1_double_in_2(7) <= entry_allocated_for_port_7(2);
	TEMP_1_double_in_2(23) <= entry_allocated_for_port_7(2);
	TEMP_1_double_in_2(8) <= entry_allocated_for_port_8(2);
	TEMP_1_double_in_2(24) <= entry_allocated_for_port_8(2);
	TEMP_1_double_in_2(9) <= entry_allocated_for_port_9(2);
	TEMP_1_double_in_2(25) <= entry_allocated_for_port_9(2);
	TEMP_1_double_in_2(10) <= entry_allocated_for_port_10(2);
	TEMP_1_double_in_2(26) <= entry_allocated_for_port_10(2);
	TEMP_1_double_in_2(11) <= entry_allocated_for_port_11(2);
	TEMP_1_double_in_2(27) <= entry_allocated_for_port_11(2);
	TEMP_1_double_in_2(12) <= entry_allocated_for_port_12(2);
	TEMP_1_double_in_2(28) <= entry_allocated_for_port_12(2);
	TEMP_1_double_in_2(13) <= entry_allocated_for_port_13(2);
	TEMP_1_double_in_2(29) <= entry_allocated_for_port_13(2);
	TEMP_1_double_in_2(14) <= entry_allocated_for_port_14(2);
	TEMP_1_double_in_2(30) <= entry_allocated_for_port_14(2);
	TEMP_1_double_in_2(15) <= entry_allocated_for_port_15(2);
	TEMP_1_double_in_2(31) <= entry_allocated_for_port_15(2);
	TEMP_1_double_out_2 <= TEMP_1_double_in_2 and not std_logic_vector( unsigned( TEMP_1_double_in_2 ) - unsigned( "0000000000000000" & queue_head_oh_i ) );
	oldest_entry_allocated_per_port_0(2) <= TEMP_1_double_out_2(0) or TEMP_1_double_out_2(16);
	oldest_entry_allocated_per_port_1(2) <= TEMP_1_double_out_2(1) or TEMP_1_double_out_2(17);
	oldest_entry_allocated_per_port_2(2) <= TEMP_1_double_out_2(2) or TEMP_1_double_out_2(18);
	oldest_entry_allocated_per_port_3(2) <= TEMP_1_double_out_2(3) or TEMP_1_double_out_2(19);
	oldest_entry_allocated_per_port_4(2) <= TEMP_1_double_out_2(4) or TEMP_1_double_out_2(20);
	oldest_entry_allocated_per_port_5(2) <= TEMP_1_double_out_2(5) or TEMP_1_double_out_2(21);
	oldest_entry_allocated_per_port_6(2) <= TEMP_1_double_out_2(6) or TEMP_1_double_out_2(22);
	oldest_entry_allocated_per_port_7(2) <= TEMP_1_double_out_2(7) or TEMP_1_double_out_2(23);
	oldest_entry_allocated_per_port_8(2) <= TEMP_1_double_out_2(8) or TEMP_1_double_out_2(24);
	oldest_entry_allocated_per_port_9(2) <= TEMP_1_double_out_2(9) or TEMP_1_double_out_2(25);
	oldest_entry_allocated_per_port_10(2) <= TEMP_1_double_out_2(10) or TEMP_1_double_out_2(26);
	oldest_entry_allocated_per_port_11(2) <= TEMP_1_double_out_2(11) or TEMP_1_double_out_2(27);
	oldest_entry_allocated_per_port_12(2) <= TEMP_1_double_out_2(12) or TEMP_1_double_out_2(28);
	oldest_entry_allocated_per_port_13(2) <= TEMP_1_double_out_2(13) or TEMP_1_double_out_2(29);
	oldest_entry_allocated_per_port_14(2) <= TEMP_1_double_out_2(14) or TEMP_1_double_out_2(30);
	oldest_entry_allocated_per_port_15(2) <= TEMP_1_double_out_2(15) or TEMP_1_double_out_2(31);
	TEMP_1_double_in_3(0) <= entry_allocated_for_port_0(3);
	TEMP_1_double_in_3(16) <= entry_allocated_for_port_0(3);
	TEMP_1_double_in_3(1) <= entry_allocated_for_port_1(3);
	TEMP_1_double_in_3(17) <= entry_allocated_for_port_1(3);
	TEMP_1_double_in_3(2) <= entry_allocated_for_port_2(3);
	TEMP_1_double_in_3(18) <= entry_allocated_for_port_2(3);
	TEMP_1_double_in_3(3) <= entry_allocated_for_port_3(3);
	TEMP_1_double_in_3(19) <= entry_allocated_for_port_3(3);
	TEMP_1_double_in_3(4) <= entry_allocated_for_port_4(3);
	TEMP_1_double_in_3(20) <= entry_allocated_for_port_4(3);
	TEMP_1_double_in_3(5) <= entry_allocated_for_port_5(3);
	TEMP_1_double_in_3(21) <= entry_allocated_for_port_5(3);
	TEMP_1_double_in_3(6) <= entry_allocated_for_port_6(3);
	TEMP_1_double_in_3(22) <= entry_allocated_for_port_6(3);
	TEMP_1_double_in_3(7) <= entry_allocated_for_port_7(3);
	TEMP_1_double_in_3(23) <= entry_allocated_for_port_7(3);
	TEMP_1_double_in_3(8) <= entry_allocated_for_port_8(3);
	TEMP_1_double_in_3(24) <= entry_allocated_for_port_8(3);
	TEMP_1_double_in_3(9) <= entry_allocated_for_port_9(3);
	TEMP_1_double_in_3(25) <= entry_allocated_for_port_9(3);
	TEMP_1_double_in_3(10) <= entry_allocated_for_port_10(3);
	TEMP_1_double_in_3(26) <= entry_allocated_for_port_10(3);
	TEMP_1_double_in_3(11) <= entry_allocated_for_port_11(3);
	TEMP_1_double_in_3(27) <= entry_allocated_for_port_11(3);
	TEMP_1_double_in_3(12) <= entry_allocated_for_port_12(3);
	TEMP_1_double_in_3(28) <= entry_allocated_for_port_12(3);
	TEMP_1_double_in_3(13) <= entry_allocated_for_port_13(3);
	TEMP_1_double_in_3(29) <= entry_allocated_for_port_13(3);
	TEMP_1_double_in_3(14) <= entry_allocated_for_port_14(3);
	TEMP_1_double_in_3(30) <= entry_allocated_for_port_14(3);
	TEMP_1_double_in_3(15) <= entry_allocated_for_port_15(3);
	TEMP_1_double_in_3(31) <= entry_allocated_for_port_15(3);
	TEMP_1_double_out_3 <= TEMP_1_double_in_3 and not std_logic_vector( unsigned( TEMP_1_double_in_3 ) - unsigned( "0000000000000000" & queue_head_oh_i ) );
	oldest_entry_allocated_per_port_0(3) <= TEMP_1_double_out_3(0) or TEMP_1_double_out_3(16);
	oldest_entry_allocated_per_port_1(3) <= TEMP_1_double_out_3(1) or TEMP_1_double_out_3(17);
	oldest_entry_allocated_per_port_2(3) <= TEMP_1_double_out_3(2) or TEMP_1_double_out_3(18);
	oldest_entry_allocated_per_port_3(3) <= TEMP_1_double_out_3(3) or TEMP_1_double_out_3(19);
	oldest_entry_allocated_per_port_4(3) <= TEMP_1_double_out_3(4) or TEMP_1_double_out_3(20);
	oldest_entry_allocated_per_port_5(3) <= TEMP_1_double_out_3(5) or TEMP_1_double_out_3(21);
	oldest_entry_allocated_per_port_6(3) <= TEMP_1_double_out_3(6) or TEMP_1_double_out_3(22);
	oldest_entry_allocated_per_port_7(3) <= TEMP_1_double_out_3(7) or TEMP_1_double_out_3(23);
	oldest_entry_allocated_per_port_8(3) <= TEMP_1_double_out_3(8) or TEMP_1_double_out_3(24);
	oldest_entry_allocated_per_port_9(3) <= TEMP_1_double_out_3(9) or TEMP_1_double_out_3(25);
	oldest_entry_allocated_per_port_10(3) <= TEMP_1_double_out_3(10) or TEMP_1_double_out_3(26);
	oldest_entry_allocated_per_port_11(3) <= TEMP_1_double_out_3(11) or TEMP_1_double_out_3(27);
	oldest_entry_allocated_per_port_12(3) <= TEMP_1_double_out_3(12) or TEMP_1_double_out_3(28);
	oldest_entry_allocated_per_port_13(3) <= TEMP_1_double_out_3(13) or TEMP_1_double_out_3(29);
	oldest_entry_allocated_per_port_14(3) <= TEMP_1_double_out_3(14) or TEMP_1_double_out_3(30);
	oldest_entry_allocated_per_port_15(3) <= TEMP_1_double_out_3(15) or TEMP_1_double_out_3(31);
	TEMP_1_double_in_4(0) <= entry_allocated_for_port_0(4);
	TEMP_1_double_in_4(16) <= entry_allocated_for_port_0(4);
	TEMP_1_double_in_4(1) <= entry_allocated_for_port_1(4);
	TEMP_1_double_in_4(17) <= entry_allocated_for_port_1(4);
	TEMP_1_double_in_4(2) <= entry_allocated_for_port_2(4);
	TEMP_1_double_in_4(18) <= entry_allocated_for_port_2(4);
	TEMP_1_double_in_4(3) <= entry_allocated_for_port_3(4);
	TEMP_1_double_in_4(19) <= entry_allocated_for_port_3(4);
	TEMP_1_double_in_4(4) <= entry_allocated_for_port_4(4);
	TEMP_1_double_in_4(20) <= entry_allocated_for_port_4(4);
	TEMP_1_double_in_4(5) <= entry_allocated_for_port_5(4);
	TEMP_1_double_in_4(21) <= entry_allocated_for_port_5(4);
	TEMP_1_double_in_4(6) <= entry_allocated_for_port_6(4);
	TEMP_1_double_in_4(22) <= entry_allocated_for_port_6(4);
	TEMP_1_double_in_4(7) <= entry_allocated_for_port_7(4);
	TEMP_1_double_in_4(23) <= entry_allocated_for_port_7(4);
	TEMP_1_double_in_4(8) <= entry_allocated_for_port_8(4);
	TEMP_1_double_in_4(24) <= entry_allocated_for_port_8(4);
	TEMP_1_double_in_4(9) <= entry_allocated_for_port_9(4);
	TEMP_1_double_in_4(25) <= entry_allocated_for_port_9(4);
	TEMP_1_double_in_4(10) <= entry_allocated_for_port_10(4);
	TEMP_1_double_in_4(26) <= entry_allocated_for_port_10(4);
	TEMP_1_double_in_4(11) <= entry_allocated_for_port_11(4);
	TEMP_1_double_in_4(27) <= entry_allocated_for_port_11(4);
	TEMP_1_double_in_4(12) <= entry_allocated_for_port_12(4);
	TEMP_1_double_in_4(28) <= entry_allocated_for_port_12(4);
	TEMP_1_double_in_4(13) <= entry_allocated_for_port_13(4);
	TEMP_1_double_in_4(29) <= entry_allocated_for_port_13(4);
	TEMP_1_double_in_4(14) <= entry_allocated_for_port_14(4);
	TEMP_1_double_in_4(30) <= entry_allocated_for_port_14(4);
	TEMP_1_double_in_4(15) <= entry_allocated_for_port_15(4);
	TEMP_1_double_in_4(31) <= entry_allocated_for_port_15(4);
	TEMP_1_double_out_4 <= TEMP_1_double_in_4 and not std_logic_vector( unsigned( TEMP_1_double_in_4 ) - unsigned( "0000000000000000" & queue_head_oh_i ) );
	oldest_entry_allocated_per_port_0(4) <= TEMP_1_double_out_4(0) or TEMP_1_double_out_4(16);
	oldest_entry_allocated_per_port_1(4) <= TEMP_1_double_out_4(1) or TEMP_1_double_out_4(17);
	oldest_entry_allocated_per_port_2(4) <= TEMP_1_double_out_4(2) or TEMP_1_double_out_4(18);
	oldest_entry_allocated_per_port_3(4) <= TEMP_1_double_out_4(3) or TEMP_1_double_out_4(19);
	oldest_entry_allocated_per_port_4(4) <= TEMP_1_double_out_4(4) or TEMP_1_double_out_4(20);
	oldest_entry_allocated_per_port_5(4) <= TEMP_1_double_out_4(5) or TEMP_1_double_out_4(21);
	oldest_entry_allocated_per_port_6(4) <= TEMP_1_double_out_4(6) or TEMP_1_double_out_4(22);
	oldest_entry_allocated_per_port_7(4) <= TEMP_1_double_out_4(7) or TEMP_1_double_out_4(23);
	oldest_entry_allocated_per_port_8(4) <= TEMP_1_double_out_4(8) or TEMP_1_double_out_4(24);
	oldest_entry_allocated_per_port_9(4) <= TEMP_1_double_out_4(9) or TEMP_1_double_out_4(25);
	oldest_entry_allocated_per_port_10(4) <= TEMP_1_double_out_4(10) or TEMP_1_double_out_4(26);
	oldest_entry_allocated_per_port_11(4) <= TEMP_1_double_out_4(11) or TEMP_1_double_out_4(27);
	oldest_entry_allocated_per_port_12(4) <= TEMP_1_double_out_4(12) or TEMP_1_double_out_4(28);
	oldest_entry_allocated_per_port_13(4) <= TEMP_1_double_out_4(13) or TEMP_1_double_out_4(29);
	oldest_entry_allocated_per_port_14(4) <= TEMP_1_double_out_4(14) or TEMP_1_double_out_4(30);
	oldest_entry_allocated_per_port_15(4) <= TEMP_1_double_out_4(15) or TEMP_1_double_out_4(31);
	TEMP_1_double_in_5(0) <= entry_allocated_for_port_0(5);
	TEMP_1_double_in_5(16) <= entry_allocated_for_port_0(5);
	TEMP_1_double_in_5(1) <= entry_allocated_for_port_1(5);
	TEMP_1_double_in_5(17) <= entry_allocated_for_port_1(5);
	TEMP_1_double_in_5(2) <= entry_allocated_for_port_2(5);
	TEMP_1_double_in_5(18) <= entry_allocated_for_port_2(5);
	TEMP_1_double_in_5(3) <= entry_allocated_for_port_3(5);
	TEMP_1_double_in_5(19) <= entry_allocated_for_port_3(5);
	TEMP_1_double_in_5(4) <= entry_allocated_for_port_4(5);
	TEMP_1_double_in_5(20) <= entry_allocated_for_port_4(5);
	TEMP_1_double_in_5(5) <= entry_allocated_for_port_5(5);
	TEMP_1_double_in_5(21) <= entry_allocated_for_port_5(5);
	TEMP_1_double_in_5(6) <= entry_allocated_for_port_6(5);
	TEMP_1_double_in_5(22) <= entry_allocated_for_port_6(5);
	TEMP_1_double_in_5(7) <= entry_allocated_for_port_7(5);
	TEMP_1_double_in_5(23) <= entry_allocated_for_port_7(5);
	TEMP_1_double_in_5(8) <= entry_allocated_for_port_8(5);
	TEMP_1_double_in_5(24) <= entry_allocated_for_port_8(5);
	TEMP_1_double_in_5(9) <= entry_allocated_for_port_9(5);
	TEMP_1_double_in_5(25) <= entry_allocated_for_port_9(5);
	TEMP_1_double_in_5(10) <= entry_allocated_for_port_10(5);
	TEMP_1_double_in_5(26) <= entry_allocated_for_port_10(5);
	TEMP_1_double_in_5(11) <= entry_allocated_for_port_11(5);
	TEMP_1_double_in_5(27) <= entry_allocated_for_port_11(5);
	TEMP_1_double_in_5(12) <= entry_allocated_for_port_12(5);
	TEMP_1_double_in_5(28) <= entry_allocated_for_port_12(5);
	TEMP_1_double_in_5(13) <= entry_allocated_for_port_13(5);
	TEMP_1_double_in_5(29) <= entry_allocated_for_port_13(5);
	TEMP_1_double_in_5(14) <= entry_allocated_for_port_14(5);
	TEMP_1_double_in_5(30) <= entry_allocated_for_port_14(5);
	TEMP_1_double_in_5(15) <= entry_allocated_for_port_15(5);
	TEMP_1_double_in_5(31) <= entry_allocated_for_port_15(5);
	TEMP_1_double_out_5 <= TEMP_1_double_in_5 and not std_logic_vector( unsigned( TEMP_1_double_in_5 ) - unsigned( "0000000000000000" & queue_head_oh_i ) );
	oldest_entry_allocated_per_port_0(5) <= TEMP_1_double_out_5(0) or TEMP_1_double_out_5(16);
	oldest_entry_allocated_per_port_1(5) <= TEMP_1_double_out_5(1) or TEMP_1_double_out_5(17);
	oldest_entry_allocated_per_port_2(5) <= TEMP_1_double_out_5(2) or TEMP_1_double_out_5(18);
	oldest_entry_allocated_per_port_3(5) <= TEMP_1_double_out_5(3) or TEMP_1_double_out_5(19);
	oldest_entry_allocated_per_port_4(5) <= TEMP_1_double_out_5(4) or TEMP_1_double_out_5(20);
	oldest_entry_allocated_per_port_5(5) <= TEMP_1_double_out_5(5) or TEMP_1_double_out_5(21);
	oldest_entry_allocated_per_port_6(5) <= TEMP_1_double_out_5(6) or TEMP_1_double_out_5(22);
	oldest_entry_allocated_per_port_7(5) <= TEMP_1_double_out_5(7) or TEMP_1_double_out_5(23);
	oldest_entry_allocated_per_port_8(5) <= TEMP_1_double_out_5(8) or TEMP_1_double_out_5(24);
	oldest_entry_allocated_per_port_9(5) <= TEMP_1_double_out_5(9) or TEMP_1_double_out_5(25);
	oldest_entry_allocated_per_port_10(5) <= TEMP_1_double_out_5(10) or TEMP_1_double_out_5(26);
	oldest_entry_allocated_per_port_11(5) <= TEMP_1_double_out_5(11) or TEMP_1_double_out_5(27);
	oldest_entry_allocated_per_port_12(5) <= TEMP_1_double_out_5(12) or TEMP_1_double_out_5(28);
	oldest_entry_allocated_per_port_13(5) <= TEMP_1_double_out_5(13) or TEMP_1_double_out_5(29);
	oldest_entry_allocated_per_port_14(5) <= TEMP_1_double_out_5(14) or TEMP_1_double_out_5(30);
	oldest_entry_allocated_per_port_15(5) <= TEMP_1_double_out_5(15) or TEMP_1_double_out_5(31);
	TEMP_1_double_in_6(0) <= entry_allocated_for_port_0(6);
	TEMP_1_double_in_6(16) <= entry_allocated_for_port_0(6);
	TEMP_1_double_in_6(1) <= entry_allocated_for_port_1(6);
	TEMP_1_double_in_6(17) <= entry_allocated_for_port_1(6);
	TEMP_1_double_in_6(2) <= entry_allocated_for_port_2(6);
	TEMP_1_double_in_6(18) <= entry_allocated_for_port_2(6);
	TEMP_1_double_in_6(3) <= entry_allocated_for_port_3(6);
	TEMP_1_double_in_6(19) <= entry_allocated_for_port_3(6);
	TEMP_1_double_in_6(4) <= entry_allocated_for_port_4(6);
	TEMP_1_double_in_6(20) <= entry_allocated_for_port_4(6);
	TEMP_1_double_in_6(5) <= entry_allocated_for_port_5(6);
	TEMP_1_double_in_6(21) <= entry_allocated_for_port_5(6);
	TEMP_1_double_in_6(6) <= entry_allocated_for_port_6(6);
	TEMP_1_double_in_6(22) <= entry_allocated_for_port_6(6);
	TEMP_1_double_in_6(7) <= entry_allocated_for_port_7(6);
	TEMP_1_double_in_6(23) <= entry_allocated_for_port_7(6);
	TEMP_1_double_in_6(8) <= entry_allocated_for_port_8(6);
	TEMP_1_double_in_6(24) <= entry_allocated_for_port_8(6);
	TEMP_1_double_in_6(9) <= entry_allocated_for_port_9(6);
	TEMP_1_double_in_6(25) <= entry_allocated_for_port_9(6);
	TEMP_1_double_in_6(10) <= entry_allocated_for_port_10(6);
	TEMP_1_double_in_6(26) <= entry_allocated_for_port_10(6);
	TEMP_1_double_in_6(11) <= entry_allocated_for_port_11(6);
	TEMP_1_double_in_6(27) <= entry_allocated_for_port_11(6);
	TEMP_1_double_in_6(12) <= entry_allocated_for_port_12(6);
	TEMP_1_double_in_6(28) <= entry_allocated_for_port_12(6);
	TEMP_1_double_in_6(13) <= entry_allocated_for_port_13(6);
	TEMP_1_double_in_6(29) <= entry_allocated_for_port_13(6);
	TEMP_1_double_in_6(14) <= entry_allocated_for_port_14(6);
	TEMP_1_double_in_6(30) <= entry_allocated_for_port_14(6);
	TEMP_1_double_in_6(15) <= entry_allocated_for_port_15(6);
	TEMP_1_double_in_6(31) <= entry_allocated_for_port_15(6);
	TEMP_1_double_out_6 <= TEMP_1_double_in_6 and not std_logic_vector( unsigned( TEMP_1_double_in_6 ) - unsigned( "0000000000000000" & queue_head_oh_i ) );
	oldest_entry_allocated_per_port_0(6) <= TEMP_1_double_out_6(0) or TEMP_1_double_out_6(16);
	oldest_entry_allocated_per_port_1(6) <= TEMP_1_double_out_6(1) or TEMP_1_double_out_6(17);
	oldest_entry_allocated_per_port_2(6) <= TEMP_1_double_out_6(2) or TEMP_1_double_out_6(18);
	oldest_entry_allocated_per_port_3(6) <= TEMP_1_double_out_6(3) or TEMP_1_double_out_6(19);
	oldest_entry_allocated_per_port_4(6) <= TEMP_1_double_out_6(4) or TEMP_1_double_out_6(20);
	oldest_entry_allocated_per_port_5(6) <= TEMP_1_double_out_6(5) or TEMP_1_double_out_6(21);
	oldest_entry_allocated_per_port_6(6) <= TEMP_1_double_out_6(6) or TEMP_1_double_out_6(22);
	oldest_entry_allocated_per_port_7(6) <= TEMP_1_double_out_6(7) or TEMP_1_double_out_6(23);
	oldest_entry_allocated_per_port_8(6) <= TEMP_1_double_out_6(8) or TEMP_1_double_out_6(24);
	oldest_entry_allocated_per_port_9(6) <= TEMP_1_double_out_6(9) or TEMP_1_double_out_6(25);
	oldest_entry_allocated_per_port_10(6) <= TEMP_1_double_out_6(10) or TEMP_1_double_out_6(26);
	oldest_entry_allocated_per_port_11(6) <= TEMP_1_double_out_6(11) or TEMP_1_double_out_6(27);
	oldest_entry_allocated_per_port_12(6) <= TEMP_1_double_out_6(12) or TEMP_1_double_out_6(28);
	oldest_entry_allocated_per_port_13(6) <= TEMP_1_double_out_6(13) or TEMP_1_double_out_6(29);
	oldest_entry_allocated_per_port_14(6) <= TEMP_1_double_out_6(14) or TEMP_1_double_out_6(30);
	oldest_entry_allocated_per_port_15(6) <= TEMP_1_double_out_6(15) or TEMP_1_double_out_6(31);
	TEMP_1_double_in_7(0) <= entry_allocated_for_port_0(7);
	TEMP_1_double_in_7(16) <= entry_allocated_for_port_0(7);
	TEMP_1_double_in_7(1) <= entry_allocated_for_port_1(7);
	TEMP_1_double_in_7(17) <= entry_allocated_for_port_1(7);
	TEMP_1_double_in_7(2) <= entry_allocated_for_port_2(7);
	TEMP_1_double_in_7(18) <= entry_allocated_for_port_2(7);
	TEMP_1_double_in_7(3) <= entry_allocated_for_port_3(7);
	TEMP_1_double_in_7(19) <= entry_allocated_for_port_3(7);
	TEMP_1_double_in_7(4) <= entry_allocated_for_port_4(7);
	TEMP_1_double_in_7(20) <= entry_allocated_for_port_4(7);
	TEMP_1_double_in_7(5) <= entry_allocated_for_port_5(7);
	TEMP_1_double_in_7(21) <= entry_allocated_for_port_5(7);
	TEMP_1_double_in_7(6) <= entry_allocated_for_port_6(7);
	TEMP_1_double_in_7(22) <= entry_allocated_for_port_6(7);
	TEMP_1_double_in_7(7) <= entry_allocated_for_port_7(7);
	TEMP_1_double_in_7(23) <= entry_allocated_for_port_7(7);
	TEMP_1_double_in_7(8) <= entry_allocated_for_port_8(7);
	TEMP_1_double_in_7(24) <= entry_allocated_for_port_8(7);
	TEMP_1_double_in_7(9) <= entry_allocated_for_port_9(7);
	TEMP_1_double_in_7(25) <= entry_allocated_for_port_9(7);
	TEMP_1_double_in_7(10) <= entry_allocated_for_port_10(7);
	TEMP_1_double_in_7(26) <= entry_allocated_for_port_10(7);
	TEMP_1_double_in_7(11) <= entry_allocated_for_port_11(7);
	TEMP_1_double_in_7(27) <= entry_allocated_for_port_11(7);
	TEMP_1_double_in_7(12) <= entry_allocated_for_port_12(7);
	TEMP_1_double_in_7(28) <= entry_allocated_for_port_12(7);
	TEMP_1_double_in_7(13) <= entry_allocated_for_port_13(7);
	TEMP_1_double_in_7(29) <= entry_allocated_for_port_13(7);
	TEMP_1_double_in_7(14) <= entry_allocated_for_port_14(7);
	TEMP_1_double_in_7(30) <= entry_allocated_for_port_14(7);
	TEMP_1_double_in_7(15) <= entry_allocated_for_port_15(7);
	TEMP_1_double_in_7(31) <= entry_allocated_for_port_15(7);
	TEMP_1_double_out_7 <= TEMP_1_double_in_7 and not std_logic_vector( unsigned( TEMP_1_double_in_7 ) - unsigned( "0000000000000000" & queue_head_oh_i ) );
	oldest_entry_allocated_per_port_0(7) <= TEMP_1_double_out_7(0) or TEMP_1_double_out_7(16);
	oldest_entry_allocated_per_port_1(7) <= TEMP_1_double_out_7(1) or TEMP_1_double_out_7(17);
	oldest_entry_allocated_per_port_2(7) <= TEMP_1_double_out_7(2) or TEMP_1_double_out_7(18);
	oldest_entry_allocated_per_port_3(7) <= TEMP_1_double_out_7(3) or TEMP_1_double_out_7(19);
	oldest_entry_allocated_per_port_4(7) <= TEMP_1_double_out_7(4) or TEMP_1_double_out_7(20);
	oldest_entry_allocated_per_port_5(7) <= TEMP_1_double_out_7(5) or TEMP_1_double_out_7(21);
	oldest_entry_allocated_per_port_6(7) <= TEMP_1_double_out_7(6) or TEMP_1_double_out_7(22);
	oldest_entry_allocated_per_port_7(7) <= TEMP_1_double_out_7(7) or TEMP_1_double_out_7(23);
	oldest_entry_allocated_per_port_8(7) <= TEMP_1_double_out_7(8) or TEMP_1_double_out_7(24);
	oldest_entry_allocated_per_port_9(7) <= TEMP_1_double_out_7(9) or TEMP_1_double_out_7(25);
	oldest_entry_allocated_per_port_10(7) <= TEMP_1_double_out_7(10) or TEMP_1_double_out_7(26);
	oldest_entry_allocated_per_port_11(7) <= TEMP_1_double_out_7(11) or TEMP_1_double_out_7(27);
	oldest_entry_allocated_per_port_12(7) <= TEMP_1_double_out_7(12) or TEMP_1_double_out_7(28);
	oldest_entry_allocated_per_port_13(7) <= TEMP_1_double_out_7(13) or TEMP_1_double_out_7(29);
	oldest_entry_allocated_per_port_14(7) <= TEMP_1_double_out_7(14) or TEMP_1_double_out_7(30);
	oldest_entry_allocated_per_port_15(7) <= TEMP_1_double_out_7(15) or TEMP_1_double_out_7(31);
	-- Priority Masking End

	-- Mux1H Begin
	-- Mux1H(port_payload_0, entry_payload, oldest_entry_allocated_per_port)
	TEMP_2_mux_0 <= entry_payload_0_i when oldest_entry_allocated_per_port_0(0) = '1' else "00000000";
	TEMP_2_mux_1 <= entry_payload_1_i when oldest_entry_allocated_per_port_1(0) = '1' else "00000000";
	TEMP_2_mux_2 <= entry_payload_2_i when oldest_entry_allocated_per_port_2(0) = '1' else "00000000";
	TEMP_2_mux_3 <= entry_payload_3_i when oldest_entry_allocated_per_port_3(0) = '1' else "00000000";
	TEMP_2_mux_4 <= entry_payload_4_i when oldest_entry_allocated_per_port_4(0) = '1' else "00000000";
	TEMP_2_mux_5 <= entry_payload_5_i when oldest_entry_allocated_per_port_5(0) = '1' else "00000000";
	TEMP_2_mux_6 <= entry_payload_6_i when oldest_entry_allocated_per_port_6(0) = '1' else "00000000";
	TEMP_2_mux_7 <= entry_payload_7_i when oldest_entry_allocated_per_port_7(0) = '1' else "00000000";
	TEMP_2_mux_8 <= entry_payload_8_i when oldest_entry_allocated_per_port_8(0) = '1' else "00000000";
	TEMP_2_mux_9 <= entry_payload_9_i when oldest_entry_allocated_per_port_9(0) = '1' else "00000000";
	TEMP_2_mux_10 <= entry_payload_10_i when oldest_entry_allocated_per_port_10(0) = '1' else "00000000";
	TEMP_2_mux_11 <= entry_payload_11_i when oldest_entry_allocated_per_port_11(0) = '1' else "00000000";
	TEMP_2_mux_12 <= entry_payload_12_i when oldest_entry_allocated_per_port_12(0) = '1' else "00000000";
	TEMP_2_mux_13 <= entry_payload_13_i when oldest_entry_allocated_per_port_13(0) = '1' else "00000000";
	TEMP_2_mux_14 <= entry_payload_14_i when oldest_entry_allocated_per_port_14(0) = '1' else "00000000";
	TEMP_2_mux_15 <= entry_payload_15_i when oldest_entry_allocated_per_port_15(0) = '1' else "00000000";
	TEMP_3_res_0 <= TEMP_2_mux_0 or TEMP_2_mux_8;
	TEMP_3_res_1 <= TEMP_2_mux_1 or TEMP_2_mux_9;
	TEMP_3_res_2 <= TEMP_2_mux_2 or TEMP_2_mux_10;
	TEMP_3_res_3 <= TEMP_2_mux_3 or TEMP_2_mux_11;
	TEMP_3_res_4 <= TEMP_2_mux_4 or TEMP_2_mux_12;
	TEMP_3_res_5 <= TEMP_2_mux_5 or TEMP_2_mux_13;
	TEMP_3_res_6 <= TEMP_2_mux_6 or TEMP_2_mux_14;
	TEMP_3_res_7 <= TEMP_2_mux_7 or TEMP_2_mux_15;
	-- Layer End
	TEMP_4_res_0 <= TEMP_3_res_0 or TEMP_3_res_4;
	TEMP_4_res_1 <= TEMP_3_res_1 or TEMP_3_res_5;
	TEMP_4_res_2 <= TEMP_3_res_2 or TEMP_3_res_6;
	TEMP_4_res_3 <= TEMP_3_res_3 or TEMP_3_res_7;
	-- Layer End
	TEMP_5_res_0 <= TEMP_4_res_0 or TEMP_4_res_2;
	TEMP_5_res_1 <= TEMP_4_res_1 or TEMP_4_res_3;
	-- Layer End
	port_payload_0_o <= TEMP_5_res_0 or TEMP_5_res_1;
	-- Mux1H End

	-- Mux1H Begin
	-- Mux1H(port_payload_1, entry_payload, oldest_entry_allocated_per_port)
	TEMP_6_mux_0 <= entry_payload_0_i when oldest_entry_allocated_per_port_0(1) = '1' else "00000000";
	TEMP_6_mux_1 <= entry_payload_1_i when oldest_entry_allocated_per_port_1(1) = '1' else "00000000";
	TEMP_6_mux_2 <= entry_payload_2_i when oldest_entry_allocated_per_port_2(1) = '1' else "00000000";
	TEMP_6_mux_3 <= entry_payload_3_i when oldest_entry_allocated_per_port_3(1) = '1' else "00000000";
	TEMP_6_mux_4 <= entry_payload_4_i when oldest_entry_allocated_per_port_4(1) = '1' else "00000000";
	TEMP_6_mux_5 <= entry_payload_5_i when oldest_entry_allocated_per_port_5(1) = '1' else "00000000";
	TEMP_6_mux_6 <= entry_payload_6_i when oldest_entry_allocated_per_port_6(1) = '1' else "00000000";
	TEMP_6_mux_7 <= entry_payload_7_i when oldest_entry_allocated_per_port_7(1) = '1' else "00000000";
	TEMP_6_mux_8 <= entry_payload_8_i when oldest_entry_allocated_per_port_8(1) = '1' else "00000000";
	TEMP_6_mux_9 <= entry_payload_9_i when oldest_entry_allocated_per_port_9(1) = '1' else "00000000";
	TEMP_6_mux_10 <= entry_payload_10_i when oldest_entry_allocated_per_port_10(1) = '1' else "00000000";
	TEMP_6_mux_11 <= entry_payload_11_i when oldest_entry_allocated_per_port_11(1) = '1' else "00000000";
	TEMP_6_mux_12 <= entry_payload_12_i when oldest_entry_allocated_per_port_12(1) = '1' else "00000000";
	TEMP_6_mux_13 <= entry_payload_13_i when oldest_entry_allocated_per_port_13(1) = '1' else "00000000";
	TEMP_6_mux_14 <= entry_payload_14_i when oldest_entry_allocated_per_port_14(1) = '1' else "00000000";
	TEMP_6_mux_15 <= entry_payload_15_i when oldest_entry_allocated_per_port_15(1) = '1' else "00000000";
	TEMP_7_res_0 <= TEMP_6_mux_0 or TEMP_6_mux_8;
	TEMP_7_res_1 <= TEMP_6_mux_1 or TEMP_6_mux_9;
	TEMP_7_res_2 <= TEMP_6_mux_2 or TEMP_6_mux_10;
	TEMP_7_res_3 <= TEMP_6_mux_3 or TEMP_6_mux_11;
	TEMP_7_res_4 <= TEMP_6_mux_4 or TEMP_6_mux_12;
	TEMP_7_res_5 <= TEMP_6_mux_5 or TEMP_6_mux_13;
	TEMP_7_res_6 <= TEMP_6_mux_6 or TEMP_6_mux_14;
	TEMP_7_res_7 <= TEMP_6_mux_7 or TEMP_6_mux_15;
	-- Layer End
	TEMP_8_res_0 <= TEMP_7_res_0 or TEMP_7_res_4;
	TEMP_8_res_1 <= TEMP_7_res_1 or TEMP_7_res_5;
	TEMP_8_res_2 <= TEMP_7_res_2 or TEMP_7_res_6;
	TEMP_8_res_3 <= TEMP_7_res_3 or TEMP_7_res_7;
	-- Layer End
	TEMP_9_res_0 <= TEMP_8_res_0 or TEMP_8_res_2;
	TEMP_9_res_1 <= TEMP_8_res_1 or TEMP_8_res_3;
	-- Layer End
	port_payload_1_o <= TEMP_9_res_0 or TEMP_9_res_1;
	-- Mux1H End

	-- Mux1H Begin
	-- Mux1H(port_payload_2, entry_payload, oldest_entry_allocated_per_port)
	TEMP_10_mux_0 <= entry_payload_0_i when oldest_entry_allocated_per_port_0(2) = '1' else "00000000";
	TEMP_10_mux_1 <= entry_payload_1_i when oldest_entry_allocated_per_port_1(2) = '1' else "00000000";
	TEMP_10_mux_2 <= entry_payload_2_i when oldest_entry_allocated_per_port_2(2) = '1' else "00000000";
	TEMP_10_mux_3 <= entry_payload_3_i when oldest_entry_allocated_per_port_3(2) = '1' else "00000000";
	TEMP_10_mux_4 <= entry_payload_4_i when oldest_entry_allocated_per_port_4(2) = '1' else "00000000";
	TEMP_10_mux_5 <= entry_payload_5_i when oldest_entry_allocated_per_port_5(2) = '1' else "00000000";
	TEMP_10_mux_6 <= entry_payload_6_i when oldest_entry_allocated_per_port_6(2) = '1' else "00000000";
	TEMP_10_mux_7 <= entry_payload_7_i when oldest_entry_allocated_per_port_7(2) = '1' else "00000000";
	TEMP_10_mux_8 <= entry_payload_8_i when oldest_entry_allocated_per_port_8(2) = '1' else "00000000";
	TEMP_10_mux_9 <= entry_payload_9_i when oldest_entry_allocated_per_port_9(2) = '1' else "00000000";
	TEMP_10_mux_10 <= entry_payload_10_i when oldest_entry_allocated_per_port_10(2) = '1' else "00000000";
	TEMP_10_mux_11 <= entry_payload_11_i when oldest_entry_allocated_per_port_11(2) = '1' else "00000000";
	TEMP_10_mux_12 <= entry_payload_12_i when oldest_entry_allocated_per_port_12(2) = '1' else "00000000";
	TEMP_10_mux_13 <= entry_payload_13_i when oldest_entry_allocated_per_port_13(2) = '1' else "00000000";
	TEMP_10_mux_14 <= entry_payload_14_i when oldest_entry_allocated_per_port_14(2) = '1' else "00000000";
	TEMP_10_mux_15 <= entry_payload_15_i when oldest_entry_allocated_per_port_15(2) = '1' else "00000000";
	TEMP_11_res_0 <= TEMP_10_mux_0 or TEMP_10_mux_8;
	TEMP_11_res_1 <= TEMP_10_mux_1 or TEMP_10_mux_9;
	TEMP_11_res_2 <= TEMP_10_mux_2 or TEMP_10_mux_10;
	TEMP_11_res_3 <= TEMP_10_mux_3 or TEMP_10_mux_11;
	TEMP_11_res_4 <= TEMP_10_mux_4 or TEMP_10_mux_12;
	TEMP_11_res_5 <= TEMP_10_mux_5 or TEMP_10_mux_13;
	TEMP_11_res_6 <= TEMP_10_mux_6 or TEMP_10_mux_14;
	TEMP_11_res_7 <= TEMP_10_mux_7 or TEMP_10_mux_15;
	-- Layer End
	TEMP_12_res_0 <= TEMP_11_res_0 or TEMP_11_res_4;
	TEMP_12_res_1 <= TEMP_11_res_1 or TEMP_11_res_5;
	TEMP_12_res_2 <= TEMP_11_res_2 or TEMP_11_res_6;
	TEMP_12_res_3 <= TEMP_11_res_3 or TEMP_11_res_7;
	-- Layer End
	TEMP_13_res_0 <= TEMP_12_res_0 or TEMP_12_res_2;
	TEMP_13_res_1 <= TEMP_12_res_1 or TEMP_12_res_3;
	-- Layer End
	port_payload_2_o <= TEMP_13_res_0 or TEMP_13_res_1;
	-- Mux1H End

	-- Mux1H Begin
	-- Mux1H(port_payload_3, entry_payload, oldest_entry_allocated_per_port)
	TEMP_14_mux_0 <= entry_payload_0_i when oldest_entry_allocated_per_port_0(3) = '1' else "00000000";
	TEMP_14_mux_1 <= entry_payload_1_i when oldest_entry_allocated_per_port_1(3) = '1' else "00000000";
	TEMP_14_mux_2 <= entry_payload_2_i when oldest_entry_allocated_per_port_2(3) = '1' else "00000000";
	TEMP_14_mux_3 <= entry_payload_3_i when oldest_entry_allocated_per_port_3(3) = '1' else "00000000";
	TEMP_14_mux_4 <= entry_payload_4_i when oldest_entry_allocated_per_port_4(3) = '1' else "00000000";
	TEMP_14_mux_5 <= entry_payload_5_i when oldest_entry_allocated_per_port_5(3) = '1' else "00000000";
	TEMP_14_mux_6 <= entry_payload_6_i when oldest_entry_allocated_per_port_6(3) = '1' else "00000000";
	TEMP_14_mux_7 <= entry_payload_7_i when oldest_entry_allocated_per_port_7(3) = '1' else "00000000";
	TEMP_14_mux_8 <= entry_payload_8_i when oldest_entry_allocated_per_port_8(3) = '1' else "00000000";
	TEMP_14_mux_9 <= entry_payload_9_i when oldest_entry_allocated_per_port_9(3) = '1' else "00000000";
	TEMP_14_mux_10 <= entry_payload_10_i when oldest_entry_allocated_per_port_10(3) = '1' else "00000000";
	TEMP_14_mux_11 <= entry_payload_11_i when oldest_entry_allocated_per_port_11(3) = '1' else "00000000";
	TEMP_14_mux_12 <= entry_payload_12_i when oldest_entry_allocated_per_port_12(3) = '1' else "00000000";
	TEMP_14_mux_13 <= entry_payload_13_i when oldest_entry_allocated_per_port_13(3) = '1' else "00000000";
	TEMP_14_mux_14 <= entry_payload_14_i when oldest_entry_allocated_per_port_14(3) = '1' else "00000000";
	TEMP_14_mux_15 <= entry_payload_15_i when oldest_entry_allocated_per_port_15(3) = '1' else "00000000";
	TEMP_15_res_0 <= TEMP_14_mux_0 or TEMP_14_mux_8;
	TEMP_15_res_1 <= TEMP_14_mux_1 or TEMP_14_mux_9;
	TEMP_15_res_2 <= TEMP_14_mux_2 or TEMP_14_mux_10;
	TEMP_15_res_3 <= TEMP_14_mux_3 or TEMP_14_mux_11;
	TEMP_15_res_4 <= TEMP_14_mux_4 or TEMP_14_mux_12;
	TEMP_15_res_5 <= TEMP_14_mux_5 or TEMP_14_mux_13;
	TEMP_15_res_6 <= TEMP_14_mux_6 or TEMP_14_mux_14;
	TEMP_15_res_7 <= TEMP_14_mux_7 or TEMP_14_mux_15;
	-- Layer End
	TEMP_16_res_0 <= TEMP_15_res_0 or TEMP_15_res_4;
	TEMP_16_res_1 <= TEMP_15_res_1 or TEMP_15_res_5;
	TEMP_16_res_2 <= TEMP_15_res_2 or TEMP_15_res_6;
	TEMP_16_res_3 <= TEMP_15_res_3 or TEMP_15_res_7;
	-- Layer End
	TEMP_17_res_0 <= TEMP_16_res_0 or TEMP_16_res_2;
	TEMP_17_res_1 <= TEMP_16_res_1 or TEMP_16_res_3;
	-- Layer End
	port_payload_3_o <= TEMP_17_res_0 or TEMP_17_res_1;
	-- Mux1H End

	-- Mux1H Begin
	-- Mux1H(port_payload_4, entry_payload, oldest_entry_allocated_per_port)
	TEMP_18_mux_0 <= entry_payload_0_i when oldest_entry_allocated_per_port_0(4) = '1' else "00000000";
	TEMP_18_mux_1 <= entry_payload_1_i when oldest_entry_allocated_per_port_1(4) = '1' else "00000000";
	TEMP_18_mux_2 <= entry_payload_2_i when oldest_entry_allocated_per_port_2(4) = '1' else "00000000";
	TEMP_18_mux_3 <= entry_payload_3_i when oldest_entry_allocated_per_port_3(4) = '1' else "00000000";
	TEMP_18_mux_4 <= entry_payload_4_i when oldest_entry_allocated_per_port_4(4) = '1' else "00000000";
	TEMP_18_mux_5 <= entry_payload_5_i when oldest_entry_allocated_per_port_5(4) = '1' else "00000000";
	TEMP_18_mux_6 <= entry_payload_6_i when oldest_entry_allocated_per_port_6(4) = '1' else "00000000";
	TEMP_18_mux_7 <= entry_payload_7_i when oldest_entry_allocated_per_port_7(4) = '1' else "00000000";
	TEMP_18_mux_8 <= entry_payload_8_i when oldest_entry_allocated_per_port_8(4) = '1' else "00000000";
	TEMP_18_mux_9 <= entry_payload_9_i when oldest_entry_allocated_per_port_9(4) = '1' else "00000000";
	TEMP_18_mux_10 <= entry_payload_10_i when oldest_entry_allocated_per_port_10(4) = '1' else "00000000";
	TEMP_18_mux_11 <= entry_payload_11_i when oldest_entry_allocated_per_port_11(4) = '1' else "00000000";
	TEMP_18_mux_12 <= entry_payload_12_i when oldest_entry_allocated_per_port_12(4) = '1' else "00000000";
	TEMP_18_mux_13 <= entry_payload_13_i when oldest_entry_allocated_per_port_13(4) = '1' else "00000000";
	TEMP_18_mux_14 <= entry_payload_14_i when oldest_entry_allocated_per_port_14(4) = '1' else "00000000";
	TEMP_18_mux_15 <= entry_payload_15_i when oldest_entry_allocated_per_port_15(4) = '1' else "00000000";
	TEMP_19_res_0 <= TEMP_18_mux_0 or TEMP_18_mux_8;
	TEMP_19_res_1 <= TEMP_18_mux_1 or TEMP_18_mux_9;
	TEMP_19_res_2 <= TEMP_18_mux_2 or TEMP_18_mux_10;
	TEMP_19_res_3 <= TEMP_18_mux_3 or TEMP_18_mux_11;
	TEMP_19_res_4 <= TEMP_18_mux_4 or TEMP_18_mux_12;
	TEMP_19_res_5 <= TEMP_18_mux_5 or TEMP_18_mux_13;
	TEMP_19_res_6 <= TEMP_18_mux_6 or TEMP_18_mux_14;
	TEMP_19_res_7 <= TEMP_18_mux_7 or TEMP_18_mux_15;
	-- Layer End
	TEMP_20_res_0 <= TEMP_19_res_0 or TEMP_19_res_4;
	TEMP_20_res_1 <= TEMP_19_res_1 or TEMP_19_res_5;
	TEMP_20_res_2 <= TEMP_19_res_2 or TEMP_19_res_6;
	TEMP_20_res_3 <= TEMP_19_res_3 or TEMP_19_res_7;
	-- Layer End
	TEMP_21_res_0 <= TEMP_20_res_0 or TEMP_20_res_2;
	TEMP_21_res_1 <= TEMP_20_res_1 or TEMP_20_res_3;
	-- Layer End
	port_payload_4_o <= TEMP_21_res_0 or TEMP_21_res_1;
	-- Mux1H End

	-- Mux1H Begin
	-- Mux1H(port_payload_5, entry_payload, oldest_entry_allocated_per_port)
	TEMP_22_mux_0 <= entry_payload_0_i when oldest_entry_allocated_per_port_0(5) = '1' else "00000000";
	TEMP_22_mux_1 <= entry_payload_1_i when oldest_entry_allocated_per_port_1(5) = '1' else "00000000";
	TEMP_22_mux_2 <= entry_payload_2_i when oldest_entry_allocated_per_port_2(5) = '1' else "00000000";
	TEMP_22_mux_3 <= entry_payload_3_i when oldest_entry_allocated_per_port_3(5) = '1' else "00000000";
	TEMP_22_mux_4 <= entry_payload_4_i when oldest_entry_allocated_per_port_4(5) = '1' else "00000000";
	TEMP_22_mux_5 <= entry_payload_5_i when oldest_entry_allocated_per_port_5(5) = '1' else "00000000";
	TEMP_22_mux_6 <= entry_payload_6_i when oldest_entry_allocated_per_port_6(5) = '1' else "00000000";
	TEMP_22_mux_7 <= entry_payload_7_i when oldest_entry_allocated_per_port_7(5) = '1' else "00000000";
	TEMP_22_mux_8 <= entry_payload_8_i when oldest_entry_allocated_per_port_8(5) = '1' else "00000000";
	TEMP_22_mux_9 <= entry_payload_9_i when oldest_entry_allocated_per_port_9(5) = '1' else "00000000";
	TEMP_22_mux_10 <= entry_payload_10_i when oldest_entry_allocated_per_port_10(5) = '1' else "00000000";
	TEMP_22_mux_11 <= entry_payload_11_i when oldest_entry_allocated_per_port_11(5) = '1' else "00000000";
	TEMP_22_mux_12 <= entry_payload_12_i when oldest_entry_allocated_per_port_12(5) = '1' else "00000000";
	TEMP_22_mux_13 <= entry_payload_13_i when oldest_entry_allocated_per_port_13(5) = '1' else "00000000";
	TEMP_22_mux_14 <= entry_payload_14_i when oldest_entry_allocated_per_port_14(5) = '1' else "00000000";
	TEMP_22_mux_15 <= entry_payload_15_i when oldest_entry_allocated_per_port_15(5) = '1' else "00000000";
	TEMP_23_res_0 <= TEMP_22_mux_0 or TEMP_22_mux_8;
	TEMP_23_res_1 <= TEMP_22_mux_1 or TEMP_22_mux_9;
	TEMP_23_res_2 <= TEMP_22_mux_2 or TEMP_22_mux_10;
	TEMP_23_res_3 <= TEMP_22_mux_3 or TEMP_22_mux_11;
	TEMP_23_res_4 <= TEMP_22_mux_4 or TEMP_22_mux_12;
	TEMP_23_res_5 <= TEMP_22_mux_5 or TEMP_22_mux_13;
	TEMP_23_res_6 <= TEMP_22_mux_6 or TEMP_22_mux_14;
	TEMP_23_res_7 <= TEMP_22_mux_7 or TEMP_22_mux_15;
	-- Layer End
	TEMP_24_res_0 <= TEMP_23_res_0 or TEMP_23_res_4;
	TEMP_24_res_1 <= TEMP_23_res_1 or TEMP_23_res_5;
	TEMP_24_res_2 <= TEMP_23_res_2 or TEMP_23_res_6;
	TEMP_24_res_3 <= TEMP_23_res_3 or TEMP_23_res_7;
	-- Layer End
	TEMP_25_res_0 <= TEMP_24_res_0 or TEMP_24_res_2;
	TEMP_25_res_1 <= TEMP_24_res_1 or TEMP_24_res_3;
	-- Layer End
	port_payload_5_o <= TEMP_25_res_0 or TEMP_25_res_1;
	-- Mux1H End

	-- Mux1H Begin
	-- Mux1H(port_payload_6, entry_payload, oldest_entry_allocated_per_port)
	TEMP_26_mux_0 <= entry_payload_0_i when oldest_entry_allocated_per_port_0(6) = '1' else "00000000";
	TEMP_26_mux_1 <= entry_payload_1_i when oldest_entry_allocated_per_port_1(6) = '1' else "00000000";
	TEMP_26_mux_2 <= entry_payload_2_i when oldest_entry_allocated_per_port_2(6) = '1' else "00000000";
	TEMP_26_mux_3 <= entry_payload_3_i when oldest_entry_allocated_per_port_3(6) = '1' else "00000000";
	TEMP_26_mux_4 <= entry_payload_4_i when oldest_entry_allocated_per_port_4(6) = '1' else "00000000";
	TEMP_26_mux_5 <= entry_payload_5_i when oldest_entry_allocated_per_port_5(6) = '1' else "00000000";
	TEMP_26_mux_6 <= entry_payload_6_i when oldest_entry_allocated_per_port_6(6) = '1' else "00000000";
	TEMP_26_mux_7 <= entry_payload_7_i when oldest_entry_allocated_per_port_7(6) = '1' else "00000000";
	TEMP_26_mux_8 <= entry_payload_8_i when oldest_entry_allocated_per_port_8(6) = '1' else "00000000";
	TEMP_26_mux_9 <= entry_payload_9_i when oldest_entry_allocated_per_port_9(6) = '1' else "00000000";
	TEMP_26_mux_10 <= entry_payload_10_i when oldest_entry_allocated_per_port_10(6) = '1' else "00000000";
	TEMP_26_mux_11 <= entry_payload_11_i when oldest_entry_allocated_per_port_11(6) = '1' else "00000000";
	TEMP_26_mux_12 <= entry_payload_12_i when oldest_entry_allocated_per_port_12(6) = '1' else "00000000";
	TEMP_26_mux_13 <= entry_payload_13_i when oldest_entry_allocated_per_port_13(6) = '1' else "00000000";
	TEMP_26_mux_14 <= entry_payload_14_i when oldest_entry_allocated_per_port_14(6) = '1' else "00000000";
	TEMP_26_mux_15 <= entry_payload_15_i when oldest_entry_allocated_per_port_15(6) = '1' else "00000000";
	TEMP_27_res_0 <= TEMP_26_mux_0 or TEMP_26_mux_8;
	TEMP_27_res_1 <= TEMP_26_mux_1 or TEMP_26_mux_9;
	TEMP_27_res_2 <= TEMP_26_mux_2 or TEMP_26_mux_10;
	TEMP_27_res_3 <= TEMP_26_mux_3 or TEMP_26_mux_11;
	TEMP_27_res_4 <= TEMP_26_mux_4 or TEMP_26_mux_12;
	TEMP_27_res_5 <= TEMP_26_mux_5 or TEMP_26_mux_13;
	TEMP_27_res_6 <= TEMP_26_mux_6 or TEMP_26_mux_14;
	TEMP_27_res_7 <= TEMP_26_mux_7 or TEMP_26_mux_15;
	-- Layer End
	TEMP_28_res_0 <= TEMP_27_res_0 or TEMP_27_res_4;
	TEMP_28_res_1 <= TEMP_27_res_1 or TEMP_27_res_5;
	TEMP_28_res_2 <= TEMP_27_res_2 or TEMP_27_res_6;
	TEMP_28_res_3 <= TEMP_27_res_3 or TEMP_27_res_7;
	-- Layer End
	TEMP_29_res_0 <= TEMP_28_res_0 or TEMP_28_res_2;
	TEMP_29_res_1 <= TEMP_28_res_1 or TEMP_28_res_3;
	-- Layer End
	port_payload_6_o <= TEMP_29_res_0 or TEMP_29_res_1;
	-- Mux1H End

	-- Mux1H Begin
	-- Mux1H(port_payload_7, entry_payload, oldest_entry_allocated_per_port)
	TEMP_30_mux_0 <= entry_payload_0_i when oldest_entry_allocated_per_port_0(7) = '1' else "00000000";
	TEMP_30_mux_1 <= entry_payload_1_i when oldest_entry_allocated_per_port_1(7) = '1' else "00000000";
	TEMP_30_mux_2 <= entry_payload_2_i when oldest_entry_allocated_per_port_2(7) = '1' else "00000000";
	TEMP_30_mux_3 <= entry_payload_3_i when oldest_entry_allocated_per_port_3(7) = '1' else "00000000";
	TEMP_30_mux_4 <= entry_payload_4_i when oldest_entry_allocated_per_port_4(7) = '1' else "00000000";
	TEMP_30_mux_5 <= entry_payload_5_i when oldest_entry_allocated_per_port_5(7) = '1' else "00000000";
	TEMP_30_mux_6 <= entry_payload_6_i when oldest_entry_allocated_per_port_6(7) = '1' else "00000000";
	TEMP_30_mux_7 <= entry_payload_7_i when oldest_entry_allocated_per_port_7(7) = '1' else "00000000";
	TEMP_30_mux_8 <= entry_payload_8_i when oldest_entry_allocated_per_port_8(7) = '1' else "00000000";
	TEMP_30_mux_9 <= entry_payload_9_i when oldest_entry_allocated_per_port_9(7) = '1' else "00000000";
	TEMP_30_mux_10 <= entry_payload_10_i when oldest_entry_allocated_per_port_10(7) = '1' else "00000000";
	TEMP_30_mux_11 <= entry_payload_11_i when oldest_entry_allocated_per_port_11(7) = '1' else "00000000";
	TEMP_30_mux_12 <= entry_payload_12_i when oldest_entry_allocated_per_port_12(7) = '1' else "00000000";
	TEMP_30_mux_13 <= entry_payload_13_i when oldest_entry_allocated_per_port_13(7) = '1' else "00000000";
	TEMP_30_mux_14 <= entry_payload_14_i when oldest_entry_allocated_per_port_14(7) = '1' else "00000000";
	TEMP_30_mux_15 <= entry_payload_15_i when oldest_entry_allocated_per_port_15(7) = '1' else "00000000";
	TEMP_31_res_0 <= TEMP_30_mux_0 or TEMP_30_mux_8;
	TEMP_31_res_1 <= TEMP_30_mux_1 or TEMP_30_mux_9;
	TEMP_31_res_2 <= TEMP_30_mux_2 or TEMP_30_mux_10;
	TEMP_31_res_3 <= TEMP_30_mux_3 or TEMP_30_mux_11;
	TEMP_31_res_4 <= TEMP_30_mux_4 or TEMP_30_mux_12;
	TEMP_31_res_5 <= TEMP_30_mux_5 or TEMP_30_mux_13;
	TEMP_31_res_6 <= TEMP_30_mux_6 or TEMP_30_mux_14;
	TEMP_31_res_7 <= TEMP_30_mux_7 or TEMP_30_mux_15;
	-- Layer End
	TEMP_32_res_0 <= TEMP_31_res_0 or TEMP_31_res_4;
	TEMP_32_res_1 <= TEMP_31_res_1 or TEMP_31_res_5;
	TEMP_32_res_2 <= TEMP_31_res_2 or TEMP_31_res_6;
	TEMP_32_res_3 <= TEMP_31_res_3 or TEMP_31_res_7;
	-- Layer End
	TEMP_33_res_0 <= TEMP_32_res_0 or TEMP_32_res_2;
	TEMP_33_res_1 <= TEMP_32_res_1 or TEMP_32_res_3;
	-- Layer End
	port_payload_7_o <= TEMP_33_res_0 or TEMP_33_res_1;
	-- Mux1H End

	entry_waiting_for_port_valid_0 <= oldest_entry_allocated_per_port_0 when entry_payload_valid_0_i else "00000000";
	entry_waiting_for_port_valid_1 <= oldest_entry_allocated_per_port_1 when entry_payload_valid_1_i else "00000000";
	entry_waiting_for_port_valid_2 <= oldest_entry_allocated_per_port_2 when entry_payload_valid_2_i else "00000000";
	entry_waiting_for_port_valid_3 <= oldest_entry_allocated_per_port_3 when entry_payload_valid_3_i else "00000000";
	entry_waiting_for_port_valid_4 <= oldest_entry_allocated_per_port_4 when entry_payload_valid_4_i else "00000000";
	entry_waiting_for_port_valid_5 <= oldest_entry_allocated_per_port_5 when entry_payload_valid_5_i else "00000000";
	entry_waiting_for_port_valid_6 <= oldest_entry_allocated_per_port_6 when entry_payload_valid_6_i else "00000000";
	entry_waiting_for_port_valid_7 <= oldest_entry_allocated_per_port_7 when entry_payload_valid_7_i else "00000000";
	entry_waiting_for_port_valid_8 <= oldest_entry_allocated_per_port_8 when entry_payload_valid_8_i else "00000000";
	entry_waiting_for_port_valid_9 <= oldest_entry_allocated_per_port_9 when entry_payload_valid_9_i else "00000000";
	entry_waiting_for_port_valid_10 <= oldest_entry_allocated_per_port_10 when entry_payload_valid_10_i else "00000000";
	entry_waiting_for_port_valid_11 <= oldest_entry_allocated_per_port_11 when entry_payload_valid_11_i else "00000000";
	entry_waiting_for_port_valid_12 <= oldest_entry_allocated_per_port_12 when entry_payload_valid_12_i else "00000000";
	entry_waiting_for_port_valid_13 <= oldest_entry_allocated_per_port_13 when entry_payload_valid_13_i else "00000000";
	entry_waiting_for_port_valid_14 <= oldest_entry_allocated_per_port_14 when entry_payload_valid_14_i else "00000000";
	entry_waiting_for_port_valid_15 <= oldest_entry_allocated_per_port_15 when entry_payload_valid_15_i else "00000000";
	-- Reduction Begin
	-- Reduce(port_valid_vec, entry_waiting_for_port_valid, or)
	TEMP_34_res_0 <= entry_waiting_for_port_valid_0 or entry_waiting_for_port_valid_8;
	TEMP_34_res_1 <= entry_waiting_for_port_valid_1 or entry_waiting_for_port_valid_9;
	TEMP_34_res_2 <= entry_waiting_for_port_valid_2 or entry_waiting_for_port_valid_10;
	TEMP_34_res_3 <= entry_waiting_for_port_valid_3 or entry_waiting_for_port_valid_11;
	TEMP_34_res_4 <= entry_waiting_for_port_valid_4 or entry_waiting_for_port_valid_12;
	TEMP_34_res_5 <= entry_waiting_for_port_valid_5 or entry_waiting_for_port_valid_13;
	TEMP_34_res_6 <= entry_waiting_for_port_valid_6 or entry_waiting_for_port_valid_14;
	TEMP_34_res_7 <= entry_waiting_for_port_valid_7 or entry_waiting_for_port_valid_15;
	-- Layer End
	TEMP_35_res_0 <= TEMP_34_res_0 or TEMP_34_res_4;
	TEMP_35_res_1 <= TEMP_34_res_1 or TEMP_34_res_5;
	TEMP_35_res_2 <= TEMP_34_res_2 or TEMP_34_res_6;
	TEMP_35_res_3 <= TEMP_34_res_3 or TEMP_34_res_7;
	-- Layer End
	TEMP_36_res_0 <= TEMP_35_res_0 or TEMP_35_res_2;
	TEMP_36_res_1 <= TEMP_35_res_1 or TEMP_35_res_3;
	-- Layer End
	port_valid_vec <= TEMP_36_res_0 or TEMP_36_res_1;
	-- Reduction End

	port_valid_0_o <= port_valid_vec(0);
	port_valid_1_o <= port_valid_vec(1);
	port_valid_2_o <= port_valid_vec(2);
	port_valid_3_o <= port_valid_vec(3);
	port_valid_4_o <= port_valid_vec(4);
	port_valid_5_o <= port_valid_vec(5);
	port_valid_6_o <= port_valid_vec(6);
	port_valid_7_o <= port_valid_vec(7);
	entry_port_transfer_0(0) <= entry_waiting_for_port_valid_0(0) and port_ready_0_i;
	entry_port_transfer_0(1) <= entry_waiting_for_port_valid_0(1) and port_ready_1_i;
	entry_port_transfer_0(2) <= entry_waiting_for_port_valid_0(2) and port_ready_2_i;
	entry_port_transfer_0(3) <= entry_waiting_for_port_valid_0(3) and port_ready_3_i;
	entry_port_transfer_0(4) <= entry_waiting_for_port_valid_0(4) and port_ready_4_i;
	entry_port_transfer_0(5) <= entry_waiting_for_port_valid_0(5) and port_ready_5_i;
	entry_port_transfer_0(6) <= entry_waiting_for_port_valid_0(6) and port_ready_6_i;
	entry_port_transfer_0(7) <= entry_waiting_for_port_valid_0(7) and port_ready_7_i;
	entry_port_transfer_1(0) <= entry_waiting_for_port_valid_1(0) and port_ready_0_i;
	entry_port_transfer_1(1) <= entry_waiting_for_port_valid_1(1) and port_ready_1_i;
	entry_port_transfer_1(2) <= entry_waiting_for_port_valid_1(2) and port_ready_2_i;
	entry_port_transfer_1(3) <= entry_waiting_for_port_valid_1(3) and port_ready_3_i;
	entry_port_transfer_1(4) <= entry_waiting_for_port_valid_1(4) and port_ready_4_i;
	entry_port_transfer_1(5) <= entry_waiting_for_port_valid_1(5) and port_ready_5_i;
	entry_port_transfer_1(6) <= entry_waiting_for_port_valid_1(6) and port_ready_6_i;
	entry_port_transfer_1(7) <= entry_waiting_for_port_valid_1(7) and port_ready_7_i;
	entry_port_transfer_2(0) <= entry_waiting_for_port_valid_2(0) and port_ready_0_i;
	entry_port_transfer_2(1) <= entry_waiting_for_port_valid_2(1) and port_ready_1_i;
	entry_port_transfer_2(2) <= entry_waiting_for_port_valid_2(2) and port_ready_2_i;
	entry_port_transfer_2(3) <= entry_waiting_for_port_valid_2(3) and port_ready_3_i;
	entry_port_transfer_2(4) <= entry_waiting_for_port_valid_2(4) and port_ready_4_i;
	entry_port_transfer_2(5) <= entry_waiting_for_port_valid_2(5) and port_ready_5_i;
	entry_port_transfer_2(6) <= entry_waiting_for_port_valid_2(6) and port_ready_6_i;
	entry_port_transfer_2(7) <= entry_waiting_for_port_valid_2(7) and port_ready_7_i;
	entry_port_transfer_3(0) <= entry_waiting_for_port_valid_3(0) and port_ready_0_i;
	entry_port_transfer_3(1) <= entry_waiting_for_port_valid_3(1) and port_ready_1_i;
	entry_port_transfer_3(2) <= entry_waiting_for_port_valid_3(2) and port_ready_2_i;
	entry_port_transfer_3(3) <= entry_waiting_for_port_valid_3(3) and port_ready_3_i;
	entry_port_transfer_3(4) <= entry_waiting_for_port_valid_3(4) and port_ready_4_i;
	entry_port_transfer_3(5) <= entry_waiting_for_port_valid_3(5) and port_ready_5_i;
	entry_port_transfer_3(6) <= entry_waiting_for_port_valid_3(6) and port_ready_6_i;
	entry_port_transfer_3(7) <= entry_waiting_for_port_valid_3(7) and port_ready_7_i;
	entry_port_transfer_4(0) <= entry_waiting_for_port_valid_4(0) and port_ready_0_i;
	entry_port_transfer_4(1) <= entry_waiting_for_port_valid_4(1) and port_ready_1_i;
	entry_port_transfer_4(2) <= entry_waiting_for_port_valid_4(2) and port_ready_2_i;
	entry_port_transfer_4(3) <= entry_waiting_for_port_valid_4(3) and port_ready_3_i;
	entry_port_transfer_4(4) <= entry_waiting_for_port_valid_4(4) and port_ready_4_i;
	entry_port_transfer_4(5) <= entry_waiting_for_port_valid_4(5) and port_ready_5_i;
	entry_port_transfer_4(6) <= entry_waiting_for_port_valid_4(6) and port_ready_6_i;
	entry_port_transfer_4(7) <= entry_waiting_for_port_valid_4(7) and port_ready_7_i;
	entry_port_transfer_5(0) <= entry_waiting_for_port_valid_5(0) and port_ready_0_i;
	entry_port_transfer_5(1) <= entry_waiting_for_port_valid_5(1) and port_ready_1_i;
	entry_port_transfer_5(2) <= entry_waiting_for_port_valid_5(2) and port_ready_2_i;
	entry_port_transfer_5(3) <= entry_waiting_for_port_valid_5(3) and port_ready_3_i;
	entry_port_transfer_5(4) <= entry_waiting_for_port_valid_5(4) and port_ready_4_i;
	entry_port_transfer_5(5) <= entry_waiting_for_port_valid_5(5) and port_ready_5_i;
	entry_port_transfer_5(6) <= entry_waiting_for_port_valid_5(6) and port_ready_6_i;
	entry_port_transfer_5(7) <= entry_waiting_for_port_valid_5(7) and port_ready_7_i;
	entry_port_transfer_6(0) <= entry_waiting_for_port_valid_6(0) and port_ready_0_i;
	entry_port_transfer_6(1) <= entry_waiting_for_port_valid_6(1) and port_ready_1_i;
	entry_port_transfer_6(2) <= entry_waiting_for_port_valid_6(2) and port_ready_2_i;
	entry_port_transfer_6(3) <= entry_waiting_for_port_valid_6(3) and port_ready_3_i;
	entry_port_transfer_6(4) <= entry_waiting_for_port_valid_6(4) and port_ready_4_i;
	entry_port_transfer_6(5) <= entry_waiting_for_port_valid_6(5) and port_ready_5_i;
	entry_port_transfer_6(6) <= entry_waiting_for_port_valid_6(6) and port_ready_6_i;
	entry_port_transfer_6(7) <= entry_waiting_for_port_valid_6(7) and port_ready_7_i;
	entry_port_transfer_7(0) <= entry_waiting_for_port_valid_7(0) and port_ready_0_i;
	entry_port_transfer_7(1) <= entry_waiting_for_port_valid_7(1) and port_ready_1_i;
	entry_port_transfer_7(2) <= entry_waiting_for_port_valid_7(2) and port_ready_2_i;
	entry_port_transfer_7(3) <= entry_waiting_for_port_valid_7(3) and port_ready_3_i;
	entry_port_transfer_7(4) <= entry_waiting_for_port_valid_7(4) and port_ready_4_i;
	entry_port_transfer_7(5) <= entry_waiting_for_port_valid_7(5) and port_ready_5_i;
	entry_port_transfer_7(6) <= entry_waiting_for_port_valid_7(6) and port_ready_6_i;
	entry_port_transfer_7(7) <= entry_waiting_for_port_valid_7(7) and port_ready_7_i;
	entry_port_transfer_8(0) <= entry_waiting_for_port_valid_8(0) and port_ready_0_i;
	entry_port_transfer_8(1) <= entry_waiting_for_port_valid_8(1) and port_ready_1_i;
	entry_port_transfer_8(2) <= entry_waiting_for_port_valid_8(2) and port_ready_2_i;
	entry_port_transfer_8(3) <= entry_waiting_for_port_valid_8(3) and port_ready_3_i;
	entry_port_transfer_8(4) <= entry_waiting_for_port_valid_8(4) and port_ready_4_i;
	entry_port_transfer_8(5) <= entry_waiting_for_port_valid_8(5) and port_ready_5_i;
	entry_port_transfer_8(6) <= entry_waiting_for_port_valid_8(6) and port_ready_6_i;
	entry_port_transfer_8(7) <= entry_waiting_for_port_valid_8(7) and port_ready_7_i;
	entry_port_transfer_9(0) <= entry_waiting_for_port_valid_9(0) and port_ready_0_i;
	entry_port_transfer_9(1) <= entry_waiting_for_port_valid_9(1) and port_ready_1_i;
	entry_port_transfer_9(2) <= entry_waiting_for_port_valid_9(2) and port_ready_2_i;
	entry_port_transfer_9(3) <= entry_waiting_for_port_valid_9(3) and port_ready_3_i;
	entry_port_transfer_9(4) <= entry_waiting_for_port_valid_9(4) and port_ready_4_i;
	entry_port_transfer_9(5) <= entry_waiting_for_port_valid_9(5) and port_ready_5_i;
	entry_port_transfer_9(6) <= entry_waiting_for_port_valid_9(6) and port_ready_6_i;
	entry_port_transfer_9(7) <= entry_waiting_for_port_valid_9(7) and port_ready_7_i;
	entry_port_transfer_10(0) <= entry_waiting_for_port_valid_10(0) and port_ready_0_i;
	entry_port_transfer_10(1) <= entry_waiting_for_port_valid_10(1) and port_ready_1_i;
	entry_port_transfer_10(2) <= entry_waiting_for_port_valid_10(2) and port_ready_2_i;
	entry_port_transfer_10(3) <= entry_waiting_for_port_valid_10(3) and port_ready_3_i;
	entry_port_transfer_10(4) <= entry_waiting_for_port_valid_10(4) and port_ready_4_i;
	entry_port_transfer_10(5) <= entry_waiting_for_port_valid_10(5) and port_ready_5_i;
	entry_port_transfer_10(6) <= entry_waiting_for_port_valid_10(6) and port_ready_6_i;
	entry_port_transfer_10(7) <= entry_waiting_for_port_valid_10(7) and port_ready_7_i;
	entry_port_transfer_11(0) <= entry_waiting_for_port_valid_11(0) and port_ready_0_i;
	entry_port_transfer_11(1) <= entry_waiting_for_port_valid_11(1) and port_ready_1_i;
	entry_port_transfer_11(2) <= entry_waiting_for_port_valid_11(2) and port_ready_2_i;
	entry_port_transfer_11(3) <= entry_waiting_for_port_valid_11(3) and port_ready_3_i;
	entry_port_transfer_11(4) <= entry_waiting_for_port_valid_11(4) and port_ready_4_i;
	entry_port_transfer_11(5) <= entry_waiting_for_port_valid_11(5) and port_ready_5_i;
	entry_port_transfer_11(6) <= entry_waiting_for_port_valid_11(6) and port_ready_6_i;
	entry_port_transfer_11(7) <= entry_waiting_for_port_valid_11(7) and port_ready_7_i;
	entry_port_transfer_12(0) <= entry_waiting_for_port_valid_12(0) and port_ready_0_i;
	entry_port_transfer_12(1) <= entry_waiting_for_port_valid_12(1) and port_ready_1_i;
	entry_port_transfer_12(2) <= entry_waiting_for_port_valid_12(2) and port_ready_2_i;
	entry_port_transfer_12(3) <= entry_waiting_for_port_valid_12(3) and port_ready_3_i;
	entry_port_transfer_12(4) <= entry_waiting_for_port_valid_12(4) and port_ready_4_i;
	entry_port_transfer_12(5) <= entry_waiting_for_port_valid_12(5) and port_ready_5_i;
	entry_port_transfer_12(6) <= entry_waiting_for_port_valid_12(6) and port_ready_6_i;
	entry_port_transfer_12(7) <= entry_waiting_for_port_valid_12(7) and port_ready_7_i;
	entry_port_transfer_13(0) <= entry_waiting_for_port_valid_13(0) and port_ready_0_i;
	entry_port_transfer_13(1) <= entry_waiting_for_port_valid_13(1) and port_ready_1_i;
	entry_port_transfer_13(2) <= entry_waiting_for_port_valid_13(2) and port_ready_2_i;
	entry_port_transfer_13(3) <= entry_waiting_for_port_valid_13(3) and port_ready_3_i;
	entry_port_transfer_13(4) <= entry_waiting_for_port_valid_13(4) and port_ready_4_i;
	entry_port_transfer_13(5) <= entry_waiting_for_port_valid_13(5) and port_ready_5_i;
	entry_port_transfer_13(6) <= entry_waiting_for_port_valid_13(6) and port_ready_6_i;
	entry_port_transfer_13(7) <= entry_waiting_for_port_valid_13(7) and port_ready_7_i;
	entry_port_transfer_14(0) <= entry_waiting_for_port_valid_14(0) and port_ready_0_i;
	entry_port_transfer_14(1) <= entry_waiting_for_port_valid_14(1) and port_ready_1_i;
	entry_port_transfer_14(2) <= entry_waiting_for_port_valid_14(2) and port_ready_2_i;
	entry_port_transfer_14(3) <= entry_waiting_for_port_valid_14(3) and port_ready_3_i;
	entry_port_transfer_14(4) <= entry_waiting_for_port_valid_14(4) and port_ready_4_i;
	entry_port_transfer_14(5) <= entry_waiting_for_port_valid_14(5) and port_ready_5_i;
	entry_port_transfer_14(6) <= entry_waiting_for_port_valid_14(6) and port_ready_6_i;
	entry_port_transfer_14(7) <= entry_waiting_for_port_valid_14(7) and port_ready_7_i;
	entry_port_transfer_15(0) <= entry_waiting_for_port_valid_15(0) and port_ready_0_i;
	entry_port_transfer_15(1) <= entry_waiting_for_port_valid_15(1) and port_ready_1_i;
	entry_port_transfer_15(2) <= entry_waiting_for_port_valid_15(2) and port_ready_2_i;
	entry_port_transfer_15(3) <= entry_waiting_for_port_valid_15(3) and port_ready_3_i;
	entry_port_transfer_15(4) <= entry_waiting_for_port_valid_15(4) and port_ready_4_i;
	entry_port_transfer_15(5) <= entry_waiting_for_port_valid_15(5) and port_ready_5_i;
	entry_port_transfer_15(6) <= entry_waiting_for_port_valid_15(6) and port_ready_6_i;
	entry_port_transfer_15(7) <= entry_waiting_for_port_valid_15(7) and port_ready_7_i;
	-- Reduction Begin
	-- Reduce(entry_reset_0, entry_port_transfer_0, or)
	TEMP_37_res(0) <= entry_port_transfer_0(0) or entry_port_transfer_0(4);
	TEMP_37_res(1) <= entry_port_transfer_0(1) or entry_port_transfer_0(5);
	TEMP_37_res(2) <= entry_port_transfer_0(2) or entry_port_transfer_0(6);
	TEMP_37_res(3) <= entry_port_transfer_0(3) or entry_port_transfer_0(7);
	-- Layer End
	TEMP_38_res(0) <= TEMP_37_res(0) or TEMP_37_res(2);
	TEMP_38_res(1) <= TEMP_37_res(1) or TEMP_37_res(3);
	-- Layer End
	entry_reset_0_o <= TEMP_38_res(0) or TEMP_38_res(1);
	-- Reduction End

	-- Reduction Begin
	-- Reduce(entry_reset_1, entry_port_transfer_1, or)
	TEMP_39_res(0) <= entry_port_transfer_1(0) or entry_port_transfer_1(4);
	TEMP_39_res(1) <= entry_port_transfer_1(1) or entry_port_transfer_1(5);
	TEMP_39_res(2) <= entry_port_transfer_1(2) or entry_port_transfer_1(6);
	TEMP_39_res(3) <= entry_port_transfer_1(3) or entry_port_transfer_1(7);
	-- Layer End
	TEMP_40_res(0) <= TEMP_39_res(0) or TEMP_39_res(2);
	TEMP_40_res(1) <= TEMP_39_res(1) or TEMP_39_res(3);
	-- Layer End
	entry_reset_1_o <= TEMP_40_res(0) or TEMP_40_res(1);
	-- Reduction End

	-- Reduction Begin
	-- Reduce(entry_reset_2, entry_port_transfer_2, or)
	TEMP_41_res(0) <= entry_port_transfer_2(0) or entry_port_transfer_2(4);
	TEMP_41_res(1) <= entry_port_transfer_2(1) or entry_port_transfer_2(5);
	TEMP_41_res(2) <= entry_port_transfer_2(2) or entry_port_transfer_2(6);
	TEMP_41_res(3) <= entry_port_transfer_2(3) or entry_port_transfer_2(7);
	-- Layer End
	TEMP_42_res(0) <= TEMP_41_res(0) or TEMP_41_res(2);
	TEMP_42_res(1) <= TEMP_41_res(1) or TEMP_41_res(3);
	-- Layer End
	entry_reset_2_o <= TEMP_42_res(0) or TEMP_42_res(1);
	-- Reduction End

	-- Reduction Begin
	-- Reduce(entry_reset_3, entry_port_transfer_3, or)
	TEMP_43_res(0) <= entry_port_transfer_3(0) or entry_port_transfer_3(4);
	TEMP_43_res(1) <= entry_port_transfer_3(1) or entry_port_transfer_3(5);
	TEMP_43_res(2) <= entry_port_transfer_3(2) or entry_port_transfer_3(6);
	TEMP_43_res(3) <= entry_port_transfer_3(3) or entry_port_transfer_3(7);
	-- Layer End
	TEMP_44_res(0) <= TEMP_43_res(0) or TEMP_43_res(2);
	TEMP_44_res(1) <= TEMP_43_res(1) or TEMP_43_res(3);
	-- Layer End
	entry_reset_3_o <= TEMP_44_res(0) or TEMP_44_res(1);
	-- Reduction End

	-- Reduction Begin
	-- Reduce(entry_reset_4, entry_port_transfer_4, or)
	TEMP_45_res(0) <= entry_port_transfer_4(0) or entry_port_transfer_4(4);
	TEMP_45_res(1) <= entry_port_transfer_4(1) or entry_port_transfer_4(5);
	TEMP_45_res(2) <= entry_port_transfer_4(2) or entry_port_transfer_4(6);
	TEMP_45_res(3) <= entry_port_transfer_4(3) or entry_port_transfer_4(7);
	-- Layer End
	TEMP_46_res(0) <= TEMP_45_res(0) or TEMP_45_res(2);
	TEMP_46_res(1) <= TEMP_45_res(1) or TEMP_45_res(3);
	-- Layer End
	entry_reset_4_o <= TEMP_46_res(0) or TEMP_46_res(1);
	-- Reduction End

	-- Reduction Begin
	-- Reduce(entry_reset_5, entry_port_transfer_5, or)
	TEMP_47_res(0) <= entry_port_transfer_5(0) or entry_port_transfer_5(4);
	TEMP_47_res(1) <= entry_port_transfer_5(1) or entry_port_transfer_5(5);
	TEMP_47_res(2) <= entry_port_transfer_5(2) or entry_port_transfer_5(6);
	TEMP_47_res(3) <= entry_port_transfer_5(3) or entry_port_transfer_5(7);
	-- Layer End
	TEMP_48_res(0) <= TEMP_47_res(0) or TEMP_47_res(2);
	TEMP_48_res(1) <= TEMP_47_res(1) or TEMP_47_res(3);
	-- Layer End
	entry_reset_5_o <= TEMP_48_res(0) or TEMP_48_res(1);
	-- Reduction End

	-- Reduction Begin
	-- Reduce(entry_reset_6, entry_port_transfer_6, or)
	TEMP_49_res(0) <= entry_port_transfer_6(0) or entry_port_transfer_6(4);
	TEMP_49_res(1) <= entry_port_transfer_6(1) or entry_port_transfer_6(5);
	TEMP_49_res(2) <= entry_port_transfer_6(2) or entry_port_transfer_6(6);
	TEMP_49_res(3) <= entry_port_transfer_6(3) or entry_port_transfer_6(7);
	-- Layer End
	TEMP_50_res(0) <= TEMP_49_res(0) or TEMP_49_res(2);
	TEMP_50_res(1) <= TEMP_49_res(1) or TEMP_49_res(3);
	-- Layer End
	entry_reset_6_o <= TEMP_50_res(0) or TEMP_50_res(1);
	-- Reduction End

	-- Reduction Begin
	-- Reduce(entry_reset_7, entry_port_transfer_7, or)
	TEMP_51_res(0) <= entry_port_transfer_7(0) or entry_port_transfer_7(4);
	TEMP_51_res(1) <= entry_port_transfer_7(1) or entry_port_transfer_7(5);
	TEMP_51_res(2) <= entry_port_transfer_7(2) or entry_port_transfer_7(6);
	TEMP_51_res(3) <= entry_port_transfer_7(3) or entry_port_transfer_7(7);
	-- Layer End
	TEMP_52_res(0) <= TEMP_51_res(0) or TEMP_51_res(2);
	TEMP_52_res(1) <= TEMP_51_res(1) or TEMP_51_res(3);
	-- Layer End
	entry_reset_7_o <= TEMP_52_res(0) or TEMP_52_res(1);
	-- Reduction End

	-- Reduction Begin
	-- Reduce(entry_reset_8, entry_port_transfer_8, or)
	TEMP_53_res(0) <= entry_port_transfer_8(0) or entry_port_transfer_8(4);
	TEMP_53_res(1) <= entry_port_transfer_8(1) or entry_port_transfer_8(5);
	TEMP_53_res(2) <= entry_port_transfer_8(2) or entry_port_transfer_8(6);
	TEMP_53_res(3) <= entry_port_transfer_8(3) or entry_port_transfer_8(7);
	-- Layer End
	TEMP_54_res(0) <= TEMP_53_res(0) or TEMP_53_res(2);
	TEMP_54_res(1) <= TEMP_53_res(1) or TEMP_53_res(3);
	-- Layer End
	entry_reset_8_o <= TEMP_54_res(0) or TEMP_54_res(1);
	-- Reduction End

	-- Reduction Begin
	-- Reduce(entry_reset_9, entry_port_transfer_9, or)
	TEMP_55_res(0) <= entry_port_transfer_9(0) or entry_port_transfer_9(4);
	TEMP_55_res(1) <= entry_port_transfer_9(1) or entry_port_transfer_9(5);
	TEMP_55_res(2) <= entry_port_transfer_9(2) or entry_port_transfer_9(6);
	TEMP_55_res(3) <= entry_port_transfer_9(3) or entry_port_transfer_9(7);
	-- Layer End
	TEMP_56_res(0) <= TEMP_55_res(0) or TEMP_55_res(2);
	TEMP_56_res(1) <= TEMP_55_res(1) or TEMP_55_res(3);
	-- Layer End
	entry_reset_9_o <= TEMP_56_res(0) or TEMP_56_res(1);
	-- Reduction End

	-- Reduction Begin
	-- Reduce(entry_reset_10, entry_port_transfer_10, or)
	TEMP_57_res(0) <= entry_port_transfer_10(0) or entry_port_transfer_10(4);
	TEMP_57_res(1) <= entry_port_transfer_10(1) or entry_port_transfer_10(5);
	TEMP_57_res(2) <= entry_port_transfer_10(2) or entry_port_transfer_10(6);
	TEMP_57_res(3) <= entry_port_transfer_10(3) or entry_port_transfer_10(7);
	-- Layer End
	TEMP_58_res(0) <= TEMP_57_res(0) or TEMP_57_res(2);
	TEMP_58_res(1) <= TEMP_57_res(1) or TEMP_57_res(3);
	-- Layer End
	entry_reset_10_o <= TEMP_58_res(0) or TEMP_58_res(1);
	-- Reduction End

	-- Reduction Begin
	-- Reduce(entry_reset_11, entry_port_transfer_11, or)
	TEMP_59_res(0) <= entry_port_transfer_11(0) or entry_port_transfer_11(4);
	TEMP_59_res(1) <= entry_port_transfer_11(1) or entry_port_transfer_11(5);
	TEMP_59_res(2) <= entry_port_transfer_11(2) or entry_port_transfer_11(6);
	TEMP_59_res(3) <= entry_port_transfer_11(3) or entry_port_transfer_11(7);
	-- Layer End
	TEMP_60_res(0) <= TEMP_59_res(0) or TEMP_59_res(2);
	TEMP_60_res(1) <= TEMP_59_res(1) or TEMP_59_res(3);
	-- Layer End
	entry_reset_11_o <= TEMP_60_res(0) or TEMP_60_res(1);
	-- Reduction End

	-- Reduction Begin
	-- Reduce(entry_reset_12, entry_port_transfer_12, or)
	TEMP_61_res(0) <= entry_port_transfer_12(0) or entry_port_transfer_12(4);
	TEMP_61_res(1) <= entry_port_transfer_12(1) or entry_port_transfer_12(5);
	TEMP_61_res(2) <= entry_port_transfer_12(2) or entry_port_transfer_12(6);
	TEMP_61_res(3) <= entry_port_transfer_12(3) or entry_port_transfer_12(7);
	-- Layer End
	TEMP_62_res(0) <= TEMP_61_res(0) or TEMP_61_res(2);
	TEMP_62_res(1) <= TEMP_61_res(1) or TEMP_61_res(3);
	-- Layer End
	entry_reset_12_o <= TEMP_62_res(0) or TEMP_62_res(1);
	-- Reduction End

	-- Reduction Begin
	-- Reduce(entry_reset_13, entry_port_transfer_13, or)
	TEMP_63_res(0) <= entry_port_transfer_13(0) or entry_port_transfer_13(4);
	TEMP_63_res(1) <= entry_port_transfer_13(1) or entry_port_transfer_13(5);
	TEMP_63_res(2) <= entry_port_transfer_13(2) or entry_port_transfer_13(6);
	TEMP_63_res(3) <= entry_port_transfer_13(3) or entry_port_transfer_13(7);
	-- Layer End
	TEMP_64_res(0) <= TEMP_63_res(0) or TEMP_63_res(2);
	TEMP_64_res(1) <= TEMP_63_res(1) or TEMP_63_res(3);
	-- Layer End
	entry_reset_13_o <= TEMP_64_res(0) or TEMP_64_res(1);
	-- Reduction End

	-- Reduction Begin
	-- Reduce(entry_reset_14, entry_port_transfer_14, or)
	TEMP_65_res(0) <= entry_port_transfer_14(0) or entry_port_transfer_14(4);
	TEMP_65_res(1) <= entry_port_transfer_14(1) or entry_port_transfer_14(5);
	TEMP_65_res(2) <= entry_port_transfer_14(2) or entry_port_transfer_14(6);
	TEMP_65_res(3) <= entry_port_transfer_14(3) or entry_port_transfer_14(7);
	-- Layer End
	TEMP_66_res(0) <= TEMP_65_res(0) or TEMP_65_res(2);
	TEMP_66_res(1) <= TEMP_65_res(1) or TEMP_65_res(3);
	-- Layer End
	entry_reset_14_o <= TEMP_66_res(0) or TEMP_66_res(1);
	-- Reduction End

	-- Reduction Begin
	-- Reduce(entry_reset_15, entry_port_transfer_15, or)
	TEMP_67_res(0) <= entry_port_transfer_15(0) or entry_port_transfer_15(4);
	TEMP_67_res(1) <= entry_port_transfer_15(1) or entry_port_transfer_15(5);
	TEMP_67_res(2) <= entry_port_transfer_15(2) or entry_port_transfer_15(6);
	TEMP_67_res(3) <= entry_port_transfer_15(3) or entry_port_transfer_15(7);
	-- Layer End
	TEMP_68_res(0) <= TEMP_67_res(0) or TEMP_67_res(2);
	TEMP_68_res(1) <= TEMP_67_res(1) or TEMP_67_res(3);
	-- Layer End
	entry_reset_15_o <= TEMP_68_res(0) or TEMP_68_res(1);
	-- Reduction End


end architecture;
