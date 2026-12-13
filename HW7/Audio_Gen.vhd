library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity Audio_Gen is
	port(	
		CLOCK_50 : in std_logic;
		SW : in std_logic_vector(9 downto 0);
		KEY : in std_logic_vector(3 downto 0);
		FPGA_I2C_SCLK : out std_logic;
		FPGA_I2C_SDAT : inout std_logic;
		AUD_XCK : buffer std_logic;
		AUD_BCLK : inout std_logic;
		AUD_ADCLRCK : out std_logic;
		AUD_ADCDAT : in std_logic;
		AUD_DACLRCK : buffer std_logic;
		AUD_DACDAT : out std_logic
		);
end;

architecture DE1_SoC of Audio_Gen is
	signal Lin, Rout : signed(15 downto 0);
	signal wave : signed(15 downto 0);
	signal rand_LFSR, rand_LCG : std_logic_vector(31 downto 0);
	signal reset : std_logic;
	signal freq : std_logic_vector(15 downto 0);
	signal seed : std_logic_vector(31 downto 0);

begin
	reset <= NOT key(0);
	freq <= x"0" & SW(7 downto 0) & x"0";
	seed <= x"000000" & SW(7 downto 0);
	Rout <= 	wave when SW(9) = '0' else
				signed(rand_LFSR(15 downto 0)) when SW(8) = '0' else
				signed(rand_LCG(15 downto 0));

	Waveform_Synth: entity work.Wavetable
	generic map (
		SAMPLE_RATE => 48 --in KHz
		)
	port map(	
		clock => AUD_DACLRCK,
		reset => reset,
		waveform_type => SW(8),
		freq => freq,
		wave => wave
		);
		
	White_Noise_LFSR: entity work.random_LFSR port map
		(	clock => AUD_DACLRCK,
			reset => reset,
			rand	=> rand_LFSR,
			seed	=> seed
		);

	White_Noise_LCG: entity work.random_LCG port map
		(	clock => AUD_DACLRCK,
			reset => reset,
			rand	=> rand_LCG,
			seed	=> seed
		);
		
	Audio_interface: entity work.Audio
	Generic map (
		SAMPLE_RATE => 48 --in KHz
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
		Lin => Lin,
		Rout => Rout,
		Lout => Lin
		);
end architecture DE1_SoC;
