library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity binary_to_bcd is
    port (
        binary_in : in  std_logic_vector(7 downto 0);
        hundreds  : out std_logic_vector(3 downto 0);
        tens      : out std_logic_vector(3 downto 0);
        ones      : out std_logic_vector(3 downto 0)
    );
end entity binary_to_bcd;

architecture rtl of binary_to_bcd is
begin

    process(binary_in)
        variable bcd : unsigned(19 downto 0);
    begin
        -- Clear temporary register
        bcd := (others => '0');

        -- Put binary input into lower 8 bits
        bcd(7 downto 0) := unsigned(binary_in);

        -- Double-Dabble algorithm
        for i in 0 to 7 loop

            -- Add 3 to any BCD digit >= 5
            if bcd(11 downto 8) >= 5 then
                bcd(11 downto 8) := bcd(11 downto 8) + 3;
            end if;

            if bcd(15 downto 12) >= 5 then
                bcd(15 downto 12) := bcd(15 downto 12) + 3;
            end if;

            if bcd(19 downto 16) >= 5 then
                bcd(19 downto 16) := bcd(19 downto 16) + 3;
            end if;

            -- Shift left
            bcd := shift_left(bcd, 1);

        end loop;

        -- Assign BCD outputs
        ones     <= std_logic_vector(bcd(11 downto 8));
        tens     <= std_logic_vector(bcd(15 downto 12));
        hundreds <= std_logic_vector(bcd(19 downto 16));

    end process;

end architecture rtl;
