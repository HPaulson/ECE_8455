library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity circular_FIFO is
	generic (DEPTH : natural := 98304);
	port(	clk, reset, rd, wr : in  std_logic;
			data_in            : in  std_logic_vector(15 downto 0);
			full, empty        : out std_logic;
			rd_ptr, wr_ptr     : out std_logic_vector(16 downto 0);
			data_out           : out std_logic_vector(15 downto 0)
			);
end entity;

architecture Logic of circular_FIFO is
	signal wr_p, rd_p      : unsigned(16 downto 0);
	signal wr_en, rd_en    : std_logic;
	signal full_i, empty_i : std_logic;
	signal wr_next         : unsigned(16 downto 0);
	constant zero_17b: unsigned(16 downto 0) := to_unsigned(0,17); 

begin
	wr_en <= wr AND (NOT full_i);
	rd_en <= rd AND (NOT empty_i);

	process(clk, reset)
	begin
		if reset = '1' then
			wr_p <= zero_17b;
			rd_p <= zero_17b;
		elsif rising_edge(clk) then
			if wr_en = '1' then
				if (wr_p = DEPTH-1) then wr_p <= zero_17b;
				else wr_p <= wr_p + 1;
				end if;
			end if;
			if rd_en = '1' then
				if (rd_p = DEPTH-1) then rd_p <= zero_17b;
				else rd_p <= rd_p + 1;
				end if;
			end if;
		end if;
	end process;

	Memory : entity work.BlockMemory port map(
		clock     => clk,
		data      => data_in,
		wraddress => std_logic_vector(wr_p),
		wren      => wr_en,
		rdaddress => std_logic_vector(rd_p),
		q         => data_out
	);

	wr_next <= zero_17b when (wr_p = DEPTH-1) else (wr_p + 1);
	empty_i <= '1' when (wr_p = rd_p) else '0';
	full_i  <= '1' when (wr_next = rd_p) else '0';

	full <= full_i;
	empty <= empty_i;
	wr_ptr <= std_logic_vector(wr_p);
	rd_ptr <= std_logic_vector(rd_p);
end architecture;