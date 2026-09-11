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
-- CREATED		"Fri Sep 04 19:10:25 2026"

LIBRARY ieee;
USE ieee.std_logic_1164.all; 

LIBRARY work;

ENTITY HW2 IS 
	PORT
	(
		KEY :  IN  STD_LOGIC_VECTOR(1 DOWNTO 0);
		SW :  IN  STD_LOGIC_VECTOR(7 DOWNTO 0);
		HEX0 :  OUT  STD_LOGIC_VECTOR(0 TO 6);
		HEX1 :  OUT  STD_LOGIC_VECTOR(0 TO 6);
		LEDR :  OUT  STD_LOGIC_VECTOR(9 DOWNTO 0)
	);
END HW2;

ARCHITECTURE bdf_type OF HW2 IS 

COMPONENT addr8b
	PORT(dataa : IN STD_LOGIC_VECTOR(7 DOWNTO 0);
		 datab : IN STD_LOGIC_VECTOR(7 DOWNTO 0);
		 overflow : OUT STD_LOGIC;
		 result : OUT STD_LOGIC_VECTOR(7 DOWNTO 0)
	);
END COMPONENT;

COMPONENT reg8b
	PORT(load : IN STD_LOGIC;
		 clock : IN STD_LOGIC;
		 aclr : IN STD_LOGIC;
		 data : IN STD_LOGIC_VECTOR(7 DOWNTO 0);
		 q : OUT STD_LOGIC_VECTOR(7 DOWNTO 0)
	);
END COMPONENT;

COMPONENT decode7seg
	PORT(SW : IN STD_LOGIC_VECTOR(3 DOWNTO 0);
		 HEX0 : OUT STD_LOGIC_VECTOR(0 TO 6);
		 LEDR : OUT STD_LOGIC_VECTOR(3 DOWNTO 0)
	);
END COMPONENT;

SIGNAL	ADD :  STD_LOGIC;
SIGNAL	CLEAR :  STD_LOGIC;
SIGNAL	HIGH :  STD_LOGIC;
SIGNAL	LED :  STD_LOGIC_VECTOR(7 DOWNTO 0);
SIGNAL	LOW :  STD_LOGIC;
SIGNAL	OVERFLOW :  STD_LOGIC;
SIGNAL	S :  STD_LOGIC_VECTOR(7 DOWNTO 0);
SIGNAL	X :  STD_LOGIC_VECTOR(7 DOWNTO 0);
SIGNAL	SYNTHESIZED_WIRE_0 :  STD_LOGIC_VECTOR(7 DOWNTO 0);
SIGNAL	SYNTHESIZED_WIRE_1 :  STD_LOGIC;


BEGIN 



b2v_inst : addr8b
PORT MAP(dataa => X,
		 datab => S,
		 overflow => SYNTHESIZED_WIRE_1,
		 result => SYNTHESIZED_WIRE_0);


b2v_inst1 : reg8b
PORT MAP(load => HIGH,
		 clock => ADD,
		 aclr => CLEAR,
		 data => SYNTHESIZED_WIRE_0,
		 q => S);




b2v_inst3 : decode7seg
PORT MAP(SW => S(3 DOWNTO 0),
		 HEX0 => HEX0,
		 LEDR => LED(3 DOWNTO 0));


b2v_inst4 : decode7seg
PORT MAP(SW => S(7 DOWNTO 4),
		 HEX0 => HEX1,
		 LEDR => LED(7 DOWNTO 4));


CLEAR <= NOT(KEY(1));



PROCESS(ADD,CLEAR)
BEGIN
IF (CLEAR = '0') THEN
	OVERFLOW <= '0';
ELSIF (RISING_EDGE(ADD)) THEN
	OVERFLOW <= SYNTHESIZED_WIRE_1;
END IF;
END PROCESS;

ADD <= KEY(0);
X <= SW;
LEDR(9) <= OVERFLOW;
LEDR(8) <= LOW;
LEDR(7 DOWNTO 0) <= LED;

ADD <= KEY(0);
HIGH <= '1';
LOW <= '0';
END bdf_type;