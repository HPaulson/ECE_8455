-- HW4.vhd
-- Rotaiting display of DE1 on the 7-seg
-- Engineer: Hunter Paulson
-- Sep. 2026

library ieee;                                   
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

ENTITY HW4 is
	PORT(
		CLOCK_50	:  IN   STD_LOGIC;
		KEY 		:  IN   STD_LOGIC_VECTOR(3 DOWNTO 0);
		HEX0 		:  OUT  STD_LOGIC_VECTOR(0 TO 6);
		HEX1 		:  OUT  STD_LOGIC_VECTOR(0 TO 6);
		HEX2 		:  OUT  STD_LOGIC_VECTOR(0 TO 6);
		HEX3 		:  OUT  STD_LOGIC_VECTOR(0 TO 6);
		HEX4 		:  OUT  STD_LOGIC_VECTOR(0 TO 6);
		HEX5 		:  OUT  STD_LOGIC_VECTOR(0 TO 6)
	);
	
END entity;

ARCHITECTURE Logic of HW4 is

---------COMPONENTS--------------

	component Counter3b is
		PORT
		(
			aclr		: IN STD_LOGIC ;
			clock		: IN STD_LOGIC ;
			q			: OUT STD_LOGIC_VECTOR (2 DOWNTO 0)
		);
		
	END component;
	component Counter26b IS
		PORT
		(
			aclr		: IN STD_LOGIC ;
			clock		: IN STD_LOGIC ;
			q			: OUT STD_LOGIC_VECTOR (25 DOWNTO 0)
		);
	END component;

----------INTERNAL SIGNALS-------------

	signal pause	: std_logic;

	signal clock_cycle_count		: STD_LOGIC_VECTOR (25 DOWNTO 0);
	signal clock_cycle_reset		: std_logic;
	
	signal clk_1Hz		: std_logic;
	signal state			: STD_LOGIC_VECTOR (2 DOWNTO 0);
	signal state_reset	: std_logic;
	
	constant clock_divide_by	: integer 								:= 50_000_000; -- 50_000_000;
	constant display_blank		: std_logic_vector(6 downto 0)	:= "1111111";
	constant display_D 			: std_logic_vector(6 downto 0)	:= "1000010";
	constant display_E 			: std_logic_vector(6 downto 0)	:= "0110000";
	constant display_1 			: std_logic_vector(6 downto 0)	:= "1111001";

-----------------------

	BEGIN
	
		pause <= KEY(3);
		
---------1MHz CLOCK COUNTER--------------

		Clock	: Counter26b PORT MAP(
			clock => CLOCK_50,
			aclr	=>	clock_cycle_reset,
			q		=>	clock_cycle_count
		);
		
		
		PROCESS(clock_cycle_count)
		BEGIN
			if to_integer(unsigned(clock_cycle_count)) >= clock_divide_by then
				clock_cycle_reset <= '1';
				clk_1Hz <= pause; -- if pause is pressed (=0), we skip this clock cycle.
			else
				clock_cycle_reset <= '0';
				clk_1Hz <= '0';
			end if;
		END PROCESS;
		
----------STATE COUNTER-------------

		
		Counter : Counter3b PORT MAP(
			aclr => state_reset,
			clock => clk_1Hz,
			q		=> state
		);
		
		PROCESS(state)
		BEGIN
			case state is
			
				when "000" =>
					state_reset <= '0';
					HEX5	<= display_blank;
					HEX4	<= display_blank;
					HEX3	<= display_blank;
					HEX2	<= display_D;
					HEX1	<= display_E;
					HEX0	<=	display_1;
					
				when "001" =>
					state_reset <= '0';
					HEX5	<= display_blank;
					HEX4	<= display_blank;
					HEX3	<= display_D;
					HEX2	<= display_E;
					HEX1	<= display_1;
					HEX0	<=	display_blank;
					
				when "010" =>
					state_reset <= '0';
					HEX5	<= display_blank;
					HEX4	<= display_D;
					HEX3	<= display_E;
					HEX2	<= display_1;
					HEX1	<= display_blank;
					HEX0	<=	display_blank;
					
				when "011" =>
					state_reset <= '0';
					HEX5	<= display_D;
					HEX4	<= display_E;
					HEX3	<= display_1;
					HEX2	<= display_blank;
					HEX1	<= display_blank;
					HEX0	<=	display_blank;
					
				when "100" =>
					state_reset <= '0';
					HEX5	<= display_E;
					HEX4	<= display_1;
					HEX3	<= display_blank;
					HEX2	<= display_blank;
					HEX1	<= display_blank;
					HEX0	<=	display_D;
					
				when "101" =>
					state_reset <= '0';
					HEX5	<= display_1;
					HEX4	<= display_blank;
					HEX3	<= display_blank;
					HEX2	<= display_blank;
					HEX1	<= display_D;
					HEX0	<=	display_E;
					
				when others =>
					state_reset <= '1';
					
			END case;
	END process;
	
-----------------------

END architecture;