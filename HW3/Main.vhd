-- Main.vhd
-- Counts button presses and displays them on the 7-seg display
-- Engineer: Hunter Paulson
-- Sep. 2026

LIBRARY ieee;                                   
USE ieee.std_logic_1164.all;

ENTITY Main IS
  PORT(
    Increment, Reset 	: IN 	STD_LOGIC;
	 Count_Binary			: OUT STD_LOGIC_VECTOR(7 downto 0);
	 Count_7Seg	  			: OUT	STD_LOGIC_VECTOR(13 DOWNTO 0)
  );
END Main;

ARCHITECTURE Behavior OF Main IS

	COMPONENT Counter
    PORT (
        aclr  : IN STD_LOGIC;
        clock : IN STD_LOGIC;
        q     : OUT STD_LOGIC_VECTOR (7 DOWNTO 0)
    );
	END COMPONENT Counter;
	
	COMPONENT binary_to_bcd is
	 PORT (
		  binary_in : IN  STD_LOGIC_VECTOR(7 DOWNTO 0);
		  hundreds  : OUT STD_LOGIC_VECTOR(3 DOWNTO 0);
		  tens      : OUT STD_LOGIC_VECTOR(3 DOWNTO 0);
		  ones      : OUT STD_LOGIC_VECTOR(3 DOWNTO 0)
	 );
	END COMPONENT binary_to_bcd;
	
	COMPONENT seven_led IS
	  PORT(
		 W : IN STD_LOGIC_VECTOR(3 DOWNTO 0);
		 F : OUT STD_LOGIC_VECTOR(0 TO 6)
	  );
	END COMPONENT seven_led;
	
	SIGNAL Count_Binary_Internal 		 	  : STD_LOGIC_VECTOR(7 DOWNTO 0);
	SIGNAL Digit_Count_Tens  	 		 	  : STD_LOGIC_VECTOR(3 downto 0);
	SIGNAL Digit_Count_Hundreds  			  : STD_LOGIC_VECTOR(3 downto 0);

BEGIN
	Count_Binary <= Count_Binary_Internal;

	Count	:	Counter
		PORT MAP (
			aclr  => Reset,
			clock => Increment,
			q     => Count_Binary_Internal
		);
		
	BinToDigit	:	binary_to_bcd
		PORT MAP (
			binary_in  => Count_Binary_Internal,
			tens => Digit_Count_Hundreds,
			ones     => Digit_Count_Tens
		);
		
	DisplayHunreds	:	seven_led
		PORT MAP (
			W  => Digit_Count_Hundreds,
			F => Count_7Seg(13 downto 7)
		);
		
	DisplayTens	:	seven_led
		PORT MAP (
			W  => Digit_Count_Tens,
			F => Count_7Seg(6 downto 0)
		);
END Behavior;
