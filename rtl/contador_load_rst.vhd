--------------------------------------------------------------------------------
-- Entidad: contador_load_rst
-- Descripción: Contador síncrono parametrizable en VHDL-2008 con reset síncrono
--              prioritario (rst), precarga paralela (load) y habilitación (en).
--------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity contador_load_rst is
  generic (
    WIDTH : positive := 8
  );
  port (
    clk   : in  std_logic;
    rst   : in  std_logic;
    load  : in  std_logic;
    en    : in  std_logic;
    d_in  : in  std_logic_vector(WIDTH - 1 downto 0);
    q_out : out std_logic_vector(WIDTH - 1 downto 0)
  );
end entity contador_load_rst;

architecture rtl of contador_load_rst is
  signal count_reg : unsigned(WIDTH - 1 downto 0) := (others => '0');
begin

  p_count : process(clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        count_reg <= (others => '0');
      elsif load = '1' then
        count_reg <= unsigned(d_in);
      elsif en = '1' then
        count_reg <= count_reg + 1;
      end if;
    end if;
  end process p_count;

  q_out <= std_logic_vector(count_reg);

end architecture rtl;
