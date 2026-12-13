-- HW5.vhd
-- Morse Decoder
-- Engineer: Hunter Paulson
-- Oct. 2026

library ieee;                                   
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

ENTITY HW5 is
	PORT(
		CLOCK_50	:  IN   STD_LOGIC;
		KEY 		:  IN   STD_LOGIC_VECTOR(1 DOWNTO 0); -- Active low
		SW 		:  IN   STD_LOGIC_VECTOR(2 DOWNTO 0);
		LEDR		:	OUT	  STD_LOGIC_VECTOR(9 downto 0)

	);
	
END entity;

ARCHITECTURE Logic of HW5 is

---------COMPONENTS--------------

	component Counter26b IS
		PORT
		(
			aclr		: IN STD_LOGIC ;
			clock		: IN STD_LOGIC ;
			q			: OUT STD_LOGIC_VECTOR (25 DOWNTO 0)
		);
	END component;
	 

	component Counter3b IS
		PORT
		(
			cnt_en	: IN STD_LOGIC ;
			aclr		: IN STD_LOGIC ;
			aload		: IN STD_LOGIC ;
			clock		: IN STD_LOGIC ;
			data		: IN STD_LOGIC_VECTOR (2 DOWNTO 0);
			q			: OUT STD_LOGIC_VECTOR (2 DOWNTO 0)
		);
	END component;
	
	component ShiftReg IS
		PORT
		(
			aclr		: IN STD_LOGIC ;
			clock		: IN STD_LOGIC ;
			data		: IN STD_LOGIC_VECTOR (3 DOWNTO 0);
			load		: IN STD_LOGIC ;
			enable	: IN STD_LOGIC ;
			q			: OUT STD_LOGIC_VECTOR (3 DOWNTO 0)

		);
	END component;

----------INTERNAL SIGNALS-------------

	signal clock_cycle_count		: STD_LOGIC_VECTOR (25 DOWNTO 0);
	signal clock_cycle_reset		: std_logic;
	constant clock_divide_by	: integer 								:= 25_000_000; -- Sim: 25, Board: 25_000_000
	signal clk_2Hz			: std_logic; 
		
	signal load_en			: std_logic;
	signal next_signal	: std_logic;
	signal morse_length 	: std_logic_vector(2 downto 0); 
	signal flashes_left	: std_logic_vector(2 downto 0);
	
	signal morse_signals	: std_logic_vector(3 downto 0);
	signal morse_reg_q	: std_logic_vector(3 downto 0);
		
	type STATE_Enum is (IDLE, DOT, DASH1, DASH2, DASH3);
	signal state : STATE_Enum := IDLE;
	signal clear: std_logic;
	signal reg_enable : std_logic;
	
	BEGIN
			
----------------------

	Clock	: Counter26b PORT MAP(
		clock => CLOCK_50,
		aclr	=>	clock_cycle_reset,
		q		=>	clock_cycle_count
	);
	
	MorseLength	: Counter3b PORT MAP(
		aclr		=> clear,
		aload 	=> load_en,
		clock		=>	clk_2Hz,
		data 		=> morse_length,
		q 			=> flashes_left,
		cnt_en	=> next_signal
	);
	
	MorseSignals	: ShiftReg PORT MAP(
		aclr		=> clear,
		load 		=> load_en,
		clock		=>	clk_2Hz,
		data 		=> morse_signals,
		q 			=> morse_reg_q,
		enable	=> reg_enable
	);
	
	
-----------------------
		clear       <= NOT KEY(0);
		load_en     <= NOT KEY(1);
		reg_enable  <= next_signal OR load_en;
		next_signal <= '1' when (state = DOT OR state = DASH3) else '0';
		LEDR(0) <= '0' when state = IDLE else '1';

		
		PROCESS(clock_cycle_count) BEGIN
			if to_integer(unsigned(clock_cycle_count)) >= (clock_divide_by / 2) then
				if to_integer(unsigned(clock_cycle_count)) >= clock_divide_by then
					clock_cycle_reset <= '1';
				else clk_2Hz <= '1';
				end if;
			else
				clock_cycle_reset <= '0';
				clk_2Hz <= '0';
			end if;
		END PROCESS;
	
		PROCESS(SW) BEGIN
				case SW is
					-- Dash is 1, Dot is 0. Reverse order (LSB is played first).
					when "000" => -- A
						morse_signals	<= "0010"; -- dot dash blank blank
						morse_length	<= "010";
					when "001" => -- B
						morse_signals <= "0001";
						morse_length <= "100";
					when "010" => -- C
						morse_signals <= "0101";
						morse_length <= "100";
					when "011" => -- D
						morse_signals <= "0001";
						morse_length <= "011";
					when "100" => -- E
						morse_signals <= "0000";
						morse_length <= "001";
					when "101" => -- F
						morse_signals <= "0100";
						morse_length <= "100";
					when "110" => -- G
						morse_signals <= "0011";
						morse_length <= "011";
					when "111" => -- H
						morse_signals <= "0000";
						morse_length <= "100";
					when others =>
						morse_signals <= "0000";
						morse_length <= "100";
				END CASE;
	END process;
	
	
	PROCESS(clk_2Hz) BEGIN
		IF (rising_edge(clk_2Hz)) THEN
			IF (clear = '1') then state <= IDLE;
			ELSE case state is
				when DOT =>
					state <= IDLE;
				when DASH1 =>
					state <= DASH2;
				when DASH2 =>
					state <= DASH3;
				when DASH3 =>
					state <= IDLE;
				when IDLE =>
					IF (flashes_left /= "000" AND load_en = '0') THEN
						IF morse_reg_q(0) = '0' THEN
							state <= DOT;
						ELSE state <= DASH1;
						END IF;
					ELSE state <= IDLE;
					END IF;
				when others =>
					state <= IDLE;
			END CASE;
			END IF;
		END IF;
	END process;
END;
