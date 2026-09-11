-- Copyright (C) 2018  Intel Corporation. All rights reserved.
-- Your use of Intel Corporation's design tools, logic functions 
-- and other software and tools, and its AMPP partner logic 
-- functions, and any output files from any of the foregoing 
-- (including device programming or simulation files), and any 
-- associated documentation or information are expressly subject 
-- to the terms and conditions of the Intel Program License 
-- Subscription Agreement, the Intel Quartus Prime License Agreement,
-- the Intel FPGA IP License Agreement, or other applicable license
-- agreement, including, without limitation, that your use is for
-- the sole purpose of programming logic devices manufactured by
-- Intel and sold by Intel or its authorized distributors.  Please
-- refer to the applicable agreement for further details.

-- PROGRAM		"Quartus Prime"
-- VERSION		"Version 18.1.0 Build 625 09/12/2018 SJ Lite Edition"
-- CREATED		"Sun Aug 30 10:33:31 2026"

LIBRARY ieee;
USE ieee.std_logic_1164.all; 

LIBRARY work;

ENTITY HQ1 IS 
	PORT
	(
		CLK :  IN  STD_LOGIC;
		CLR :  IN  STD_LOGIC;
		Q :  OUT  STD_LOGIC_VECTOR(2 DOWNTO 0)
	);
END HQ1;

ARCHITECTURE bdf_type OF HQ1 IS 

SIGNAL	Q_ALTERA_SYNTHESIZED :  STD_LOGIC_VECTOR(2 DOWNTO 0);
SIGNAL	SYNTHESIZED_WIRE_0 :  STD_LOGIC;
SIGNAL	SYNTHESIZED_WIRE_1 :  STD_LOGIC;
SIGNAL	SYNTHESIZED_WIRE_2 :  STD_LOGIC;
SIGNAL	SYNTHESIZED_WIRE_3 :  STD_LOGIC;
SIGNAL	SYNTHESIZED_WIRE_4 :  STD_LOGIC;
SIGNAL	SYNTHESIZED_WIRE_5 :  STD_LOGIC;
SIGNAL	SYNTHESIZED_WIRE_6 :  STD_LOGIC;
SIGNAL	SYNTHESIZED_WIRE_7 :  STD_LOGIC;


BEGIN 



PROCESS(CLK,CLR)
BEGIN
IF (CLR = '0') THEN
	Q_ALTERA_SYNTHESIZED(0) <= '0';
ELSIF (RISING_EDGE(CLK)) THEN
	Q_ALTERA_SYNTHESIZED(0) <= SYNTHESIZED_WIRE_0;
END IF;
END PROCESS;


PROCESS(CLK,CLR)
BEGIN
IF (CLR = '0') THEN
	Q_ALTERA_SYNTHESIZED(1) <= '0';
ELSIF (RISING_EDGE(CLK)) THEN
	Q_ALTERA_SYNTHESIZED(1) <= SYNTHESIZED_WIRE_1;
END IF;
END PROCESS;


PROCESS(CLK,CLR)
BEGIN
IF (CLR = '0') THEN
	Q_ALTERA_SYNTHESIZED(2) <= '0';
ELSIF (RISING_EDGE(CLK)) THEN
	Q_ALTERA_SYNTHESIZED(2) <= Q_ALTERA_SYNTHESIZED(0);
END IF;
END PROCESS;


SYNTHESIZED_WIRE_0 <= SYNTHESIZED_WIRE_2 OR SYNTHESIZED_WIRE_3;


SYNTHESIZED_WIRE_3 <= NOT(Q_ALTERA_SYNTHESIZED(2));



SYNTHESIZED_WIRE_2 <= SYNTHESIZED_WIRE_4 AND Q_ALTERA_SYNTHESIZED(0);


SYNTHESIZED_WIRE_4 <= NOT(Q_ALTERA_SYNTHESIZED(1));



SYNTHESIZED_WIRE_1 <= SYNTHESIZED_WIRE_5 AND SYNTHESIZED_WIRE_6;


SYNTHESIZED_WIRE_5 <= NOT(Q_ALTERA_SYNTHESIZED(1));



SYNTHESIZED_WIRE_6 <= SYNTHESIZED_WIRE_7 OR Q_ALTERA_SYNTHESIZED(0);


SYNTHESIZED_WIRE_7 <= NOT(Q_ALTERA_SYNTHESIZED(2));


Q <= Q_ALTERA_SYNTHESIZED;

END bdf_type;