-- DE board AUDIO CODEC sample code
-- Major components: Audio interface, ARAM (blockRAM) X 2 (left & right), AUDIO memory control
-- From Chapter 8 of the textbook "Modern Digital Designs with EDA, VHDL and FPGA"
-- Read the chapter for more details
-- Tested on the DE1-SoC board

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity Echo_Test is
	port(	CLOCK_50 : in std_logic;
			SW : in std_logic_vector(9 downto 0);
			KEY : in std_logic_vector(3 downto 0);
			LEDR: out std_logic_vector(9 downto 0);
			FPGA_I2C_SCLK : out std_logic;
			FPGA_I2C_SDAT : inout std_logic;
			AUD_XCK : buffer std_logic;
			AUD_BCLK : inout std_logic;
			AUD_ADCLRCK : out std_logic;
			AUD_ADCDAT : in std_logic;
			AUD_DACLRCK : out std_logic;
			AUD_DACDAT : out std_logic
			);
end entity;

architecture DE1_SoC of Echo_Test is
	signal L_rd, R_rd, L_full, R_full : std_logic;
	signal L_wr, R_wr, Ldone, Rdone : std_logic;
	signal Lin, Rin, Lout, Rout : signed(15 downto 0);
	signal ML, MR : std_logic_vector(15 downto 0);
	signal L_echo, R_echo : signed(15 downto 0);
	signal reset : std_logic;
	
	type sstate is (s1, s2, s3, s4, s5, s6, s7);
	signal RCV : sstate;

begin
	reset <= NOT key(0);
  Audio_interface: entity work.Audio		--configuration map
  Generic map (SAMPLE_RATE => 48 --in KHz
					)
  Port map (
		clock => clock_50,
		reset => reset,
		AUD_XCK => AUD_XCK,
		I2C_SCLK => FPGA_I2C_SCLK,
      I2C_SDAT => FPGA_I2C_SDAT,
		AUD_BCLK => AUD_BCLK,
		AUD_DACLRCK => AUD_DACLRCK,
		AUD_ADCLRCK => AUD_ADCLRCK,
		AUD_ADCDAT => AUD_ADCDAT,
		AUD_DACDAT => AUD_DACDAT,
		Rin => Rin,
		Lin => Lin,
		Rout => Rout,
		Lout => Lout,
		Rdone => Rdone,
		Ldone => Ldone
		);
--------------------------------------------------------------
--Audio Memories: 4K x 16 x 2 channels
--------------------------------------------------------------
	FIFO_Left : entity work.circular_FIFO port map(
		clk      => AUD_XCK,
		reset    => reset,
		rd       => L_rd,
		wr       => L_wr,
		data_in  => std_logic_vector(Lin),
		full     => L_full,
		data_out => ML
	);
	FIFO_Right : entity work.circular_FIFO port map(
		clk      => AUD_XCK,
		reset    => reset,
		rd       => R_rd,
		wr       => R_wr,
		data_in  => std_logic_vector(Rin),
		full     => R_full,
		data_out => MR
	);
--------------------------------------------------------------
	LEDR(0) <= SW(0);
-------------------------------------------------------------
-- SW(0)=0 send out Lin/Rin (bypass)
-- SW(0)=1 send out L_echo/R_echo (echo)
--------------------------------------------------------------
	Audio_Mem_control: process(AUD_XCK, key(0))
	begin
		if(key(0) = '0') then			
			L_echo <= x"0000";
			R_echo <= x"0000";
			L_wr <= '0';
			R_wr <= '0';
			L_rd <= '0';
			R_rd <= '0';
			RCV <= s1;	
		elsif(AUD_XCK'event AND AUD_XCK = '1') then
			case RCV is
				when s1 =>	
					R_wr <= '0';
					if(Ldone='1') then RCV <= s2; end if;
				when s2 =>	
					L_echo <= Lin/2 + signed(ML)/2;
					L_rd <= L_full;
					RCV <= s3;
				when s3 =>
					L_rd <= '0';
					L_wr <= '1';
					if(SW(0)='0') then 
						Lout <= Lin; 
					else 
						Lout <= L_echo; 
					end if; 
					RCV <= s4;
				when s4 =>	
					L_wr <= '0';
					if(Rdone='1') then RCV <= s5; end if;
				when s5 =>	
					R_echo <= Rin/2 + signed(MR)/2;
					R_rd <= R_full;
					RCV <= s6;
				when s6 =>
					R_rd <= '0';
					R_wr <= '1';
					if(SW(0)='0') then 
						Rout <= Rin; 
					else 
						Rout <= R_echo; 
					end if; 
					RCV <= s7;	
				when s7 =>
					R_wr <= '0';
					RCV <= s1;
				when others =>
					RCV <= s1;
			end case;
		end if;		
	end process;
end architecture DE1_SoC;
